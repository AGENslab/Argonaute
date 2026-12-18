extends Node
# Autoload "Sonido": efectos chiptune sintetizados con código al iniciar el juego
# (ondas cuadradas, de sierra y ruido). No usa archivos de audio.
# Uso:  Sonido.tocar("corte")

const FRECUENCIA := 22050     # muestras por segundo
const VOLUMEN := 0.3

var sonidos := {}             # nombre -> AudioStreamWAV
var reproductores: Array = [] # varios, para que suenen efectos a la vez
var siguiente := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # también suena con el juego en pausa (menú)
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.volume_db = -6.0
		add_child(p)
		reproductores.append(p)

	sonidos["captura"] = _barrido(300.0, 900.0, 0.10, "cuadrada")
	sonidos["lanzar"] = _barrido(800.0, 250.0, 0.12, "cuadrada")
	sonidos["corte"] = _notas([660.0, 990.0], 0.07, "cuadrada")
	sonidos["combo"] = _notas([784.0, 988.0, 1319.0], 0.05, "cuadrada")
	sonidos["medalla"] = _notas([523.0, 659.0, 784.0, 1047.0], 0.09, "cuadrada")
	sonidos["error"] = _barrido(180.0, 90.0, 0.22, "sierra")
	sonidos["perdido"] = _ruido(0.35)
	sonidos["turbo"] = _barrido(200.0, 600.0, 0.08, "triangular")
	sonidos["mover"] = _notas([440.0], 0.03, "cuadrada")
	sonidos["aceptar"] = _notas([523.0, 784.0], 0.05, "cuadrada")
	sonidos["fin"] = _notas([784.0, 659.0, 523.0, 392.0], 0.12, "triangular")


func tocar(nombre: String) -> void:
	if not sonidos.has(nombre):
		return
	var p: AudioStreamPlayer = reproductores[siguiente]
	siguiente = (siguiente + 1) % reproductores.size()
	p.stream = sonidos[nombre]
	p.play()


# ---------- síntesis ----------
# Valor de la onda (-1..1) para una fase medida en ciclos
func _onda(tipo: String, fase: float) -> float:
	var f := fase - floorf(fase)
	if tipo == "cuadrada":
		if f < 0.5:
			return 1.0
		return -1.0
	if tipo == "sierra":
		return 2.0 * f - 1.0
	return 4.0 * absf(f - 0.5) - 1.0   # triangular


# Tono que va de f0 a f1 Hz en 'dur' segundos, apagándose al final
func _barrido(f0: float, f1: float, dur: float, tipo: String) -> AudioStreamWAV:
	var n := int(dur * FRECUENCIA)
	var muestras := PackedFloat32Array()
	muestras.resize(n)
	var fase := 0.0
	for i in n:
		var t := float(i) / n
		fase += lerpf(f0, f1, t) / FRECUENCIA
		muestras[i] = _onda(tipo, fase) * (1.0 - t) * VOLUMEN
	return _a_stream(muestras)


# Varias notas seguidas, cada una de 'dur_nota' segundos
func _notas(frecuencias: Array, dur_nota: float, tipo: String) -> AudioStreamWAV:
	var n_nota := int(dur_nota * FRECUENCIA)
	var muestras := PackedFloat32Array()
	muestras.resize(n_nota * frecuencias.size())
	var fase := 0.0
	for k in frecuencias.size():
		for i in n_nota:
			var t := float(i) / n_nota
			fase += frecuencias[k] / FRECUENCIA
			muestras[k * n_nota + i] = _onda(tipo, fase) * (1.0 - 0.6 * t) * VOLUMEN
	return _a_stream(muestras)


# Ruido que se va apagando y haciendo más grave (para "perder" el miRNA)
func _ruido(dur: float) -> AudioStreamWAV:
	var n := int(dur * FRECUENCIA)
	var muestras := PackedFloat32Array()
	muestras.resize(n)
	var valor := 0.0
	for i in n:
		var t := float(i) / n
		var paso := 1 + int(t * 12)   # mantener el valor más muestras = más grave
		if i % paso == 0:
			valor = randf_range(-1.0, 1.0)
		muestras[i] = valor * (1.0 - t) * VOLUMEN
	return _a_stream(muestras)


# Convierte las muestras a un AudioStreamWAV de 16 bits
func _a_stream(muestras: PackedFloat32Array) -> AudioStreamWAV:
	var datos := PackedByteArray()
	datos.resize(muestras.size() * 2)
	for i in muestras.size():
		datos.encode_s16(i * 2, int(clampf(muestras[i], -1.0, 1.0) * 32767.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = FRECUENCIA
	s.stereo = false
	s.data = datos
	return s
