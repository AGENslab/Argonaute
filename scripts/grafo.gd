extends Control
# Panel izquierdo: red miRNA–mRNA de la tabla.
# Disposición en "estrellas": miRNA en un círculo, cada mRNA junto a sus miRNA
# (si comparte varios, queda en el promedio de ellos).
# Resalta: miRNA cargado + sus blancos, entidad que se está tocando, parejas ya hechas.

var main            # referencia al nodo principal (lo asigna main.gd)
var pos := {}       # nombre -> Vector2 (coordenadas aprox. -1..1)
var t := 0.0

func construir(parejas: Dictionary) -> void:
	var mirnas := parejas.keys()
	var n := mirnas.size()
	for i in n:
		pos[mirnas[i]] = Vector2.from_angle(TAU * i / n) * 0.62
	var duenos := {}
	for mi in parejas:
		for m in parejas[mi]:
			if not duenos.has(m): duenos[m] = []
			duenos[m].append(mi)
	var k := {}
	for m in duenos:
		var p := Vector2.ZERO
		for mi in duenos[m]: p += pos[mi]
		p /= duenos[m].size()
		var mi0: String = duenos[m][0]
		var tot: int = parejas[mi0].size()
		k[mi0] = int(k.get(mi0, 0)) + 1
		var afuera := p.normalized() if p != Vector2.ZERO else Vector2.RIGHT
		if duenos[m].size() == 1:
			var ang: float = afuera.angle() + (k[mi0] - (tot + 1) / 2.0) * 0.22
			p += Vector2.from_angle(ang) * (0.14 + 0.07 * (k[mi0] % 3))
		else:
			p *= 0.55   # compartidos: hacia el centro
		pos[m] = p

func _process(d: float) -> void:
	t += d
	queue_redraw()

func _txt(f: Font, p: Vector2, s: String, tam: int, c: Color, borde := 5) -> void:
	draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, borde, Color(0, 0, 0, 0.9))
	draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, c)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("070a14"))
	draw_line(Vector2(size.x - 2, 0), Vector2(size.x - 2, size.y), Color(0.4, 0.6, 1, 0.6), 4)
	if main == null: return
	var f := ThemeDB.fallback_font
	var area := Rect2(30, 80, size.x - 60, size.y - 170)   # deja espacio a título y leyenda
	var c0 := area.get_center()
	var esc := area.size / 2.0 / 1.0
	var P := func(n): return c0 + pos[n] * esc
	var car: String = main.cargando
	var toc: String = main.tocando
	var destacados := {}
	var pulso := 0.5 + 0.5 * sin(t * 5)

	# aristas
	for mi in main.PAREJAS:
		for m in main.PAREJAS[mi]:
			var c := Color(0.6, 0.7, 1, 0.12)
			var w := 1.0
			if main.hechas.has(mi + "|" + m):
				c = main.C_OK; w = 3.0
			if mi == car:
				c = Color(main.C_MIRNA, 0.6 + 0.4 * pulso); w = 3.5; destacados[m] = true
			if (mi == toc or m == toc) and mi != car:
				c = Color(1, 1, 1, 0.8); w = 3.0; destacados[mi] = true; destacados[m] = true
			draw_line(P.call(mi), P.call(m), c, w, true)

	# nodos
	for n in pos:
		var es_mi: bool = main.PAREJAS.has(n)
		var c: Color = main.C_MIRNA if es_mi else main.C_MRNA
		var r := 8.0 if es_mi else 4.5
		var apagado: bool = car != "" and not destacados.has(n) and n != car and n != toc
		if apagado: c = c.darkened(0.65)
		if destacados.has(n): r *= 1.4
		draw_circle(P.call(n), r + 4, Color(c, 0.2))
		draw_circle(P.call(n), r, c)
		if main.medallas.has(n):   # medalla: anillo dorado doble
			draw_arc(P.call(n), r + 5, 0, TAU, 24, main.C_OK, 3, true)
			draw_arc(P.call(n), r + 9, 0, TAU, 24, Color(main.C_OK, 0.5), 2, true)

	# etiquetas de miRNA (siempre, discretas)
	for mi in main.PAREJAS:
		if mi != car and mi != toc:
			var p: Vector2 = P.call(mi)
			var dirx := 1 if p.x >= c0.x else -1
			var s: String = main.corto(mi)
			var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			_txt(f, p + Vector2(12 if dirx > 0 else -w - 12, 4), s, 12, Color(1, 1, 1, 0.35 if car != "" else 0.7), 3)

	# vecinos destacados
	for n in destacados:
		if n != car and n != toc:
			_txt(f, P.call(n) + Vector2(9, -6), main.corto(n), 14, Color.WHITE, 4)

	# foco: cargado y tocando, con anillo pulsante
	for n in [car, toc]:
		if n != "" and pos.has(n):
			var p: Vector2 = P.call(n)
			var col: Color = main.C_MIRNA if n == car else Color.WHITE
			draw_arc(p, 16 + pulso * 6, 0, TAU, 32, col, 3, true)
			draw_arc(p, 26 + pulso * 10, 0, TAU, 32, Color(col, 0.3 * (1 - pulso)), 2, true)
			_txt(f, p + Vector2(20, -14), main.corto(n), 22, col, 7)

	# título
	_txt(f, Vector2(28, 46), "RED  miRNA ⇄ mRNA", 34, Color.WHITE, 9)
	var prog: float = float(main.hechas.size()) / max(main.total_parejas, 1)
	draw_rect(Rect2(30, 60, size.x - 60, 8), Color(1, 1, 1, 0.1))
	draw_rect(Rect2(30, 60, (size.x - 60) * prog, 8), main.C_OK)

	# leyenda
	var y := size.y - 40
	var items := [[main.C_MIRNA, "miRNA"], [main.C_MRNA, "mRNA"], [main.C_OK, "pareja / medalla"], [Color.WHITE, "tocando"]]
	var x := 30.0
	for it in items:
		draw_circle(Vector2(x + 8, y - 6), 8, it[0])
		_txt(f, Vector2(x + 22, y), it[1], 18, Color.WHITE, 4)
		x += 40 + f.get_string_size(it[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
