extends Control
# HUD de la partida, todo en la fuente pixel art: puntaje, tiempo, objetivo actual,
# mensajes (banner), tutorial y resumen final. Cubre toda la pantalla pero solo dibuja
# en la columna izquierda (sobre y bajo la red) y, lo mínimo, en el área de juego.
# Solo dibuja: lee el estado desde 'main' (main.gd).

const Config := preload("res://scripts/config.gd")
const FuentePixel := preload("res://scripts/arte/fuente_pixel.gd")

const PX := 3.0               # tamaño de la letra normal del HUD
const LINEA := 22.0           # alto de cada línea de texto
const MAX_BLANCOS_LISTA := 8  # blancos que se listan como máximo (el resto se resume)

# Tutorial de la primera partida: 3 pasos de 3 líneas (claves de textos.gd)
const TUTORIAL := [
	["tut_1_1", "tut_1_2", "tut_1_3"],
	["tut_2_1", "tut_2_2", "tut_2_3"],
	["tut_3_1", "tut_3_2", "tut_3_3"],
]

var main


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if main == null:
		return
	_dibujar_estado()
	_dibujar_banner()
	if main.paso_tutorial >= 0:
		_dibujar_tutorial()
	if main.terminado:
		_dibujar_fin()


# ---------- información de la partida ----------
# Computador: un cuadro arriba de la columna izquierda (sobre la red); el área de juego
# solo muestra el tiempo en una esquina.
# Táctil (celular): una línea arriba de la columna izquierda (tiempo, puntaje, red) y otra
# arriba del área de juego (miRNA cargado); el resto de la pantalla queda para jugar.
func _dibujar_estado() -> void:
	if main.tactil:
		_dibujar_estado_tactil()
	else:
		_dibujar_estado_computador()


func _texto_tiempo() -> String:
	if main.sin_limite:
		return Ajustes.t("hud_explorar")
	return Ajustes.t("hud_tiempo") % ceili(main.tiempo)


# Rojo y parpadeando cuando quedan 30 s o menos (cuando también se acelera la música)
func _color_tiempo() -> Color:
	if not main.sin_limite and main.tiempo <= main.MUSICA_RAPIDA_DESDE:
		if int(main.reloj * 4) % 2 == 0:
			return Config.C_RNASA
		return Color.WHITE
	return Config.C_TEXTO


# Blancos del miRNA cargado: primero los pendientes y luego los ya hechos
func _lista_blancos() -> Array:
	var lista: Array = []   # cada uno: [texto, color]
	var mi: String = main.cargando
	for m in Red.parejas[mi]:
		if not main.hechas.has(Red.clave(mi, m)):
			lista.append(["- " + Red.corto(m), Config.C_MRNA])
	for m in Red.parejas[mi]:
		if main.hechas.has(Red.clave(mi, m)):
			lista.append(["+ " + Red.corto(m), Config.C_TEXTO_SUAVE])
	return lista


func _pendientes() -> int:
	var n := 0
	for m in Red.parejas[main.cargando]:
		if not main.hechas.has(Red.clave(main.cargando, m)):
			n += 1
	return n


func _dibujar_estado_computador() -> void:
	var ancho: float = main.ancho_panel
	var alto: float = main.alto_info
	draw_rect(Rect2(Vector2.ZERO, Vector2(ancho, alto)), Config.C_PANEL)
	draw_line(Vector2(ancho - 2, 0), Vector2(ancho - 2, alto), Color(0.4, 0.6, 1, 0.6), 4)
	draw_line(Vector2(0, alto - 2), Vector2(ancho, alto - 2), Color(0.4, 0.6, 1, 0.35), 2)

	# puntaje grande y multiplicador del combo
	FuentePixel.escribir(self, Vector2(24, 14), "* %d" % main.puntaje, 5.0, Config.C_OK)
	if main.multiplicador() > 1:
		var x := 24.0 + FuentePixel.ancho("* %d" % main.puntaje, 5.0) + 20.0
		FuentePixel.dibujar_en(self, Vector2(x, 18), Ajustes.t("combo") % main.multiplicador(), 3.0, Config.C_MIRNA, Config.C_MRNA, main.reloj * 6, 2.0, false)

	FuentePixel.escribir(self, Vector2(24, 52), _texto_tiempo(), PX, _color_tiempo())
	var x_stats := 24.0 + FuentePixel.ancho(_texto_tiempo(), PX)
	FuentePixel.escribir(self, Vector2(x_stats, 52), Ajustes.t("hud_stats") % [main.aciertos, main.errores, main.racha], PX, Config.C_TEXTO)
	var n_hechas: int = main.hechas.size()
	FuentePixel.escribir(self, Vector2(24, 76), Ajustes.t("hud_red") % [n_hechas, Red.total_parejas, main.medallas.size(), Red.parejas.size(), Ajustes.t(Red.ajuste("nombre"))], PX, Config.C_TEXTO)

	# miRNA cargado y sus blancos, en dos líneas como máximo
	if main.cargando != "":
		FuentePixel.escribir(self, Vector2(24, 104), Ajustes.t("hud_cargando") % Red.corto(main.cargando), PX, Config.C_MIRNA)
		var lista := _lista_blancos()
		var x := 24.0
		var y := 128.0
		var mostrados := 0
		for item in lista:
			var ancho_item := FuentePixel.ancho(item[0], 2.0) + 18.0
			if x + ancho_item > ancho - 24:
				if y > 128.0:
					break   # ya se usaron las dos líneas
				x = 24.0
				y += 18.0
			FuentePixel.escribir(self, Vector2(x, y), item[0], 2.0, item[1])
			x += ancho_item
			mostrados += 1
		if mostrados < lista.size():
			FuentePixel.escribir(self, Vector2(x, y), Ajustes.t("hud_mas") % (lista.size() - mostrados), 2.0, Config.C_TEXTO_SUAVE)
	else:
		FuentePixel.escribir(self, Vector2(24, 104), Ajustes.t("hud_toca"), PX, Color.WHITE)

	# teclas, al final del cuadro
	FuentePixel.escribir(self, Vector2(24, alto - 24), Ajustes.t("hud_ayuda"), 2.0, Config.C_TEXTO_SUAVE)

	# en el área de juego, solo el tiempo, chico, en la esquina superior derecha
	var txt := _texto_tiempo()
	var ancho_t := FuentePixel.ancho(txt, 3.0)
	var caja := Rect2(Vector2(size.x - ancho_t - 36, 10), Vector2(ancho_t + 24, 32))
	draw_rect(caja, Color(0, 0, 0, 0.45))
	FuentePixel.escribir(self, caja.position + Vector2(12, 9), txt, 3.0, _color_tiempo())


func _dibujar_estado_tactil() -> void:
	var ancho: float = main.ancho_panel
	var alto: float = main.alto_info
	# columna izquierda: tiempo, puntaje y avance de la red
	draw_rect(Rect2(Vector2.ZERO, Vector2(ancho, alto)), Config.C_PANEL)
	var x := 20.0
	FuentePixel.escribir(self, Vector2(x, 18), _texto_tiempo(), PX, _color_tiempo())
	x += FuentePixel.ancho(_texto_tiempo(), PX) + 28
	var puntos := "* %d" % main.puntaje
	if main.multiplicador() > 1:
		puntos += "  X%d" % main.multiplicador()
	FuentePixel.escribir(self, Vector2(x, 18), puntos, PX, Config.C_OK)
	x += FuentePixel.ancho(puntos, PX) + 28
	FuentePixel.escribir(self, Vector2(x, 18), Ajustes.t("hud_red_corto") % [main.hechas.size(), Red.total_parejas], PX, Config.C_TEXTO)

	# franja del joystick, bajo la red
	var y_franja: float = main.alto_info + main.alto_red
	draw_rect(Rect2(Vector2(0, y_franja), Vector2(ancho, size.y - y_franja)), Config.C_PANEL)
	draw_line(Vector2(0, y_franja), Vector2(ancho, y_franja), Color(0.4, 0.6, 1, 0.35), 2)
	draw_line(Vector2(ancho - 2, y_franja), Vector2(ancho - 2, size.y), Color(0.4, 0.6, 1, 0.6), 4)

	# área de juego: una línea con el miRNA cargado (el botón de pausa va a su derecha)
	draw_rect(Rect2(Vector2(ancho, 0), Vector2(size.x - ancho, alto)), Color(0, 0, 0, 0.5))
	if main.cargando != "":
		FuentePixel.escribir(self, Vector2(ancho + 20, 18), Ajustes.t("hud_cargando_corto") % [Red.corto(main.cargando), _pendientes()], PX, Config.C_MIRNA)
	else:
		FuentePixel.escribir(self, Vector2(ancho + 20, 18), Ajustes.t("hud_toca"), PX, Color.WHITE)


# ---------- mensaje que aparece y se desvanece, arriba del área de juego ----------
func _dibujar_banner() -> void:
	var t: float = main.banner_t
	if t >= main.DURACION_BANNER or main.banner_texto == "":
		return
	var alfa := 1.0
	if t > 0.9:
		alfa = 1.0 - (t - 0.9) / (main.DURACION_BANNER - 0.9)
	var c: Color = main.banner_color
	var zona := _zona_juego()
	# letra de 4 px, o más chica si el texto no cabe
	var px := minf(4.0, (zona.size.x - 60.0) / FuentePixel.ancho(main.banner_texto, 1.0))
	var centro := Vector2(zona.get_center().x, zona.position.y + 90)
	FuentePixel.dibujar_texto(self, centro, main.banner_texto, px, c, c, main.reloj * 6.0, 2.0, false, alfa)


# Rectángulo del área de juego (a la derecha de la columna izquierda)
func _zona_juego() -> Rect2:
	var ancho: float = main.ancho_panel
	return Rect2(Vector2(ancho, 0), Vector2(size.x - ancho, size.y))


# ---------- tutorial ----------
func _dibujar_tutorial() -> void:
	var zona := _zona_juego()
	draw_rect(zona, Color(0, 0, 0, 0.7))
	var paso: int = main.paso_tutorial
	var caja := Rect2(Vector2(zona.position.x + 30, size.y / 2.0 - 130), Vector2(zona.size.x - 60, 260))
	_recuadro(caja, Config.C_OK)
	var cx := zona.get_center().x
	FuentePixel.dibujar_texto(self, Vector2(cx, caja.position.y + 40), Ajustes.t("tut_titulo") % [paso + 1, TUTORIAL.size()], 5.0, Config.C_MIRNA, Config.C_MRNA, main.reloj * 4.0, 3.0, false)
	var y := caja.position.y + 100
	for clave in TUTORIAL[paso]:
		FuentePixel.dibujar_texto(self, Vector2(cx, y), Ajustes.t(clave), PX, Color.WHITE, Color.WHITE, 0.0, 0.0, false)
		y += 32
	FuentePixel.dibujar_texto(self, Vector2(cx, caja.end.y - 26), Ajustes.t("tut_ayuda"), 2.0, Config.C_TEXTO_SUAVE, Config.C_TEXTO_SUAVE, 0.0, 0.0, false)


# ---------- resumen final ----------
func _dibujar_fin() -> void:
	var zona := _zona_juego()
	draw_rect(zona, Color(0, 0, 0, 0.72))
	var cx := zona.get_center().x
	var y := size.y * 0.20
	FuentePixel.dibujar_texto(self, Vector2(cx, y), Ajustes.t("fin_titulo"), 8.0, Config.C_MIRNA, Config.C_MRNA, main.reloj * 4.0, 6.0, true)
	y += 110
	var puntos := Ajustes.t("fin_puntos") % main.puntaje
	if main.es_record:
		puntos += Ajustes.t("fin_record")
	FuentePixel.dibujar_texto(self, Vector2(cx, y), puntos, 5.0, Config.C_OK, Config.C_OK, 0.0, 0.0, false)
	y += 60
	var lineas := [
		Ajustes.t("fin_stats") % [main.aciertos, main.errores, main.racha_max, main.medallas.size()],
		Ajustes.t("fin_nuevas") % main.nuevas,
		Ajustes.t("fin_red") % [Progreso.descubiertas.size(), Red.total_completa, roundi(100.0 * Progreso.descubiertas.size() / Red.total_completa)],
		"",
		Ajustes.t("fin_izquierda"),
	]
	for l in lineas:
		FuentePixel.dibujar_texto(self, Vector2(cx, y), l, PX, Color.WHITE, Color.WHITE, 0.0, 0.0, false)
		y += 30
	y += 30
	FuentePixel.dibujar_texto(self, Vector2(cx, y), Ajustes.t("fin_ayuda"), 4.0, Config.C_OK, Config.C_OK, 0.0, 0.0, false)


# Recuadro pixel art: relleno oscuro, borde de 4 px y esquinas recortadas
func _recuadro(r: Rect2, borde: Color) -> void:
	var p := 4.0
	draw_rect(Rect2(r.position + Vector2(p, p), r.size - Vector2(2 * p, 2 * p)), Config.C_SURCO)
	draw_rect(Rect2(r.position + Vector2(p, 0), Vector2(r.size.x - 2 * p, p)), borde)
	draw_rect(Rect2(r.position + Vector2(p, r.size.y - p), Vector2(r.size.x - 2 * p, p)), borde)
	draw_rect(Rect2(r.position + Vector2(0, p), Vector2(p, r.size.y - 2 * p)), borde)
	draw_rect(Rect2(r.position + Vector2(r.size.x - p, p), Vector2(p, r.size.y - 2 * p)), borde)
