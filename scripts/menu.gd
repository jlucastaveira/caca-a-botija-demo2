extends Control

const TELA_JOGO := "res://scenes/world.tscn"


func _ready() -> void:
	$Musica.finished.connect($Musica.play)
	$Botoes/Jogar.pressed.connect(_on_jogar_pressed)
	$Botoes/Sair.pressed.connect(_on_sair_pressed)
	$Botoes/Jogar.grab_focus()


func _on_jogar_pressed() -> void:
	get_tree().change_scene_to_file(TELA_JOGO)


func _on_sair_pressed() -> void:
	get_tree().quit()
