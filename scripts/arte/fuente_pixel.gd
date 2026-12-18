extends RefCounted
# Fuente pixel art mínima de 5 píxeles de alto: mayúsculas A-Z, Ñ, números y signos.
# Cada letra es una grilla de 5 filas; "#" = píxel encendido. Casi todas miden 3 de
# ancho; M, N, Ñ y W son más anchas (4 o 5) para que se lean bien.
# Una letra con más de 5 filas (la Ñ) dibuja las filas extra por encima de la línea.
# Se usa para todo el texto del juego: secuencias de RNA, HUD, panel y menús.
# Las minúsculas se muestran como mayúsculas y los acentos se quitan (Á -> A).
# El texto se dibuja con borde oscuro y puede "bailar" (ondular) como una hebra,
# con una línea de "esqueleto" bajo las letras.

const GLIFOS := {
	"A": [".#.", "#.#", "###", "#.#", "#.#"],
	"B": ["##.", "#.#", "##.", "#.#", "##."],
	"C": [".##", "#..", "#..", "#..", ".##"],
	"D": ["##.", "#.#", "#.#", "#.#", "##."],
	"E": ["###", "#..", "##.", "#..", "###"],
	"F": ["###", "#..", "##.", "#..", "#.."],
	"G": [".##", "#..", "#.#", "#.#", ".##"],
	"H": ["#.#", "#.#", "###", "#.#", "#.#"],
	"I": ["###", ".#.", ".#.", ".#.", "###"],
	"J": ["..#", "..#", "..#", "#.#", ".#."],
	"K": ["#.#", "#.#", "##.", "#.#", "#.#"],
	"L": ["#..", "#..", "#..", "#..", "###"],
	"M": ["#...#", "##.##", "#.#.#", "#...#", "#...#"],
	"N": ["#..#", "##.#", "#.##", "#..#", "#..#"],
	"Ñ": ["####", "....", "#..#", "##.#", "#.##", "#..#", "#..#"],
	"O": [".#.", "#.#", "#.#", "#.#", ".#."],
	"P": ["##.", "#.#", "##.", "#..", "#.."],
	"Q": [".#.", "#.#", "#.#", "##.", ".##"],
	"R": ["##.", "#.#", "##.", "#.#", "#.#"],
	"S": [".##", "#..", ".#.", "..#", "##."],
	"T": ["###", ".#.", ".#.", ".#.", ".#."],
	"U": ["#.#", "#.#", "#.#", "#.#", "###"],
	"V": ["#.#", "#.#", "#.#", "#.#", ".#."],
	"W": ["#...#", "#...#", "#.#.#", "##.##", "#...#"],
	"X": ["#.#", "#.#", ".#.", "#.#", "#.#"],
	"Y": ["#.#", "#.#", ".#.", ".#.", ".#."],
	"Z": ["###", "..#", ".#.", "#..", "###"],
	"0": ["###", "#.#", "#.#", "#.#", "###"],
	"1": [".#.", "##.", ".#.", ".#.", "###"],
	"2": ["##.", "..#", ".#.", "#..", "###"],
	"3": ["##.", "..#", ".#.", "..#", "##."],
	"4": ["#.#", "#.#", "###", "..#", "..#"],
	"5": ["###", "#..", "##.", "..#", "##."],
	"6": [".##", "#..", "###", "#.#", "###"],
	"7": ["###", "..#", ".#.", ".#.", ".#."],
	"8": ["###", "#.#", "###", "#.#", "###"],
	"9": ["###", "#.#", "###", "..#", "##."],
	" ": ["...", "...", "...", "...", "..."],
	"-": ["...", "...", "###", "...", "..."],
	"_": ["...", "...", "...", "...", "###"],
	".": ["...", "...", "...", "...", ".#."],
	",": ["...", "...", "...", ".#.", "#.."],
	":": ["...", ".#.", "...", ".#.", "..."],
	"/": ["..#", "..#", ".#.", "#..", "#.."],
	"+": ["...", ".#.", "###", ".#.", "..."],
	"%": ["#.#", "..#", ".#.", "#..", "#.#"],
	"(": [".#.", "#..", "#..", "#..", ".#."],
	")": [".#.", "..#", "..#", "..#", ".#."],
	"[": ["##.", "#..", "#..", "#..", "##."],
	"]": [".##", "..#", "..#", "..#", ".##"],
	"!": [".#.", ".#.", ".#.", "...", ".#."],
	"?": ["##.", "..#", ".#.", "...", ".#."],
	"*": [".#.", "###", ".#.", "#.#", "..."],
	">": ["#..", ".#.", "..#", ".#.", "#.."],
	"<": ["..#", ".#.", "#..", ".#.", "..#"],
	"=": ["...", "###", "...", "###", "..."],
	"'": [".#.", ".#.", "...", "...", "..."],
	"|": [".#.", ".#.", ".#.", ".#.", ".#."],
}
# Caracteres que se reemplazan antes de dibujar
const REEMPLAZOS := {"Á": "A", "É": "E", "Í": "I", "Ó": "O", "Ú": "U", "Ü": "U",
	"¡": "!", "¿": "?", "→": ">", "←": "<", "×": "X", "★": "*", "✔": "+", "✘": "X"}

const ALTO_GLIFO := 5
const ESPACIO := 1          # píxeles entre letras
const ONDA := 2.0           # cuánto sube y baja cada base de RNA (en píxeles de pantalla)
const C_BORDE := Color(0, 0, 0, 0.85)


# Mayúsculas, sin acentos y solo con caracteres que la fuente conoce
static func normalizar(texto: String) -> String:
	var t := texto.to_upper()
	for c in REEMPLAZOS:
		t = t.replace(c, REEMPLAZOS[c])
	var limpio := ""
	for i in t.length():
		var c: String = t[i]
		if GLIFOS.has(c):
			limpio += c
		else:
			limpio += " "
	return limpio


# Secuencia al azar de 'largo' bases
static func secuencia_al_azar(largo: int) -> String:
	var bases := "AUCG"
	var sec := ""
	for i in largo:
		sec += bases[randi() % 4]
	return sec


# Ancho de una letra en píxeles de la fuente
static func _ancho_letra(letra: String) -> int:
	return GLIFOS[letra][0].length()


# Ancho total en píxeles de pantalla de un texto
static func ancho(texto: String, px: float) -> float:
	var t := normalizar(texto)
	if t.length() == 0:
		return 0.0
	var total := 0
	for i in t.length():
		total += _ancho_letra(t[i]) + ESPACIO
	return (total - ESPACIO) * px


# Alto de una línea de texto en píxeles de pantalla
static func alto(px: float) -> float:
	return ALTO_GLIFO * px


# Secuencia de RNA: un solo color, ondulación suave y esqueleto
static func dibujar_secuencia(lienzo: CanvasItem, centro: Vector2, sec: String, px: float, color: Color, fase: float, alfa := 1.0) -> void:
	dibujar_texto(lienzo, centro, sec, px, color, color, fase, ONDA, true, alfa)


# Texto centrado en 'centro'.
#   color_a / color_b : colores de las letras pares / impares (iguales = un solo color)
#   fase              : avanza en el tiempo para que las letras bailen
#   onda              : cuánto sube y baja cada letra (0 = quieto)
#   con_esqueleto     : dibuja la línea bajo las letras, como una hebra de RNA
#   alfa              : transparencia de todo el texto (1 = opaco)
static func dibujar_texto(lienzo: CanvasItem, centro: Vector2, texto: String, px: float, color_a: Color, color_b: Color, fase: float, onda: float, con_esqueleto: bool, alfa := 1.0) -> void:
	var esquina := Vector2(centro.x - ancho(texto, px) / 2.0, centro.y - ALTO_GLIFO * px / 2.0)
	dibujar_en(lienzo, esquina, texto, px, color_a, color_b, fase, onda, con_esqueleto, alfa)


# Texto simple alineado a la izquierda, con 'esquina' arriba a la izquierda (para el HUD)
static func escribir(lienzo: CanvasItem, esquina: Vector2, texto: String, px: float, color: Color, alfa := 1.0) -> void:
	dibujar_en(lienzo, esquina, texto, px, color, color, 0.0, 0.0, false, alfa)


# Dibuja el texto con su esquina superior izquierda en 'esquina'
static func dibujar_en(lienzo: CanvasItem, esquina: Vector2, texto: String, px: float, color_a: Color, color_b: Color, fase: float, onda: float, con_esqueleto: bool, alfa := 1.0) -> void:
	var t := normalizar(texto)
	var borde := Color(C_BORDE, C_BORDE.a * alfa)
	var esqueleto := PackedVector2Array()
	var x := esquina.x   # avanza letra a letra (las letras pueden tener anchos distintos)

	for i in t.length():
		var letra: String = t[i]
		var ancho_l := _ancho_letra(letra)
		var dy := 0.0
		if onda > 0.0:
			dy = round(sin(fase + i * 0.9) * onda)
		var pos := Vector2(x, esquina.y + dy).round()
		var color := color_a
		if i % 2 == 1:
			color = color_b
		if letra != " ":
			_dibujar_glifo(lienzo, pos, GLIFOS[letra], px, Color(color, color.a * alfa), borde)
		# punto del esqueleto: bajo el centro de la letra
		esqueleto.append(pos + Vector2(ancho_l * px / 2.0, (ALTO_GLIFO + 1.5) * px))
		x += (ancho_l + ESPACIO) * px

	if con_esqueleto and esqueleto.size() > 1:
		var c_esq := color_a.darkened(0.35)
		lienzo.draw_polyline(esqueleto, borde, px + 2)
		lienzo.draw_polyline(esqueleto, Color(c_esq, alfa), px)


# Una letra: primero el borde oscuro, luego los píxeles de color
static func _dibujar_glifo(lienzo: CanvasItem, esquina: Vector2, glifo: Array, px: float, color: Color, borde: Color) -> void:
	var extra := glifo.size() - ALTO_GLIFO   # filas que van por encima (tilde de la Ñ)
	for pasada in 2:
		for fila in glifo.size():
			var linea: String = glifo[fila]
			for col in linea.length():
				if linea[col] != "#":
					continue
				var pos := esquina + Vector2(col, fila - extra) * px
				if pasada == 0:
					lienzo.draw_rect(Rect2(pos - Vector2.ONE, Vector2(px + 2, px + 2)), borde)
				else:
					lienzo.draw_rect(Rect2(pos, Vector2(px, px)), color)
