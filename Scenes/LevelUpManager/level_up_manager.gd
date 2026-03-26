extends Node2D

@export var bar_controller: Control

var current_level = 0
var squash_count = 0
var squash_count_max = 4


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	updateUI()
	pass # Replace with function body.

func addSquash():
	if current_level == 5:
		return
#	increase count
	squash_count += 1
#	update bar
	updateUI()
#	check for level up
	checkLevelUp()

func checkLevelUp():
	pass
#	0 -> 1 => 5 kills
#	1 -> 2 => 10
#	2 -> 3 -> 4 -> 5 => 15
	if squash_count >= squash_count_max:
		levelUp()


func levelUp():
	current_level += 1
	squash_count = 0
	setNewMax()
	
	var message = "Max" if current_level==5 else "+1"
	bar_controller.showPlusLevel(message)
	
	if current_level != 5:
		await get_tree().create_timer(1).timeout
		updateUI()

func setNewMax():
	if current_level == 1:
		squash_count_max = 8
	if current_level > 1:
		squash_count_max = 13

func updateUI():
	var newValue = 100.0 * squash_count/squash_count_max 
	bar_controller.setBar(newValue)
	pass
