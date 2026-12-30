extends RefCounted
# Constantes compartidas por todas las escenas (colores, tamaños, archivos).
# Se usa con:  const Config := preload("res://scripts/config.gd")

# --- Mapa ---
const MAPA := Vector2(2400, 1800)
const PARED := 110            # franja exterior: pared celular + membrana (los 4 lados)
const SEMILLA_FONDO := 1401   # misma semilla = misma célula de fondo en todas las escenas
const ANCHO_PANEL := 720      # ancho de la columna izquierda (información + red) en el computador
const ALTO_INFO := 200        # alto del cuadro de información sobre la red, en el computador
const ANCHO_PANEL_TACTIL := 640   # en modo táctil (celular)
const ALTO_INFO_TACTIL := 56      # una sola línea de información
const ALTO_FRANJA_JOYSTICK := 230 # en modo táctil, bajo la red queda una franja para el joystick

# --- Datos ---
const ARCHIVO_PAREJAS := "res://data/top250_inverse_plant_miRNA_mRNA_pairs.tsv"
const ARCHIVO_PROGRESO := "user://progreso.cfg"

# --- Colores ---
const C_MIRNA := Color("ff9f1c")     # naranja
const C_MRNA := Color("4cc9f0")      # azul cielo
const C_MIMO := Color("9d8cf0")      # violeta: el "parpadeo" que delata a un imitador
const C_RNASA := Color("e5484d")     # rojo: ribonucleasa
const C_JUGADOR := Color("4d96ff")
const C_OK := Color("ffd166")        # amarillo/dorado: aciertos, medallas, selección
const C_ERROR := Color("ef476f")
const C_SURCO := Color("101830")
const C_CABEZA := Color("ffb3c7")    # membrana: cabezas polares de los fosfolípidos
const C_COLA := Color("f7d488")      # membrana: colas hidrofóbicas
const C_PANEL := Color("070a14")
const C_TEXTO := Color("c8d2ea")
const C_TEXTO_SUAVE := Color("6a7aa0")
