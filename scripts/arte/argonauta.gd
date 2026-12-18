extends RefCounted
# Sprite pixel art de la Argonauta (el jugador), dibujado con rectángulos.
# No usa imágenes: cada cuadro es una lista de textos y cada letra es un píxel.
#
#   .  transparente
#   o  borde
#   h  brillo
#   n  dominio N        p  dominio PAZ     (lóbulo de arriba)
#   m  dominio MID      w  dominio PIWI    (lóbulo de abajo)
#   g  surco central, donde se acomoda el miRNA cargado
#
# Hay dos cuadros: NORMAL y ESTRECHO (más angosto y alto, con el surco más cerrado).
# main.gd los alterna cada PERIODO_ANIM segundos para dar sensación de movimiento.
# Para cambiar el dibujo, basta con editar las letras (todas las filas de un
# cuadro deben tener el mismo largo).

const NORMAL := [
	"....oooooooo....",
	"..oonnnnppppoo..",
	".onnhnnnpphpppo.",
	".onnnnnnppppppo.",
	"onnnnnnnpppppppo",
	"onnnnnngggpppppo",
	"onggggggggggggpo",
	"omgggggggggggwwo",
	"ommmmmmgggwwwwwo",
	"ommmmmmmwwwwwwwo",
	".ommmmmmwwwwwwo.",
	".ommhmmmwwhwwwo.",
	"..oommmmwwwwoo..",
	"....oooooooo....",
]

const ESTRECHO := [
	".....oooooo.....",
	"...oonnnpppoo...",
	"..onnhnnpphppo..",
	"..onnnnnpppppo..",
	"..onnnnnpppppo..",
	".onnnnnnppppppo.",
	".onnnnnggpppppo.",
	".omggggggggggwo.",
	".ommmmmggwwwwwo.",
	".ommmmmmwwwwwwo.",
	"..ommmmmwwwwwo..",
	"..ommmmmwwwwwo..",
	"..ommhmmwwhwwo..",
	"...oommmwwwoo...",
	".....oooooo.....",
]

const PALETA := {
	"o": Color("0b1a3a"),
	"h": Color("e8f1ff"),
	"n": Color("4d96ff"),
	"p": Color("7fb8ff"),
	"m": Color("3a7bd5"),
	"w": Color("2a5bb0"),
}

# Dibuja un cuadro centrado en 'centro'.
#   lienzo       : el nodo que dibuja (se llama desde su _draw)
#   px           : tamaño en pantalla de cada píxel
#   color_surco  : color del surco (oscuro vacío, o el color del miRNA cargado)
#   tinte, mezcla: tiñe todo el sprite hacia 'tinte' (mezcla 0 = nada, 1 = todo)
static func dibujar(lienzo: CanvasItem, centro: Vector2, cuadro: Array, px: float, color_surco: Color, tinte: Color, mezcla: float) -> void:
	var alto: int = cuadro.size()
	var ancho: int = cuadro[0].length()
	var esquina: Vector2 = centro - Vector2(ancho, alto) * px / 2.0
	esquina = esquina.round()   # coordenadas enteras: bordes nítidos
	for fila in alto:
		var linea: String = cuadro[fila]
		for col in ancho:
			var letra: String = linea[col]
			if letra == ".":
				continue
			var color: Color
			if letra == "g":
				color = color_surco
			else:
				color = PALETA[letra]
			color = color.lerp(tinte, mezcla)
			var pos: Vector2 = esquina + Vector2(col, fila) * px
			lienzo.draw_rect(Rect2(pos, Vector2(px, px)), color)
