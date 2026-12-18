extends Node
# Autoload "Progreso": lo que se guarda entre partidas (en user://progreso.cfg).
# - Las parejas de la red de Añañuca que el jugador ya descubrió (se acumulan).
# - Si ya vio el tutorial.
# - El mejor puntaje de cada dificultad.

const Config := preload("res://scripts/config.gd")

var descubiertas := {}        # "miRNA|mRNA" -> true
var tutorial_visto := false
var records := {}             # dificultad -> mejor puntaje


func _ready() -> void:
	cargar()


func cargar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(Config.ARCHIVO_PROGRESO) != OK:
		return   # primera vez: no hay nada guardado
	descubiertas = {}
	for c in cfg.get_value("red", "descubiertas", []):
		descubiertas[c] = true
	tutorial_visto = cfg.get_value("general", "tutorial_visto", false)
	records = cfg.get_value("general", "records", {})


func guardar() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("red", "descubiertas", descubiertas.keys())
	cfg.set_value("general", "tutorial_visto", tutorial_visto)
	cfg.set_value("general", "records", records)
	cfg.save(Config.ARCHIVO_PROGRESO)


# Registra una pareja. Devuelve true si es nueva para la red del jugador.
func descubrir(mirna: String, mrna: String) -> bool:
	var c := mirna + "|" + mrna
	if descubiertas.has(c):
		return false
	descubiertas[c] = true
	guardar()
	return true


# miRNA de la red completa con todos sus blancos descubiertos
func medallas_totales() -> int:
	var n := 0
	for mi in Red.completa:
		var completo := true
		for m in Red.completa[mi]:
			if not descubiertas.has(mi + "|" + m):
				completo = false
				break
		if completo:
			n += 1
	return n


# Guarda el puntaje si es récord. Devuelve true si lo es.
func registrar_puntaje(dificultad: String, puntos: int) -> bool:
	if records.has(dificultad) and records[dificultad] >= puntos:
		return false
	records[dificultad] = puntos
	guardar()
	return true


func marcar_tutorial_visto() -> void:
	tutorial_visto = true
	guardar()
