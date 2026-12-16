extends Node2D
# El jugador es una proteína (tipo Argonauta) en un mapa 2D más grande que la pantalla.
# - Toca un miRNA para cargarlo (solo uno a la vez). Espacio lo suelta.
# - Con un miRNA cargado, toca un mRNA:
#     pareja permitida  -> +1 punto, ambos desaparecen y aparecen nuevos
#     pareja prohibida  -> -1 punto (con pausa corta para no restar en cada frame)
# Controles: flechas, B/Shift = turbo, Espacio = soltar miRNA, R = reiniciar (Enter también al final).

const MAPA := Vector2(2400, 1800)
const VEL_JUGADOR := 320.0
const RADIO_JUGADOR := 28.0
const RADIO_ENTIDAD := 20.0
const N_MIRNA := 8
const N_MRNA := 14
const TIEMPO_PARTIDA := 120.0
const PAUSA_ERROR := 1.0
const BONO_MEDALLA := 20.0    # segundos extra al completar todos los blancos de un miRNA
const DURACION_TURBO := 0.3   # tecla B: acelera 0.3 s en la dirección actual
const MULT_TURBO := 2.5
const ANCHO_PANEL := 720
const PARED := 110            # franja exterior: membrana plasmática + espacio extracelular (los 4 lados)
const C_PARED := Color("5a8f3c")   # (sin uso; se mantiene por compatibilidad)
const C_CABEZA := Color("ffb3c7")  # cabezas polares de los fosfolípidos
const C_COLA := Color("f7d488")    # colas hidrofóbicas
# Interior jugable: el mapa menos la pared en los 4 lados
const MIN_INT := Vector2(PARED, PARED)
const MAX_INT := MAPA - Vector2(PARED, PARED)

const C_MIRNA := Color("ff9f1c")
const C_MRNA := Color("2ec4b6")
const C_JUGADOR := Color("4d96ff")
const C_OK := Color("ffd166")
const C_ERROR := Color("ef476f")

# Tabla de parejas permitidas (miRNA -> [mRNAs blanco]), cargada desde el TSV
const ARCHIVO_PAREJAS := "res://top250_inverse_plant_miRNA_mRNA_pairs.tsv"
var PAREJAS := {}
var total_parejas := 0

var jugador_pos := MAPA / 2
var cargando := ""            # nombre del miRNA cargado ("" = nada)
var entidades: Array = []     # cada una: {tipo, nombre, pos, vel}
var puntaje := 0
var aciertos := 0
var errores := 0
var tiempo := TIEMPO_PARTIDA
var cooldown := 0.0
var terminado := false
var tocando := ""             # entidad que el jugador está tocando (para el grafo)
var hechas := {}              # "miRNA|mRNA" -> true, parejas logradas
var medallas := {}            # miRNA -> true, miRNAs con todos sus blancos emparejados
var flotantes: Array = []     # textos que suben y se desvanecen {txt, pos, t, color}
var reloj := 0.0              # para animaciones (pulsos)
var turbo := 0.0              # tiempo restante de aceleración
var dir_turbo := Vector2.RIGHT
var ultima_dir := Vector2.RIGHT   # última dirección de movimiento (si B se aprieta quieto)
var estela: Array = []        # posiciones recientes del jugador durante el turbo

var camara := Camera2D.new()
var lbl_puntaje := Label.new()
var lbl_info := Label.new()
var lbl_banner := Label.new()
var lbl_fin := Label.new()
var tween_banner: Tween

static func corto(n: String) -> String:
	return n.replace("new_ananuca_", "miR-").replace("TRINITY_", "")

func _estilo(tam: int, color := Color.WHITE, borde := 6) -> LabelSettings:
	var s := LabelSettings.new()
	s.font_size = tam
	s.font_color = color
	s.outline_size = borde
	s.outline_color = Color(0, 0, 0, 0.9)
	s.shadow_size = 4
	s.shadow_color = Color(0, 0, 0, 0.5)
	s.shadow_offset = Vector2(2, 3)
	return s

func _ready() -> void:
	randomize()
	_cargar_parejas()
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
	add_child(camara)
	# La cámara se calcula a mano en _mover_camara(): sin limits/offset de Godot.
	camara.position = _objetivo_camara()

	var capa := CanvasLayer.new()
	add_child(capa)
	var vp := get_viewport_rect().size
	var grafo := preload("res://grafo.gd").new()
	grafo.main = self
	grafo.size = Vector2(ANCHO_PANEL, vp.y)
	capa.add_child(grafo)

	lbl_puntaje.label_settings = _estilo(44, C_OK, 10)
	lbl_puntaje.position = Vector2(ANCHO_PANEL + 24, 14)
	lbl_info.label_settings = _estilo(22)
	lbl_info.position = Vector2(ANCHO_PANEL + 26, 78)
	lbl_banner.label_settings = _estilo(56, C_OK, 14)
	lbl_fin.label_settings = _estilo(40, Color.WHITE, 12)
	for l in [lbl_banner, lbl_fin]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.position = Vector2(ANCHO_PANEL, 0)
		l.size = Vector2(vp.x - ANCHO_PANEL, vp.y * 0.6)
	lbl_fin.size.y = vp.y
	lbl_banner.modulate.a = 0
	for l in [lbl_puntaje, lbl_info, lbl_banner, lbl_fin]:
		capa.add_child(l)

	for i in N_MIRNA:
		_crear("mirna")
	for i in N_MRNA:
		_crear("mrna")
	_asegurar_blancos()
	grafo.construir(PAREJAS)
	_banner("¡Busca parejas miRNA → mRNA!", Color.WHITE)

# ---------- datos ----------
func _cargar_parejas() -> void:
	var f := FileAccess.open(ARCHIVO_PAREJAS, FileAccess.READ)
	if f == null:
		push_error("No se pudo abrir " + ARCHIVO_PAREJAS)
		return
	var cab := f.get_line().split("\t")
	var i_mi := cab.find("miRNA")
	var i_m := cab.find("target_gene")
	while not f.eof_reached():
		var col := f.get_line().split("\t")
		if col.size() <= max(i_mi, i_m) or col[i_mi] == "":
			continue
		if not PAREJAS.has(col[i_mi]):
			PAREJAS[col[i_mi]] = []
		if col[i_m] not in PAREJAS[col[i_mi]]:
			PAREJAS[col[i_mi]].append(col[i_m])
			total_parejas += 1

func _todos_los_mrna() -> Array:
	var r := []
	for m in PAREJAS.values():
		for x in m:
			if x not in r:
				r.append(x)
	return r

# Blancos de un miRNA que aún no se han emparejado
func pendientes(mi: String) -> Array:
	return PAREJAS[mi].filter(func(m): return not hechas.has(mi + "|" + m))

# Prefiere blancos pendientes, para que completar un miRNA sea posible
func _elegir_blanco(mi: String) -> String:
	var p := pendientes(mi)
	return p.pick_random() if not p.is_empty() else PAREJAS[mi].pick_random()

func es_pareja(mirna: String, mrna: String) -> bool:
	return PAREJAS.has(mirna) and mrna in PAREJAS[mirna]

# ---------- creación de entidades ----------
func _crear(tipo: String, nombre := "") -> void:
	if nombre == "":
		if tipo == "mirna":
			nombre = PAREJAS.keys().pick_random()
		else:
			var presentes := entidades.filter(func(e): return e.tipo == "mirna").map(func(e): return e.nombre)
			if cargando != "": presentes.append(cargando)
			if presentes.size() > 0 and randf() < 0.5:
				nombre = _elegir_blanco(presentes.pick_random())
			else:
				nombre = _todos_los_mrna().pick_random()
	var pos := Vector2(randf_range(MIN_INT.x + 50, MAX_INT.x - 50), randf_range(MIN_INT.y + 50, MAX_INT.y - 50))
	while pos.distance_to(jugador_pos) < 200:   # no aparecer encima del jugador
		pos = Vector2(randf_range(MIN_INT.x + 50, MAX_INT.x - 50), randf_range(MIN_INT.y + 50, MAX_INT.y - 50))
	var vel := Vector2.from_angle(randf() * TAU) * randf_range(20, 60)
	entidades.append({"tipo": tipo, "nombre": nombre, "pos": pos, "vel": vel, "fase": randf() * TAU})

# Garantiza que cada miRNA en el mapa (o cargado) tenga al menos un blanco válido.
func _asegurar_blancos() -> void:
	var mirnas := []
	if cargando != "":
		mirnas.append(cargando)
	var mrnas := []
	for e in entidades:
		if e.tipo == "mirna": mirnas.append(e.nombre)
		else: mrnas.append(e.nombre)
	for mi in mirnas:
		var tiene := false
		for b in PAREJAS[mi]:
			if b in mrnas: tiene = true
		if not tiene:
			var nuevo: String = _elegir_blanco(mi)
			_crear("mrna", nuevo)
			mrnas.append(nuevo)

# ---------- feedback ----------
func _flotante(txt: String, pos: Vector2, color: Color) -> void:
	flotantes.append({"txt": txt, "pos": pos, "t": 0.0, "color": color})

func _banner(txt: String, color: Color) -> void:
	lbl_banner.text = txt
	lbl_banner.label_settings.font_color = color
	lbl_banner.modulate.a = 1
	lbl_banner.scale = Vector2.ONE
	if tween_banner: tween_banner.kill()
	tween_banner = create_tween()
	tween_banner.tween_interval(0.8)
	tween_banner.tween_property(lbl_banner, "modulate:a", 0.0, 0.6)

# ---------- game loop ----------
func _process(delta: float) -> void:
	reloj += delta
	if Input.is_action_just_pressed("reiniciar"):   # R: reiniciar el nivel en cualquier momento
		get_tree().reload_current_scene()
		return
	for t in flotantes: t.t += delta
	flotantes = flotantes.filter(func(t): return t.t < 1.2)

	if terminado:
		if Input.is_action_just_pressed("ui_accept"):
			get_tree().reload_current_scene()
		_actualizar_hud()
		queue_redraw()
		return

	tiempo -= delta
	cooldown = max(cooldown - delta, 0)
	if tiempo <= 0:
		tiempo = 0
		terminado = true

	# 1) Entrada
	# Sin normalizar: en diagonal cada eje vale 1, así la rapidez es VEL * sqrt(2)
	var dir := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	if dir != Vector2.ZERO:
		ultima_dir = dir   # el turbo hereda la diagonal (también ×sqrt(2))
	if Input.is_action_just_pressed("turbo") and turbo <= 0:
		turbo = DURACION_TURBO
		dir_turbo = ultima_dir
		_flotante("¡TURBO!", jugador_pos, C_JUGADOR.lightened(0.4))
	if turbo > 0:
		turbo -= delta
		jugador_pos += dir_turbo * VEL_JUGADOR * MULT_TURBO * delta
		estela.push_front(jugador_pos)
	else:
		jugador_pos += dir * VEL_JUGADOR * delta
	if estela.size() > 12 or (turbo <= 0 and estela.size() > 0):
		estela.pop_back()
	jugador_pos = jugador_pos.clamp(MIN_INT + Vector2.ONE * RADIO_JUGADOR, MAX_INT - Vector2.ONE * RADIO_JUGADOR)
	if Input.is_action_just_pressed("ui_select") and cargando != "":   # Espacio
		_crear("mirna", cargando)
		entidades[-1].pos = jugador_pos + Vector2(0, -90)
		cargando = ""

	# 2) Mover entidades (flotan y rebotan en los bordes)
	for e in entidades:
		e.pos += e.vel * delta
		var lo := MIN_INT + Vector2.ONE * RADIO_ENTIDAD
		var hi := MAX_INT - Vector2.ONE * RADIO_ENTIDAD
		if e.pos.x < lo.x: e.vel.x = absf(e.vel.x)
		if e.pos.x > hi.x: e.vel.x = -absf(e.vel.x)
		if e.pos.y < lo.y: e.vel.y = absf(e.vel.y)
		if e.pos.y > hi.y: e.vel.y = -absf(e.vel.y)
		e.pos = e.pos.clamp(lo, hi)

	# 3) Colisiones jugador-entidad
	tocando = ""
	for e in entidades.duplicate():
		if e.pos.distance_to(jugador_pos) > RADIO_JUGADOR + RADIO_ENTIDAD:
			continue
		tocando = e.nombre
		if e.tipo == "mirna" and cargando == "":
			cargando = e.nombre
			entidades.erase(e)
			_flotante("Cargado " + corto(e.nombre), jugador_pos, C_MIRNA)
		elif e.tipo == "mrna" and cargando != "" and cooldown == 0:
			if es_pareja(cargando, e.nombre):
				puntaje += 1
				aciertos += 1
				hechas[cargando + "|" + e.nombre] = true
				_flotante("+1", e.pos, C_OK)
				_banner("¡PAREJA CORRECTA!", C_OK)
				if not medallas.has(cargando) and pendientes(cargando).is_empty():
					medallas[cargando] = true
					tiempo += BONO_MEDALLA
					_flotante("+%d s" % BONO_MEDALLA, jugador_pos + Vector2(0, -50), C_OK)
					_banner("¡MEDALLA!  %s completo  +%d s" % [corto(cargando), BONO_MEDALLA], C_OK)
				entidades.erase(e)
				cargando = ""
				_crear("mirna")
				_crear("mrna")
			else:
				puntaje -= 1
				errores += 1
				cooldown = PAUSA_ERROR
				_flotante("−1", e.pos, C_ERROR)
				_banner("No es su blanco", C_ERROR)
	_asegurar_blancos()

	camara.position = camara.position.lerp(_objetivo_camara(), minf(1.0, 8.0 * delta))
	_actualizar_hud()
	queue_redraw()

# Zona de juego visible = pantalla menos el panel. Se centra en el jugador
# y se acota para que nunca muestre nada fuera del mapa (incluida la pared).
func _objetivo_camara() -> Vector2:
	var vp := get_viewport_rect().size
	var medio := Vector2((vp.x - ANCHO_PANEL) / 2.0, vp.y / 2.0)
	var c := jugador_pos.clamp(medio, MAPA - medio)
	# el centro de la pantalla está ANCHO_PANEL/2 a la izquierda del centro de la zona de juego
	return c - Vector2(ANCHO_PANEL / 2.0, 0)

# ---------- dibujo ----------
func _texto(f: Font, p: Vector2, txt: String, tam: int, color: Color, borde := 5) -> void:
	var ancho := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var q := p - Vector2(ancho / 2, 0)   # centrado
	draw_string_outline(f, q, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, borde, Color(0, 0, 0, 0.85))
	draw_string(f, q, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)

func _draw() -> void:
	var f := ThemeDB.fallback_font
	_dibujar_pared(f)

	var blancos: Array = PAREJAS.get(cargando, [])
	for e in entidades:
		var es_mi: bool = e.tipo == "mirna"
		var c := C_MIRNA if es_mi else C_MRNA
		var r := RADIO_ENTIDAD + sin(reloj * 2 + e.fase) * 2
		var es_blanco: bool = not es_mi and e.nombre in blancos
		draw_circle(e.pos, r + 10, Color(c, 0.12))           # halo
		draw_circle(e.pos, r, c)
		draw_arc(e.pos, r, 0, TAU, 32, c.lightened(0.5), 2)
		if es_blanco:   # pista: los blancos del miRNA cargado brillan
			draw_arc(e.pos, r + 8 + sin(reloj * 6) * 3, 0, TAU, 32, C_OK, 3)
		_texto(f, e.pos + Vector2(0, -r - 12), corto(e.nombre), 17, Color.WHITE)

	# estela del turbo
	for i in estela.size():
		var a := 1.0 - float(i) / 12.0
		draw_circle(estela[i], RADIO_JUGADOR * a, Color(C_JUGADOR.lightened(0.3), 0.25 * a))
	# jugador
	var cj := C_ERROR if cooldown > 0 else C_JUGADOR
	draw_circle(jugador_pos, RADIO_JUGADOR + 14, Color(cj, 0.15))
	draw_circle(jugador_pos, RADIO_JUGADOR, cj)
	draw_arc(jugador_pos, RADIO_JUGADOR + 6 + sin(reloj * 4) * 2, 0, TAU, 40, Color(1, 1, 1, 0.6), 2)
	if cargando != "":
		var orb := jugador_pos + Vector2.from_angle(reloj * 3) * (RADIO_JUGADOR + 16)
		draw_circle(orb, 9, C_MIRNA)
		_texto(f, jugador_pos + Vector2(0, RADIO_JUGADOR + 36), corto(cargando), 18, C_MIRNA)

	# textos flotantes
	for t in flotantes:
		var a: float = 1.0 - t.t / 1.2
		_texto(f, t.pos + Vector2(0, -40 - t.t * 70), t.txt, 34, Color(t.color, a), 8)

func _dibujar_pared(f: Font) -> void:
	# 1) espacio extracelular (todo el mapa) y citoplasma (interior)
	draw_rect(Rect2(Vector2.ZERO, MAPA), Color("071a1f"))
	var interior := Rect2(MIN_INT, MAX_INT - MIN_INT)
	draw_rect(interior, Color("0b1020"))
	for gx in range(int(MIN_INT.x), int(MAX_INT.x) + 1, 100):
		draw_line(Vector2(gx, MIN_INT.y), Vector2(gx, MAX_INT.y), Color(1, 1, 1, 0.04))
	for gy in range(int(MIN_INT.y), int(MAX_INT.y) + 1, 100):
		draw_line(Vector2(MIN_INT.x, gy), Vector2(MAX_INT.x, gy), Color(1, 1, 1, 0.04))

	# 2) membrana: marco cuadrado, doble línea (las dos hojas) con banda interna y brillo
	var memb := interior.grow(18)            # eje de la membrana, justo fuera del interior
	draw_rect(memb.grow(18), Color(C_CABEZA, 0.10), false, 20)   # brillo exterior
	draw_rect(memb, Color(C_COLA, 0.35), false, 22)              # banda hidrofóbica
	draw_rect(memb.grow(11), C_CABEZA, false, 6)                 # hoja externa
	draw_rect(memb.grow(-11), C_CABEZA, false, 6)                # hoja interna

	# 3) rótulos en el espacio extracelular
	var t := "MEMBRANA PLASMÁTICA"
	var tam := 20
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var m := 24.0
	var rotulos := []
	for xx in range(600, int(MAPA.x) - 300, 900):
		rotulos.append([Vector2(xx, m), 0.0])
		rotulos.append([Vector2(xx, MAPA.y - m), 0.0])
	for yy in range(500, int(MAPA.y) - 300, 800):
		rotulos.append([Vector2(m, yy), -PI / 2])
		rotulos.append([Vector2(MAPA.x - m, yy), -PI / 2])
	for rr in rotulos:
		draw_set_transform(rr[0], rr[1])
		draw_string_outline(f, Vector2(-w / 2, 7), t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 6, Color(0, 0, 0, 0.85))
		draw_string(f, Vector2(-w / 2, 7), t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, C_CABEZA)
	draw_set_transform(Vector2.ZERO)


func _actualizar_hud() -> void:
	lbl_puntaje.text = "★ %d" % puntaje
	var info := "⏱ %d s      ✔ %d   ✘ %d      Red: %d / %d      Medallas: %d / %d" % [ceil(tiempo), aciertos, errores, hechas.size(), total_parejas, medallas.size(), PAREJAS.size()]
	if cargando != "":
		info += "\n\nCargando  %s  →  busca:" % corto(cargando)
		for b in PAREJAS[cargando]:
			info += ("\n   ✔ " if hechas.has(cargando + "|" + b) else "\n   • ") + corto(b)
	else:
		info += "\n\nToca un miRNA (naranja) para cargarlo"
	info += "\n\n[B / Shift] turbo   [Espacio] soltar miRNA   [R] reiniciar"
	lbl_info.text = info
	lbl_info.label_settings.font_color = C_MIRNA if cargando != "" else Color.WHITE
	lbl_fin.text = "FIN DEL TIEMPO\n\n★ %d puntos\n%d parejas · %d errores\nMedallas: %d\n\nEnter o R para jugar de nuevo" % [puntaje, aciertos, errores, medallas.size()] if terminado else ""
