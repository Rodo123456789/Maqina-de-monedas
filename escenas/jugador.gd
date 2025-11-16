class_name ClienteFila
extends CharacterBody2D

signal already_in_chasdrawer
var time_scale: float = 0.9
var movement_speed: float = 150.0
var target_position: Vector2 = Vector2.ZERO
var items_count: int = 1:
	set(value):
		items_count = value
		if self.is_inside_tree():
			self.money.text = str(items_count)

var already_in_cashdrawer_flag: bool = false


@onready var color_rect: ColorRect = %ColorRect
@onready var money: Label = %money

func _ready() -> void:
	self.money.text = str(self.items_count)
	
func _process(delta: float) -> void:
	if self.already_in_cashdrawer_flag:
		return
		
	if self.position.distance_to(self.target_position) < 15:
		self.color_rect.color = Color.BLACK
		self.already_in_chasdrawer.emit()
		self.already_in_cashdrawer_flag = true
		return
		
	self.velocity = self.movement_speed * (1.0 / self.time_scale) * self.position.direction_to(target_position)
	self.move_and_slide()
	
