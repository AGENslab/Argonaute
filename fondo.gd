extends RefCounted
# Fondo pixel art: una célula vegetal vista por dentro (solo decoración).
# Se pinta UNA vez en una imagen pequeña (1 píxel de la imagen = PX x PX en pantalla)
# y main.gd la dibuja ampliada sin suavizado: se ve pixelada y no cuesta nada por frame.
#
# De afuera hacia adentro:
#   pared celular (verde) -> membrana plasmática (la dibuja main.gd encima)
#   -> citoplasma con ribosomas, retículo, cloroplastos, mitocondrias y la vacuola central.
# Los colores son apagados para que el jugador y las secuencias resalten.

const PX := 6                 # tamaño en pantalla de cada píxel del fondo
const ANCHO_PARED := 54       # grosor de la pared celular (en píxeles del mapa)
const N_CLOROPLASTOS := 14
const N_MITOCONDRIAS := 8
const N_RETICULO := 8         # hebras de retículo endoplasmático
const N_RIBOSOMAS := 700
const OPACIDAD := 0.4         # organelos semitransparentes (0 = invisibles, 1 = sólidos)

const C_AFUERA := Color("071a1f")
const C_PARED := Color("2c5a2a")
const C_PARED_FIBRA := Color("3b7536")
const C_CITO := Color("0b1020")
const C_CITO_RUIDO := Color("0e1529")
const C_RIBOSOMA := Color("2a3756")
const C_RETICULO := Color("1a2742")
const C_VACUOLA := Color("0f2236")
const C_VACUOLA_BORDE := Color("1d3d5c")
const C_VACUOLA_BRILLO := Color("2a5580")
const C_CLORO := Color("1d4a2a")
const C_CLORO_BORDE := Color("2a6338")
const C_TILACOIDE := Color("3a8a4c")
const C_MITO := Color("40261d")
const C_MITO_BORDE := Color("5e3a2a")
const C_CRESTA := Color("7a4c35")


# Crea la textura del fondo. Con la misma 'semilla' siempre sale la misma célula.
static func crear_textura(mapa: Vector2, pared: int, semilla: int) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var w := int(mapa.x / PX)
	var h := int(mapa.y / PX)
	var borde := int(ceil(float(pared) / PX))     # celdas desde el borde hasta el citoplasma
	var grosor_pared := int(ANCHO_PARED / PX)
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)

	# 1) exterior, pared celular y citoplasma
	img.fill(C_AFUERA)
	for y in h:
		for x in w:
			var dist_borde := mini(mini(x, w - 1 - x), mini(y, h - 1 - y))
			if dist_borde < grosor_pared:
				# fibras de celulosa: rayas diagonales y algo de ruido
				var c := C_PARED
				if (x + y) % 7 == 0 or rng.randf() < 0.08:
					c = C_PARED_FIBRA
				img.set_pixel(x, y, c)
			elif dist_borde >= borde:
				var c2 := C_CITO
				if rng.randf() < 0.05:
					c2 = C_CITO_RUIDO
				img.set_pixel(x, y, c2)

	# 2) vacuola central: óvalo grande, fuera del centro (ahí parte el jugador)
	var vc := Vector2i(int(w * 0.68), int(h * 0.60))
	var va := int(w * 0.17)
	var vb := int(h * 0.20)
	_ovalo(img, vc, va, vb, C_VACUOLA, C_VACUOLA_BORDE)
	for k in 24:   # brillo curvo arriba a la izquierda
		var ang := deg_to_rad(195.0 + k * 3.0)
		_pintar(img, vc.x + int(cos(ang) * va * 0.82), vc.y + int(sin(ang) * vb * 0.82), C_VACUOLA_BRILLO)
	var ocupados: Array = []
	ocupados.append(Rect2i(vc.x - va - 3, vc.y - vb - 3, va * 2 + 7, vb * 2 + 7))

	# 3) retículo endoplasmático rugoso: hebras que serpentean, con ribosomas pegados
	var direcciones := [Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1),
		Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1)]
	for n in N_RETICULO:
		var p := Vector2i(rng.randi_range(borde + 5, w - borde - 6), rng.randi_range(borde + 5, h - borde - 6))
		var d := rng.randi_range(0, 7)
		for paso in 70:
			if rng.randf() < 0.25:
				d = (d + rng.randi_range(-1, 1) + 8) % 8   # gira un poco
			p += direcciones[d]
			if not _en_citoplasma(p, w, h, borde) or _en_ovalo(p, vc, va, vb):
				break
			_pintar(img, p.x, p.y, C_RETICULO)
			if rng.randf() < 0.3:
				var q: Vector2i = p + direcciones[(d + 2) % 8]
				if _en_citoplasma(q, w, h, borde) and not _en_ovalo(q, vc, va, vb):
					_pintar(img, q.x, q.y, C_RIBOSOMA)

	# 4) ribosomas libres: puntitos sueltos
	for n in N_RIBOSOMAS:
		var r := Vector2i(rng.randi_range(borde, w - borde - 1), rng.randi_range(borde, h - borde - 1))
		if not _en_ovalo(r, vc, va, vb):
			_pintar(img, r.x, r.y, C_RIBOSOMA)

	# 5) cloroplastos: óvalos verdes con pilas de tilacoides (horizontales o verticales)
	for n in N_CLOROPLASTOS:
		var vertical := rng.randf() < 0.4
		var a := 7
		var b := 4
		if vertical:
			a = 4
			b = 7
		var c := _lugar_libre(rng, w, h, borde, a, b, ocupados)
		if c.x < 0:
			continue
		_ovalo(img, c, a, b, C_CLORO, C_CLORO_BORDE)
		for linea in [-2, 0, 2]:
			for i in range(-4, 5):
				if (i + 5) % 3 == 0:
					continue   # hueco entre grana
				if vertical:
					_pintar(img, c.x + linea, c.y + i, C_TILACOIDE)
				else:
					_pintar(img, c.x + i, c.y + linea, C_TILACOIDE)

	# 6) mitocondrias: óvalos café con crestas en zigzag
	for n in N_MITOCONDRIAS:
		var c := _lugar_libre(rng, w, h, borde, 6, 3, ocupados)
		if c.x < 0:
			continue
		_ovalo(img, c, 6, 3, C_MITO, C_MITO_BORDE)
		for i in range(-4, 5):
			var dy := 1
			if i % 2 == 0:
				dy = -1
			_pintar(img, c.x + i, c.y + dy, C_CRESTA)

	return ImageTexture.create_from_image(img)


# Pinta un óvalo relleno con borde de 1 píxel
static func _ovalo(img: Image, c: Vector2i, a: int, b: int, relleno: Color, borde: Color) -> void:
	for y in range(c.y - b, c.y + b + 1):
		for x in range(c.x - a, c.x + a + 1):
			var p := Vector2i(x, y)
			if _en_ovalo(p, c, a, b):
				if _en_ovalo(p, c, a - 1, b - 1):
					_pintar(img, x, y, relleno)
				else:
					_pintar(img, x, y, borde)

# Pinta un píxel de organelo mezclado con el color del citoplasma,
# para que se vea translúcido y no parezca algo con lo que se interactúa.
static func _pintar(img: Image, x: int, y: int, color: Color) -> void:
	img.set_pixel(x, y, C_CITO.lerp(color, OPACIDAD))

static func _en_ovalo(p: Vector2i, c: Vector2i, a: int, b: int) -> bool:
	var dx := float(p.x - c.x) / a
	var dy := float(p.y - c.y) / b
	return dx * dx + dy * dy <= 1.0

static func _en_citoplasma(p: Vector2i, w: int, h: int, borde: int) -> bool:
	return p.x >= borde and p.y >= borde and p.x < w - borde and p.y < h - borde

# Busca un centro donde quepa un óvalo de semiejes a x b sin chocar con lo ya puesto.
# Devuelve (-1, -1) si no encuentra lugar.
static func _lugar_libre(rng: RandomNumberGenerator, w: int, h: int, borde: int, a: int, b: int, ocupados: Array) -> Vector2i:
	for intento in 200:
		var c := Vector2i(rng.randi_range(borde + a + 2, w - borde - a - 3), rng.randi_range(borde + b + 2, h - borde - b - 3))
		var caja := Rect2i(c.x - a - 2, c.y - b - 2, a * 2 + 5, b * 2 + 5)
		var libre := true
		for o in ocupados:
			if caja.intersects(o):
				libre = false
				break
		if libre:
			ocupados.append(caja)
			return c
	return Vector2i(-1, -1)
