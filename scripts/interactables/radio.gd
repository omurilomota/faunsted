class_name RadioInteractable
extends Interactable
## The radio is how the outside world reaches the village. Its news changes
## with the village state, so the crisis is heard before it is seen.

var _cooldown := 0.0


func _ready() -> void:
	prompt = "Ouvir o rádio"
	kind = "radio"
	radius = 1.1
	super._ready()


func can_use(_player: Node) -> bool:
	return _cooldown <= 0.0


func use(_player: Node) -> void:
	_cooldown = 3.0
	Audio.play("radio", -10.0)
	var text := ""
	match Village.state:
		Village.State.TENSION:
			text = "Rádio: \"...estoques de grãos abaixo do normal nas rotas do sul... moradores devem racionar...\""
		Village.State.CRISIS:
			text = "Rádio: \"...saques registrados na estrada velha. Evitem deslocamentos até o amanhecer...\""
		Village.State.RECOVERY:
			text = "Rádio: \"...a comunidade de Faunstead reabriu o comércio. Ainda faltam mantimentos...\""
		_:
			text = "Rádio: \"...tempo estável na região. Pequenas feiras retomam nas estradas do vale...\""
	Bus.toast.emit(text, "radio")
	await get_tree().create_timer(3.0).timeout
	_cooldown = 0.0
