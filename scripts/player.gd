extends CharacterBody2D

signal vida_mudou(vida: int, vida_maxima: int)
signal morreu

@export var velocidade: float = 80.0
@export var vida_maxima: int = 3
@export var forca_empurrao: float = 280.0
@export var duracao_empurrao: float = 0.3

var vida: int
var empurrao := Vector2.ZERO
var tempo_empurrao := 0.0
var invencivel := false
var ultima_direcao := Vector2.DOWN

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurt_box: Area2D = $HurtBox
@onready var hit_box_pa: Area2D = $HitBoxPa
@onready var forma_pa: CollisionShape2D = $HitBoxPa/CollisionShape2D
@onready var som_dano: AudioStreamPlayer = $SomDano
@onready var som_golpe: AudioStreamPlayer = $SomGolpe


func _ready() -> void:
	vida = vida_maxima
	forma_pa.disabled = true


func _physics_process(delta: float) -> void:
	var direcao := Input.get_vector("mover_esquerda", "mover_direita", "mover_cima", "mover_baixo")
	if tempo_empurrao > 0.0:
		tempo_empurrao -= delta
		velocity = empurrao
		empurrao = empurrao.move_toward(Vector2.ZERO, forca_empurrao / duracao_empurrao * delta)
		direcao = Vector2.ZERO
	else:
		velocity = direcao * velocidade
	move_and_slide()

	if direcao != Vector2.ZERO:
		ultima_direcao = direcao
	atualizar_animacao(direcao)

	if Input.is_action_just_pressed("atacar"):
		atacar()
	verificar_dano()


func atualizar_animacao(direcao: Vector2) -> void:
	if direcao == Vector2.ZERO:
		sprite.stop()
		return

	if abs(direcao.x) > abs(direcao.y):
		if direcao.x > 0:
			sprite.play("andar_direita")
		else:
			sprite.play("andar_esquerda")
	else:
		if direcao.y > 0:
			sprite.play("andar_baixo")
		else:
			sprite.play("andar_cima")


func atacar() -> void:
	som_golpe.play()
	hit_box_pa.position = ultima_direcao * 16 + Vector2(0, -12)
	forma_pa.disabled = false
	await get_tree().create_timer(0.2).timeout
	forma_pa.disabled = true


func verificar_dano() -> void:
	if invencivel:
		return
	for area in hurt_box.get_overlapping_areas():
		if area.is_in_group("hitbox_inimigo"):
			receber_dano(1, area.global_position)
			return


func receber_dano(quantidade: int, origem: Vector2 = global_position) -> void:
	vida -= quantidade
	som_dano.play()
	vida_mudou.emit(vida, vida_maxima)
	if vida <= 0:
		set_physics_process(false)
		morreu.emit()
		return
	empurrar(origem)
	invencivel = true
	sprite.modulate.a = 0.4
	await get_tree().create_timer(1.0).timeout
	sprite.modulate.a = 1.0
	invencivel = false


func empurrar(origem: Vector2) -> void:
	var direcao := origem.direction_to(global_position)
	if direcao == Vector2.ZERO:
		direcao = -ultima_direcao
	empurrao = direcao * forca_empurrao
	tempo_empurrao = duracao_empurrao
