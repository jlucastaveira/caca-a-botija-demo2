extends Node2D

const TELA_VITORIA := "res://ui/vitoria.tscn"
const TELA_DERROTA := "res://ui/derrota.tscn"

@export var tempo_limite: float = 180.0

var tempo_restante: float
var jogo_ativo := true
var total_covas := 0
var covas_cavadas := 0

@onready var player: CharacterBody2D = $Player
@onready var hud: CanvasLayer = $HUD
@onready var musica: AudioStreamPlayer = $Musica


func _ready() -> void:
	musica.finished.connect(musica.play)

	var pontos := get_tree().get_nodes_in_group("ponto_escavacao")
	pontos.pick_random().tem_botija = true
	total_covas = pontos.size()
	for ponto in pontos:
		ponto.cavado.connect(_on_ponto_cavado)

	player.vida_mudou.connect(hud.atualizar_vida)
	player.morreu.connect(_on_player_morreu)
	hud.atualizar_vida(player.vida, player.vida_maxima)
	hud.atualizar_covas(covas_cavadas, total_covas)
	tempo_restante = tempo_limite
	hud.atualizar_tempo(tempo_restante)


func _process(delta: float) -> void:
	if not jogo_ativo:
		return
	tempo_restante -= delta
	hud.atualizar_tempo(maxf(tempo_restante, 0.0))
	if tempo_restante <= 0.0:
		_on_amanheceu()


func _on_ponto_cavado(tem_botija: bool) -> void:
	if not jogo_ativo:
		return
	covas_cavadas += 1
	hud.atualizar_covas(covas_cavadas, total_covas)
	if tem_botija:
		jogo_ativo = false
		player.set_physics_process(false)
		hud.mostrar_dica("Você encontrou a botija!")
		await get_tree().create_timer(2.0).timeout
		get_tree().change_scene_to_file(TELA_VITORIA)
	else:
		hud.mostrar_dica("Só terra... continue procurando.")


func _on_player_morreu() -> void:
	jogo_ativo = false
	hud.mostrar_dica("As almas te pegaram...")
	await get_tree().create_timer(1.5).timeout
	get_tree().change_scene_to_file(TELA_DERROTA)


func _on_amanheceu() -> void:
	jogo_ativo = false
	player.set_physics_process(false)
	hud.mostrar_dica("O galo cantou... a botija ficou para outra noite.")
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_file(TELA_DERROTA)
