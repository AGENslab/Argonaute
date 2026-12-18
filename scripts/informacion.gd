extends Node2D
# Pantalla "Información": ficha formal de cada elemento del juego.
# Para cada uno: qué representa en el juego, una explicación biológica y las
# referencias (artículos con DOI; un clic en una referencia abre su DOI).
# Títulos en la fuente pixel; los párrafos en una fuente legible, con tildes.
# Los textos están en español e inglés (según Ajustes.idioma).
# Controles: flechas arriba/abajo o el mouse para elegir; Esc o VOLVER regresan al menú.

const Config := preload("res://scripts/config.gd")
const FuentePixel := preload("res://scripts/arte/fuente_pixel.gd")
const Argonauta := preload("res://scripts/arte/argonauta.gd")
const Ribonucleasa := preload("res://scripts/arte/ribonucleasa.gd")

# --- Referencias (verificadas por DOI) ---
const REF_BAUMBERGER := ["Baumberger N, Baulcombe DC (2005). Arabidopsis ARGONAUTE1 is an RNA Slicer that selectively recruits microRNAs and short interfering RNAs. PNAS 102(33):11928–11933.", "10.1073/pnas.0505461102"]
const REF_BARTEL_2004 := ["Bartel DP (2004). MicroRNAs: genomics, biogenesis, mechanism, and function. Cell 116(2):281–297.", "10.1016/S0092-8674(04)00045-5"]
const REF_JONES_RHOADES := ["Jones-Rhoades MW, Bartel DP, Bartel B (2006). MicroRNAs and their regulatory roles in plants. Annual Review of Plant Biology 57:19–53.", "10.1146/annurev.arplant.57.032905.105218"]
const REF_LLAVE := ["Llave C, Xie Z, Kasschau KD, Carrington JC (2002). Cleavage of Scarecrow-like mRNA targets directed by a class of Arabidopsis miRNA. Science 297(5589):2053–2056.", "10.1126/science.1076311"]
const REF_RHOADES := ["Rhoades MW, Reinhart BJ, Lim LP, Burge CB, Bartel B, Bartel DP (2002). Prediction of plant microRNA targets. Cell 110(4):513–520.", "10.1016/S0092-8674(02)00863-2"]
const REF_SOURET := ["Souret FF, Kastenmayer JP, Green PJ (2004). AtXRN4 degrades mRNA in Arabidopsis and its substrates include selected miRNA targets. Molecular Cell 15(2):173–183.", "10.1016/j.molcel.2004.06.006"]
const REF_FRANCO_ZORRILLA := ["Franco-Zorrilla JM, Valli A, Todesco M, et al. (2007). Target mimicry provides a new mechanism for regulation of microRNA activity. Nature Genetics 39(8):1033–1037.", "10.1038/ng2079"]
const REF_RAMACHANDRAN := ["Ramachandran V, Chen X (2008). Degradation of microRNAs by a family of exoribonucleases in Arabidopsis. Science 321(5895):1490–1492.", "10.1126/science.1163728"]
const REF_BARTEL_2009 := ["Bartel DP (2009). MicroRNAs: target recognition and regulatory functions. Cell 136(2):215–233.", "10.1016/j.cell.2009.01.002"]
const REF_GRABHERR := ["Grabherr MG, Haas BJ, Yassour M, et al. (2011). Full-length transcriptome assembly from RNA-Seq data without a reference genome. Nature Biotechnology 29(7):644–652.", "10.1038/nbt.1883"]
const REF_BENJAMINI := ["Benjamini Y, Hochberg Y (1995). Controlling the false discovery rate: a practical and powerful approach to multiple testing. Journal of the Royal Statistical Society B 57(1):289–300.", "10.1111/j.2517-6161.1995.tb02031.x"]

# --- Fichas ---
# Cada texto es [español, inglés]; Ajustes.elegir() toma el del idioma actual.
# dibujo: qué ilustración se muestra (ver _dibujar_ilustracion)
const ENTRADAS := [
	{"nombre": ["ARGONAUTA", "ARGONAUTE"], "dibujo": "argonauta",
	 "subtitulo": ["Proteína ARGONAUTE (AGO1 en Arabidopsis)", "ARGONAUTE protein (AGO1 in Arabidopsis)"],
	 "juego": ["Eres tú. Cargas un miRNA en el surco central y, guiada por él, cortas sus mRNA blanco. Tras cada corte el miRNA sigue cargado. El sprite está dividido en cuatro zonas de color, por los dominios de una proteína AGO: N, PAZ, MID y PIWI.",
		"That's you. You load a miRNA into the central groove and, guided by it, you cut its target mRNAs. After each cut the miRNA stays loaded. The sprite is split into four colour zones, after the domains of an AGO protein: N, PAZ, MID and PIWI."],
	 "biologia": ["Las proteínas ARGONAUTE (AGO) unen RNA pequeños, como los miRNA, a través de su dominio PAZ, y los usan como guía para reconocer un RNA blanco por complementariedad de bases. En Arabidopsis, AGO1 se asocia selectivamente con miRNA y tiene actividad «Slicer»: corta in vitro un RNA blanco de miR165, y esa actividad depende de residuos del dominio PIWI que forman su centro catalítico.",
		"ARGONAUTE (AGO) proteins bind small RNAs, such as miRNAs, through their PAZ domain and use them as guides to recognise a target RNA by base complementarity. In Arabidopsis, AGO1 selectively associates with miRNAs and has 'Slicer' activity: it cleaves a miR165 target RNA in vitro, and this activity depends on residues of the PIWI domain that form its catalytic centre."],
	 "refs": [REF_BAUMBERGER]},
	{"nombre": ["MICRORNA", "MICRORNA"], "dibujo": "mirna",
	 "subtitulo": ["miRNA: RNA pequeño regulador", "miRNA: small regulatory RNA"],
	 "juego": ["Las secuencias naranjas cortas. Tócalas para cargarlas en la Argonauta. Cada miRNA tiene su propio conjunto de mRNA blanco en la red de Añañuca.",
		"The short orange sequences. Touch them to load them into the Argonaute. Each miRNA has its own set of target mRNAs in the Añañuca network."],
	 "biologia": ["Los microRNA son RNA endógenos de unos 22 nucleótidos que regulan la expresión génica: al aparearse con el mRNA de un gen blanco, dirigen su corte o reprimen su traducción. En plantas, la mayoría de los miRNA tiene una complementariedad casi perfecta con sus blancos y su principal modo de acción es el corte del mRNA. Participan en procesos como el desarrollo y la respuesta al estrés.",
		"MicroRNAs are endogenous RNAs of about 22 nucleotides that regulate gene expression: by pairing with the mRNA of a target gene, they direct its cleavage or repress its translation. In plants, most miRNAs have near-perfect complementarity to their targets, and their main mode of action is mRNA cleavage. They take part in processes such as development and the stress response."],
	 "refs": [REF_BARTEL_2004, REF_JONES_RHOADES]},
	{"nombre": ["MRNA BLANCO", "MRNA TARGET"], "dibujo": "mrna",
	 "subtitulo": ["RNA mensajero regulado por un miRNA", "Messenger RNA regulated by a miRNA"],
	 "juego": ["Las secuencias azules largas. Con un miRNA cargado, toca uno de sus blancos para cortarlo. Según la dificultad, los blancos brillan con un anillo dorado.",
		"The long blue sequences. With a miRNA loaded, touch one of its targets to cut it. Depending on the difficulty, targets glow with a golden ring."],
	 "biologia": ["El RNA mensajero (mRNA) lleva la información de un gen para sintetizar una proteína. Es blanco de un miRNA cuando contiene un sitio complementario a él. En Arabidopsis se mostró que miR171 es complementario a una región interna de tres mRNA de la familia SCARECROW-LIKE y dirige su corte dentro de esa región. En plantas, esa complementariedad casi perfecta permite predecir los blancos de un miRNA a partir de su secuencia.",
		"Messenger RNA (mRNA) carries a gene's information for making a protein. It is a target of a miRNA when it contains a site complementary to it. In Arabidopsis, miR171 was shown to be complementary to an internal region of three SCARECROW-LIKE mRNAs and to direct their cleavage within that region. In plants, this near-perfect complementarity makes it possible to predict a miRNA's targets from its sequence."],
	 "refs": [REF_LLAVE, REF_RHOADES]},
	{"nombre": ["CORTE", "CLEAVAGE"], "dibujo": "corte",
	 "subtitulo": ["Qué le pasa al mRNA cortado", "What happens to the cleaved mRNA"],
	 "juego": ["Al acertar una pareja, el mRNA se parte en dos y desaparece del mapa. El miRNA queda cargado para buscar otro blanco.",
		"When you make a correct pair, the mRNA splits in two and disappears from the map. The miRNA stays loaded to look for another target."],
	 "biologia": ["El corte guiado por un miRNA ocurre dentro de la región complementaria y deja dos fragmentos del mRNA, que la célula degrada. En Arabidopsis, la exorribonucleasa XRN4 degrada mRNA, y los fragmentos 3' que resultan del corte de varios blancos de miRNA, entre ellos los mRNA SCARECROW-LIKE, se acumulan en plantas mutantes xrn4.",
		"miRNA-guided cleavage occurs within the complementary region and leaves two mRNA fragments, which the cell degrades. In Arabidopsis, the exoribonuclease XRN4 degrades mRNAs, and the 3' fragments produced by cleavage of several miRNA targets, including SCARECROW-LIKE mRNAs, accumulate in xrn4 mutant plants."],
	 "refs": [REF_LLAVE, REF_SOURET]},
	{"nombre": ["IMITADORES", "MIMICS"], "dibujo": "mimo",
	 "subtitulo": ["Imitadores de blanco (target mimicry)", "Target mimics (target mimicry)"],
	 "juego": ["Parecen mRNA azules, pero en vez de nombre muestran «???» y cada tanto parpadean en violeta. Si los tocas con un miRNA cargado, te lo quitan.",
		"They look like blue mRNAs, but show '???' instead of a name and flash violet now and then. If you touch them with a miRNA loaded, they take it from you."],
	 "biologia": ["Un imitador de blanco es un RNA con un sitio complementario a un miRNA, interrumpido por un bucle desapareado justo donde ocurriría el corte. Por eso no se corta: secuestra al miRNA y reduce su acción sobre los blancos reales. Se describió primero en IPS1, un gen no codificante de Arabidopsis que secuestra a miR-399; su sobreexpresión aumenta el mRNA de PHO2, blanco de miR-399.",
		"A target mimic is an RNA with a site complementary to a miRNA, interrupted by a mismatched loop exactly where cleavage would occur. It is therefore not cleaved: it sequesters the miRNA and reduces its action on the real targets. It was first described for IPS1, a non-coding gene of Arabidopsis that sequesters miR-399; its overexpression increases the mRNA of PHO2, a miR-399 target."],
	 "refs": [REF_FRANCO_ZORRILLA]},
	{"nombre": ["RIBONUCLEASAS", "RIBONUCLEASES"], "dibujo": "rnasa",
	 "subtitulo": ["Enzimas que degradan RNA", "Enzymes that degrade RNA"],
	 "juego": ["El enemigo rojo. Si llevas un miRNA y estás cerca, te persigue; si te alcanza, degrada el miRNA. Es más lento que tú.",
		"The red enemy. If you carry a miRNA and are close, it chases you; if it catches you, it degrades the miRNA. It is slower than you."],
	 "biologia": ["Las ribonucleasas son enzimas que degradan RNA. En Arabidopsis, las exorribonucleasas de la familia SMALL RNA DEGRADING NUCLEASE (SDN) degradan miRNA maduros: SDN1 actúa sobre miRNA de hebra simple in vitro, y al reducir a la vez la expresión de tres genes SDN aumentan los niveles de miRNA y aparecen defectos en el desarrollo. El recambio de los miRNA es parte de su regulación.",
		"Ribonucleases are enzymes that degrade RNA. In Arabidopsis, exoribonucleases of the SMALL RNA DEGRADING NUCLEASE (SDN) family degrade mature miRNAs: SDN1 acts on single-stranded miRNAs in vitro, and knocking down three SDN genes at once raises miRNA levels and causes developmental defects. miRNA turnover is part of their regulation."],
	 "refs": [REF_RAMACHANDRAN]},
	{"nombre": ["CO-REGULACION", "CO-REGULATION"], "dibujo": "corregulacion",
	 "subtitulo": ["Varios miRNA sobre un mismo blanco", "Several miRNAs on the same target"],
	 "juego": ["Cortar un mRNA que regulan varios miRNA da un punto extra. En la red de Añañuca, 45 de los 192 mRNA tienen más de un miRNA regulador.",
		"Cutting an mRNA regulated by several miRNAs gives an extra point. In the Añañuca network, 45 of the 192 mRNAs have more than one regulating miRNA."],
	 "biologia": ["La regulación por miRNA es combinatoria: un miRNA puede tener muchos blancos, y un mismo mRNA puede tener sitios para varios miRNA distintos, cuyos efectos se suman. Por eso estas interacciones forman redes de regulación y no pares aislados.",
		"miRNA regulation is combinatorial: one miRNA can have many targets, and the same mRNA can carry sites for several different miRNAs, whose effects add up. That is why these interactions form regulatory networks rather than isolated pairs."],
	 "refs": [REF_BARTEL_2009]},
	{"nombre": ["RED DE AÑAÑUCA", "AÑAÑUCA NETWORK"], "dibujo": "red",
	 "subtitulo": ["Red de regulación in silico con datos propios", "In silico regulatory network from our own data"],
	 "juego": ["El panel izquierdo de la partida y la pantalla RED DESCUBIERTA. Haz clic en un nodo para ver su ficha con log2FC y padj.",
		"The left panel during a game and the DISCOVERED NETWORK screen. Click a node to see its card with log2FC and padj."],
	 "biologia": ["La red reúne 250 parejas candidatas miRNA → mRNA de Añañuca (31 miRNA y 192 mRNA), generadas in silico con datos propios de expresión. Las parejas se eligieron por expresión inversa: si un miRNA reprime a su blanco, cuando el miRNA aumenta su mRNA debería disminuir, y al revés. Los mRNA son transcritos ensamblados de novo con Trinity. En cada ficha, log2FC es el logaritmo en base 2 del cambio de expresión entre condiciones, y padj es el p-valor ajustado por comparaciones múltiples, habitualmente para controlar la tasa de falsos descubrimientos. Son interacciones candidatas, no validadas experimentalmente.",
		"The network gathers 250 candidate miRNA → mRNA pairs from Añañuca (31 miRNAs and 192 mRNAs), generated in silico from our own expression data. Pairs were chosen by inverse expression: if a miRNA represses its target, when the miRNA goes up its mRNA should go down, and vice versa. The mRNAs are transcripts assembled de novo with Trinity. On each card, log2FC is the base-2 logarithm of the expression change between conditions, and padj is the p-value adjusted for multiple comparisons, usually to control the false discovery rate. These are candidate interactions, not experimentally validated."],
	 "refs": [REF_GRABHERR, REF_BENJAMINI]},
]

const PANEL := Rect2(450, 100, 1110, 750)
const ITEM_ALTO := 58.0
const ITEM_SEP := 12.0
const TAM_TEXTO := 19
const TAM_REF := 16

var seleccion := 0
var reloj := 0.0
var ultimo_mouse := Vector2.ZERO
var refs_en_pantalla: Array = []   # [Rect2, doi] de las referencias dibujadas (para el clic)


func _process(delta: float) -> void:
	reloj += delta
	queue_redraw()
	if Input.is_action_just_pressed("ui_cancel"):
		_volver()
		return
	if Input.is_action_just_pressed("ui_down"):
		seleccion = (seleccion + 1) % ENTRADAS.size()
		Sonido.tocar("mover")
	if Input.is_action_just_pressed("ui_up"):
		seleccion = (seleccion - 1 + ENTRADAS.size()) % ENTRADAS.size()
		Sonido.tocar("mover")
	var mouse := get_local_mouse_position()
	if mouse != ultimo_mouse:
		ultimo_mouse = mouse
		for i in ENTRADAS.size():
			if _rect_item(i).has_point(mouse) and seleccion != i:
				seleccion = i
				Sonido.tocar("mover")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse := get_local_mouse_position()
		if _rect_volver().has_point(mouse):
			_volver()
			return
		for r in refs_en_pantalla:
			if r[0].has_point(mouse):
				OS.shell_open("https://doi.org/" + r[1])
				return


func _volver() -> void:
	Sonido.tocar("aceptar")
	get_tree().change_scene_to_file("res://scenes/inicio.tscn")


func _rect_item(i: int) -> Rect2:
	return Rect2(Vector2(40, 110 + i * (ITEM_ALTO + ITEM_SEP)), Vector2(370, ITEM_ALTO))


func _rect_volver() -> Rect2:
	return Rect2(Vector2(1390, 26), Vector2(170, 44))


# ---------- dibujo ----------
func _draw() -> void:
	var vp := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vp), Config.C_PANEL)
	FuentePixel.dibujar_texto(self, Vector2(260, 52), Ajustes.t("menu_info"), 6.0, Config.C_MIRNA, Config.C_MRNA, reloj * 4.0, 3.0, false)

	var mouse := get_local_mouse_position()
	var rv := _rect_volver()
	var borde_v := Config.C_TEXTO_SUAVE
	if rv.has_point(mouse):
		borde_v = Config.C_OK
	_recuadro(rv, borde_v, Config.C_SURCO)
	FuentePixel.dibujar_texto(self, rv.get_center(), Ajustes.t("boton_volver"), 3.0, Color.WHITE, Color.WHITE, 0.0, 0.0, false)

	# lista de elementos
	for i in ENTRADAS.size():
		var r := _rect_item(i)
		var borde := Color("3a4a70")
		var color_txt := Config.C_TEXTO
		if i == seleccion:
			borde = Config.C_OK
			color_txt = Color.WHITE
		_recuadro(r, borde, Config.C_SURCO)
		FuentePixel.escribir(self, r.position + Vector2(20, r.size.y / 2.0 - 7), Ajustes.elegir(ENTRADAS[i].nombre), 3.0, color_txt)

	# ficha del elemento elegido
	var e: Dictionary = ENTRADAS[seleccion]
	_recuadro(PANEL, Config.C_OK, Config.C_SURCO)
	var ilus := Rect2(PANEL.position + Vector2(24, 24), Vector2(240, 170))
	draw_rect(ilus, Color(0, 0, 0, 0.35))
	_dibujar_ilustracion(e.dibujo, ilus.get_center())

	var x := ilus.end.x + 30
	var ancho_titulo := PANEL.end.x - x - 30
	FuentePixel.escribir(self, Vector2(x, ilus.position.y + 30), Ajustes.elegir(e.nombre), 6.0, Color.WHITE)
	_parrafo(Ajustes.elegir(e.subtitulo), Vector2(x, ilus.position.y + 80), ancho_titulo, 22, Config.C_TEXTO)

	var izq := PANEL.position.x + 30
	var ancho := PANEL.size.x - 60
	var y := ilus.end.y + 26
	FuentePixel.escribir(self, Vector2(izq, y), Ajustes.t("info_juego"), 3.0, Config.C_OK)
	y += 24
	y += _parrafo(Ajustes.elegir(e.juego), Vector2(izq, y), ancho, TAM_TEXTO, Color.WHITE) + 22
	FuentePixel.escribir(self, Vector2(izq, y), Ajustes.t("info_bio"), 3.0, Config.C_OK)
	y += 24
	y += _parrafo(Ajustes.elegir(e.biologia), Vector2(izq, y), ancho, TAM_TEXTO, Color.WHITE) + 22
	FuentePixel.escribir(self, Vector2(izq, y), Ajustes.t("info_refs"), 3.0, Config.C_OK)
	y += 24
	refs_en_pantalla = []
	for ref in e.refs:
		var texto: String = ref[0] + " doi:" + ref[1]
		var alto := ThemeDB.fallback_font.get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, ancho, TAM_REF).y
		var caja := Rect2(Vector2(izq, y), Vector2(ancho, alto))
		var color := Config.C_TEXTO
		if caja.has_point(mouse):
			color = Config.C_MRNA   # se puede hacer clic: abre el DOI
		_parrafo(texto, Vector2(izq, y), ancho, TAM_REF, color)
		refs_en_pantalla.append([caja, ref[1]])
		y += alto + 10

	FuentePixel.dibujar_texto(self, Vector2(vp.x / 2.0, vp.y - 26), Ajustes.t("info_ayuda"), 2.0, Config.C_TEXTO_SUAVE, Config.C_TEXTO_SUAVE, 0.0, 0.0, false)


# Párrafo en fuente legible, con 'pos' arriba a la izquierda. Devuelve su alto.
func _parrafo(texto: String, pos: Vector2, ancho: float, tam: int, color: Color) -> float:
	var f := ThemeDB.fallback_font
	draw_multiline_string(f, pos + Vector2(0, f.get_ascent(tam)), texto, HORIZONTAL_ALIGNMENT_LEFT, ancho, tam, -1, color)
	return f.get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, ancho, tam).y


# Ilustración animada de cada elemento, con el mismo arte del juego
func _dibujar_ilustracion(tipo: String, c: Vector2) -> void:
	if tipo == "argonauta":
		var cuadro: Array = Argonauta.NORMAL
		if int(reloj) % 2 == 1:
			cuadro = Argonauta.ESTRECHO
		Argonauta.dibujar(self, c, cuadro, 8.0, Config.C_MIRNA, Color.WHITE, 0.0)
	elif tipo == "mirna":
		FuentePixel.dibujar_secuencia(self, c, "UGCCU", 6.0, Config.C_MIRNA, reloj * 3.0)
	elif tipo == "mrna":
		FuentePixel.dibujar_secuencia(self, c, "AGGCAUUCGA", 4.0, Config.C_MRNA, reloj * 3.0)
		_elipse(c, Vector2(96 + sin(reloj * 6.0) * 3.0, 34), Config.C_OK, 3.0)
	elif tipo == "corte":
		# ciclo: entero, luego se parte en dos y se desvanece
		var k := fmod(reloj, 1.8) / 1.8
		if k < 0.4:
			FuentePixel.dibujar_secuencia(self, c, "AGGCAUUCGA", 4.0, Config.C_MRNA, reloj * 3.0)
		else:
			var p := (k - 0.4) / 0.6
			var sep := 44.0 + p * 30.0
			FuentePixel.dibujar_secuencia(self, c + Vector2(-sep, p * 20.0), "AGGCA", 4.0, Config.C_MRNA, reloj * 3.0, 1.0 - p)
			FuentePixel.dibujar_secuencia(self, c + Vector2(sep, -p * 14.0), "UUCGA", 4.0, Config.C_MRNA, reloj * 3.0, 1.0 - p)
	elif tipo == "mimo":
		var col := Config.C_MRNA
		if fmod(reloj, 1.5) < 0.3:
			col = Config.C_MIMO
		FuentePixel.dibujar_secuencia(self, c + Vector2(0, 14), "AGGCAUUCGA", 4.0, col, reloj * 3.0)
		FuentePixel.dibujar_texto(self, c + Vector2(0, -36), "???", 4.0, Color.WHITE, Color.WHITE, 0.0, 0.0, false)
	elif tipo == "rnasa":
		var cuadro_r: Array = Ribonucleasa.ABIERTA
		if int(reloj * 4.0) % 2 == 1:
			cuadro_r = Ribonucleasa.CERRADA
		Ribonucleasa.dibujar(self, c, cuadro_r, 9.0, false)
	elif tipo == "corregulacion":
		var m := c + Vector2(30, 0)
		var mirnas := [c + Vector2(-70, -50), c + Vector2(-70, 50)]
		for mi in mirnas:
			draw_line(mi, m, Config.C_OK, 3.0, true)
		draw_line(mirnas[0], c + Vector2(20, -65), Color(0.6, 0.7, 1, 0.4), 1.5, true)
		draw_line(mirnas[1], c + Vector2(20, 65), Color(0.6, 0.7, 1, 0.4), 1.5, true)
		for mi in mirnas:
			draw_circle(mi, 12, Config.C_MIRNA)
		draw_circle(m, 9, Config.C_MRNA)
		draw_arc(m, 16 + sin(reloj * 5.0) * 3.0, 0, TAU, 24, Color.WHITE, 2.0, true)
		draw_circle(c + Vector2(20, -65), 6, Config.C_MRNA)
		draw_circle(c + Vector2(20, 65), 6, Config.C_MRNA)
	elif tipo == "red":
		# una mini red en estrella: 5 miRNA con sus blancos; algunas parejas encendidas
		for i in 5:
			var mi := c + Vector2.from_angle(TAU * i / 5.0 + 0.3) * 50.0
			for j in 3:
				var ang := TAU * i / 5.0 + 0.3 + (j - 1) * 0.5
				var m := c + Vector2.from_angle(ang) * 78.0
				var col_l := Color(0.6, 0.7, 1, 0.35)
				var w := 1.5
				if (i + j) % 3 == 0 and int(reloj * 2.0) % 5 != i:
					col_l = Config.C_OK
					w = 2.5
				draw_line(mi, m, col_l, w, true)
				draw_circle(m, 4.5, Config.C_MRNA)
			draw_circle(mi, 8, Config.C_MIRNA)


func _elipse(c: Vector2, semiejes: Vector2, color: Color, ancho: float) -> void:
	var puntos := PackedVector2Array()
	for i in 33:
		var ang := TAU * i / 32.0
		puntos.append(c + Vector2(cos(ang) * semiejes.x, sin(ang) * semiejes.y))
	draw_polyline(puntos, color, ancho)


# Recuadro pixel art: relleno, borde de 4 px y esquinas recortadas
func _recuadro(r: Rect2, borde: Color, relleno: Color) -> void:
	var p := 4.0
	draw_rect(Rect2(r.position + Vector2(p, p), r.size - Vector2(2 * p, 2 * p)), relleno)
	draw_rect(Rect2(r.position + Vector2(p, 0), Vector2(r.size.x - 2 * p, p)), borde)
	draw_rect(Rect2(r.position + Vector2(p, r.size.y - p), Vector2(r.size.x - 2 * p, p)), borde)
	draw_rect(Rect2(r.position + Vector2(0, p), Vector2(p, r.size.y - 2 * p)), borde)
	draw_rect(Rect2(r.position + Vector2(r.size.x - p, p), Vector2(p, r.size.y - 2 * p)), borde)
