extends Node
# Autoload "Ajustes": idioma, volumen, silencio y controles, guardados en user://ajustes.cfg.
# Traducir un texto:  Ajustes.t("clave")   (las claves están en scripts/textos.gd)

const Textos := preload("res://scripts/textos.gd")
const ARCHIVO := "user://ajustes.cfg"
const PASO_VOLUMEN := 0.1

var idioma := "es"            # "es" o "en"
var volumen := 0.8            # 0 a 1
var silencio := false
var controles := "flechas"    # "flechas", "wasd" o "tactil" (joystick y botones en pantalla, para celular)

# Acciones de movimiento que usa main.gd, y sus teclas según "controles"
const ACCIONES_MOVER := ["mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo"]
const TECLAS_FLECHAS := [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]
const TECLAS_WASD := [KEY_A, KEY_D, KEY_W, KEY_S]


func _ready() -> void:
	cargar()
	aplicar_audio()
	aplicar_controles()


# Texto en el idioma actual. Si falta la clave, devuelve la clave (así se nota).
# Con controles WASD o táctil, si existe una versión "clave_wasd" o "clave_tactil"
# del texto, se usa esa.
func t(clave: String) -> String:
	if Textos.T.has(clave + "_" + controles):
		clave = clave + "_" + controles
	if not Textos.T.has(clave):
		push_warning("Falta el texto: " + clave)
		return clave
	var par: Array = Textos.T[clave]
	if idioma == "en":
		return par[1]
	return par[0]


# Para textos que vienen como [español, inglés] (p. ej. las fichas de Información)
func elegir(par: Array) -> String:
	if idioma == "en":
		return par[1]
	return par[0]


func cambiar_idioma(nuevo: String) -> void:
	idioma = nuevo
	guardar()


func cambiar_volumen(delta: float) -> void:
	volumen = clampf(snappedf(volumen + delta, PASO_VOLUMEN), 0.0, 1.0)
	aplicar_audio()
	guardar()


func fijar_volumen(valor: float) -> void:
	volumen = clampf(snappedf(valor, PASO_VOLUMEN), 0.0, 1.0)
	aplicar_audio()
	guardar()


func alternar_silencio() -> void:
	silencio = not silencio
	aplicar_audio()
	guardar()


func cambiar_controles(nuevo: String) -> void:
	controles = nuevo
	aplicar_controles()
	guardar()


# Rehace las acciones de movimiento con las teclas elegidas.
# En modo táctil el teclado sigue funcionando con las flechas; el joystick
# en pantalla (scripts/tactil.gd) aprieta estas mismas acciones.
func aplicar_controles() -> void:
	var teclas: Array = TECLAS_FLECHAS
	if controles == "wasd":
		teclas = TECLAS_WASD
	for i in ACCIONES_MOVER.size():
		var accion: String = ACCIONES_MOVER[i]
		if InputMap.has_action(accion):
			InputMap.action_erase_events(accion)
		else:
			InputMap.add_action(accion)
		var ev := InputEventKey.new()
		ev.physical_keycode = teclas[i]
		InputMap.action_add_event(accion, ev)


# El bus "Master" (el 0) controla todo el sonido del juego
func aplicar_audio() -> void:
	AudioServer.set_bus_mute(0, silencio or volumen <= 0.0)
	if volumen > 0.0:
		AudioServer.set_bus_volume_db(0, linear_to_db(volumen))


func cargar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(ARCHIVO) != OK:
		return
	idioma = cfg.get_value("ajustes", "idioma", "es")
	volumen = cfg.get_value("ajustes", "volumen", 0.8)
	silencio = cfg.get_value("ajustes", "silencio", false)
	controles = cfg.get_value("ajustes", "controles", "flechas")


func guardar() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("ajustes", "idioma", idioma)
	cfg.set_value("ajustes", "volumen", volumen)
	cfg.set_value("ajustes", "silencio", silencio)
	cfg.set_value("ajustes", "controles", controles)
	cfg.save(ARCHIVO)
