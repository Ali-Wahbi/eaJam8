extends Node2D

@export var barController: Control

var currentLevel = 0
var squashCount = 0
var squashCountMax = 4


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	updateUI()
	pass # Replace with function body.

func addSquash():
	if currentLevel == 5:
		return
#	increase count
	squashCount += 1
#	update bar
	updateUI()
#	check for level up
	checkLevelUp()

func checkLevelUp():
	pass
#	0 -> 1 => 5 kills
#	1 -> 2 => 10
#	2 -> 3 -> 4 -> 5 => 15
	if squashCount >= squashCountMax:
		levelUp()


func levelUp():
	currentLevel += 1
	squashCount = 0
	setNewMax()
	
	var message = "Max" if currentLevel==5 else "+1"
	barController.showPlusLevel(message)
	
	if currentLevel != 5:
		await get_tree().create_timer(1).timeout
		updateUI()

func setNewMax():
	if currentLevel == 1:
		squashCountMax = 8
	if currentLevel > 1:
		squashCountMax = 13

func updateUI():
	var newValue = 100.0 * squashCount/squashCountMax 
	barController.setBar(newValue)
	pass
