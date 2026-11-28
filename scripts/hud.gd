extends CanvasLayer

const CORACAO := preload("res://assets/sprites/coracao.png")

@onready var vidas: HBoxContainer = $Vidas
@onready var covas: Label = $Covas
@onready var dica: Label = $Dica
@onready var tempo: Label = $Tempo


func atualizar_vida(vida: int, vida_maxima: int) -> void:
	for coracao in vidas.get_children():
		coracao.queue_free()
	for i in vida_maxima:
		var coracao := TextureRect.new()
		coracao.texture = CORACAO
		coracao.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		coracao.custom_minimum_size = Vector2(26, 24)
		if i >= vida:
			coracao.modulate = Color(0.25, 0.25, 0.3)
		vidas.add_child(coracao)


func atualizar_covas(cavadas: int, total: int) -> void:
	covas.text = "Covas: %d/%d" % [cavadas, total]


func mostrar_dica(texto: String) -> void:
	dica.text = texto
	dica.visible = true


func esconder_dica() -> void:
	dica.visible = false


func atualizar_tempo(segundos: float) -> void:
	var total := ceili(segundos)
	tempo.text = "Amanhecer em %d:%02d" % [total / 60, total % 60]
	if segundos <= 30.0:
		tempo.modulate = Color(1, 0.45, 0.4)
