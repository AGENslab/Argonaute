extends Control
# Panel con la red miRNA -> mRNA (interactivo).
# Disposición por fuerzas (arte/disposicion.gd), como se dibuja una red de interacción:
# cada miRNA (rombo) rodeado de sus mRNA (círculos), y los miRNA que comparten blancos, cerca.
# Resalta: el miRNA cargado y sus blancos, lo que se está tocando, las parejas ya hechas.
# Con el mouse: pasar sobre un nodo resalta su vecindario; clic abre su ficha
# (blancos, reguladores, log2FC, padj). Clic de nuevo o en otro lugar la cierra.
# Mientras se mantiene apretada la F, se iluminan todas las conexiones de la red.
#
# Lee el estado desde 'main', que puede ser main.gd (partida) o red_descubierta.gd.
# 'main' debe tener: cargando, tocando, hechas, medallas, terminado.

signal volver   # se emite al hacer clic en el botón VOLVER (si se muestra)
signal ampliar  # modo táctil: se emite al tocar el panel (main.gd abre la red en grande)

const Config := preload("res://scripts/config.gd")
const FuentePixel := preload("res://scripts/arte/fuente_pixel.gd")
const Disposicion := preload("res://scripts/arte/disposicion.gd")

const RADIO_CLIC := 14.0      # distancia máxima del mouse a un nodo para tomarlo
const ALTO_FICHA := 200.0

var main
var parejas := {}             # la red que se dibuja: miRNA -> [mRNA]
var titulo := "grafo_titulo"   # clave de textos.gd
var subtitulo := ""
var con_boton_volver := false
var compacto := false         # en la partida: título chico, más espacio para la red
var ampliar_al_tocar := false # en la partida, modo táctil: tocar el panel emite 'ampliar'
var pos := {}                 # nombre -> Vector2 (coordenadas aprox. -1..1)
var t := 0.0
var sobre := ""               # nodo bajo el mouse
var seleccionado := ""        # nodo con la ficha abierta


func construir(p: Dictionary) -> void:
	parejas = p
	pos = Disposicion.calcular(parejas)


func _area() -> Rect2:
	if compacto:
		return Rect2(30, 58, size.x - 60, size.y - 58 - 84)
	return Rect2(30, 96, size.x - 60, size.y - 180)


# Posición en pantalla de un nodo
func _p(n: String) -> Vector2:
	var a := _area()
	return a.get_center() + pos[n] * a.size / 2.0


func _rect_volver() -> Rect2:
	return Rect2(Vector2(size.x - 190, 16), Vector2(170, 44))


func _process(delta: float) -> void:
	t += delta
	sobre = _nodo_en(get_local_mouse_position())
	queue_redraw()


func _nodo_en(m: Vector2) -> String:
	if not Rect2(Vector2.ZERO, size).has_point(m):
		return ""
	var mejor := ""
	var dist := RADIO_CLIC
	for n in pos:
		var d := _p(n).distance_to(m)
		if d < dist:
			dist = d
			mejor = n
	return mejor


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if ampliar_al_tocar:
			ampliar.emit()
			accept_event()
			return
		if con_boton_volver and _rect_volver().has_point(event.position):
			volver.emit()
			return
		var n := _nodo_en(event.position)
		if n == seleccionado:
			seleccionado = ""
		else:
			seleccionado = n
			if n != "":
				Sonido.tocar("mover")
		accept_event()


func _es_mirna(n: String) -> bool:
	return parejas.has(n)


# ---------- dibujo ----------
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Config.C_PANEL)
	draw_line(Vector2(size.x - 2, 0), Vector2(size.x - 2, size.y), Color(0.4, 0.6, 1, 0.6), 4)
	if main == null:
		return
	var car: String = main.cargando
	var toc: String = main.tocando
	var resumen: bool = main.terminado   # al final: se apaga lo que no se descubrió
	var hechas: Dictionary = main.hechas
	var destacados := {}
	var pulso := 0.5 + 0.5 * sin(t * 5)
	var toda := Input.is_physical_key_pressed(KEY_F)   # F apretada: toda la red iluminada

	# nodos que tocan alguna pareja hecha (para el modo resumen)
	var con_pareja := {}
	for mi in parejas:
		for m in parejas[mi]:
			if hechas.has(mi + "|" + m):
				con_pareja[mi] = true
				con_pareja[m] = true

	# aristas
	var n_hechas := 0
	var n_total := 0
	for mi in parejas:
		for m in parejas[mi]:
			n_total += 1
			var c := Color(0.6, 0.7, 1, 0.12)
			var w := 1.0
			if resumen:
				c = Color(0.6, 0.7, 1, 0.04)
			if toda:
				c = Color(0.75, 0.88, 1, 0.75)
				w = 2.0
			if hechas.has(mi + "|" + m):
				n_hechas += 1
				c = Config.C_OK
				w = 3.0
			if mi == car:
				c = Color(Config.C_MIRNA, 0.6 + 0.4 * pulso)
				w = 3.5
				destacados[m] = true
			var en_foco := false
			for f in [toc, sobre, seleccionado]:
				if f != "" and (mi == f or m == f):
					en_foco = true
			if en_foco and mi != car:
				c = Color(1, 1, 1, 0.8)
				w = 3.0
				destacados[mi] = true
				destacados[m] = true
			draw_line(_p(mi), _p(m), c, w, true)

	# nodos
	var hay_foco := car != "" or sobre != "" or seleccionado != ""
	if toda:
		hay_foco = false   # con F no se apaga ningún nodo
	for n in pos:
		var es_mi := _es_mirna(n)
		var c := Config.C_MRNA
		var r := 4.5
		if es_mi:
			c = Config.C_MIRNA
			r = 8.0
		var en_foco: bool = n == car or n == toc or n == sobre or n == seleccionado
		var apagado: bool = hay_foco and not destacados.has(n) and not en_foco
		if resumen and not con_pareja.has(n) and not toda:
			apagado = true
		if apagado:
			c = c.darkened(0.65)
		if destacados.has(n):
			r *= 1.4
		if es_mi:
			_rombo(_p(n), r + 5, Color(c, 0.2))   # miRNA: rombo, como en las figuras de redes
			_rombo(_p(n), r + 1.5, c)
		else:
			draw_circle(_p(n), r + 4, Color(c, 0.2))
			draw_circle(_p(n), r, c)
		if main.medallas.has(n):   # medalla: anillo dorado doble
			draw_arc(_p(n), r + 5, 0, TAU, 24, Config.C_OK, 3, true)
			draw_arc(_p(n), r + 9, 0, TAU, 24, Color(Config.C_OK, 0.5), 2, true)

	# etiquetas de miRNA (siempre, discretas)
	for mi in parejas:
		if mi == car or mi == toc or mi == sobre or mi == seleccionado:
			continue
		var p := _p(mi)
		var s := Red.corto(mi)
		var ancho := FuentePixel.ancho(s, 2.0)
		var x := p.x + 12
		if p.x < _area().get_center().x:
			x = p.x - ancho - 12
		var alfa := 0.75
		if hay_foco:
			alfa = 0.35
		FuentePixel.escribir(self, Vector2(x, p.y - 5), s, 2.0, Color.WHITE, alfa)

	# vecinos destacados (si no son demasiados)
	if destacados.size() <= 30:
		for n in destacados:
			if n == car or n == toc or n == sobre or n == seleccionado:
				continue
			FuentePixel.escribir(self, _p(n) + Vector2(9, -12), Red.corto(n), 2.0, Color.WHITE)

	# foco: cargado, tocando, bajo el mouse y seleccionado, con anillo pulsante
	for n in [car, toc, sobre, seleccionado]:
		if n == "" or not pos.has(n):
			continue
		var p := _p(n)
		var col := Color.WHITE
		if n == car:
			col = Config.C_MIRNA
		draw_arc(p, 16 + pulso * 6, 0, TAU, 32, col, 3, true)
		draw_arc(p, 26 + pulso * 10, 0, TAU, 32, Color(col, 0.3 * (1 - pulso)), 2, true)
		FuentePixel.escribir(self, p + Vector2(20, -22), Red.corto(n), 3.0, col)

	# título, barra de progreso y subtítulo
	var prog := float(n_hechas) / maxi(n_total, 1)
	if compacto:
		FuentePixel.escribir(self, Vector2(28, 14), Ajustes.t(titulo), 3.0, Color.WHITE)
		draw_rect(Rect2(30, 38, size.x - 60, 6), Color(1, 1, 1, 0.1))
		draw_rect(Rect2(30, 38, (size.x - 60) * prog, 6), Config.C_OK)
	else:
		FuentePixel.escribir(self, Vector2(28, 22), Ajustes.t(titulo), 5.0, Color.WHITE)
		draw_rect(Rect2(30, 58, size.x - 60, 8), Color(1, 1, 1, 0.1))
		draw_rect(Rect2(30, 58, (size.x - 60) * prog, 8), Config.C_OK)
	if subtitulo != "":
		FuentePixel.escribir(self, Vector2(30, 74), subtitulo, 2.0, Config.C_TEXTO)

	if con_boton_volver:
		var rv := _rect_volver()
		var borde := Config.C_TEXTO_SUAVE
		if rv.has_point(get_local_mouse_position()):
			borde = Config.C_OK
		_recuadro(rv, borde)
		FuentePixel.dibujar_texto(self, rv.get_center(), Ajustes.t("boton_volver"), 3.0, Color.WHITE, Color.WHITE, 0.0, 0.0, false)

	_dibujar_leyenda()
	if seleccionado != "" and pos.has(seleccionado):
		_dibujar_ficha(seleccionado)


# Rombo (cuadrado girado 45°) centrado en c, con "radio" r hasta cada punta
func _rombo(c: Vector2, r: float, color: Color) -> void:
	var puntas := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
	draw_colored_polygon(puntas, color)


func _dibujar_leyenda() -> void:
	var y := size.y - 30
	var items := [[Config.C_MIRNA, Ajustes.t("ley_mirna")], [Config.C_MRNA, Ajustes.t("ley_mrna")], [Config.C_OK, Ajustes.t("ley_pareja")], [Color.WHITE, Ajustes.t("ley_clic")]]
	var x := 30.0
	for i in items.size():
		var it: Array = items[i]
		var centro := Vector2(x + 6, y + 5)
		if i == 0:
			_rombo(centro, 7, it[0])
		elif i == 1:
			draw_circle(centro, 6, it[0])
		else:
			draw_rect(Rect2(Vector2(x, y - 1), Vector2(12, 12)), it[0])
		FuentePixel.escribir(self, Vector2(x + 20, y), it[1], 2.0, Color.WHITE)
		x += 48 + FuentePixel.ancho(it[1], 2.0)
	# aviso en una línea sobre la leyenda: en táctil, que tocar la red la amplía;
	# con teclado, que la F ilumina toda la red (en el celular no hay F, así que no se muestra)
	if ampliar_al_tocar:
		FuentePixel.escribir(self, Vector2(30, y - 24), Ajustes.t("ley_ampliar"), 2.0, Config.C_OK)
	elif Ajustes.controles != "tactil":
		var col_f := Config.C_TEXTO_SUAVE
		if Input.is_physical_key_pressed(KEY_F):
			col_f = Config.C_OK
		FuentePixel.escribir(self, Vector2(30, y - 24), Ajustes.t("ley_f"), 2.0, col_f)


# ---------- ficha de un nodo ----------
func _dibujar_ficha(n: String) -> void:
	var caja := Rect2(Vector2(16, size.y - 60 - ALTO_FICHA), Vector2(size.x - 32, ALTO_FICHA))
	draw_rect(caja, Color(Config.C_SURCO, 0.95))
	_recuadro(caja, Config.C_OK)
	var x := caja.position.x + 18
	var y := caja.position.y + 18
	var ancho_max := caja.size.x - 36
	for l in _lineas_ficha(n):
		for parte in _envolver(l[0], 3.0, ancho_max):
			if y > caja.end.y - 30:
				break
			FuentePixel.escribir(self, Vector2(x, y), parte, 3.0, l[1])
			y += 22
	FuentePixel.escribir(self, Vector2(x, caja.end.y - 20), Ajustes.t("ficha_cerrar"), 2.0, Config.C_TEXTO_SUAVE)


func _lineas_ficha(n: String) -> Array:
	var l: Array = []
	if _es_mirna(n):
		var blancos: Array = parejas[n]
		var encontrados := 0
		for m in blancos:
			if main.hechas.has(n + "|" + m):
				encontrados += 1
		l.append([Red.corto(n) + "   (MIRNA)", Config.C_MIRNA])
		l.append([Ajustes.t("ficha_blancos") % [blancos.size(), encontrados], Color.WHITE])
		var fc: float = Red.log2fc_mirna.get(n, 0.0)
		l.append(["LOG2FC: %s    PADJ: %s" % [_num(fc), _cientifico(Red.padj_mirna.get(n, 0.0))], Color.WHITE])
		if fc < 0:
			l.append([Ajustes.t("ficha_baja"), Config.C_TEXTO])
		else:
			l.append([Ajustes.t("ficha_sube"), Config.C_TEXTO])
		l.append([Ajustes.t("ficha_lista_blancos") + _nombres(blancos), Config.C_MRNA])
	else:
		var regs: Array = []
		for mi in parejas:
			if n in parejas[mi]:
				regs.append(mi)
		l.append([Red.corto(n) + "   (MRNA)", Config.C_MRNA])
		var txt := Ajustes.t("ficha_regulado") % regs.size()
		if Red.es_corregulado(n):
			txt += Ajustes.t("ficha_correg")
		l.append([txt, Color.WHITE])
		l.append(["LOG2FC: %s    PADJ: %s" % [_num(Red.log2fc_mrna.get(n, 0.0)), _cientifico(Red.padj_mrna.get(n, 0.0))], Color.WHITE])
		l.append([Ajustes.t("ficha_reguladores") + _nombres(regs), Config.C_MIRNA])
	return l


func _nombres(lista: Array) -> String:
	var s := ""
	for i in lista.size():
		if i > 0:
			s += ", "
		s += Red.corto(lista[i])
	return s


func _num(x: float) -> String:
	return "%.2f" % x


# Notación científica corta: 0.000123 -> "1.2E-4"
func _cientifico(x: float) -> String:
	if x <= 0.0:
		return "0"
	var e := floori(log(x) / log(10.0))
	var m := x / pow(10.0, e)
	return "%.1fE%d" % [m, e]


# Parte un texto en líneas que quepan en 'ancho_max' (cortando entre palabras)
func _envolver(texto: String, px: float, ancho_max: float) -> Array:
	var lineas: Array = []
	var actual := ""
	for palabra in texto.split(" "):
		var prueba := palabra
		if actual != "":
			prueba = actual + " " + palabra
		if FuentePixel.ancho(prueba, px) > ancho_max and actual != "":
			lineas.append(actual)
			actual = palabra
		else:
			actual = prueba
	lineas.append(actual)
	return lineas


# Recuadro pixel art: borde de 4 px con esquinas recortadas
func _recuadro(r: Rect2, borde: Color) -> void:
	var p := 4.0
	draw_rect(Rect2(r.position + Vector2(p, 0), Vector2(r.size.x - 2 * p, p)), borde)
	draw_rect(Rect2(r.position + Vector2(p, r.size.y - p), Vector2(r.size.x - 2 * p, p)), borde)
	draw_rect(Rect2(r.position + Vector2(0, p), Vector2(p, r.size.y - 2 * p)), borde)
	draw_rect(Rect2(r.position + Vector2(r.size.x - p, p), Vector2(p, r.size.y - 2 * p)), borde)
