extends RefCounted
# Sprite pixel art de una ribonucleasa (enemigo): una enzima que degrada RNA.
# Igual que argonauta.gd: cada cuadro es una lista de textos y cada letra es un píxel.
#
#   .  transparente   o  borde   r  cuerpo   d  sombra   h  brillo
#   e  ojo            p  pupila
#
# Dos cuadros: boca ABIERTA y CERRADA, que se alternan para que "mastique".

const ABIERTA := [
	"...oooooo...",
	".oorrrrrroo.",
	".orhrrrrrro.",
	"orhrrrreerro",
	"orrrrrrpro..",
	"orrrrrro....",
	"orrrrro.....",
	"orrrrrro....",
	"orrrrrrrro..",
	".odrrrrrrdo.",
	".ooddddddoo.",
	"...oooooo...",
]

const CERRADA := [
	"...oooooo...",
	".oorrrrrroo.",
	".orhrrrrrro.",
	"orhrrrreerro",
	"orrrrrrprrro",
	"orrrrrooooo.",
	"orrrrrrrrrro",
	"orrrrrrrrrro",
	"orrrrrrrrro.",
	".odrrrrrrdo.",
	".ooddddddoo.",
	"...oooooo...",
]

const PALETA := {
	"o": Color("2a0a0f"),
	"r": Color("e5484d"),
	"d": Color("a8323a"),
	"h": Color("ffb3b5"),
	"e": Color("ffffff"),
	"p": Color("000000"),
}

# Dibuja un cuadro centrado en 'centro'. Con espejo = true mira hacia la izquierda.
static func dibujar(lienzo: CanvasItem, centro: Vector2, cuadro: Array, px: float, espejo: bool) -> void:
	var alto: int = cuadro.size()
	var ancho: int = cuadro[0].length()
	var esquina: Vector2 = (centro - Vector2(ancho, alto) * px / 2.0).round()
	for fila in alto:
		var linea: String = cuadro[fila]
		for col in ancho:
			var letra: String = linea[col]
			if letra == ".":
				continue
			var x := col
			if espejo:
				x = ancho - 1 - col
			lienzo.draw_rect(Rect2(esquina + Vector2(x, fila) * px, Vector2(px, px)), PALETA[letra])
