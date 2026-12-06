extends Node
## Plays the ending with short picture times, for a screenshot of the closing screen.

func _ready() -> void:
	var outro := get_node("/root/Outro")
	outro.set(&"image1_time", 0.1)
	outro.set(&"image2_time", 0.1)
	outro.set(&"fade_time", 0.2)
	outro.call(&"play_ending")
