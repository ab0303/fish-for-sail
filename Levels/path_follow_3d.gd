extends PathFollow3D

var speed = 10.0
var waiting = false
var leaving = false

func _ready() -> void:
	progress_ratio = 0.5

func _process(delta: float) -> void:
	if waiting:
		return
	if progress_ratio<1.0:
		progress_ratio += speed * delta  / get_parent().curve.get_baked_length()
	elif progress_ratio==1:
		$CustomerBoat.pick_order()
		waiting=true
		

func fed() -> void:
	waiting = false
	progress_ratio=0.0
	$CustomerBoat/InteractableArea.take_item()
	$CustomerBoat/Sprite3D.texture = null
