extends Node2D
# Pantalla "Red descubierta": la red completa de Añañuca con todas las parejas que el
# jugador ha encontrado en todas sus partidas (las guarda el autoload Progreso).
# Usa el mismo panel interactivo de la partida (grafo.gd) a pantalla completa:
# pasar el mouse resalta un nodo y su vecindario; clic abre su ficha.
# Esc o el botón VOLVER regresan al menú.

const Grafo := preload("res://scripts/grafo.gd")

# Lo que grafo.gd lee de 'main' (aquí no hay partida en curso)
var cargando := ""
var tocando := ""
var hechas := {}
var medallas := {}
var terminado := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hechas = Progreso.descubiertas
	for mi in Red.completa:
		var completo := true
		for m in Red.completa[mi]:
			if not hechas.has(Red.clave(mi, m)):
				completo = false
				break
		if completo:
			medallas[mi] = true

	var n := hechas.size()
	var grafo := Grafo.new()
	grafo.main = self
	grafo.size = get_viewport_rect().size
	grafo.titulo = "TU RED DE AÑAÑUCA"
	grafo.subtitulo = "%d DE %d PAREJAS DESCUBIERTAS (%d%%)    MEDALLAS %d DE %d    PASA EL MOUSE O HAZ CLIC EN UN NODO" % [
		n, Red.total_completa, roundi(100.0 * n / Red.total_completa), medallas.size(), Red.completa.size()]
	grafo.con_boton_volver = true
	grafo.volver.connect(_volver)
	add_child(grafo)
	grafo.construir(Red.completa)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		_volver()


func _volver() -> void:
	Sonido.tocar("aceptar")
	get_tree().change_scene_to_file("res://scenes/inicio.tscn")
