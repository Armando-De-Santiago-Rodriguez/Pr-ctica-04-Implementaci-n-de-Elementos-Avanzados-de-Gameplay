extends Area3D


@onready var sound_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var mesh: MeshInstance3D = $hat
@onready var collision: CollisionShape3D = $CollisionShape3D

func _on_body_entered(body):
	if body.is_in_group("player"):
		collision.set_deferred("disabled", true)
		mesh.hide()
		GameManager.current_coins += 1
		sound_player.play()
		sound_player.finished.connect(queue_free)
