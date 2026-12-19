extends Node
# Autoload "Musica": la música de fondo de los niveles.
# - main.gd la inicia al empezar una partida; reiniciar (R) no la corta.
# - inicio.gd la apaga con un fundido al volver al menú.
# - Sigue sonando con el juego en pausa.
# El volumen general y el silencio de la configuración también la afectan (bus Master).

const ARCHIVO := "res://assets/musica/musica_niveles.ogg"
const VOLUMEN_DB := -8.0      # más baja que los efectos, para que se oigan
const SILENCIO_DB := -40.0
const FUNDIDO := 0.8          # segundos de subida o bajada de volumen
const RAPIDA := 1.15          # velocidad de la música cuando queda poco tiempo (1.0 = normal)
const CAMBIO_VELOCIDAD := 1.5 # segundos que tarda en pasar a la velocidad rápida

var reproductor := AudioStreamPlayer.new()
var fundido: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var pista: AudioStreamOggVorbis = load(ARCHIVO)
	pista.loop = true   # se repite sin cortes
	reproductor.stream = pista
	reproductor.volume_db = SILENCIO_DB
	add_child(reproductor)


# Empieza (o sigue) sonando, subiendo el volumen suavemente
func reproducir() -> void:
	_cancelar_fundido()
	reproductor.pitch_scale = 1.0   # cada partida empieza a velocidad normal
	if not reproductor.playing:
		reproductor.volume_db = SILENCIO_DB
		reproductor.play()
	fundido = create_tween()
	fundido.tween_property(reproductor, "volume_db", VOLUMEN_DB, FUNDIDO)


# Acelera la música poco a poco (main.gd la llama cuando quedan 30 s).
# Como en los juegos clásicos, al ir más rápido también suena un poco más aguda.
func acelerar() -> void:
	var cambio := create_tween()
	cambio.tween_property(reproductor, "pitch_scale", RAPIDA, CAMBIO_VELOCIDAD)


# Baja el volumen suavemente y se detiene
func detener() -> void:
	if not reproductor.playing:
		return
	_cancelar_fundido()
	fundido = create_tween()
	fundido.tween_property(reproductor, "volume_db", SILENCIO_DB, FUNDIDO)
	fundido.tween_callback(reproductor.stop)


func _cancelar_fundido() -> void:
	if fundido != null and fundido.is_valid():
		fundido.kill()
