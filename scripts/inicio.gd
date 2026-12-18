extends Node2D
# Menú en pixel art. Tiene tres modos:
# - "inicio"     : pantalla de inicio (escena inicio.tscn).
# - "dificultad" : elegir Fácil, Medio, Difícil (red completa) o Explorar (sin tiempo).
# - "pausa"      : main.gd lo crea encima del juego al apretar Esc.
# Título grande con las letras "bailando" como una hebra de RNA
# (letras alternadas naranja/azul, los colores de miRNA y mRNA).
# Controles: flechas arriba/abajo + Enter (o Espacio), o el mouse. Esc vuelve atrás.

const Config := preload("res://scripts/config.gd")
const FuentePixel := preload("res://scripts/arte/fuente_pixel.gd")
const Argonauta := preload("res://scripts/arte/argonauta.gd")
const Fondo := preload("res://scripts/arte/fondo.gd")

const TITULO := "ARGONAUTA"
# Cada opción: [texto, acción]
const OPCIONES_INICIO := [["INICIAR PARTIDA", "jugar"], ["RED DESCUBIERTA", "red"], ["INFORMACION", "info"], ["SALIR DEL JUEGO", "salir"]]
const OPCIONES_DIFICULTAD := [["FACIL", "facil"], ["MEDIO", "medio"], ["DIFICIL - RED COMPLETA", "dificil"],
	["EXPLORAR - SIN TIEMPO", "explorar"], ["VOLVER", "volver"]]
const OPCIONES_PAUSA := [["REANUDAR JUEGO", "reanudar"], ["REINICIAR", "reiniciar"],
	["MENU PRINCIPAL", "menu"], ["SALIR DEL JUEGO", "salir"]]
# Descripción que aparece abajo al marcar cada dificultad
const DESCRIPCIONES := {
	"facil": "7 MIRNA CONECTADOS, 150 S Y PISTAS SIEMPRE",
	"medio": "15 MIRNA, 120 S, PISTA A LOS 3 S, 1 IMITADOR Y 1 RIBONUCLEASA",
	"dificil": "LA RED COMPLETA (250 PAREJAS), PISTA A LOS 3 S, 2 IMITADORES, 2 RIBONUCLEASAS, ERROR -3 S",
	"explorar": "LA RED COMPLETA SIN TIEMPO NI CASTIGOS, PARA RECORRERLA CON CALMA",
}

const PX_TITULO := 14.0       # tamaño de cada píxel de las letras del título
const ONDA_TITULO := 14.0     # cuánto bailan las letras del título
const PX_OPCION := 5.0
const PX_BORDE := 5.0
const TAM_RECUADRO := Vector2(560, 64)
const SEPARACION := 18

var modo := "inicio"          # "inicio", "dificultad" o "pausa" (main.gd asigna "pausa")
var opciones: Array = []
var cerrando := false         # true mientras se cierra la pausa (evita elegir dos veces)
var seleccion := 0
var reloj := 0.0
var textura_fondo: ImageTexture
var recuadros: Array = []     # Rect2 de cada opción (para el mouse)
var ultimo_mouse := Vector2.ZERO


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if modo != "pausa":
		# Mismo fondo que el juego (la célula), para que se sienta parte del mismo mundo
		textura_fondo = Fondo.crear_textura(Config.MAPA, Config.PARED, Config.SEMILLA_FONDO)
	_cambiar_modo(modo)


func _cambiar_modo(nuevo: String) -> void:
	modo = nuevo
	seleccion = 0
	opciones = []
	var fuente: Array = OPCIONES_INICIO
	if modo == "dificultad":
		fuente = OPCIONES_DIFICULTAD
	elif modo == "pausa":
		fuente = OPCIONES_PAUSA
	for o in fuente:
		# en la versión web no se puede cerrar el juego: se oculta "Salir"
		if o[1] == "salir" and OS.has_feature("web"):
			continue
		opciones.append(o)
	_calcular_recuadros()


func _calcular_recuadros() -> void:
	var vp := get_viewport_rect().size
	recuadros.clear()
	var n := opciones.size()
	var alto_total := n * TAM_RECUADRO.y + (n - 1) * SEPARACION
	var y0 := maxf(vp.y * 0.46, vp.y - 110 - alto_total)
	for i in n:
		var x := vp.x / 2.0 - TAM_RECUADRO.x / 2.0
		var y := y0 + i * (TAM_RECUADRO.y + SEPARACION)
		recuadros.append(Rect2(Vector2(x, y), TAM_RECUADRO))


func _process(delta: float) -> void:
	reloj += delta
	queue_redraw()
	if cerrando:
		return

	if Input.is_action_just_pressed("ui_down"):
		seleccion = (seleccion + 1) % opciones.size()
		Sonido.tocar("mover")
	if Input.is_action_just_pressed("ui_up"):
		seleccion = (seleccion - 1 + opciones.size()) % opciones.size()
		Sonido.tocar("mover")
	if Input.is_action_just_pressed("ui_accept"):
		_elegir(seleccion)
		return
	# Esc: en pausa reanuda (se ignora el primer instante: es el mismo Esc que abrió el menú);
	# en la selección de dificultad vuelve al inicio
	if reloj > 0.1 and Input.is_action_just_pressed("ui_cancel"):
		if modo == "pausa":
			_reanudar()
		elif modo == "dificultad":
			Sonido.tocar("mover")
			_cambiar_modo("inicio")

	# Mouse: solo cuando se mueve, pasar por encima marca la opción
	# (así no le gana al teclado si el mouse quedó quieto sobre un recuadro)
	var mouse := get_local_mouse_position()
	if mouse != ultimo_mouse:
		ultimo_mouse = mouse
		for i in recuadros.size():
			if recuadros[i].has_point(mouse) and seleccion != i:
				seleccion = i
				Sonido.tocar("mover")


func _unhandled_input(event: InputEvent) -> void:
	if cerrando:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse := get_local_mouse_position()
		for i in recuadros.size():
			if recuadros[i].has_point(mouse):
				_elegir(i)
				return


func _elegir(i: int) -> void:
	var accion: String = opciones[i][1]
	Sonido.tocar("aceptar")
	if accion == "jugar":
		_cambiar_modo("dificultad")
	elif accion == "red":
		get_tree().change_scene_to_file("res://scenes/red_descubierta.tscn")
	elif accion == "info":
		get_tree().change_scene_to_file("res://scenes/informacion.tscn")
	elif accion == "volver":
		_cambiar_modo("inicio")
	elif Red.DIFICULTADES.has(accion):
		Red.dificultad = accion
		get_tree().change_scene_to_file("res://scenes/main.tscn")
	elif accion == "reanudar":
		_reanudar()
	elif accion == "reiniciar":
		get_tree().paused = false
		get_tree().reload_current_scene()
	elif accion == "menu":
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/inicio.tscn")
	else:   # salir
		get_tree().quit()


# Cierra el menú de pausa y sigue el juego.
# Espera un frame antes de quitar la pausa: así la tecla que se apretó para reanudar
# (Enter, Espacio o Esc) no la recibe también el juego (por ejemplo, Espacio lanzaría el miRNA).
func _reanudar() -> void:
	cerrando = true
	await get_tree().process_frame
	get_tree().paused = false
	get_parent().queue_free()   # el CanvasLayer que creó main.gd, con este menú adentro


# ---------- dibujo ----------
func _draw() -> void:
	var vp := get_viewport_rect().size

	# Fondo: en inicio, un trozo de la célula; en pausa, el juego detenido detrás.
	if modo == "pausa":
		draw_rect(Rect2(Vector2.ZERO, vp), Color(0, 0, 0, 0.65))
	else:
		draw_texture_rect(textura_fondo, Rect2(Vector2(-400, -450), Config.MAPA), false)
		draw_rect(Rect2(Vector2.ZERO, vp), Color(0, 0, 0, 0.55))

	# Título bailando (naranja = miRNA, azul = mRNA) con una Argonauta a cada lado
	var centro_titulo := Vector2(vp.x / 2.0, vp.y * 0.2)
	FuentePixel.dibujar_texto(self, centro_titulo, TITULO, PX_TITULO, Config.C_MIRNA, Config.C_MRNA, reloj * 4.0, ONDA_TITULO, true)
	var cuadro: Array = Argonauta.NORMAL
	if int(reloj) % 2 == 1:
		cuadro = Argonauta.ESTRECHO
	var mitad := FuentePixel.ancho(TITULO, PX_TITULO) / 2.0
	Argonauta.dibujar(self, centro_titulo + Vector2(-mitad - 90, 0), cuadro, 6.0, Config.C_SURCO, Color.WHITE, 0.0)
	Argonauta.dibujar(self, centro_titulo + Vector2(mitad + 90, 0), cuadro, 6.0, Config.C_MIRNA, Color.WHITE, 0.0)

	var subtitulo := "LA RED DE REGULACION DE AÑAÑUCA"
	if modo == "pausa":
		subtitulo = "PAUSA"
	elif modo == "dificultad":
		subtitulo = "ELIGE LA DIFICULTAD"
	FuentePixel.dibujar_texto(self, centro_titulo + Vector2(0, 120), subtitulo, 4.0, Color.WHITE, Color.WHITE, 0.0, 0.0, false)

	# Opciones
	for i in opciones.size():
		var r: Rect2 = recuadros[i]
		var marcada := i == seleccion
		var color_borde := Color("3a4a70")
		var color_texto := Config.C_TEXTO
		var onda := 0.0
		if marcada:
			color_borde = Config.C_OK
			color_texto = Color.WHITE
			onda = 3.0   # la opción marcada también baila un poco
			r.position.y -= round(abs(sin(reloj * 6.0)) * 4.0)   # pequeño salto
		_recuadro(r, color_borde, Config.C_SURCO)
		FuentePixel.dibujar_texto(self, r.get_center(), opciones[i][0], PX_OPCION, color_texto, color_texto, reloj * 5.0, onda, false)
		if marcada:
			_flecha(Vector2(r.position.x - 40, r.get_center().y), Config.C_OK)

	# Abajo: descripción de la dificultad marcada (con el récord) o ayuda
	var ayuda := "FLECHAS Y ENTER, O EL MOUSE"
	if modo == "pausa":
		ayuda = "FLECHAS Y ENTER, O EL MOUSE.   ESC: REANUDAR"
	var accion: String = opciones[seleccion][1]
	if modo == "dificultad" and DESCRIPCIONES.has(accion):
		var desc: String = DESCRIPCIONES[accion]
		if Progreso.records.has(accion):
			desc += "   RECORD: %d" % Progreso.records[accion]
		FuentePixel.dibujar_texto(self, Vector2(vp.x / 2.0, vp.y - 72), desc, 3.0, Config.C_OK, Config.C_OK, 0.0, 0.0, false)
		ayuda = "FLECHAS Y ENTER, O EL MOUSE.   ESC: VOLVER"
	FuentePixel.dibujar_texto(self, Vector2(vp.x / 2.0, vp.y - 34), ayuda, 3.0, Config.C_TEXTO_SUAVE, Config.C_TEXTO_SUAVE, 0.0, 0.0, false)


# Recuadro pixel art: relleno, borde grueso, esquinas recortadas y sombra
func _recuadro(r: Rect2, borde: Color, relleno: Color) -> void:
	var p := PX_BORDE
	draw_rect(Rect2(r.position + Vector2(p, p), r.size - Vector2(2 * p, 2 * p)), relleno)
	draw_rect(Rect2(r.position + Vector2(p, 0), Vector2(r.size.x - 2 * p, p)), borde)
	draw_rect(Rect2(r.position + Vector2(p, r.size.y - p), Vector2(r.size.x - 2 * p, p)), borde)
	draw_rect(Rect2(r.position + Vector2(0, p), Vector2(p, r.size.y - 2 * p)), borde)
	draw_rect(Rect2(r.position + Vector2(r.size.x - p, p), Vector2(p, r.size.y - 2 * p)), borde)
	draw_rect(Rect2(r.position + Vector2(p, r.size.y), Vector2(r.size.x - 2 * p, p)), Color(0, 0, 0, 0.5))


# Flecha "▶" de píxeles, apuntando a la derecha
func _flecha(punta_centro: Vector2, color: Color) -> void:
	var filas := ["#..", "##.", "###", "##.", "#.."]
	var px := 5.0
	var esquina := punta_centro - Vector2(3 * px / 2.0, 5 * px / 2.0)
	esquina.x += round(sin(reloj * 8.0) * 3.0)   # se mueve hacia los lados
	for f in filas.size():
		var linea: String = filas[f]
		for c in 3:
			if linea[c] == "#":
				draw_rect(Rect2(esquina + Vector2(c, f) * px, Vector2(px, px)), color)
