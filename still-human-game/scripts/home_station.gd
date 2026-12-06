extends WorldInteractable
@export var kind: String = "storage"
func interact() -> String:
	var state = get_node("/root/InventorySession")
	var message := description
	match kind:
		"cook": message = "Refeição preparada e guardada na mochila." if state.cook() else "Preciso de um mantimento e espaço para a refeição."
		"bed":
			state.energy = 100
			message = "Descanso concluído. Disposição recuperada."
		"eat":
			if state.consume("meal",1):
				state.energy = mini(100,state.energy+25)
				message = "Refeição consumida."
			else: message = "Prepare uma refeição no fogão primeiro."
		"storage": message = "Prateleiras secas, potes alinhados. Neville mantém a reserva em ordem."
		"window": message = "A janela ao lado da cozinha precisa de reparo."
	get_tree().get_first_node_in_group("game_hud").feedback(message)
	return ""
