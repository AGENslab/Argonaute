extends Node
# Autoload "Red": la red de regulación miRNA -> mRNA de Añañuca.
# - Lee el TSV una sola vez y guarda la red completa con sus datos de expresión.
# - Arma la subred de cada partida según la dificultad elegida en el menú.
# Cualquier escena la usa directamente:  Red.parejas, Red.es_pareja(...), Red.corto(...)

const Config := preload("res://scripts/config.gd")
const Disposicion := preload("res://scripts/arte/disposicion.gd")

# Ajustes de cada dificultad ("nombre" es la clave de su texto en textos.gd).
#   n_mirna        : cuántos miRNA entran a la subred (0 = la red completa)
#   min/max_blancos: rango de blancos que puede tener un miRNA elegido
#   senuelos_todos : los mRNA que no son blancos salen de la red completa (más difícil)
#   pista          : "siempre", "retardo" (aparece tras unos segundos) o "nunca"
#   flechas        : si se muestran flechas hacia los blancos que están fuera de pantalla
#   castigo_tiempo : segundos que se pierden con un error
#   penaliza       : si un error resta puntos
#   mimos, rnasas  : cuántos imitadores de blanco y ribonucleasas hay en el mapa
#   tiempo         : duración de la partida en segundos (-1 = sin límite)
const DIFICULTADES := {
	"facil": {"nombre": "dif_facil", "n_mirna": 7, "min_blancos": 2, "max_blancos": 5,
		"senuelos_todos": false, "pista": "siempre", "flechas": true, "castigo_tiempo": 0.0, "penaliza": true,
		"mimos": 0, "rnasas": 0, "tiempo": 150.0},
	"medio": {"nombre": "dif_medio", "n_mirna": 15, "min_blancos": 1, "max_blancos": 12,
		"senuelos_todos": true, "pista": "retardo", "flechas": true, "castigo_tiempo": 0.0, "penaliza": true,
		"mimos": 1, "rnasas": 1, "tiempo": 120.0},
	"dificil": {"nombre": "dif_dificil", "n_mirna": 0, "min_blancos": 1, "max_blancos": 99,
		"senuelos_todos": true, "pista": "siempre", "flechas": false, "castigo_tiempo": 3.0, "penaliza": true,
		"mimos": 2, "rnasas": 2, "tiempo": 120.0},
	"explorar": {"nombre": "dif_explorar", "n_mirna": 0, "min_blancos": 1, "max_blancos": 99,
		"senuelos_todos": true, "pista": "siempre", "flechas": true, "castigo_tiempo": 0.0, "penaliza": false,
		"mimos": 0, "rnasas": 0, "tiempo": -1.0},
}
const RETARDO_PISTA := 3.0    # en "medio", segundos con el miRNA cargado antes de ver la pista

# --- Red completa ---
var completa := {}            # miRNA -> [mRNA blanco]
var reguladores := {}         # mRNA -> [miRNA que lo regulan]
var log2fc_mirna := {}        # miRNA -> log2FC
var padj_mirna := {}          # miRNA -> padj
var log2fc_mrna := {}         # mRNA -> log2FC
var padj_mrna := {}           # mRNA -> padj
var direccion := {}           # "miRNA|mRNA" -> p. ej. "miRNA_down_mRNA_up"
var total_completa := 0

# --- Partida actual ---
var dificultad := "facil"
var parejas := {}             # subred de la partida: miRNA -> [mRNA blanco]
var total_parejas := 0
var mrna_partida: Array = []  # mRNA que pueden aparecer en el mapa (blancos y señuelos)


func _ready() -> void:
	_cargar()
	preparar_partida()
	# La disposición de la red completa tarda casi un segundo: se calcula una vez al abrir
	# el juego y queda guardada para la pantalla Red descubierta y los niveles con la red completa.
	Disposicion.calcular(completa)


func ajuste(clave: String):
	return DIFICULTADES[dificultad][clave]


static func corto(nombre: String) -> String:
	return nombre.replace("new_ananuca_", "miR-").replace("TRINITY_", "")


static func clave(mirna: String, mrna: String) -> String:
	return mirna + "|" + mrna


func es_pareja(mirna: String, mrna: String) -> bool:
	return parejas.has(mirna) and mrna in parejas[mirna]


# true si el mRNA lo regula más de un miRNA (en la red completa)
func es_corregulado(mrna: String) -> bool:
	return reguladores.has(mrna) and reguladores[mrna].size() > 1


# ---------- lectura del TSV ----------
func _cargar() -> void:
	var f := FileAccess.open(Config.ARCHIVO_PAREJAS, FileAccess.READ)
	if f == null:
		push_error("No se pudo abrir " + Config.ARCHIVO_PAREJAS)
		return
	var cab := f.get_line().split("\t")
	var i_mi := cab.find("miRNA")
	var i_m := cab.find("target_gene")
	var i_fc_mi := cab.find("mirna_log2FC")
	var i_p_mi := cab.find("mirna_padj")
	var i_fc_m := cab.find("mrna_log2FC")
	var i_p_m := cab.find("mrna_padj")
	var i_dir := cab.find("direction")
	while not f.eof_reached():
		var col := f.get_line().split("\t")
		if col.size() < cab.size() or col[i_mi] == "":
			continue
		var mi: String = col[i_mi]
		var m: String = col[i_m]
		if not completa.has(mi):
			completa[mi] = []
		if m in completa[mi]:
			continue
		completa[mi].append(m)
		if not reguladores.has(m):
			reguladores[m] = []
		reguladores[m].append(mi)
		log2fc_mirna[mi] = float(col[i_fc_mi])
		padj_mirna[mi] = float(col[i_p_mi])
		log2fc_mrna[m] = float(col[i_fc_m])
		padj_mrna[m] = float(col[i_p_m])
		direccion[clave(mi, m)] = col[i_dir]
		total_completa += 1


# ---------- subred de la partida ----------
# Se llama al empezar cada partida (o al reiniciar), con la dificultad ya elegida.
func preparar_partida() -> void:
	parejas = {}
	total_parejas = 0
	var elegidos: Array = []
	if ajuste("n_mirna") <= 0:
		elegidos = completa.keys()
	else:
		elegidos = _subred_conectada(ajuste("n_mirna"), ajuste("min_blancos"), ajuste("max_blancos"))
	for mi in elegidos:
		parejas[mi] = completa[mi].duplicate()
		total_parejas += parejas[mi].size()

	mrna_partida = []
	if ajuste("senuelos_todos"):
		mrna_partida = reguladores.keys()
	else:
		for mi in parejas:
			for m in parejas[mi]:
				if not m in mrna_partida:
					mrna_partida.append(m)


# Elige 'n' miRNA (con entre min_b y max_b blancos) que estén conectados entre sí
# por blancos compartidos, recorriendo la red en anchura (BFS) desde una semilla al azar.
# Si un grupo conectado se acaba antes de llegar a 'n', parte otro desde una nueva semilla.
# Así el panel muestra un trozo real de la red, no nodos sueltos.
func _subred_conectada(n: int, min_b: int, max_b: int) -> Array:
	var candidatos: Array = []
	for mi in completa:
		var grado: int = completa[mi].size()
		if grado >= min_b and grado <= max_b:
			candidatos.append(mi)
	candidatos.shuffle()

	var elegidos: Array = []
	var cola: Array = []
	while elegidos.size() < n and (not cola.is_empty() or not candidatos.is_empty()):
		if cola.is_empty():
			cola.append(candidatos.pop_back())   # nueva semilla
		var mi: String = cola.pop_front()
		if mi in elegidos:
			continue
		elegidos.append(mi)
		candidatos.erase(mi)
		# vecinos: otros miRNA que comparten algún blanco con este
		for m in completa[mi]:
			for otro in reguladores[m]:
				if otro in candidatos and not otro in cola:
					cola.append(otro)
	return elegidos


# mRNA al azar para el mapa, con más probabilidad para los más expresados:
# el peso es |log2FC| del mRNA (un mRNA con log2FC 6 sale ~6 veces más que uno con 1).
func mrna_al_azar() -> String:
	var total := 0.0
	for m in mrna_partida:
		total += absf(log2fc_mrna[m])
	var r := randf() * total
	for m in mrna_partida:
		r -= absf(log2fc_mrna[m])
		if r <= 0.0:
			return m
	return mrna_partida[mrna_partida.size() - 1]
