extends RefCounted
# Todos los textos cortos del juego, en español e inglés.
# Cada clave tiene [español, inglés]. Se usan con  Ajustes.t("clave").
# Los que llevan %d o %s se completan con:  Ajustes.t("clave") % valores
# (Los textos largos de la pantalla Información están en informacion.gd.)

const T := {
	# --- menú de inicio ---
	"menu_iniciar": ["INICIAR PARTIDA", "START GAME"],
	"menu_red": ["RED DESCUBIERTA", "DISCOVERED NETWORK"],
	"menu_info": ["INFORMACION", "INFORMATION"],
	"menu_salir": ["SALIR DEL JUEGO", "QUIT GAME"],
	"sub_inicio": ["LA RED DE REGULACION DE AÑAÑUCA", "THE AÑAÑUCA REGULATORY NETWORK"],
	"ayuda_menu": ["FLECHAS Y ENTER, O EL MOUSE", "ARROWS AND ENTER, OR THE MOUSE"],
	"volver": ["VOLVER", "BACK"],
	"boton_volver": ["< VOLVER", "< BACK"],

	# --- dificultad ---
	"sub_dificultad": ["ELIGE LA DIFICULTAD", "CHOOSE THE DIFFICULTY"],
	"op_facil": ["FACIL", "EASY"],
	"op_medio": ["MEDIO", "MEDIUM"],
	"op_dificil": ["DIFICIL - RED COMPLETA", "HARD - FULL NETWORK"],
	"op_explorar": ["EXPLORAR - SIN TIEMPO", "EXPLORE - NO TIME LIMIT"],
	"dif_facil": ["FACIL", "EASY"],
	"dif_medio": ["MEDIO", "MEDIUM"],
	"dif_dificil": ["DIFICIL", "HARD"],
	"dif_explorar": ["EXPLORAR", "EXPLORE"],
	"desc_facil": ["7 MIRNA CONECTADOS, 150 S Y PISTAS SIEMPRE",
		"7 CONNECTED MIRNAS, 150 S, HINTS ALWAYS ON"],
	"desc_medio": ["15 MIRNA, 120 S, PISTA A LOS 3 S, 1 IMITADOR Y 1 RIBONUCLEASA",
		"15 MIRNAS, 120 S, HINT AFTER 3 S, 1 MIMIC AND 1 RIBONUCLEASE"],
	"desc_dificil": ["LA RED COMPLETA (250 PAREJAS), PISTA SIN FLECHAS, 2 IMITADORES, 2 RIBONUCLEASAS, ERROR -3 S",
		"THE FULL NETWORK (250 PAIRS), HINT WITHOUT ARROWS, 2 MIMICS, 2 RIBONUCLEASES, ERROR -3 S"],
	"desc_explorar": ["LA RED COMPLETA SIN TIEMPO NI CASTIGOS, PARA RECORRERLA CON CALMA",
		"THE FULL NETWORK WITH NO TIME LIMIT OR PENALTIES, TO EXPLORE AT YOUR PACE"],
	"record": ["RECORD: %d", "BEST: %d"],
	"ayuda_dificultad": ["FLECHAS Y ENTER, O EL MOUSE.   ESC: VOLVER", "ARROWS AND ENTER, OR THE MOUSE.   ESC: BACK"],

	# --- pausa ---
	"sub_pausa": ["PAUSA", "PAUSED"],
	"pausa_reanudar": ["REANUDAR JUEGO", "RESUME GAME"],
	"pausa_reiniciar": ["REINICIAR", "RESTART"],
	"pausa_menu": ["MENU PRINCIPAL", "MAIN MENU"],
	"ayuda_pausa": ["FLECHAS Y ENTER, O EL MOUSE.   ESC: REANUDAR", "ARROWS AND ENTER, OR THE MOUSE.   ESC: RESUME"],

	# --- configuración ---
	"ajustes_titulo": ["CONFIGURACION", "SETTINGS"],
	"ajustes_volumen": ["VOLUMEN", "VOLUME"],
	"ajustes_sonido": ["SONIDO", "SOUND"],
	"ajustes_activado": ["ACTIVADO", "ON"],
	"ajustes_silenciado": ["SILENCIADO", "MUTED"],
	"ajustes_idioma": ["IDIOMA", "LANGUAGE"],
	"ajustes_controles": ["CONTROLES", "CONTROLS"],
	"ajustes_flechas": ["FLECHAS", "ARROWS"],
	"ajustes_tactil": ["TACTIL", "TOUCH"],
	"ajustes_ayuda": ["ARRIBA/ABAJO: ELEGIR   IZQ/DER: CAMBIAR   ENTER: ACEPTAR   ESC: VOLVER",
		"UP/DOWN: SELECT   LEFT/RIGHT: CHANGE   ENTER: OK   ESC: BACK"],

	# --- partida ---
	"banner_inicio": ["BUSCA PAREJAS MIRNA > MRNA", "FIND MIRNA > MRNA PAIRS"],
	"cargado": ["CARGADO %s", "LOADED %s"],
	"coregulado": [" CO-REGULADO", " CO-REGULATED"],
	"nueva_red": ["NUEVA EN TU RED", "NEW IN YOUR NETWORK"],
	"combo": ["COMBO X%d", "COMBO X%d"],
	"medalla": ["MEDALLA! %s COMPLETO", "MEDAL! %s COMPLETE"],
	"no_blanco": ["NO ES SU BLANCO", "NOT ITS TARGET"],
	"mirna_perdido": ["MIRNA PERDIDO", "MIRNA LOST"],
	"perdido_mimo": ["UN IMITADOR SECUESTRO TU MIRNA", "A MIMIC SEQUESTERED YOUR MIRNA"],
	"perdido_rnasa": ["UNA RIBONUCLEASA DEGRADO TU MIRNA", "A RIBONUCLEASE DEGRADED YOUR MIRNA"],

	# --- HUD ---
	"hud_tiempo": ["TIEMPO %d", "TIME %d"],
	"hud_explorar": ["MODO EXPLORAR, SIN TIEMPO", "EXPLORE MODE, NO TIME LIMIT"],
	"hud_stats": ["    ACIERTOS %d   ERRORES %d   RACHA %d", "    HITS %d   ERRORS %d   STREAK %d"],
	"hud_red": ["RED %d/%d    MEDALLAS %d/%d    NIVEL %s", "NETWORK %d/%d    MEDALS %d/%d    LEVEL %s"],
	"hud_cargando": ["CARGANDO %s > BUSCA SUS BLANCOS:", "LOADED %s > FIND ITS TARGETS:"],
	"hud_cargando_corto": ["CARGANDO %s: %d BLANCOS PENDIENTES", "LOADED %s: %d TARGETS LEFT"],
	"hud_red_corto": ["RED %d/%d", "NETWORK %d/%d"],
	"hud_mas": ["  ... Y %d MAS", "  ... AND %d MORE"],
	"hud_toca": ["TOCA UN MIRNA (NARANJA) PARA CARGARLO", "TOUCH A MIRNA (ORANGE) TO LOAD IT"],
	"hud_ayuda": ["FLECHAS: MOVER   B/SHIFT: TURBO   ESPACIO: LANZAR   R: REINICIAR   ESC: PAUSA",
		"ARROWS: MOVE   B/SHIFT: BOOST   SPACE: RELEASE   R: RESTART   ESC: PAUSE"],
	"hud_ayuda_wasd": ["WASD: MOVER   B/SHIFT: TURBO   ESPACIO: LANZAR   R: REINICIAR   ESC: PAUSA",
		"WASD: MOVE   B/SHIFT: BOOST   SPACE: RELEASE   R: RESTART   ESC: PAUSE"],
	"hud_ayuda_tactil": ["JOYSTICK: MOVER   TURBO: IMPULSO   LANZAR: SOLTAR EL MIRNA   II: PAUSA",
		"JOYSTICK: MOVE   BOOST: DASH   RELEASE: DROP THE MIRNA   II: PAUSE"],
	"tactil_turbo": ["TURBO", "BOOST"],
	"tactil_lanzar": ["LANZAR", "RELEASE"],

	# --- tutorial (3 pasos de 3 líneas) ---
	"tut_titulo": ["COMO JUGAR  %d/%d", "HOW TO PLAY  %d/%d"],
	"tut_ayuda": ["ENTER: SIGUIENTE   ESC: SALTAR", "ENTER: NEXT   ESC: SKIP"],
	"tut_ayuda_tactil": ["TOCA LA PANTALLA: SIGUIENTE   II: SALTAR", "TAP THE SCREEN: NEXT   II: SKIP"],
	"tut_1_1": ["ERES UNA PROTEINA ARGONAUTA.", "YOU ARE AN ARGONAUTE PROTEIN."],
	"tut_1_2": ["MUEVETE CON LAS FLECHAS.", "MOVE WITH THE ARROW KEYS."],
	"tut_1_2_wasd": ["MUEVETE CON W A S D.", "MOVE WITH W A S D."],
	"tut_1_2_tactil": ["MUEVETE CON EL JOYSTICK DE LA IZQUIERDA.", "MOVE WITH THE JOYSTICK ON THE LEFT."],
	"tut_1_3": ["TOCA UN MIRNA (NARANJA) PARA CARGARLO.", "TOUCH A MIRNA (ORANGE) TO LOAD IT."],
	"tut_2_1": ["CON UN MIRNA CARGADO, TOCA SUS MRNA BLANCO (AZUL).", "WITH A MIRNA LOADED, TOUCH ITS MRNA TARGETS (BLUE)."],
	"tut_2_2": ["LOS BLANCOS BRILLAN CON UN ANILLO DORADO.", "TARGETS GLOW WITH A GOLDEN RING."],
	"tut_2_3": ["CADA PAREJA ENCIENDE UNA CONEXION DE LA RED.", "EACH PAIR LIGHTS UP A LINK IN THE NETWORK."],
	"tut_3_1": ["ESPACIO: LANZAR EL MIRNA.   B O SHIFT: TURBO.", "SPACE: RELEASE THE MIRNA.   B OR SHIFT: BOOST."],
	"tut_3_1_tactil": ["BOTON LANZAR: SOLTAR EL MIRNA.   BOTON TURBO: IMPULSO.", "RELEASE BUTTON: DROP THE MIRNA.   BOOST BUTTON: DASH."],
	"tut_3_2": ["CUIDADO CON LOS IMITADORES (???) Y LAS RIBONUCLEASAS.", "WATCH OUT FOR MIMICS (???) AND RIBONUCLEASES."],
	"tut_3_3": ["COMPLETA LA RED DE AÑAÑUCA!", "COMPLETE THE AÑAÑUCA NETWORK!"],

	# --- fin de partida ---
	"fin_titulo": ["FIN DEL TIEMPO", "TIME'S UP"],
	"fin_puntos": ["* %d PUNTOS", "* %d POINTS"],
	"fin_record": ["  NUEVO RECORD!", "  NEW BEST!"],
	"fin_stats": ["%d PAREJAS   %d ERRORES   RACHA MAXIMA %d   MEDALLAS %d", "%d PAIRS   %d ERRORS   BEST STREAK %d   MEDALS %d"],
	"fin_nuevas": ["PAREJAS NUEVAS PARA TU RED: %d", "NEW PAIRS FOR YOUR NETWORK: %d"],
	"fin_red": ["TU RED DE AÑAÑUCA: %d DE %d PAREJAS (%d%%)", "YOUR AÑAÑUCA NETWORK: %d OF %d PAIRS (%d%%)"],
	"fin_izquierda": ["A LA IZQUIERDA, LA RED QUE ARMASTE EN ESTA PARTIDA", "ON THE LEFT, THE NETWORK YOU BUILT THIS GAME"],
	"fin_ayuda": ["ENTER: JUGAR DE NUEVO   ESC: MENU", "ENTER: PLAY AGAIN   ESC: MENU"],
	"fin_ayuda_tactil": ["TOCA LA PANTALLA: JUGAR DE NUEVO   II: MENU", "TAP THE SCREEN: PLAY AGAIN   II: MENU"],

	# --- panel de la red ---
	"grafo_titulo": ["RED MIRNA <> MRNA", "MIRNA <> MRNA NETWORK"],
	"ley_mirna": ["MIRNA", "MIRNA"],
	"ley_mrna": ["MRNA", "MRNA"],
	"ley_pareja": ["PAREJA / MEDALLA", "PAIR / MEDAL"],
	"ley_clic": ["CLIC: VER FICHA", "CLICK: DETAILS"],
	"ley_f": ["MANTEN APRETADA LA F PARA ILUMINAR TODA LA RED", "HOLD F TO LIGHT UP THE WHOLE NETWORK"],
	"ley_ampliar": ["TOCA LA RED PARA VERLA EN GRANDE", "TAP THE NETWORK TO SEE IT FULL SCREEN"],
	"ficha_blancos": ["BLANCOS: %d    ENCONTRADOS: %d", "TARGETS: %d    FOUND: %d"],
	"ficha_baja": ["EL MIRNA BAJA Y SUS BLANCOS SUBEN", "THE MIRNA GOES DOWN AND ITS TARGETS GO UP"],
	"ficha_sube": ["EL MIRNA SUBE Y SUS BLANCOS BAJAN", "THE MIRNA GOES UP AND ITS TARGETS GO DOWN"],
	"ficha_lista_blancos": ["BLANCOS: ", "TARGETS: "],
	"ficha_regulado": ["REGULADO POR %d MIRNA", "REGULATED BY %d MIRNAS"],
	"ficha_correg": ["  (CO-REGULADO)", "  (CO-REGULATED)"],
	"ficha_reguladores": ["REGULADORES: ", "REGULATORS: "],
	"ficha_cerrar": ["CLIC EN OTRO LUGAR PARA CERRAR", "CLICK ELSEWHERE TO CLOSE"],

	# --- red descubierta ---
	"red_titulo": ["TU RED DE AÑAÑUCA", "YOUR AÑAÑUCA NETWORK"],
	"red_sub": ["%d DE %d PAREJAS DESCUBIERTAS (%d%%)    MEDALLAS %d DE %d    PASA EL MOUSE O HAZ CLIC EN UN NODO",
		"%d OF %d PAIRS DISCOVERED (%d%%)    MEDALS %d OF %d    HOVER OR CLICK A NODE"],

	# --- información ---
	"info_juego": ["EN EL JUEGO", "IN THE GAME"],
	"info_bio": ["BIOLOGIA", "BIOLOGY"],
	"info_refs": ["REFERENCIAS", "REFERENCES"],
	"info_ayuda": ["FLECHAS O MOUSE: ELEGIR   CLIC EN UNA REFERENCIA: ABRIR SU DOI   ESC: VOLVER",
		"ARROWS OR MOUSE: SELECT   CLICK A REFERENCE: OPEN ITS DOI   ESC: BACK"],
}
