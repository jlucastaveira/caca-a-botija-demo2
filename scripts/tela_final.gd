extends Control

const TELA_JOGO := "res://scenes/world.tscn"
const TELA_MENU := "res://ui/menu.tscn"


func _ready() -> void:
	$Botoes/JogarDeNovo.pressed.connect(_on_jogar_de_novo_pressed)
	$Botoes/Menu.pressed.connect(_on_menu_pressed)
	$Botoes/JogarDeNovo.grab_focus()


func _on_jogar_de_novo_pressed() -> void:
	get_tree().change_scene_to_file(TELA_JOGO)


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file(TELA_MENU)
