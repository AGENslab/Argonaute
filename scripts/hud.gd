extends Control
# HUD de la partida (zona derecha de la pantalla), todo en la fuente pixel art:
# puntaje, tiempo, objetivo actual, mensajes grandes (banner), tutorial y resumen final.
# Solo dibuja: lee el estado desde 'main' (main.gd).

const Config := preload("res://scripts/config.gd")
const FuentePixel := preload("res://scripts/arte/fuente_pixel.gd")

const PX := 3.0               # tamaño de la letra normal del HUD
const LINEA := 22.0           # alto de cada línea de texto
const MAX_BLANCOS_LISTA := 8  # blancos que se listan como máximo (el resto se resume)

# Tutorial de la primera partida: 3 pasos de 3 líneas
const TUTORIAL := [
	["ERES UNA PROTEINA ARGONAUTA.",
	 "MUEVETE CON LAS FLECHAS.",
	 "TOCA UN MIRNA (NARANJA) PARA CARGARLO."],
	["CON UN MIRNA CARGADO, TOCA SUS MRNA BLANCO (AZUL).",
	 "LOS BLANCOS BRILLAN CON UN ANILLO DORADO.",
	 "CADA PAREJA ENCIENDE UNA CONEXION DE LA RED."],
	["ESPACIO: LANZAR EL MIRNA.   B O SHIFT: TURBO.",
	 "CUIDADO CON LOS IMITADORES (???) Y LAS RIBONUCLEASAS.",
	 "COMPLETA LA RED DE AÑAÑUCA!"],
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


# ---------- arriba: puntaje, tiempo, objetivo ----------
func _dibujar_estado() -> void:
	var lineas: Array = []   # cada una: [texto, color]
	var tiempo_txt := "TIEMPO %d" % ceili(main.tiempo)
	if main.sin_limite:
		tiempo_txt = "MODO EXPLORAR, SIN TIEMPO"
	lineas.append([tiempo_txt + "    ACIERTOS %d   ERRORES %d   RACHA %d" % [main.aciertos, main.errores, main.racha], Config.C_TEXTO])
	var n_hechas: int = main.hechas.size()
	lineas.append(["RED %d/%d    MEDALLAS %d/%d    NIVEL %s" % [n_hechas, Red.total_parejas, main.medallas.size(), Red.parejas.size(), Red.ajuste("nombre")], Config.C_TEXTO])
	lineas.append(["", Config.C_TEXTO])

	if main.cargando != "":
		var mi: String = main.cargando
		lineas.append(["CARGANDO %s > BUSCA SUS BLANCOS:" % Red.corto(mi), Config.C_MIRNA])
		# primero los pendientes, luego los ya hechos; como máximo MAX_BLANCOS_LISTA
		var lista: Array = []
		for m in Red.parejas[mi]:
			if not main.hechas.has(Red.clave(mi, m)):
				lista.append(["  - " + Red.corto(m), Config.C_MRNA])
		for m in Red.parejas[mi]:
			if main.hechas.has(Red.clave(mi, m)):
				lista.append(["  + " + Red.corto(m), Config.C_TEXTO_SUAVE])
		for i in mini(lista.size(), MAX_BLANCOS_LISTA):
			lineas.append(lista[i])
		if lista.size() > MAX_BLANCOS_LISTA:
			lineas.append(["  ... Y %d MAS" % (lista.size() - MAX_BLANCOS_LISTA), Config.C_TEXTO_SUAVE])
	else:
		lineas.append(["TOCA UN MIRNA (NARANJA) PARA CARGARLO", Color.WHITE])

	# fondo semitransparente para que el texto se lea sobre el juego
	var alto_total := 70.0 + lineas.size() * LINEA
	draw_rect(Rect2(Vector2(12, 8), Vector2(size.x - 24, alto_total)), Color(0, 0, 0, 0.6))

	# puntaje grande y multiplicador del combo
	FuentePixel.escribir(self, Vector2(26, 20), "* %d" % main.puntaje, 6.0, Config.C_OK)
	if main.multiplicador() > 1:
		var x := 26.0 + FuentePixel.ancho("* %d" % main.puntaje, 6.0) + 24.0
		FuentePixel.dibujar_en(self, Vector2(x, 26), "COMBO X%d" % main.multiplicador(), 4.0, Config.C_MIRNA, Config.C_MRNA, main.reloj * 6, 2.0, false)

	var y := 66.0
	for l in lineas:
		FuentePixel.escribir(self, Vector2(26, y), l[0], PX, l[1])
		y += LINEA

	# ayuda abajo
	FuentePixel.escribir(self, Vector2(26, size.y - 26), "FLECHAS: MOVER   B/SHIFT: TURBO   ESPACIO: LANZAR   R: REINICIAR   ESC: PAUSA", 2.0, Config.C_TEXTO_SUAVE)


# ---------- mensaje grande que aparece y se desvanece ----------
func _dibujar_banner() -> void:
	var t: float = main.banner_t
	if t >= main.DURACION_BANNER or main.banner_texto == "":
		return
	var alfa := 1.0
	if t > 0.9:
		alfa = 1.0 - (t - 0.9) / (main.DURACION_BANNER - 0.9)
	var c: Color = main.banner_color
	FuentePixel.dibujar_texto(self, Vector2(size.x / 2.0, size.y * 0.30), main.banner_texto, 6.0, c, c, main.reloj * 6.0, 3.0, false, alfa)


# ---------- tutorial ----------
func _dibujar_tutorial() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.7))
	var paso: int = main.paso_tutorial
	var caja := Rect2(Vector2(40, size.y / 2.0 - 130), Vector2(size.x - 80, 260))
	_recuadro(caja, Config.C_OK)
	var cx := size.x / 2.0
	FuentePixel.dibujar_texto(self, Vector2(cx, caja.position.y + 40), "COMO JUGAR  %d/%d" % [paso + 1, TUTORIAL.size()], 5.0, Config.C_MIRNA, Config.C_MRNA, main.reloj * 4.0, 3.0, false)
	var y := caja.position.y + 100
	for linea in TUTORIAL[paso]:
		FuentePixel.dibujar_texto(self, Vector2(cx, y), linea, PX, Color.WHITE, Color.WHITE, 0.0, 0.0, false)
		y += 32
	FuentePixel.dibujar_texto(self, Vector2(cx, caja.end.y - 26), "ENTER: SIGUIENTE   ESC: SALTAR", 2.0, Config.C_TEXTO_SUAVE, Config.C_TEXTO_SUAVE, 0.0, 0.0, false)


# ---------- resumen final ----------
func _dibujar_fin() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.72))
	var cx := size.x / 2.0
	var y := size.y * 0.20
	FuentePixel.dibujar_texto(self, Vector2(cx, y), "FIN DEL TIEMPO", 8.0, Config.C_MIRNA, Config.C_MRNA, main.reloj * 4.0, 6.0, true)
	y += 110
	var puntos := "* %d PUNTOS" % main.puntaje
	if main.es_record:
		puntos += "  NUEVO RECORD!"
	FuentePixel.dibujar_texto(self, Vector2(cx, y), puntos, 5.0, Config.C_OK, Config.C_OK, 0.0, 0.0, false)
	y += 60
	var lineas := [
		"%d PAREJAS   %d ERRORES   RACHA MAXIMA %d   MEDALLAS %d" % [main.aciertos, main.errores, main.racha_max, main.medallas.size()],
		"PAREJAS NUEVAS PARA TU RED: %d" % main.nuevas,
		"TU RED DE AÑAÑUCA: %d DE %d PAREJAS (%d%%)" % [Progreso.descubiertas.size(), Red.total_completa, roundi(100.0 * Progreso.descubiertas.size() / Red.total_completa)],
		"",
		"A LA IZQUIERDA, LA RED QUE ARMASTE EN ESTA PARTIDA",
	]
	for l in lineas:
		FuentePixel.dibujar_texto(self, Vector2(cx, y), l, PX, Color.WHITE, Color.WHITE, 0.0, 0.0, false)
		y += 30
	y += 30
	FuentePixel.dibujar_texto(self, Vector2(cx, y), "ENTER: JUGAR DE NUEVO   ESC: MENU", 4.0, Config.C_OK, Config.C_OK, 0.0, 0.0, false)


# Recuadro pixel art: relleno oscuro, borde de 4 px y esquinas recortadas
func _recuadro(r: Rect2, borde: Color) -> void:
	var p := 4.0
	draw_rect(Rect2(r.position + Vector2(p, p), r.size - Vector2(2 * p, 2 * p)), Config.C_SURCO)
	draw_rect(Rect2(r.position + Vector2(p, 0), Vector2(r.size.x - 2 * p, p)), borde)
	draw_rect(Rect2(r.position + Vector2(p, r.size.y - p), Vector2(r.size.x - 2 * p, p)), borde)
	draw_rect(Rect2(r.position + Vector2(0, p), Vector2(p, r.size.y - 2 * p)), borde)
	draw_rect(Rect2(r.position + Vector2(r.size.x - p, p), Vector2(p, r.size.y - 2 * p)), borde)
