extends Area2D

signal cavado(tem_botija: bool)

@export var tem_botija := false

var jogador_perto := false
var ja_cavado := false

@onready var monte: Sprite2D = $Monte
@onready var botija: Sprite2D = $Botija
@onready var particulas: CPUParticles2D = $Particulas
@onready var som_cavar: AudioStreamPlayer2D = $SomCavar
@onready var som_botija: AudioStreamPlayer2D = $SomBotija


func _ready() -> void:
	botija.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	if jogador_perto and not ja_cavado and Input.is_action_just_pressed("cavar"):
		cavar()


func cavar() -> void:
	ja_cavado = true
	jogador_perto = false
	get_tree().call_group("hud", "esconder_dica")
	particulas.restart()
	som_cavar.play()
	monte.frame = 1
	if tem_botija:
		botija.visible = true
		som_botija.play()
	cavado.emit(tem_botija)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not ja_cavado:
		jogador_perto = true
		get_tree().call_group("hud", "mostrar_dica", "Aperte E para cavar")


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		jogador_perto = false
		get_tree().call_group("hud", "esconder_dica")
