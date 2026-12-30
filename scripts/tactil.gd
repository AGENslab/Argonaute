extends Control
# Controles táctiles en pantalla (modo "tactil" de la configuración), para jugar en el celular.
# - Joystick abajo a la izquierda, en la franja bajo la red (donde cae el pulgar izquierdo).
# - Botones abajo a la derecha: TURBO y LANZAR.
# - Botón II arriba a la derecha: pausa (en la pantalla final, vuelve al menú).
# - Tocar la red la abre en grande (eso lo maneja grafo.gd).
# - Tocar cualquier otra parte del área de juego equivale a Enter (avanza el tutorial
#   o juega de nuevo en la pantalla final).
#
# No cambia la lógica del juego: aprieta las mismas acciones que el teclado
# (mover_*, turbo, ui_select, ui_accept, ui_cancel), así main.gd no distingue de dónde vienen.
# Con el mouse también funciona, porque project.godot convierte los clics en toques.

const Config := preload("res://scripts/config.gd")
const FuentePixel := preload("res://scripts/arte/fuente_pixel.gd")

const RADIO_BASE := 95.0        # radio del joystick
const RADIO_PALANCA := 42.0
const ZONA_MUERTA := 0.15       # bajo esta fracción del radio, el joystick no mueve
const RADIO_LANZAR := 72.0
const RADIO_TURBO := 60.0

var main: Node                  # main.gd, para saber si hay un miRNA cargado
var base_reposo := Vector2.ZERO # dónde descansa el joystick
var base := Vector2.ZERO        # dónde está el joystick mientras se usa
var palanca := Vector2.ZERO     # desplazamiento de la palanca desde la base
var dedo_joystick := -1         # índice del toque que maneja el joystick (-1 = ninguno)
var dedo_turbo := -1
var dedo_lanzar := -1
var pendientes := {}            # acción -> cuadro en que se apretó (se suelta en el cuadro siguiente)


func _ready() -> void:
	# Sigue procesando en pausa para soltar las acciones, pero ignora los toques mientras tanto
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	base_reposo = _centro_joystick()
	base = base_reposo


# ---------- dónde está cada control (en coordenadas de la pantalla de 1600x900) ----------
func _centro_joystick() -> Vector2:
	return Vector2(main.ancho_panel / 2.0, size.y - Config.ALTO_FRANJA_JOYSTICK / 2.0)


func _centro_lanzar() -> Vector2:
	return Vector2(size.x - 120, size.y - 175)


func _centro_turbo() -> Vector2:
	return Vector2(size.x - 280, size.y - 110)


func _rect_pausa() -> Rect2:
	return Rect2(Vector2(size.x - 60, 4), Vector2(52, 48))


# El joystick se usa en la franja bajo la red (columna izquierda, abajo)
func _en_zona_joystick(p: Vector2) -> bool:
	return p.x < main.ancho_panel and p.y > size.y - Config.ALTO_FRANJA_JOYSTICK


# ---------- toques ----------
func _input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_tocar(event.index, event.position)
		else:
			_soltar(event.index)
	elif event is InputEventScreenDrag:
		if event.index == dedo_joystick:
			_mover_palanca(event.position)


func _tocar(dedo: int, p: Vector2) -> void:
	if _en_zona_joystick(p):
		if dedo_joystick == -1:
			dedo_joystick = dedo
			# el joystick aparece bajo el dedo, sin salirse de la franja
			var y_min := size.y - Config.ALTO_FRANJA_JOYSTICK + RADIO_PALANCA
			base = Vector2(clampf(p.x, RADIO_PALANCA, main.ancho_panel - RADIO_PALANCA), clampf(p.y, y_min, size.y - RADIO_PALANCA))
			_mover_palanca(p)
		return
	if p.x < main.ancho_panel:
		return   # el panel de la red maneja sus propios toques (lo abre en grande)
	if _rect_pausa().has_point(p):
		_apretar_un_cuadro("ui_cancel")
	elif p.distance_to(_centro_lanzar()) < RADIO_LANZAR + 10:
		dedo_lanzar = dedo
		_apretar_un_cuadro("ui_select")
	elif p.distance_to(_centro_turbo()) < RADIO_TURBO + 10:
		dedo_turbo = dedo
		_apretar_un_cuadro("turbo")
	else:
		_apretar_un_cuadro("ui_accept")


func _soltar(dedo: int) -> void:
	if dedo == dedo_joystick:
		dedo_joystick = -1
		base = base_reposo
		palanca = Vector2.ZERO
		_aplicar_direccion()
	if dedo == dedo_turbo:
		dedo_turbo = -1
	if dedo == dedo_lanzar:
		dedo_lanzar = -1


func _mover_palanca(p: Vector2) -> void:
	palanca = (p - base).limit_length(RADIO_BASE)
	_aplicar_direccion()


# Pasa la posición de la palanca a las cuatro acciones de movimiento (con su intensidad)
func _aplicar_direccion() -> void:
	var dir := palanca / RADIO_BASE
	if dir.length() < ZONA_MUERTA:
		dir = Vector2.ZERO
	_fijar_accion("mover_derecha", maxf(dir.x, 0.0))
	_fijar_accion("mover_izquierda", maxf(-dir.x, 0.0))
	_fijar_accion("mover_abajo", maxf(dir.y, 0.0))
	_fijar_accion("mover_arriba", maxf(-dir.y, 0.0))


func _fijar_accion(accion: String, fuerza: float) -> void:
	if fuerza > 0.0:
		Input.action_press(accion, fuerza)
	else:
		Input.action_release(accion)


# Acciones de un toque (lanzar, turbo, Enter, Esc): se aprietan en este cuadro y se sueltan
# en el siguiente, así main.gd las ve una sola vez y el teclado sigue funcionando después.
func _apretar_un_cuadro(accion: String) -> void:
	Input.action_press(accion)
	pendientes[accion] = Engine.get_process_frames()


func _process(_delta: float) -> void:
	var cuadro := Engine.get_process_frames()
	for accion in pendientes.keys():
		if cuadro > pendientes[accion]:
			Input.action_release(accion)
			pendientes.erase(accion)
	# Al pausar, el joystick se suelta (si no, la Argonauta seguiría moviéndose al volver)
	if get_tree().paused and dedo_joystick != -1:
		_soltar(dedo_joystick)
		dedo_turbo = -1
		dedo_lanzar = -1
	queue_redraw()


func _exit_tree() -> void:
	palanca = Vector2.ZERO
	_aplicar_direccion()
	for accion in pendientes.keys():
		Input.action_release(accion)


# ---------- dibujo ----------
func _draw() -> void:
	if get_tree().paused:
		return
	# joystick
	draw_circle(base, RADIO_BASE, Color(0.06, 0.09, 0.19, 0.45))
	draw_arc(base, RADIO_BASE, 0, TAU, 48, Color(0.87, 0.89, 0.93, 0.55), 4)
	var color_palanca := Color(0.87, 0.89, 0.93, 0.75)
	if dedo_joystick != -1:
		color_palanca = Config.C_OK
	draw_circle(base + palanca, RADIO_PALANCA, color_palanca)
	draw_arc(base + palanca, RADIO_PALANCA, 0, TAU, 32, Color(0, 0, 0, 0.6), 3)

	# botones
	var puede_lanzar: bool = main != null and main.cargando != ""
	_boton(_centro_lanzar(), RADIO_LANZAR, Ajustes.t("tactil_lanzar"), Config.C_MIRNA, dedo_lanzar != -1, puede_lanzar)
	_boton(_centro_turbo(), RADIO_TURBO, Ajustes.t("tactil_turbo"), Color("4d96ff"), dedo_turbo != -1, true)

	# pausa (dos barras)
	var r := _rect_pausa()
	draw_rect(r, Color(0.06, 0.09, 0.19, 0.7))
	draw_rect(r, Color(0.87, 0.89, 0.93, 0.7), false, 3)
	draw_rect(Rect2(r.position + Vector2(16, 12), Vector2(7, 24)), Color.WHITE)
	draw_rect(Rect2(r.position + Vector2(29, 12), Vector2(7, 24)), Color.WHITE)


func _boton(centro: Vector2, radio: float, texto: String, color: Color, apretado: bool, activo: bool) -> void:
	var alfa := 0.8
	if not activo:
		alfa = 0.3   # LANZAR se ve apagado si no hay un miRNA cargado
	var relleno := Color(color, alfa * 0.55)
	if apretado:
		relleno = Color(Config.C_OK, 0.85)
	draw_circle(centro, radio, relleno)
	draw_arc(centro, radio, 0, TAU, 40, Color(color, alfa), 4)
	var col_texto := Color(1, 1, 1, alfa + 0.2)
	FuentePixel.dibujar_texto(self, centro, texto, 3.0, col_texto, col_texto, 0.0, 0.0, false)
