extends RefCounted
# Fuente pixel art mínima de 3x5 (mayúsculas A-Z y espacio).
# Cada letra es una grilla de 3x5; "#" = píxel encendido.
# Se usa para las secuencias de RNA (A, U, C, G) y para los textos del menú.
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
	"M": ["#.#", "###", "#.#", "#.#", "#.#"],
	"N": ["##.", "#.#", "#.#", "#.#", "#.#"],
	"O": [".#.", "#.#", "#.#", "#.#", ".#."],
	"P": ["##.", "#.#", "##.", "#..", "#.."],
	"Q": [".#.", "#.#", "#.#", "##.", ".##"],
	"R": ["##.", "#.#", "##.", "#.#", "#.#"],
	"S": [".##", "#..", ".#.", "..#", "##."],
	"T": ["###", ".#.", ".#.", ".#.", ".#."],
	"U": ["#.#", "#.#", "#.#", "#.#", "###"],
	"V": ["#.#", "#.#", "#.#", "#.#", ".#."],
	"W": ["#.#", "#.#", "###", "###", "#.#"],
	"X": ["#.#", "#.#", ".#.", "#.#", "#.#"],
	"Y": ["#.#", "#.#", ".#.", ".#.", ".#."],
	"Z": ["###", "..#", ".#.", "#..", "###"],
	" ": ["...", "...", "...", "...", "..."],
}
const ANCHO_GLIFO := 3
const ALTO_GLIFO := 5
const ESPACIO := 1          # píxeles entre letras
const ONDA := 2.0           # cuánto sube y baja cada base de RNA (en píxeles de pantalla)
const C_BORDE := Color(0, 0, 0, 0.85)

# Secuencia al azar de 'largo' bases
static func secuencia_al_azar(largo: int) -> String:
	var bases := "AUCG"
	var sec := ""
	for i in largo:
		sec += bases[randi() % 4]
	return sec

# Ancho total en píxeles de pantalla de un texto
static func ancho(texto: String, px: float) -> float:
	return (texto.length() * (ANCHO_GLIFO + ESPACIO) - ESPACIO) * px

# Secuencia de RNA: un solo color, ondulación suave y esqueleto
static func dibujar_secuencia(lienzo: CanvasItem, centro: Vector2, sec: String, px: float, color: Color, fase: float) -> void:
	dibujar_texto(lienzo, centro, sec, px, color, color, fase, ONDA, true)

# Texto general, centrado en 'centro'.
#   color_a / color_b : colores de las letras pares / impares (iguales = un solo color)
#   fase              : avanza en el tiempo para que las letras bailen
#   onda              : cuánto sube y baja cada letra (0 = quieto)
#   con_esqueleto     : dibuja la línea bajo las letras, como una hebra de RNA
static func dibujar_texto(lienzo: CanvasItem, centro: Vector2, texto: String, px: float, color_a: Color, color_b: Color, fase: float, onda: float, con_esqueleto: bool) -> void:
	texto = texto.to_upper()
	var inicio_x: float = centro.x - ancho(texto, px) / 2.0
	var arriba_y: float = centro.y - ALTO_GLIFO * px / 2.0
	var esqueleto := PackedVector2Array()

	for i in texto.length():
		var letra: String = texto[i]
		if not GLIFOS.has(letra):
			letra = " "
		var dy: float = round(sin(fase + i * 0.9) * onda)
		var esquina := Vector2(inicio_x + i * (ANCHO_GLIFO + ESPACIO) * px, arriba_y + dy).round()
		var color := color_a
		if i % 2 == 1:
			color = color_b
		_dibujar_glifo(lienzo, esquina, GLIFOS[letra], px, color)
		# punto del esqueleto: bajo el centro de la letra
		esqueleto.append(esquina + Vector2(ANCHO_GLIFO * px / 2.0, (ALTO_GLIFO + 1.5) * px))

	if con_esqueleto and esqueleto.size() > 1:
		lienzo.draw_polyline(esqueleto, C_BORDE, px + 2)
		lienzo.draw_polyline(esqueleto, color_a.darkened(0.35), px)

# Una letra: primero el borde oscuro, luego los píxeles de color
static func _dibujar_glifo(lienzo: CanvasItem, esquina: Vector2, glifo: Array, px: float, color: Color) -> void:
	for pasada in 2:
		for fila in ALTO_GLIFO:
			var linea: String = glifo[fila]
			for col in ANCHO_GLIFO:
				if linea[col] != "#":
					continue
				var pos := esquina + Vector2(col, fila) * px
				if pasada == 0:
					lienzo.draw_rect(Rect2(pos - Vector2.ONE, Vector2(px + 2, px + 2)), C_BORDE)
				else:
					lienzo.draw_rect(Rect2(pos, Vector2(px, px)), color)
