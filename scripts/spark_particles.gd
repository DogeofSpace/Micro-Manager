extends Node2D

@onready var spark_particles: GPUParticles2D = $"Spark Particles"
@onready var ring_particles: GPUParticles2D = $"Ring Particles"

var time_elapsed := 0.0

func play():
	spark_particles.emitting = true
	ring_particles.emitting = true

func _process(delta: float) -> void:
	time_elapsed += delta
	if time_elapsed > 0.5:
		self.queue_free()
