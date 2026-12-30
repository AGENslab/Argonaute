extends Node2D
# La partida. El jugador es una proteína Argonauta dentro de una célula vegetal.
# - Toca un miRNA (naranja) para cargarlo. Espacio lo lanza.
# - Con un miRNA cargado, toca uno de sus mRNA blanco (azul):
#     pareja correcta   -> puntos; el mRNA se corta y el miRNA SIGUE cargado
#                          (como AGO1 en plantas: tras cortar un blanco puede buscar otro)
#     pareja incorrecta -> -1 punto (según la dificultad, también resta tiempo)
# - Rachas sin errores multiplican los puntos (combos); un mRNA co-regulado da +1.
# - Imitadores de blanco (parecen mRNA) y ribonucleasas (enemigos) te quitan el miRNA.
# La red de la partida (Red.parejas) la arma el autoload Red según la dificultad.
# Controles: flechas o WASD, B/Shift = turbo, Espacio = lanzar miRNA, R = reiniciar, Esc = pausa.
# En modo táctil se agregan un joystick y botones en pantalla (scripts/tactil.gd).

const Config := preload("res://scripts/config.gd")
const FuentePixel := preload("res://scripts/arte/fuente_pixel.gd")
const Argonauta := preload("res://scripts/arte/argonauta.gd")
const Ribonucleasa := preload("res://scripts/arte/ribonucleasa.gd")
const Fondo := preload("res://scripts/arte/fondo.gd")
const Tactil := preload("res://scripts/tactil.gd")
const Grafo := preload("res://scripts/grafo.gd")
const Hud := preload("res://scripts/hud.gd")
const Menu := preload("res://scripts/inicio.gd")

# --- Mapa ---
const MIN_INT := Vector2(Config.PARED, Config.PARED)              # interior jugable
const MAX_INT := Config.MAPA - Vector2(Config.PARED, Config.PARED)

# --- Jugador ---
const VEL_JUGADOR := 320.0
const RADIO_JUGADOR := 28.0
const MUSICA_RAPIDA_DESDE := 30.0   # con este tiempo restante, la música se acelera
const DURACION_TURBO := 0.3   # B/Shift: acelera 0.3 s en la dirección actual
const MULT_TURBO := 2.5
const TAM_PIXEL := 4.0        # cada píxel del sprite mide 4x4 en pantalla (16 px -> 64)
const PERIODO_ANIM := 1.0     # segundos que dura cada cuadro del sprite
const INVULNERABLE := 1.5     # segundos sin poder perder otro miRNA tras perder uno

# --- Moléculas ---
# Hitbox ovalada: semiejes (mitad del ancho, mitad del alto) de la secuencia escrita.
const HITBOX_MIRNA := Vector2(30, 14)
const HITBOX_MRNA := Vector2(60, 18)
const PX_LETRA := 3.0         # cada píxel de letra mide 3x3 en pantalla
const LARGO_MIRNA := 5        # bases que se muestran en un miRNA
const LARGO_MRNA := 10        # bases que se muestran en un mRNA (y en un imitador)
const N_MIRNA := 8            # miRNA en el mapa al empezar
const N_MRNA := 14            # mRNA en el mapa al empezar
const MAX_MRNA := 18          # tope de mRNA en el mapa (evita que se llene)
const DIST_CERCANA := 600.0   # al cargar un miRNA, un blanco suyo queda a menos de esto
const PERIODO_MIMO := 2.5     # cada cuánto "parpadea" un imitador y se delata
const DURACION_PARPADEO := 0.3

# --- Ribonucleasas ---
const RADIO_RNASA := 22.0
const PX_RNASA := 4.0
const VEL_RNASA_PASEO := 70.0
const VEL_RNASA_CAZA := 150.0 # más lenta que el jugador (320): se puede escapar
const RADIO_CAZA := 450.0     # persigue al jugador si lleva un miRNA y está a menos de esto

# --- Reglas ---
const PAUSA_ERROR := 1.0      # tras un error, 1 s sin poder volver a fallar
const BONO_MEDALLA := 20.0    # segundos extra al completar todos los blancos de un miRNA
const RACHA_POR_NIVEL := 3    # cada 3 aciertos seguidos sube el multiplicador
const MULT_MAXIMO := 4

# --- Animaciones ---
const DURACION_CAPTURA := 0.3
const DURACION_LANZAMIENTO := 0.35
const DURACION_CORTE := 0.5
const DISTANCIA_LANZAMIENTO := 140.0
const VEL_TRAS_LANZAR := 60.0
const DURACION_GOLPE := 0.25  # la proteína se infla un instante al capturar o lanzar
const DURACION_BANNER := 1.6

# --- Estado del jugador ---
var jugador_pos := Config.MAPA / 2
var cargando := ""            # nombre del miRNA cargado ("" = nada)
var sec_cargada := ""         # su secuencia (se conserva al lanzarlo)
var tiempo_cargado := 0.0     # segundos con el miRNA actual (para la pista con retardo)
var turbo := 0.0
var dir_turbo := Vector2.RIGHT
var ultima_dir := Vector2.RIGHT
var estela: Array = []        # posiciones recientes durante el turbo
var cooldown := 0.0           # pausa tras un error
var invulnerable := 0.0
var golpe := 0.0

# --- Mundo ---
var entidades: Array = []     # {tipo: "mirna"/"mrna"/"mimo", nombre, pos, vel, fase, sec}
var rnasas: Array = []        # {pos, vel, rumbo, giro, fase}
var animaciones: Array = []   # {tipo: "captura"/"lanzamiento"/"corte", ...}
var flotantes: Array = []     # textos que suben y se desvanecen {txt, pos, t, color}

# --- Partida ---
var puntaje := 0
var aciertos := 0
var errores := 0
var racha := 0
var racha_max := 0
var nuevas := 0               # parejas que el jugador no había descubierto nunca
var tiempo := 0.0
var sin_limite := false       # modo Explorar
var musica_rapida := false    # ¿ya se aceleró la música en esta partida?
# Distribución de la pantalla (depende del modo de controles; ver _ready):
var tactil := false           # modo celular: joystick y botones en pantalla
var ancho_panel := Config.ANCHO_PANEL   # columna izquierda: información + red (+ joystick en táctil)
var alto_info := Config.ALTO_INFO       # alto de la información arriba de la red
var alto_red := 0.0                     # alto del panel de la red
var terminado := false
var es_record := false
var tocando := ""             # entidad que se está tocando (para el grafo)
var hechas := {}              # "miRNA|mRNA" -> true, parejas logradas en esta partida
var medallas := {}            # miRNA -> true, miRNA con todos sus blancos emparejados
var paso_tutorial := -1       # -1 = sin tutorial; 0, 1, 2 = paso que se muestra
var banner_texto := ""
var banner_color := Color.WHITE
var banner_t := 99.0          # segundos desde que apareció el banner
var reloj := 0.0

var camara := Camera2D.new()
var textura_fondo: ImageTexture
var grafo: Control
var hud: Control


func _ready() -> void:
	randomize()
	Red.preparar_partida()   # nueva subred cada vez que empieza o se reinicia
	Musica.reproducir()      # música de los niveles (si ya suena, sigue sin cortarse)
	tiempo = Red.ajuste("tiempo")
	sin_limite = tiempo < 0
	textura_fondo = Fondo.crear_textura(Config.MAPA, Config.PARED, Config.SEMILLA_FONDO)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # ampliar sin suavizar: píxeles nítidos
	_crear_acciones()

	add_child(camara)
	camara.position = _objetivo_camara()

	var capa := CanvasLayer.new()
	add_child(capa)
	# Pantalla:  computador -> columna izquierda con la información arriba y la red abajo;
	#            táctil      -> columna izquierda con una línea de información, la red y,
	#                           abajo, la franja del joystick.
	# El área de juego (a la derecha) queda libre en ambos casos.
	var vp := get_viewport_rect().size
	tactil = Ajustes.controles == "tactil"
	if tactil:
		ancho_panel = Config.ANCHO_PANEL_TACTIL
		alto_info = Config.ALTO_INFO_TACTIL
		alto_red = vp.y - alto_info - Config.ALTO_FRANJA_JOYSTICK
	else:
		alto_red = vp.y - alto_info
	grafo = Grafo.new()
	grafo.main = self
	grafo.compacto = true
	grafo.position = Vector2(0, alto_info)
	grafo.size = Vector2(ancho_panel, alto_red)
	if tactil:
		grafo.ampliar_al_tocar = true   # tocar la red la abre en grande (y pausa)
		grafo.ampliar.connect(_ampliar_red)
	capa.add_child(grafo)
	hud = Hud.new()
	hud.main = self
	hud.size = vp
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(hud)
	if tactil:   # joystick y botones en pantalla, para celular
		var controles_tactiles := Tactil.new()
		controles_tactiles.main = self
		controles_tactiles.size = vp
		capa.add_child(controles_tactiles)

	for i in N_MIRNA:
		_crear("mirna")
	for i in N_MRNA:
		_crear("mrna")
	for i in Red.ajuste("mimos"):
		_crear("mimo")
	for i in Red.ajuste("rnasas"):
		_crear_rnasa()
	_asegurar_blancos()
	grafo.construir(Red.parejas)

	if not Progreso.tutorial_visto:
		paso_tutorial = 0
	else:
		_banner(Ajustes.t("banner_inicio"), Color.WHITE)


func _crear_acciones() -> void:
	if not InputMap.has_action("reiniciar"):
		InputMap.add_action("reiniciar")
		var ev_r := InputEventKey.new()
		ev_r.physical_keycode = KEY_R
		InputMap.action_add_event("reiniciar", ev_r)
	if not InputMap.has_action("turbo"):
		InputMap.add_action("turbo")
		# B y Shift: Shift evita el "ghosting" de teclados que no registran ↑+←+B a la vez
		for tecla in [KEY_B, KEY_SHIFT]:
			var ev := InputEventKey.new()
			ev.physical_keycode = tecla
			InputMap.action_add_event("turbo", ev)


# ---------- consultas ----------
func multiplicador() -> int:
	if racha <= 0:
		return 1
	return mini(1 + floori((racha - 1) / float(RACHA_POR_NIVEL)), MULT_MAXIMO)


# Blancos de un miRNA (en la red de la partida) que aún no se han emparejado
func pendientes(mi: String) -> Array:
	var r: Array = []
	for m in Red.parejas[mi]:
		if not hechas.has(Red.clave(mi, m)):
			r.append(m)
	return r


# Prefiere blancos pendientes, para que completar un miRNA sea posible
func _elegir_blanco(mi: String) -> String:
	var p := pendientes(mi)
	if not p.is_empty():
		return p.pick_random()
	return Red.parejas[mi].pick_random()


# miRNA en juego: los del mapa y el cargado
func _mirnas_presentes() -> Array:
	var r: Array = []
	if cargando != "":
		r.append(cargando)
	for e in entidades:
		if e.tipo == "mirna":
			r.append(e.nombre)
	return r


func _contar(tipo: String) -> int:
	var n := 0
	for e in entidades:
		if e.tipo == tipo:
			n += 1
	return n


# ¿Se ve el anillo dorado que marca los blancos? Depende de la dificultad.
func _pista_visible() -> bool:
	var pista: String = Red.ajuste("pista")
	if pista == "siempre":
		return true
	if pista == "retardo":
		return tiempo_cargado >= Red.RETARDO_PISTA
	return false


# ---------- creación ----------
func _crear(tipo: String, nombre := "") -> void:
	if nombre == "":
		if tipo == "mirna":
			nombre = Red.parejas.keys().pick_random()
		elif tipo == "mrna":
			# la mitad de las veces, un blanco de algún miRNA presente; si no, uno cualquiera
			# (los más expresados salen más seguido: ver Red.mrna_al_azar)
			var presentes := _mirnas_presentes()
			if presentes.size() > 0 and randf() < 0.5:
				nombre = _elegir_blanco(presentes.pick_random())
			else:
				nombre = Red.mrna_al_azar()
		else:
			nombre = "???"   # imitador de blanco
	var vel := Vector2.from_angle(randf() * TAU) * randf_range(20, 60)
	entidades.append({"tipo": tipo, "nombre": nombre, "pos": _lugar_al_azar(), "vel": vel,
		"fase": randf() * TAU, "sec": _secuencia_para(tipo)})


func _crear_rnasa() -> void:
	rnasas.append({"pos": _lugar_al_azar(), "vel": Vector2.ZERO, "rumbo": Vector2.RIGHT,
		"giro": 0.0, "fase": randf() * 2.0})


# Posición al azar en el interior, lejos del jugador
func _lugar_al_azar() -> Vector2:
	var pos := jugador_pos
	while pos.distance_to(jugador_pos) < 250:
		pos = Vector2(randf_range(MIN_INT.x + 60, MAX_INT.x - 60), randf_range(MIN_INT.y + 60, MAX_INT.y - 60))
	return pos


func _secuencia_para(tipo: String) -> String:
	if tipo == "mirna":
		return FuentePixel.secuencia_al_azar(LARGO_MIRNA)
	return FuentePixel.secuencia_al_azar(LARGO_MRNA)


func _hitbox(tipo: String) -> Vector2:
	if tipo == "mirna":
		return HITBOX_MIRNA
	return HITBOX_MRNA


# Garantiza que cada miRNA en juego tenga al menos un blanco en el mapa.
# Para el miRNA cargado exige un blanco PENDIENTE (si le quedan), para que
# completar la medalla nunca dependa de la suerte.
# Si ya hay demasiados mRNA, primero quita un señuelo para no llenar el mapa.
func _asegurar_blancos() -> void:
	var mrnas: Array = []
	for e in entidades:
		if e.tipo == "mrna":
			mrnas.append(e.nombre)
	for mi in _mirnas_presentes():
		var buscados: Array = Red.parejas[mi]
		if mi == cargando and not pendientes(mi).is_empty():
			buscados = pendientes(mi)
		var tiene := false
		for b in buscados:
			if b in mrnas:
				tiene = true
				break
		if not tiene:
			if _contar("mrna") >= MAX_MRNA:
				_quitar_senuelo()
			var nuevo := _elegir_blanco(mi)
			_crear("mrna", nuevo)
			mrnas.append(nuevo)


# Quita el mRNA más lejano al jugador que no sea blanco de ningún miRNA en juego
func _quitar_senuelo() -> void:
	var presentes := _mirnas_presentes()
	var elegido = null
	var dist_max := -1.0
	for e in entidades:
		if e.tipo != "mrna":
			continue
		var es_blanco := false
		for mi in presentes:
			if Red.es_pareja(mi, e.nombre):
				es_blanco = true
				break
		var d: float = e.pos.distance_to(jugador_pos)
		if not es_blanco and d > dist_max:
			dist_max = d
			elegido = e
	if elegido != null:
		entidades.erase(elegido)


# ---------- mensajes ----------
func _flotante(txt: String, pos: Vector2, color: Color) -> void:
	flotantes.append({"txt": txt, "pos": pos, "t": 0.0, "color": color})


func _banner(txt: String, color: Color) -> void:
	banner_texto = txt
	banner_color = color
	banner_t = 0.0


# ---------- bucle principal ----------
func _process(delta: float) -> void:
	reloj += delta
	if Input.is_action_just_pressed("ui_cancel"):
		if terminado:   # en la pantalla final, Esc vuelve al menú
			get_tree().change_scene_to_file("res://scenes/inicio.tscn")
		elif paso_tutorial >= 0:   # Esc salta el tutorial
			_terminar_tutorial()
		else:
			_pausar()
		return

	if paso_tutorial >= 0:   # el juego espera mientras se lee el tutorial
		if Input.is_action_just_pressed("ui_accept"):
			Sonido.tocar("mover")
			paso_tutorial += 1
			if paso_tutorial >= hud.TUTORIAL.size():
				_terminar_tutorial()
		queue_redraw()
		return

	if Input.is_action_just_pressed("reiniciar"):
		get_tree().reload_current_scene()
		return

	banner_t += delta
	var siguen: Array = []
	for t in flotantes:
		t.t += delta
		if t.t < 1.2:
			siguen.append(t)
	flotantes = siguen

	if terminado:
		if Input.is_action_just_pressed("ui_accept"):
			get_tree().reload_current_scene()
		queue_redraw()
		return

	if not sin_limite:
		tiempo -= delta
		if tiempo <= MUSICA_RAPIDA_DESDE and not musica_rapida:
			musica_rapida = true
			Musica.acelerar()
		if tiempo <= 0:
			tiempo = 0
			_terminar()
	cooldown = maxf(cooldown - delta, 0.0)
	invulnerable = maxf(invulnerable - delta, 0.0)
	if cargando != "":
		tiempo_cargado += delta

	_mover_jugador(delta)
	_mover_entidades(delta)
	_mover_rnasas(delta)
	_actualizar_animaciones(delta)
	_colisiones()
	_asegurar_blancos()

	camara.position = camara.position.lerp(_objetivo_camara(), minf(1.0, 8.0 * delta))
	queue_redraw()


func _terminar() -> void:
	terminado = true
	es_record = Progreso.registrar_puntaje(Red.dificultad, puntaje)
	Sonido.tocar("fin")


func _terminar_tutorial() -> void:
	paso_tutorial = -1
	Progreso.marcar_tutorial_visto()
	_banner(Ajustes.t("banner_inicio"), Color.WHITE)


func _mover_jugador(delta: float) -> void:
	# Sin normalizar: en diagonal cada eje vale 1, así la rapidez es VEL * sqrt(2)
	var dir := Vector2(Input.get_axis("mover_izquierda", "mover_derecha"), Input.get_axis("mover_arriba", "mover_abajo"))
	if dir != Vector2.ZERO:
		ultima_dir = dir   # el turbo hereda la diagonal (también ×sqrt(2))
	if Input.is_action_just_pressed("turbo") and turbo <= 0:
		turbo = DURACION_TURBO
		dir_turbo = ultima_dir
		Sonido.tocar("turbo")
	if turbo > 0:
		turbo -= delta
		jugador_pos += dir_turbo * VEL_JUGADOR * MULT_TURBO * delta
		estela.push_front(jugador_pos)
	else:
		jugador_pos += dir * VEL_JUGADOR * delta
	if estela.size() > 12 or (turbo <= 0 and estela.size() > 0):
		estela.pop_back()
	jugador_pos = jugador_pos.clamp(MIN_INT + Vector2.ONE * RADIO_JUGADOR, MAX_INT - Vector2.ONE * RADIO_JUGADOR)

	if Input.is_action_just_pressed("ui_select") and cargando != "":   # Espacio: lanzar
		# Sale hacia atrás de donde avanza la proteína, para no recapturarlo.
		# Si está quieta, sale hacia abajo.
		var avance := dir
		if turbo > 0:
			avance = dir_turbo
		var direccion := Vector2.DOWN
		if avance != Vector2.ZERO:
			direccion = -avance.normalized()
		var margen := HITBOX_MIRNA + Vector2(5, 5)
		var destino := (jugador_pos + direccion * DISTANCIA_LANZAMIENTO).clamp(MIN_INT + margen, MAX_INT - margen)
		animaciones.append({"tipo": "lanzamiento", "nombre": cargando, "desde": jugador_pos,
			"hasta": destino, "dir": direccion, "sec": sec_cargada, "t": 0.0})
		golpe = DURACION_GOLPE
		cargando = ""
		Sonido.tocar("lanzar")


# Las moléculas flotan y rebotan en los bordes
func _mover_entidades(delta: float) -> void:
	for e in entidades:
		e.pos += e.vel * delta
		var h := _hitbox(e.tipo)
		var lo := MIN_INT + h
		var hi := MAX_INT - h
		if e.pos.x < lo.x: e.vel.x = absf(e.vel.x)
		if e.pos.x > hi.x: e.vel.x = -absf(e.vel.x)
		if e.pos.y < lo.y: e.vel.y = absf(e.vel.y)
		if e.pos.y > hi.y: e.vel.y = -absf(e.vel.y)
		e.pos = e.pos.clamp(lo, hi)


# Las ribonucleasas pasean al azar; si llevas un miRNA y estás cerca, te persiguen
func _mover_rnasas(delta: float) -> void:
	for r in rnasas:
		var deseada: Vector2
		if cargando != "" and r.pos.distance_to(jugador_pos) < RADIO_CAZA:
			deseada = (jugador_pos - r.pos).normalized() * VEL_RNASA_CAZA
		else:
			r.giro -= delta
			if r.giro <= 0:
				r.giro = randf_range(1.5, 3.5)
				r.rumbo = Vector2.from_angle(randf() * TAU)
			deseada = r.rumbo * VEL_RNASA_PASEO
		r.vel = r.vel.lerp(deseada, minf(1.0, 3.0 * delta))   # gira suave
		r.pos += r.vel * delta
		var lo := MIN_INT + Vector2.ONE * RADIO_RNASA
		var hi := MAX_INT - Vector2.ONE * RADIO_RNASA
		if r.pos.x < lo.x or r.pos.x > hi.x:
			r.vel.x = -r.vel.x
			r.rumbo.x = -r.rumbo.x
		if r.pos.y < lo.y or r.pos.y > hi.y:
			r.vel.y = -r.vel.y
			r.rumbo.y = -r.rumbo.y
		r.pos = r.pos.clamp(lo, hi)


func _colisiones() -> void:
	tocando = ""
	for e in entidades.duplicate():
		if not _toca(e):
			continue
		if e.tipo == "mimo":
			if cargando != "":
				_perder_mirna(Ajustes.t("perdido_mimo"))
				entidades.erase(e)   # el imitador se va a otra parte
				_crear("mimo")
			continue
		tocando = e.nombre
		if e.tipo == "mirna" and cargando == "":
			_capturar(e)
		elif e.tipo == "mrna" and cargando != "" and cooldown == 0:
			_intentar_pareja(e)

	if cargando != "" and invulnerable == 0:
		for r in rnasas:
			if r.pos.distance_to(jugador_pos) < RADIO_JUGADOR + RADIO_RNASA:
				_perder_mirna(Ajustes.t("perdido_rnasa"))
				invulnerable = INVULNERABLE
				r.vel = (r.pos - jugador_pos).normalized() * 300.0   # rebota lejos
				break


func _capturar(e: Dictionary) -> void:
	cargando = e.nombre
	sec_cargada = e.sec
	tiempo_cargado = 0.0
	entidades.erase(e)
	animaciones.append({"tipo": "captura", "nombre": e.nombre, "desde": e.pos, "hasta": jugador_pos,
		"dir": Vector2.ZERO, "sec": e.sec, "t": 0.0})
	golpe = DURACION_GOLPE
	_flotante(Ajustes.t("cargado") % Red.corto(e.nombre), jugador_pos, Config.C_MIRNA)
	Sonido.tocar("captura")
	_acercar_blanco()


# Al cargar un miRNA, asegura que uno de sus blancos pendientes quede cerca del jugador.
# Primero busca uno que ya esté cerca; si no hay, trae uno lejano (no se ve moverse);
# si no hay ninguno en el mapa, crea uno nuevo, quitando antes un señuelo si se llegó al tope.
func _acercar_blanco() -> void:
	var buscados := pendientes(cargando)
	if buscados.is_empty():
		buscados = Red.parejas[cargando]
	var lejano = null
	for e in entidades:
		if e.tipo == "mrna" and e.nombre in buscados:
			if e.pos.distance_to(jugador_pos) < DIST_CERCANA:
				return   # ya hay uno cerca
			lejano = e
	if lejano != null:
		lejano.pos = _lugar_cercano()
		return
	if _contar("mrna") >= MAX_MRNA:
		_quitar_senuelo()
	_crear("mrna", _elegir_blanco(cargando))
	entidades[-1].pos = _lugar_cercano()


# Un punto a entre 250 y 450 px del jugador, dentro de la célula
func _lugar_cercano() -> Vector2:
	var p := jugador_pos + Vector2.from_angle(randf() * TAU) * randf_range(250.0, 450.0)
	var margen := HITBOX_MRNA + Vector2(10, 10)
	return p.clamp(MIN_INT + margen, MAX_INT - margen)


func _intentar_pareja(e: Dictionary) -> void:
	if Red.es_pareja(cargando, e.nombre):
		var mult_antes := multiplicador()
		racha += 1
		racha_max = maxi(racha_max, racha)
		var base := 1
		if Red.es_corregulado(e.nombre):
			base += 1   # bono: este mRNA lo regulan varios miRNA
		var puntos := base * multiplicador()
		puntaje += puntos
		aciertos += 1
		hechas[Red.clave(cargando, e.nombre)] = true
		var txt := "+%d" % puntos
		if base > 1:
			txt += Ajustes.t("coregulado")
		_flotante(txt, e.pos, Config.C_OK)
		if Progreso.descubrir(cargando, e.nombre):
			nuevas += 1
			_flotante(Ajustes.t("nueva_red"), e.pos + Vector2(0, 46), Config.C_MRNA)
		Sonido.tocar("corte")
		# combo: avisar cada vez que sube el multiplicador
		if multiplicador() > mult_antes:
			_banner(Ajustes.t("combo") % multiplicador(), Config.C_OK)
			Sonido.tocar("combo")
		if not medallas.has(cargando) and pendientes(cargando).is_empty():
			medallas[cargando] = true
			if not sin_limite:
				tiempo += BONO_MEDALLA
				_flotante("+%d S" % int(BONO_MEDALLA), jugador_pos + Vector2(0, -50), Config.C_OK)
			_banner(Ajustes.t("medalla") % Red.corto(cargando), Config.C_OK)
			Sonido.tocar("medalla")
		# El mRNA cortado se parte en dos (animación) y aparece otro en el mapa.
		# El miRNA no se libera: Argonauta lo mantiene cargado y puede seguir cortando.
		animaciones.append({"tipo": "corte", "pos": e.pos, "sec": e.sec, "t": 0.0})
		entidades.erase(e)
		_crear("mrna")
	else:
		errores += 1
		racha = 0
		cooldown = PAUSA_ERROR
		if Red.ajuste("penaliza"):
			puntaje -= 1
			_flotante("-1", e.pos, Config.C_ERROR)
		var castigo: float = Red.ajuste("castigo_tiempo")
		if castigo > 0 and not sin_limite:
			tiempo = maxf(tiempo - castigo, 0.0)
			_flotante("-%d S" % int(castigo), jugador_pos + Vector2(0, -50), Config.C_ERROR)
		_banner(Ajustes.t("no_blanco"), Config.C_ERROR)
		Sonido.tocar("error")


# Un imitador o una ribonucleasa te quitan el miRNA: se pierde y aparece otro en el mapa
func _perder_mirna(motivo: String) -> void:
	if cargando == "":
		return
	_flotante(Ajustes.t("mirna_perdido"), jugador_pos, Config.C_ERROR)
	_banner(motivo, Config.C_ERROR)
	Sonido.tocar("perdido")
	cargando = ""
	sec_cargada = ""
	tiempo_cargado = 0.0
	racha = 0
	_crear("mirna")


# Avanza las animaciones. Al terminar un lanzamiento, el miRNA vuelve al mapa.
func _actualizar_animaciones(delta: float) -> void:
	golpe = maxf(golpe - delta, 0.0)
	var siguen: Array = []
	for a in animaciones:
		a.t += delta
		if a.tipo == "captura":
			a.hasta = jugador_pos   # persigue al jugador mientras entra
			if a.t < DURACION_CAPTURA:
				siguen.append(a)
		elif a.tipo == "corte":
			if a.t < DURACION_CORTE:
				siguen.append(a)
		else:
			if a.t < DURACION_LANZAMIENTO:
				siguen.append(a)
			else:
				_crear("mirna", a.nombre)
				entidades[-1].pos = a.hasta
				entidades[-1].vel = a.dir * VEL_TRAS_LANZAR
				entidades[-1].sec = a.sec   # vuelve con la misma secuencia
	animaciones = siguen


# ¿El jugador (círculo) toca a la entidad (óvalo)?
# Se agranda el óvalo en el radio del jugador y se revisa si su centro cae dentro:
# (dx / ancho)² + (dy / alto)² <= 1
func _toca(e: Dictionary) -> bool:
	var h := _hitbox(e.tipo)
	var d: Vector2 = e.pos - jugador_pos
	var ancho := h.x + RADIO_JUGADOR
	var alto := h.y + RADIO_JUGADOR
	var valor := (d.x / ancho) * (d.x / ancho) + (d.y / alto) * (d.y / alto)
	return valor <= 1.0


# true si hay un miRNA entrando al surco en este momento
func _capturando() -> bool:
	for a in animaciones:
		if a.tipo == "captura":
			return true
	return false


# Modo táctil: tocar la red la muestra a pantalla completa (con sus fichas) y pausa el juego.
# El botón VOLVER la cierra y la partida sigue.
func _ampliar_red() -> void:
	if terminado or paso_tutorial >= 0:
		return
	get_tree().paused = true
	var capa := CanvasLayer.new()
	capa.layer = 20
	capa.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(capa)
	var grande := Grafo.new()
	grande.main = self
	grande.con_boton_volver = true
	grande.size = get_viewport_rect().size
	capa.add_child(grande)
	grande.construir(Red.parejas)
	grande.volver.connect(_cerrar_red_ampliada.bind(capa))
	Sonido.tocar("aceptar")


func _cerrar_red_ampliada(capa: CanvasLayer) -> void:
	capa.queue_free()
	get_tree().paused = false
	Sonido.tocar("aceptar")


# Pausa el juego y muestra el menú (inicio.gd en modo pausa) encima de todo.
# El menú sigue funcionando con el juego pausado gracias a PROCESS_MODE_ALWAYS.
func _pausar() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 10   # por encima del HUD y del panel del grafo
	capa.process_mode = Node.PROCESS_MODE_ALWAYS
	var menu = Menu.new()
	menu.modo = "pausa"
	capa.add_child(menu)
	add_child(capa)
	get_tree().paused = true
	Sonido.tocar("mover")


# Zona de juego visible = pantalla menos el panel. Se centra en el jugador
# y se acota para que nunca muestre nada fuera del mapa.
func _objetivo_camara() -> Vector2:
	var vp := get_viewport_rect().size
	var medio := Vector2((vp.x - ancho_panel) / 2.0, vp.y / 2.0)
	var c := jugador_pos.clamp(medio, Config.MAPA - medio)
	# el centro de la pantalla está ancho_panel/2 a la izquierda del centro de la zona de juego
	return c - Vector2(ancho_panel / 2.0, 0)


# ---------- dibujo ----------
func _draw() -> void:
	_dibujar_pared()

	var blancos: Array = Red.parejas.get(cargando, [])
	var pista := _pista_visible()
	for e in entidades:
		var h := _hitbox(e.tipo)
		var c := Config.C_MRNA
		var etiqueta := Red.corto(e.nombre)
		if e.tipo == "mirna":
			c = Config.C_MIRNA
		elif e.tipo == "mimo":
			etiqueta = "???"
			if fmod(reloj + e.fase, PERIODO_MIMO) < DURACION_PARPADEO:
				c = Config.C_MIMO   # se delata un instante
		draw_colored_polygon(_elipse(e.pos, h + Vector2(6, 6)), Color(c, 0.10))   # halo = forma de la hitbox
		FuentePixel.dibujar_secuencia(self, e.pos, e.sec, PX_LETRA, c, reloj * 3 + e.fase)
		if pista and e.tipo == "mrna" and e.nombre in blancos:
			# anillo dorado: tenue si esa pareja ya está en la red de la partida
			var crece := 8 + sin(reloj * 6) * 3
			var anillo := _elipse(e.pos, h + Vector2(crece, crece))
			anillo.append(anillo[0])   # repetir el primer punto para cerrar la línea
			if hechas.has(Red.clave(cargando, e.nombre)):
				draw_polyline(anillo, Color(Config.C_OK, 0.3), 2)
			else:
				draw_polyline(anillo, Config.C_OK, 3)
		FuentePixel.dibujar_texto(self, e.pos + Vector2(0, -h.y - 16), etiqueta, 2.0, Color.WHITE, Color.WHITE, 0.0, 0.0, false, 0.85)

	if pista and Red.ajuste("flechas"):   # en Difícil no hay flechas
		_dibujar_flechas_blancos(blancos)

	# estela del turbo
	for i in estela.size():
		var a := 1.0 - float(i) / 12.0
		draw_circle(estela[i], RADIO_JUGADOR * a, Color(Config.C_JUGADOR.lightened(0.3), 0.25 * a))

	# ribonucleasas: mastican (abren y cierran la boca) y miran hacia donde van
	for r in rnasas:
		var cuadro_r: Array = Ribonucleasa.ABIERTA
		if int(reloj * 4.0 + r.fase) % 2 == 1:
			cuadro_r = Ribonucleasa.CERRADA
		draw_circle(r.pos, RADIO_RNASA + 10, Color(Config.C_RNASA, 0.12))
		Ribonucleasa.dibujar(self, r.pos, cuadro_r, PX_RNASA, r.vel.x < 0)

	_dibujar_animaciones()

	# jugador: sprite pixel art que cambia de cuadro cada PERIODO_ANIM segundos
	var parpadea := invulnerable > 0 and int(reloj * 10.0) % 2 == 0
	if not parpadea:
		var cj := Config.C_JUGADOR
		if cooldown > 0:
			cj = Config.C_ERROR
		draw_circle(jugador_pos, RADIO_JUGADOR + 14, Color(cj, 0.15))   # halo
		var cuadro: Array = Argonauta.NORMAL
		if int(reloj / PERIODO_ANIM) % 2 == 1:
			cuadro = Argonauta.ESTRECHO
		var color_surco := Config.C_SURCO
		if cargando != "" and not _capturando():
			color_surco = Config.C_MIRNA   # el miRNA cargado se ve dentro del surco
		var mezcla := 0.0
		if cooldown > 0:
			mezcla = 0.5   # tras un error la proteína se tiñe de rojo
		var px := TAM_PIXEL
		if golpe > 0:
			px = TAM_PIXEL + 1   # se infla un instante al capturar o lanzar
		Argonauta.dibujar(self, jugador_pos, cuadro, px, color_surco, Config.C_ERROR, mezcla)
	if cargando != "":
		FuentePixel.dibujar_texto(self, jugador_pos + Vector2(0, RADIO_JUGADOR + 22), Red.corto(cargando), 3.0, Config.C_MIRNA, Config.C_MIRNA, 0.0, 0.0, false)

	# textos flotantes
	for t in flotantes:
		var alfa: float = 1.0 - t.t / 1.2
		FuentePixel.dibujar_texto(self, t.pos + Vector2(0, -40 - t.t * 70), t.txt, 4.0, t.color, t.color, 0.0, 0.0, false, alfa)


# Flecha dorada en el borde de la zona visible apuntando a cada blanco pendiente
# que está fuera de pantalla (solo cuando la pista está activa).
func _dibujar_flechas_blancos(blancos: Array) -> void:
	var vp := get_viewport_rect().size
	var arriba_izq := camara.position - vp / 2.0 + Vector2(ancho_panel, 0)
	var visible := Rect2(arriba_izq, vp - Vector2(ancho_panel, 0))
	var borde := visible.grow(-40)
	for e in entidades:
		if e.tipo != "mrna" or not e.nombre in blancos:
			continue
		if hechas.has(Red.clave(cargando, e.nombre)) or visible.has_point(e.pos):
			continue
		var dir: Vector2 = (e.pos - jugador_pos).normalized()
		var punta: Vector2 = e.pos.clamp(borde.position, borde.end)
		var lado := dir.orthogonal() * 12.0
		var pulso := 1.0 + 0.15 * sin(reloj * 6.0)
		var flecha := PackedVector2Array([punta + dir * 18.0 * pulso, punta - dir * 10.0 + lado, punta - dir * 10.0 - lado])
		draw_colored_polygon(flecha, Config.C_OK)
		draw_polyline(PackedVector2Array([flecha[0], flecha[1], flecha[2], flecha[0]]), Color(0, 0, 0, 0.8), 2.0)


func _dibujar_animaciones() -> void:
	for a in animaciones:
		if a.tipo == "corte":
			# el mRNA se parte en dos mitades que se separan y se desvanecen
			var k: float = a.t / DURACION_CORTE
			var alfa := 1.0 - k
			var sec: String = a.sec
			var mitad := sec.length() / 2
			var izq := sec.substr(0, mitad)
			var der := sec.substr(mitad)
			var ancho_mitad := FuentePixel.ancho(izq, PX_LETRA) / 2.0 + 6.0
			var p_izq: Vector2 = a.pos + Vector2(-ancho_mitad - k * 50.0, k * 30.0)
			var p_der: Vector2 = a.pos + Vector2(ancho_mitad + k * 50.0, -k * 20.0)
			FuentePixel.dibujar_secuencia(self, p_izq, izq, PX_LETRA, Config.C_MRNA, reloj * 3, alfa)
			FuentePixel.dibujar_secuencia(self, p_der, der, PX_LETRA, Config.C_MRNA, reloj * 3, alfa)
			continue
		var k2: float
		var escala: float   # 1 = tamaño normal, 0.3 = dentro del surco
		if a.tipo == "captura":
			k2 = a.t / DURACION_CAPTURA
			k2 = k2 * k2   # acelera al final, como si lo succionara
			escala = 1.0 - 0.7 * k2
		else:
			k2 = a.t / DURACION_LANZAMIENTO
			k2 = 1.0 - (1.0 - k2) * (1.0 - k2)   # sale rápido y frena
			escala = 0.3 + 0.7 * k2
		var p: Vector2 = a.desde.lerp(a.hasta, k2)
		FuentePixel.dibujar_secuencia(self, p, a.sec, PX_LETRA * escala, Config.C_MIRNA, reloj * 3)


func _dibujar_pared() -> void:
	# 1) fondo pixel art: pared celular, citoplasma y organelos (ver fondo.gd)
	draw_texture_rect(textura_fondo, Rect2(Vector2.ZERO, Config.MAPA), false)
	var interior := Rect2(MIN_INT, MAX_INT - MIN_INT)
	# 2) membrana: marco cuadrado, doble línea (las dos hojas) con banda interna y brillo
	var memb := interior.grow(18)            # eje de la membrana, justo fuera del interior
	draw_rect(memb.grow(18), Color(Config.C_CABEZA, 0.10), false, 20)   # brillo exterior
	draw_rect(memb, Color(Config.C_COLA, 0.35), false, 22)              # banda hidrofóbica
	draw_rect(memb.grow(11), Config.C_CABEZA, false, 6)                 # hoja externa
	draw_rect(memb.grow(-11), Config.C_CABEZA, false, 6)                # hoja interna


# Puntos de un óvalo (32 lados), para el halo y el anillo de pista
func _elipse(centro: Vector2, semiejes: Vector2) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for i in 32:
		var ang := TAU * i / 32.0
		puntos.append(centro + Vector2(cos(ang) * semiejes.x, sin(ang) * semiejes.y))
	return puntos
