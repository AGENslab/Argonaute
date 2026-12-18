extends Node
# Autoload "Ajustes": idioma, volumen y silencio, guardados en user://ajustes.cfg.
# Traducir un texto:  Ajustes.t("clave")   (las claves están en scripts/textos.gd)

const Textos := preload("res://scripts/textos.gd")
const ARCHIVO := "user://ajustes.cfg"
const PASO_VOLUMEN := 0.1

var idioma := "es"            # "es" o "en"
var volumen := 0.8            # 0 a 1
var silencio := false


func _ready() -> void:
	cargar()
	aplicar_audio()


# Texto en el idioma actual. Si falta la clave, devuelve la clave (así se nota).
func t(clave: String) -> String:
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


func guardar() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("ajustes", "idioma", idioma)
	cfg.set_value("ajustes", "volumen", volumen)
	cfg.set_value("ajustes", "silencio", silencio)
	cfg.save(ARCHIVO)
