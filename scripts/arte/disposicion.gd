extends RefCounted
# Disposición de la red "por fuerzas" (algoritmo de Fruchterman y Reingold),
# la forma habitual de dibujar una red de interacción:
# - todos los nodos se repelen entre sí (así no se amontonan),
# - cada pareja miRNA -> mRNA es un resorte que acerca a sus dos nodos,
# - una gravedad suave hacia el centro mantiene juntas las partes sueltas de la red.
# Los miRNA que comparten blancos quedan cerca, y cada miRNA queda rodeado de sus mRNA.
#
# Uso:  var pos := Disposicion.calcular(parejas)   # nombre -> Vector2 entre -1 y 1
# La semilla es fija: la misma red se dibuja siempre igual. El resultado se guarda,
# así una red ya calculada (por ejemplo, la red completa) no se vuelve a calcular.

const SEMILLA := 1401
const ITERACIONES := 300
const GRAVEDAD := 0.08        # fuerza hacia el centro (más alta = red más compacta)
const MARGEN := 0.94          # las posiciones finales van de -MARGEN a MARGEN

static var guardadas := {}    # hash de la red -> posiciones ya calculadas


static func calcular(parejas: Dictionary) -> Dictionary:
	var clave := parejas.hash()
	if guardadas.has(clave):
		return guardadas[clave]

	# 1. Nodos (con un número cada uno) y aristas (pares de números)
	var nombres: Array = []
	var indice := {}
	var aristas: Array = []   # [i, j]
	for mi in parejas:
		if not indice.has(mi):
			indice[mi] = nombres.size()
			nombres.append(mi)
		for m in parejas[mi]:
			if not indice.has(m):
				indice[m] = nombres.size()
				nombres.append(m)
			aristas.append([indice[mi], indice[m]])
	var n := nombres.size()
	if n == 0:
		return {}

	# 2. Posiciones iniciales al azar (con semilla fija)
	var azar := RandomNumberGenerator.new()
	azar.seed = SEMILLA
	var p := PackedVector2Array()
	p.resize(n)
	for i in n:
		p[i] = Vector2(azar.randf_range(-1, 1), azar.randf_range(-1, 1))

	# 3. Simulación: en cada paso se suman las fuerzas y cada nodo se mueve un poco.
	#    La "temperatura" limita cuánto se mueve y baja paso a paso hasta que la red se queda quieta.
	var k := sqrt(4.0 / n)    # distancia "ideal" entre nodos (área 2x2 repartida entre n)
	var temperatura := 0.2
	var enfriar := temperatura / ITERACIONES
	var mov := PackedVector2Array()
	mov.resize(n)
	for paso in ITERACIONES:
		for i in n:
			mov[i] = Vector2.ZERO
		# repulsión entre todos los pares
		for i in n:
			for j in range(i + 1, n):
				var d := p[i] - p[j]
				var dist := maxf(d.length(), 0.001)
				var empuje := d / dist * (k * k / dist)
				mov[i] += empuje
				mov[j] -= empuje
		# atracción en cada arista (resorte)
		for a in aristas:
			var i: int = a[0]
			var j: int = a[1]
			var d := p[i] - p[j]
			var dist := maxf(d.length(), 0.001)
			var tiron := d / dist * (dist * dist / k)
			mov[i] -= tiron
			mov[j] += tiron
		# gravedad hacia el centro y movimiento limitado por la temperatura
		for i in n:
			mov[i] -= p[i] * GRAVEDAD * n * k
			var largo := mov[i].length()
			if largo > 0:
				p[i] += mov[i] / largo * minf(largo, temperatura)
		temperatura -= enfriar

	# 4. Escalar para que la red llene el área de -MARGEN a MARGEN en cada eje
	var minimo := p[0]
	var maximo := p[0]
	for i in n:
		minimo = minimo.min(p[i])
		maximo = maximo.max(p[i])
	var centro := (minimo + maximo) / 2.0
	var mitad := ((maximo - minimo) / 2.0).max(Vector2(0.001, 0.001))
	var pos := {}
	for i in n:
		pos[nombres[i]] = (p[i] - centro) / mitad * MARGEN
	guardadas[clave] = pos
	return pos
