class_name NoticeInteractable
extends Interactable
## The village board. It carries the current state of the community and the
## player's own progress, so the world's mood is readable without a menu.

func _ready() -> void:
	prompt = "Ler o mural"
	kind = "notice"
	radius = 1.3
	super._ready()


func use(_player: Node) -> void:
	var lines: Array[String] = []
	lines.append("Mural da vila — %s" % Village.label())
	match Village.state:
		Village.State.CALM:
			lines.append("Nara abre a mercearia às 8h30. Tala colhe na horta ao sul.")
			lines.append("Ivo conserta ferramentas na oficina durante o dia.")
		Village.State.TENSION:
			lines.append("Aviso: racionar mantimentos até nova ordem.")
			lines.append("Reunião na praça ao entardecer.")
		Village.State.CRISIS:
			lines.append("A mercearia está fechada. A horta precisa de proteção.")
			lines.append("Quem puder ajudar, procure Nara na praça.")
		Village.State.RECOVERY:
			lines.append("A vila está se reorganizando. O comércio reabre aos poucos.")
			lines.append("Obrigado a quem ficou.")
	lines.append("Farfalho: %s" % ("domesticado" if _creature_found() else "avistado na beira da floresta"))
	var text := ""
	for i in range(lines.size()):
		if i > 0:
			text += "  ·  "
		text += lines[i]
	Bus.toast.emit(text, "notice")


func _creature_found() -> bool:
	var nodes := get_tree().get_nodes_in_group("creature")
	for node in nodes:
		if node.get("recruited") == true:
			return true
	return false
