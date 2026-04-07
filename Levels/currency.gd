extends Label

var coins: int = 0

func add(amount: int) -> void:
	coins += amount
	text = str("Balance: ",coins,"$")

func spend(amount: int) -> bool:
	if coins < amount:
		return false
	coins -= amount
	text = str("Balance: ",coins,"$")
	return true

func has_enough(amount: int) -> bool:
	return coins >= amount
