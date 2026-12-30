extends Node2D
# Menú en pixel art. Tiene cuatro modos:
# - "inicio"     : pantalla de inicio (escena inicio.tscn), con el engranaje de configuración
#                  en la esquina inferior derecha.
# - "dificultad" : elegir Fácil, Medio, Difícil (red completa) o Explorar (sin tiempo).
# - "ajustes"    : volumen, silencio, idioma (español / inglés, con banderas que flamean)
#                  y controles (WASD, flechas o táctil, dibujados como teclas o joystick).
# - "pausa"      : main.gd lo crea encima del juego al apretar Esc.
# Título grande con las letras "bailando" como una hebra de RNA
# (letras alternadas naranja/azul, los colores de miRNA y mRNA).
# Controles: flechas + Enter (o Espacio), o el mouse. Esc vuelve atrás.
# Los textos salen de textos.gd según el idioma (Ajustes.t).

const Config := preload("res://scripts/config.gd")
const FuentePixel := preload("res://scripts/arte/fuente_pixel.gd")
const Argonauta := preload("res://scripts/arte/argonauta.gd")
const Fondo := preload("res://scripts/arte/fondo.gd")

const TITULO := "ARGONAUTA"
# Cada opción: [clave del texto, acción]
const OPCIONES_INICIO := [["menu_iniciar", "jugar"], ["menu_red", "red"], ["menu_info", "info"], ["menu_salir", "salir"]]
const OPCIONES_DIFICULTAD := [["op_facil", "facil"], ["op_medio", "medio"], ["op_dificil", "dificil"],
	["op_explorar", "explorar"], ["volver", "volver"]]
const OPCIONES_PAUSA := [["pausa_reanudar", "reanudar"], ["pausa_reiniciar", "reiniciar"],
	["pausa_menu", "menu"], ["menu_salir", "salir"]]

const PX_TITULO := 14.0       # tamaño de cada píxel de las letras del título
const ONDA_TITULO := 14.0     # cuánto bailan las letras del título
const PX_OPCION := 5.0
const PX_BORDE := 5.0
const TAM_RECUADRO := Vector2(560, 64)
const SEPARACION := 18

# Engranaje pixel art (14x14) del botón de configuración: 8 dientes y un hueco al centro
const ENGRANAJE := [
	".....####.....",
	".##..####..##.",
	".############.",
	"..##########..",
	"..####..####..",
	"#####....#####",
	"#####....#####",
	"#####....#####",
	"#####....#####",
	"..####..####..",
	"..##########..",
	".############.",
	".##..####..##.",
	".....####.....",
]
# Estrella de la bandera de Chile (5x5)
const ESTRELLA := ["..#..", "#####", ".###.", ".#.#.", "#...#"]
const BANDERA_ANCHO := 24     # celdas
const BANDERA_ALTO := 16
const PX_BANDERA := 4.0
const FILAS_AJUSTES := 5
const TIPOS_CONTROL := ["wasd", "flechas", "tactil"]   # en el orden de los cuadros, de izquierda a derecha
# Flechas de 5x5 para dibujar las teclas (apuntan a la derecha; se giran al dibujar)
const FLECHA_TECLA := ["..#..", "...#.", "#####", "...#.", "..#.."]
const TAM_TECLA := 30.0

var modo := "inicio"          # "inicio", "dificultad", "ajustes" o "pausa" (main.gd asigna "pausa")
var opciones: Array = []
var cerrando := false         # true mientras se cierra la pausa (evita elegir dos veces)
var seleccion := 0            # en "inicio", seleccion == opciones.size() es el engranaje
var fila_ajustes := 0         # 0 volumen, 1 sonido, 2 idioma, 3 controles, 4 volver
var reloj := 0.0
var textura_fondo: ImageTexture
var recuadros: Array = []     # Rect2 de cada opción (para el mouse)
var ultimo_mouse := Vector2.ZERO


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if modo != "pausa":
		Musica.detener()   # en el menú no hay música de niveles
		# Mismo fondo que el juego (la célula), para que se sienta parte del mismo mundo
		textura_fondo = Fondo.crear_textura(Config.MAPA, Config.PARED, Config.SEMILLA_FONDO)
	_cambiar_modo(modo)


func _cambiar_modo(nuevo: String) -> void:
	modo = nuevo
	seleccion = 0
	fila_ajustes = 0
	opciones = []
	var fuente: Array = []
	if modo == "inicio":
		fuente = OPCIONES_INICIO
	elif modo == "dificultad":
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
	if n == 0:
		return
	var alto_total := n * TAM_RECUADRO.y + (n - 1) * SEPARACION
	var y0 := maxf(vp.y * 0.46, vp.y - 110 - alto_total)
	for i in n:
		var x := vp.x / 2.0 - TAM_RECUADRO.x / 2.0
		var y := y0 + i * (TAM_RECUADRO.y + SEPARACION)
		recuadros.append(Rect2(Vector2(x, y), TAM_RECUADRO))


# Cuántas cosas se pueden marcar con las flechas (en inicio, también el engranaje)
func _n_marcables() -> int:
	if modo == "inicio":
		return opciones.size() + 1
	return opciones.size()


func _rect_engranaje() -> Rect2:
	var vp := get_viewport_rect().size
	return Rect2(vp - Vector2(110, 110), Vector2(80, 80))


func _process(delta: float) -> void:
	reloj += delta
	queue_redraw()
	if cerrando:
		return
	if modo == "ajustes":
		_process_ajustes()
		return

	var n := _n_marcables()
	if Input.is_action_just_pressed("ui_down"):
		seleccion = (seleccion + 1) % n
		Sonido.tocar("mover")
	if Input.is_action_just_pressed("ui_up"):
		seleccion = (seleccion - 1 + n) % n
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
		if modo == "inicio" and _rect_engranaje().has_point(mouse) and seleccion != opciones.size():
			seleccion = opciones.size()
			Sonido.tocar("mover")


func _unhandled_input(event: InputEvent) -> void:
	if cerrando:
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var mouse := get_local_mouse_position()
	if modo == "ajustes":
		_clic_ajustes(mouse)
		return
	for i in recuadros.size():
		if recuadros[i].has_point(mouse):
			_elegir(i)
			return
	if modo == "inicio" and _rect_engranaje().has_point(mouse):
		_elegir(opciones.size())


func _elegir(i: int) -> void:
	Sonido.tocar("aceptar")
	if modo == "inicio" and i == opciones.size():   # el engranaje
		_cambiar_modo("ajustes")
		return
	var accion: String = opciones[i][1]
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


# ---------- configuración ----------
func _panel_ajustes() -> Rect2:
	var vp := get_viewport_rect().size
	return Rect2(Vector2(vp.x / 2.0 - 420, 322), Vector2(840, 528))


# Rectángulos de los controles del panel (para dibujar y para el mouse)
func _rect_bloque_volumen(i: int) -> Rect2:
	var p := _panel_ajustes()
	return Rect2(p.position + Vector2(300 + i * 40, 34), Vector2(34, 30))


func _rect_sonido() -> Rect2:
	var p := _panel_ajustes()
	return Rect2(p.position + Vector2(300, 86), Vector2(280, 48))


func _rect_idioma(i: int) -> Rect2:   # 0 = español, 1 = inglés
	var p := _panel_ajustes()
	return Rect2(p.position + Vector2(300 + i * 250, 158), Vector2(230, 116))


func _rect_controles(i: int) -> Rect2:   # 0 = WASD, 1 = flechas, 2 = táctil (de izquierda a derecha)
	var p := _panel_ajustes()
	return Rect2(p.position + Vector2(300 + i * 178, 294), Vector2(166, 116))


func _rect_volver_ajustes() -> Rect2:
	var p := _panel_ajustes()
	return Rect2(Vector2(p.get_center().x - 160, p.end.y - 88), Vector2(320, 60))


func _process_ajustes() -> void:
	if Input.is_action_just_pressed("ui_down"):
		fila_ajustes = (fila_ajustes + 1) % FILAS_AJUSTES
		Sonido.tocar("mover")
	if Input.is_action_just_pressed("ui_up"):
		fila_ajustes = (fila_ajustes + FILAS_AJUSTES - 1) % FILAS_AJUSTES
		Sonido.tocar("mover")
	var izq := Input.is_action_just_pressed("ui_left")
	var der := Input.is_action_just_pressed("ui_right")
	var ok := Input.is_action_just_pressed("ui_accept")
	if fila_ajustes == 0 and (izq or der):
		if izq:
			Ajustes.cambiar_volumen(-Ajustes.PASO_VOLUMEN)
		else:
			Ajustes.cambiar_volumen(Ajustes.PASO_VOLUMEN)
		Sonido.tocar("mover")   # se oye el volumen nuevo
	elif fila_ajustes == 1 and (izq or der or ok):
		Ajustes.alternar_silencio()
		Sonido.tocar("aceptar")
	elif fila_ajustes == 2:
		if izq:
			Ajustes.cambiar_idioma("es")
			Sonido.tocar("aceptar")
		elif der:
			Ajustes.cambiar_idioma("en")
			Sonido.tocar("aceptar")
		elif ok:
			if Ajustes.idioma == "es":
				Ajustes.cambiar_idioma("en")
			else:
				Ajustes.cambiar_idioma("es")
			Sonido.tocar("aceptar")
	elif fila_ajustes == 3:
		var actual := TIPOS_CONTROL.find(Ajustes.controles)
		if izq and actual > 0:
			Ajustes.cambiar_controles(TIPOS_CONTROL[actual - 1])
			Sonido.tocar("aceptar")
		elif der and actual < TIPOS_CONTROL.size() - 1:
			Ajustes.cambiar_controles(TIPOS_CONTROL[actual + 1])
			Sonido.tocar("aceptar")
		elif ok:   # Enter pasa a la opción siguiente, en ronda
			Ajustes.cambiar_controles(TIPOS_CONTROL[(actual + 1) % TIPOS_CONTROL.size()])
			Sonido.tocar("aceptar")
	elif fila_ajustes == 4 and ok:
		_salir_ajustes()
		return
	if Input.is_action_just_pressed("ui_cancel"):
		_salir_ajustes()
		return

	# el mouse marca la fila sobre la que está
	var mouse := get_local_mouse_position()
	if mouse != ultimo_mouse:
		ultimo_mouse = mouse
		var fila := -1
		if Rect2(_rect_bloque_volumen(0).position, Vector2(400, 30)).has_point(mouse):
			fila = 0
		elif _rect_sonido().has_point(mouse):
			fila = 1
		elif _rect_idioma(0).has_point(mouse) or _rect_idioma(1).has_point(mouse):
			fila = 2
		elif _rect_controles(0).has_point(mouse) or _rect_controles(1).has_point(mouse) or _rect_controles(2).has_point(mouse):
			fila = 3
		elif _rect_volver_ajustes().has_point(mouse):
			fila = 4
		if fila >= 0 and fila != fila_ajustes:
			fila_ajustes = fila
			Sonido.tocar("mover")


func _clic_ajustes(mouse: Vector2) -> void:
	for i in 10:
		if _rect_bloque_volumen(i).grow(3).has_point(mouse):
			Ajustes.fijar_volumen((i + 1) / 10.0)
			Sonido.tocar("mover")
			return
	if _rect_sonido().has_point(mouse):
		Ajustes.alternar_silencio()
		Sonido.tocar("aceptar")
	elif _rect_idioma(0).has_point(mouse):
		Ajustes.cambiar_idioma("es")
		Sonido.tocar("aceptar")
	elif _rect_idioma(1).has_point(mouse):
		Ajustes.cambiar_idioma("en")
		Sonido.tocar("aceptar")
	elif _rect_controles(0).has_point(mouse):
		Ajustes.cambiar_controles("wasd")
		Sonido.tocar("aceptar")
	elif _rect_controles(1).has_point(mouse):
		Ajustes.cambiar_controles("flechas")
		Sonido.tocar("aceptar")
	elif _rect_controles(2).has_point(mouse):
		Ajustes.cambiar_controles("tactil")
		Sonido.tocar("aceptar")
	elif _rect_volver_ajustes().has_point(mouse):
		_salir_ajustes()


func _salir_ajustes() -> void:
	Sonido.tocar("aceptar")
	_cambiar_modo("inicio")
	seleccion = opciones.size()   # vuelve marcado el engranaje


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

	var subtitulo := Ajustes.t("sub_inicio")
	if modo == "pausa":
		subtitulo = Ajustes.t("sub_pausa")
	elif modo == "dificultad":
		subtitulo = Ajustes.t("sub_dificultad")
	elif modo == "ajustes":
		subtitulo = Ajustes.t("ajustes_titulo")
	FuentePixel.dibujar_texto(self, centro_titulo + Vector2(0, 120), subtitulo, 4.0, Color.WHITE, Color.WHITE, 0.0, 0.0, false)

	if modo == "ajustes":
		_dibujar_ajustes()
		FuentePixel.dibujar_texto(self, Vector2(vp.x / 2.0, vp.y - 34), Ajustes.t("ajustes_ayuda"), 3.0, Config.C_TEXTO_SUAVE, Config.C_TEXTO_SUAVE, 0.0, 0.0, false)
		return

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
		FuentePixel.dibujar_texto(self, r.get_center(), Ajustes.t(opciones[i][0]), PX_OPCION, color_texto, color_texto, reloj * 5.0, onda, false)
		if marcada:
			_flecha(Vector2(r.position.x - 40, r.get_center().y), Config.C_OK)

	if modo == "inicio":
		_dibujar_engranaje(seleccion == opciones.size())

	# Abajo: descripción de la dificultad marcada (con el récord) o ayuda
	var ayuda := Ajustes.t("ayuda_menu")
	if modo == "pausa":
		ayuda = Ajustes.t("ayuda_pausa")
	elif modo == "dificultad":
		ayuda = Ajustes.t("ayuda_dificultad")
		var accion: String = opciones[seleccion][1]
		if Red.DIFICULTADES.has(accion):
			var desc := Ajustes.t("desc_" + accion)
			if Progreso.records.has(accion):
				desc += "   " + Ajustes.t("record") % Progreso.records[accion]
			FuentePixel.dibujar_texto(self, Vector2(vp.x / 2.0, vp.y - 72), desc, 3.0, Config.C_OK, Config.C_OK, 0.0, 0.0, false)
	FuentePixel.dibujar_texto(self, Vector2(vp.x / 2.0, vp.y - 34), ayuda, 3.0, Config.C_TEXTO_SUAVE, Config.C_TEXTO_SUAVE, 0.0, 0.0, false)


# Botón con el engranaje (abajo a la derecha). Marcado: borde dorado y engranaje que late.
func _dibujar_engranaje(marcado: bool) -> void:
	var r := _rect_engranaje()
	var borde := Color("3a4a70")
	var color := Config.C_TEXTO
	var px := 4.0
	if marcado:
		borde = Config.C_OK
		color = Config.C_OK
		if int(reloj * 4.0) % 2 == 0:
			px = 4.5
	_recuadro(r, borde, Config.C_SURCO)
	var esquina := (r.get_center() - Vector2(14, 14) * px / 2.0).round()
	for fila in ENGRANAJE.size():
		var linea: String = ENGRANAJE[fila]
		for col in linea.length():
			if linea[col] == "#":
				draw_rect(Rect2(esquina + Vector2(col, fila) * px, Vector2(px, px)), color)


func _dibujar_ajustes() -> void:
	var p := _panel_ajustes()
	_recuadro(p, Config.C_OK, Config.C_SURCO)
	var x_etiqueta := p.position.x + 50

	# fila 0: volumen (10 bloques)
	var y0 := _rect_bloque_volumen(0).get_center().y
	_etiqueta_ajuste(Ajustes.t("ajustes_volumen"), Vector2(x_etiqueta, y0), fila_ajustes == 0)
	var llenos := roundi(Ajustes.volumen * 10.0)
	for i in 10:
		var b := _rect_bloque_volumen(i)
		var c := Color("26324d")
		if i < llenos:
			c = Config.C_OK
			if Ajustes.silencio:
				c = Config.C_TEXTO_SUAVE
		draw_rect(b, c)
		draw_rect(b, Color(0, 0, 0, 0.6), false, 2)
	FuentePixel.escribir(self, Vector2(_rect_bloque_volumen(9).end.x + 20, y0 - 7), "%d%%" % roundi(Ajustes.volumen * 100.0), 3.0, Color.WHITE)

	# fila 1: sonido activado / silenciado
	var rs := _rect_sonido()
	_etiqueta_ajuste(Ajustes.t("ajustes_sonido"), Vector2(x_etiqueta, rs.get_center().y), fila_ajustes == 1)
	var borde_s := Color("3a4a70")
	if fila_ajustes == 1:
		borde_s = Config.C_OK
	_recuadro(rs, borde_s, Color("0b1020"))
	var txt_s := Ajustes.t("ajustes_activado")
	var col_s := Config.C_MRNA
	if Ajustes.silencio:
		txt_s = Ajustes.t("ajustes_silenciado")
		col_s = Config.C_ERROR
	FuentePixel.dibujar_texto(self, rs.get_center(), txt_s, 4.0, col_s, col_s, 0.0, 0.0, false)

	# fila 2: idioma, con banderas que flamean
	var ri0 := _rect_idioma(0)
	_etiqueta_ajuste(Ajustes.t("ajustes_idioma"), Vector2(x_etiqueta, ri0.get_center().y), fila_ajustes == 2)
	for i in 2:
		var ri := _rect_idioma(i)
		var codigo := "es"
		var nombre := "ESPAÑOL"
		if i == 1:
			codigo = "en"
			nombre = "ENGLISH"
		var elegido := Ajustes.idioma == codigo
		var borde_i := Color("3a4a70")
		if elegido:
			borde_i = Config.C_OK
		_recuadro(ri, borde_i, Color("0b1020"))
		_bandera(Vector2(ri.get_center().x + 6, ri.position.y + 48), codigo)
		var col_n := Config.C_TEXTO
		if elegido:
			col_n = Color.WHITE
		FuentePixel.dibujar_texto(self, Vector2(ri.get_center().x, ri.end.y - 20), nombre, 3.0, col_n, col_n, 0.0, 0.0, false)
		if elegido and fila_ajustes == 2:
			_flecha(Vector2(ri.position.x - 4, ri.position.y + 48), Config.C_OK)

	# fila 3: controles: WASD, flechas (dibujados como teclas) y táctil (joystick y botones)
	var rc0 := _rect_controles(0)
	_etiqueta_ajuste(Ajustes.t("ajustes_controles"), Vector2(x_etiqueta, rc0.get_center().y), fila_ajustes == 3)
	for i in TIPOS_CONTROL.size():
		var rc := _rect_controles(i)
		var tipo: String = TIPOS_CONTROL[i]
		var nombre_c := "WASD"
		if tipo == "flechas":
			nombre_c = Ajustes.t("ajustes_flechas")
		elif tipo == "tactil":
			nombre_c = Ajustes.t("ajustes_tactil")
		var elegido_c := Ajustes.controles == tipo
		var borde_c := Color("3a4a70")
		if elegido_c:
			borde_c = Config.C_OK
		_recuadro(rc, borde_c, Color("0b1020"))
		if tipo == "tactil":
			_mini_tactil(Vector2(rc.get_center().x, rc.position.y + 48), elegido_c)
		else:
			_teclas(Vector2(rc.get_center().x, rc.position.y + 48), tipo, elegido_c)
		var col_c := Config.C_TEXTO
		if elegido_c:
			col_c = Color.WHITE
		FuentePixel.dibujar_texto(self, Vector2(rc.get_center().x, rc.end.y - 20), nombre_c, 3.0, col_c, col_c, 0.0, 0.0, false)
		if elegido_c and fila_ajustes == 3:
			_flecha(Vector2(rc.position.x - 4, rc.position.y + 48), Config.C_OK)

	# fila 4: volver
	var rv := _rect_volver_ajustes()
	var borde_v := Color("3a4a70")
	var col_v := Config.C_TEXTO
	if fila_ajustes == 4:
		borde_v = Config.C_OK
		col_v = Color.WHITE
	_recuadro(rv, borde_v, Color("0b1020"))
	FuentePixel.dibujar_texto(self, rv.get_center(), Ajustes.t("volver"), PX_OPCION, col_v, col_v, 0.0, 0.0, false)
	if fila_ajustes == 4:
		_flecha(Vector2(rv.position.x - 40, rv.get_center().y), Config.C_OK)


func _etiqueta_ajuste(texto: String, pos_centro_izq: Vector2, marcada: bool) -> void:
	var color := Config.C_TEXTO
	if marcada:
		color = Config.C_OK
		_flecha(Vector2(pos_centro_izq.x - 26, pos_centro_izq.y), Config.C_OK)
	FuentePixel.escribir(self, Vector2(pos_centro_izq.x, pos_centro_izq.y - 10), texto, 4.0, color)


# Bandera pixel art que flamea: cada columna sube y baja con una onda que avanza,
# fija junto al asta (izquierda) y más suelta hacia la punta; la luz cambia con la onda.
func _bandera(centro: Vector2, codigo: String) -> void:
	var px := PX_BANDERA
	var esquina := (centro - Vector2(BANDERA_ANCHO, BANDERA_ALTO) * px / 2.0).round()
	# asta
	draw_rect(Rect2(esquina + Vector2(-px * 2, -px), Vector2(px, (BANDERA_ALTO + 4) * px)), Color("8a8f9c"))
	draw_rect(Rect2(esquina + Vector2(-px * 2.5, -px * 2), Vector2(px * 2, px)), Color("d9b44a"))
	for x in BANDERA_ANCHO:
		var fase := reloj * 5.0 - x * 0.45
		var suelta := 0.25 + 0.75 * float(x) / BANDERA_ANCHO   # junto al asta casi no se mueve
		var dy: float = round(sin(fase) * 2.5 * suelta) * px / 2.0
		var luz := 1.0 + 0.18 * cos(fase) * suelta
		for y in BANDERA_ALTO:
			var c := _color_bandera(codigo, x, y)
			c = Color(clampf(c.r * luz, 0, 1), clampf(c.g * luz, 0, 1), clampf(c.b * luz, 0, 1))
			draw_rect(Rect2(esquina + Vector2(x * px, y * px + dy), Vector2(px, px)), c)


func _color_bandera(codigo: String, x: int, y: int) -> Color:
	if codigo == "es":
		# Chile: cuadro azul con estrella blanca arriba a la izquierda, blanco arriba, rojo abajo
		if y < 8 and x < 8:
			if x >= 2 and x < 7 and y >= 1 and y < 6 and ESTRELLA[y - 1][x - 2] == "#":
				return Color.WHITE
			return Color("0039a6")
		if y < 8:
			return Color.WHITE
		return Color("d52b1e")
	# Reino Unido: diagonales blancas con rojo, cruz blanca con rojo encima, fondo azul
	var u := (x + 0.5) / BANDERA_ANCHO
	var v := (y + 0.5) / BANDERA_ALTO
	var c := Color("012169")
	var d1 := absf(u - v)
	var d2 := absf(u + v - 1.0)
	if d1 < 0.13 or d2 < 0.13:
		c = Color.WHITE
	if d1 < 0.05 or d2 < 0.05:
		c = Color("c8102e")
	if absf(u - 0.5) < 0.12 or absf(v - 0.5) < 0.2:
		c = Color.WHITE
	if absf(u - 0.5) < 0.05 or absf(v - 0.5) < 0.09:
		c = Color("c8102e")
	return c


# Dibujo del modo táctil: un joystick a la izquierda y dos botones a la derecha.
# Si está elegido, la palanca del joystick da vueltas y los botones se iluminan por turnos.
func _mini_tactil(centro: Vector2, elegido: bool) -> void:
	var claro := Color("9aa3b8")
	if elegido:
		claro = Color("dfe4ee")
	var base := centro + Vector2(-34, 4)
	draw_circle(base, 26, Color("1a2238"))
	draw_arc(base, 26, 0, TAU, 32, claro, 3)
	var palanca := Vector2.ZERO
	if elegido:
		palanca = Vector2.from_angle(reloj * 3.0) * 11
	draw_circle(base + palanca, 12, claro)
	var turno := -1
	if elegido:
		turno = int(reloj * 2.0) % 2
	var botones := [centro + Vector2(26, 14), centro + Vector2(46, -12)]
	for i in 2:
		var color := claro
		if i == turno:
			color = Config.C_OK
		draw_circle(botones[i], 11, color)
		draw_arc(botones[i], 11, 0, TAU, 20, Color(0, 0, 0, 0.7), 2)


# Cuatro teclas en forma de T invertida (arriba; izquierda, abajo, derecha).
# Si la opción está elegida, las teclas se "aprietan" una por una, en ronda.
func _teclas(centro: Vector2, tipo: String, elegido: bool) -> void:
	var paso := TAM_TECLA + 4
	var posiciones := [Vector2(0, -paso / 2.0), Vector2(-paso, paso / 2.0), Vector2(0, paso / 2.0), Vector2(paso, paso / 2.0)]
	var letras := ["W", "A", "S", "D"]
	var giros := [-PI / 2, PI, PI / 2, 0.0]   # arriba, izquierda, abajo, derecha
	var apretada := -1
	if elegido:
		apretada = int(reloj * 2.5) % 4
	for i in 4:
		var esquina: Vector2 = (centro + posiciones[i] - Vector2(TAM_TECLA, TAM_TECLA) / 2.0).round()
		var hundida := i == apretada
		_tecla(esquina, hundida, elegido)
		var desplazo := Vector2.ZERO
		if hundida:
			desplazo = Vector2(0, 3)
		var color := Color("1a2238")
		if hundida:
			color = Color("5c4310")
		var medio := esquina + desplazo + Vector2(TAM_TECLA / 2.0, TAM_TECLA / 2.0 - 2)
		if tipo == "wasd":
			FuentePixel.dibujar_texto(self, medio, letras[i], 3.0, color, color, 0.0, 0.0, false)
		else:
			_flecha_tecla(medio, giros[i], color)


# Una tecla: cara clara arriba y borde oscuro abajo, para que parezca en relieve
func _tecla(esquina: Vector2, hundida: bool, elegido: bool) -> void:
	var cara := Color("9aa3b8")
	if elegido:
		cara = Color("dfe4ee")
	if hundida:
		cara = Config.C_OK
	var lado := Color("4a5370")
	var alto := TAM_TECLA - 4
	var arriba := 0.0
	if hundida:
		arriba = 3.0
		alto = TAM_TECLA - 3
	draw_rect(Rect2(esquina + Vector2(0, 4), Vector2(TAM_TECLA, TAM_TECLA - 4)), lado)   # relieve
	draw_rect(Rect2(esquina + Vector2(0, arriba), Vector2(TAM_TECLA, alto - arriba)), cara)
	draw_rect(Rect2(esquina + Vector2(0, arriba), Vector2(TAM_TECLA, alto - arriba)), Color(0, 0, 0, 0.7), false, 2)


# Flecha de 5x5 píxeles centrada en "medio", girada en múltiplos de 90°
func _flecha_tecla(medio: Vector2, giro: float, color: Color) -> void:
	var px := 3.0
	for f in 5:
		var linea: String = FLECHA_TECLA[f]
		for c in 5:
			if linea[c] == "#":
				var punto := Vector2(c - 2, f - 2).rotated(giro).round()
				draw_rect(Rect2(medio + punto * px - Vector2(px, px) / 2.0, Vector2(px, px)), color)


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
