extends Control

@onready var number: Label = $BoxContainer/HBoxContainer/number
@onready var bar: TextureProgressBar = $BoxContainer/HBoxContainer/bar


func setBar(percentage):
	#bar.value = percentage
	tweenBar(percentage)

var tween: Tween
func tweenBar(newValue):
	if tween:
		tween.kill()
		
	tween = create_tween().set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(bar, 'value', newValue, 0.75)

func showPlusLevel(msg):
	number.text = msg
	number.visible = true
	await get_tree().create_timer(1.5).timeout
	number.visible = false
	
