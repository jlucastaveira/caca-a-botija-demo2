extends CharacterBody2D

@export var velocidade: float = 40.0
@export var raio_deteccao: float = 120.0
@export var vida: int = 3

var jogador: Node2D
var atordoada := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurt_box: Area2D = $HurtBox
@onready var forma_hit_box: CollisionShape2D = $HitBox/CollisionShape2D
@onready var som_dano: AudioStreamPlayer2D = $SomDano


func _ready() -> void:
	jogador = get_tree().get_first_node_in_group("player")
	sprite.play("flutuar")


func _physics_process(_delta: float) -> void:
	verificar_golpe()

	if atordoada or jogador == null:
		velocity = Vector2.ZERO
	elif global_position.distance_to(jogador.global_position) < raio_deteccao:
		velocity = global_position.direction_to(jogador.global_position) * velocidade
	else:
		velocity = Vector2.ZERO
	move_and_slide()


func verificar_golpe() -> void:
	if atordoada:
		return
	for area in hurt_box.get_overlapping_areas():
		if area.is_in_group("hitbox_jogador"):
			levar_golpe()
			return


func levar_golpe() -> void:
	vida -= 1
	som_dano.play()
	if vida <= 0:
		desaparecer()
		return
	atordoada = true
	sprite.modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(1.0).timeout
	sprite.modulate = Color.WHITE
	atordoada = false


func desaparecer() -> void:
	visible = false
	set_physics_process(false)
	forma_hit_box.set_deferred("disabled", true)
	await som_dano.finished
	queue_free()
