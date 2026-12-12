extends Node
## Data registry: items, villagers, creature species, dialogue lines.
## Everything the simulation needs to know about content lives here so the
## systems stay generic and new content is a data edit, not a code change.

const ITEMS := {
	"wood": {"name": "Madeira", "kind": "material", "value": 2, "color": "8a6a45",
		"desc": "Lenha e tábuas. Serve para quase tudo."},
	"stone": {"name": "Pedra", "kind": "material", "value": 2, "color": "9a958c",
		"desc": "Pedra solta dos arredores."},
	"fiber": {"name": "Fibra", "kind": "material", "value": 1, "color": "8d9a5f",
		"desc": "Capim trançado, bom para amarrar."},
	"scrap": {"name": "Sucata", "kind": "material", "value": 3, "color": "9a5a3a",
		"desc": "Metal retorcido que ainda tem uso."},
	"cloth": {"name": "Tecido", "kind": "material", "value": 3, "color": "b5533f",
		"desc": "Retalhos de roupas antigas."},
	"berry": {"name": "Frutas silvestres", "kind": "food", "value": 2, "color": "c9553f",
		"desc": "Doces e um pouco ácidas.", "hunger": 16.0, "energy": 3.0},
	"mushroom": {"name": "Cogumelo", "kind": "food", "value": 2, "color": "c9a04a",
		"desc": "Cresce na sombra das árvores.", "hunger": 12.0, "energy": 1.0},
	"bread": {"name": "Pão", "kind": "food", "value": 5, "color": "d9b98a",
		"desc": "Assado por Tala na fornada da manhã.", "hunger": 30.0, "energy": 6.0},
	"stew": {"name": "Ensopado", "kind": "food", "value": 8, "color": "a8763f",
		"desc": "Comida de panela, feita para dividir.", "hunger": 46.0, "energy": 12.0},
	"water": {"name": "Água", "kind": "drink", "value": 2, "color": "4a7a8a",
		"desc": "Do poço da praça.", "thirst": 34.0},
	"tea": {"name": "Chá de ervas", "kind": "drink", "value": 4, "color": "8a6a45",
		"desc": "Acalma e aquece.", "thirst": 22.0, "energy": 8.0},
	"seed": {"name": "Semente", "kind": "material", "value": 1, "color": "c9d9a0",
		"desc": "Guarda o que a terra ainda pode dar."},
	"coin": {"name": "Moeda", "kind": "currency", "value": 1, "color": "c9a04a",
		"desc": "Poucas, mas ainda valem alguma coisa."},
	"hammer": {"name": "Martelo", "kind": "tool", "value": 12, "color": "6f7a7a",
		"desc": "Conserta o que ainda dá para salvar."},
	"hoe": {"name": "Enxada", "kind": "tool", "value": 10, "color": "8a6a45",
		"desc": "Abre a terra para plantar."},
	"axe": {"name": "Machado", "kind": "tool", "value": 14, "color": "8a6a45",
		"desc": "Corta lenha com mais proveito. Use R para equipar."},
	"pickaxe": {"name": "Picareta", "kind": "tool", "value": 16, "color": "6f7a7a",
		"desc": "Quebra pedra com mais proveito. Use R para equipar."},
	"backpack": {"name": "Mochila de retalhos", "kind": "equipment", "value": 18, "color": "5a7a5a",
		"desc": "Mais espaço para o que encontrar.", "slots": 8},
	"coat": {"name": "Casaco remendado", "kind": "equipment", "value": 14, "color": "4a6f8a",
		"desc": "Protege do vento frio da madrugada."},
	"boots": {"name": "Botas de trabalho", "kind": "equipment", "value": 12, "color": "5f4a32",
		"desc": "Andam mais longe sem cansar."},
}

const NPCS := {
	"nara": {
		"name": "Nara",
		"role": "Merceeira",
		"look": {"skin": "c99a76", "hair": "3a2a22", "shirt": "b5533f",
			"pants": "4a3a2e", "accent": "e2d6bd", "apron": true},
		"home": "nara_home",
		"work": "shop_counter",
		"schedule": [
			{"from": 0.0, "to": 7.0, "place": "nara_home", "activity": "sleep", "label": "dormindo"},
			{"from": 7.0, "to": 8.5, "place": "nara_home", "activity": "idle", "label": "arrumando a casa"},
			{"from": 8.5, "to": 12.5, "place": "shop_counter", "activity": "sell", "label": "atendendo a mercearia"},
			{"from": 12.5, "to": 13.5, "place": "plaza", "activity": "idle", "label": "almoçando na praça"},
			{"from": 13.5, "to": 18.0, "place": "shop_counter", "activity": "sell", "label": "atendendo a mercearia"},
			{"from": 18.0, "to": 20.0, "place": "plaza", "activity": "idle", "label": "conversando na praça"},
			{"from": 20.0, "to": 24.0, "place": "nara_home", "activity": "sit", "label": "em casa"},
		],
	},
	"ivo": {
		"name": "Ivo",
		"role": "Mecânico",
		"look": {"skin": "a87a5a", "hair": "8a8378", "shirt": "4a6f8a",
			"pants": "3a3a3a", "accent": "c9a04a", "hat": true},
		"home": "ivo_home",
		"work": "workshop_bench",
		"schedule": [
			{"from": 0.0, "to": 6.5, "place": "ivo_home", "activity": "sleep", "label": "dormindo"},
			{"from": 6.5, "to": 7.5, "place": "plaza", "activity": "idle", "label": "tomando ar"},
			{"from": 7.5, "to": 12.0, "place": "workshop_bench", "activity": "hammer", "label": "trabalhando na oficina"},
			{"from": 12.0, "to": 13.0, "place": "plaza", "activity": "idle", "label": "almoçando na praça"},
			{"from": 13.0, "to": 17.5, "place": "workshop_bench", "activity": "hammer", "label": "trabalhando na oficina"},
			{"from": 17.5, "to": 19.5, "place": "plaza", "activity": "idle", "label": "conversando na praça"},
			{"from": 19.5, "to": 24.0, "place": "ivo_home", "activity": "sit", "label": "em casa"},
		],
	},
	"tala": {
		"name": "Tala",
		"role": "Agricultora",
		"look": {"skin": "c99a76", "hair": "7a3f2a", "shirt": "5a7a5a",
			"pants": "6d5a43", "accent": "c9a04a", "hat": true},
		"home": "tala_home",
		"work": "farm",
		"schedule": [
			{"from": 0.0, "to": 6.0, "place": "tala_home", "activity": "sleep", "label": "dormindo"},
			{"from": 6.0, "to": 11.5, "place": "farm", "activity": "hoe", "label": "cuidando da horta"},
			{"from": 11.5, "to": 12.5, "place": "plaza", "activity": "idle", "label": "almoçando na praça"},
			{"from": 12.5, "to": 17.0, "place": "farm", "activity": "hoe", "label": "cuidando da horta"},
			{"from": 17.0, "to": 19.0, "place": "plaza", "activity": "idle", "label": "conversando na praça"},
			{"from": 19.0, "to": 24.0, "place": "tala_home", "activity": "sit", "label": "em casa"},
		],
	},
}

const CREATURE := {
	"id": "farfalho",
	"name": "Farfalho",
	"species": "Farfalho",
	"desc": "Uma criatura de folhas e sementes que observa tudo antes de se aproximar.",
	"trust_start": 0.0,
	"trust_friend": 100.0,
	"foods": ["berry", "mushroom"],
	"traits": ["curioso", "arredio", "afetuoso"],
}

## Dialogue is short and contextual: the same villager says different things
## depending on the hour, the relationship and the state of the village.
const LINES := {
	"nara": {
		"first": [
			"Você é o novo morador da casa do norte, não é? Eu sou a Nara, cuido da mercearia.",
			"Se precisar de comida ou de água, é aqui. O que a gente tem, a gente divide.",
		],
		"morning": [
			"A manhã é o melhor horário para abrir a loja. O sol bate na porta e o dia parece que vai dar certo.",
			"Tala trouxe pão cedo hoje. Ainda tem um pouco no balcão, se quiser.",
		],
		"day": [
			"O estoque está menor do que eu gostaria. Tem semana que a estrada não traz nada.",
			"Se você achar sucata por aí, eu troco por mantimento. Ivo sempre precisa de peças.",
		],
		"night": [
			"Já é tarde. Eu fecho as portas quando o sol some — não é medo, é costume.",
			"Boa noite. Durma com a porta trancada, mesmo aqui dentro da vila.",
		],
		"tension": [
			"Você ouviu o rádio hoje? Falaram de escassez nas estradas do sul.",
			"Não quero assustar ninguém, mas o estoque não dura duas semanas se nada chegar.",
		],
		"crisis": [
			"Fechei a loja. Não por falta de vontade — por falta de tudo.",
			"Se você tiver mantimento guardado, guarde. E se puder ajudar alguém, ajude.",
		],
		"recovery": [
			"Ainda não acabou, mas já consigo respirar. Obrigada por não ter ido embora.",
			"Vamos precisar de tempo. Mas a vila já passou por coisa pior.",
		],
		"friend": [
			"Você já é parte daqui, sabia? Não é todo mundo que fica.",
			"Guardei um pouco de chá para nós dois. Senta um pouco comigo.",
		],
	},
	"ivo": {
		"first": [
			"Ivo. Conserto o que quebra e improviso o que falta.",
			"Se achar sucata na estrada, traz pra cá. Nada aqui é lixo de verdade.",
		],
		"morning": [
			"Comecei cedo. A luz da manhã é boa para ver o que está torto.",
			"Essa bancada já viu dias melhores. Eu também.",
		],
		"day": [
			"O gerador da praça está fazendo um barulho estranho. Vou dar uma olhada antes da noite.",
			"Ferramenta boa é ferramenta cuidada. O resto é sorte.",
		],
		"night": [
			"À noite eu paro. Martelo às escuras só machuca a mão.",
			"Vai dormir. Amanhã tem coisa pra consertar.",
		],
		"tension": [
			"Rádio falou de gente saindo das cidades. Isso nunca é bom sinal.",
			"Estou reforçando as dobradiças da oficina. Por precaução.",
		],
		"crisis": [
			"Trouxe as ferramentas pra dentro. Se alguém quiser levar, vai ter que levar a mim junto.",
			"Não é a primeira vez. A gente se organiza, aguenta e reconstroi.",
		],
		"recovery": [
			"Já consertei a porta da mercearia. Não ficou bonita, mas fecha.",
			"Obrigado por ter ficado. A vila precisa de gente que fica.",
		],
		"friend": [
			"Se precisar de uma ferramenta, é só pedir. Eu confio em você.",
			"Um dia a gente conserta a estrada. Aí você vai ver o que essa vila pode ser.",
		],
	},
	"tala": {
		"first": [
			"Tala. Cuido da horta e dos bichos que ainda querem ficar por aqui.",
			"Tem um Farfalho rondando a beira da floresta. Ele não confia em ninguém. Ainda.",
		],
		"morning": [
			"A terra está molhada hoje. É bom sinal.",
			"Plantei feijão onde antes era só mato. Pequenas vitórias.",
		],
		"day": [
			"Se você ver um Farfalho por aí, não corra atrás. Deixe ele chegar.",
			"Frutas silvestres são o jeito mais fácil de conquistar a confiança de uma criatura.",
		],
		"night": [
			"As plantas dormem, os bichos dormem. Eu deveria fazer o mesmo.",
			"A noite aqui é quieta. Quieta demais, às vezes.",
		],
		"tension": [
			"Se a comida faltar, a horta não dá conta sozinha. Precisamos de mais gente plantando.",
			"Os bichos sentem antes da gente. Hoje eles estão ariscos.",
		],
		"crisis": [
			"Fechei o portão da horta. Não quero ninguém pisando no que sobrou.",
			"Se você puder ajudar a proteger a plantação, eu agradeço. É o nosso alimento.",
		],
		"recovery": [
			"A terra não guarda rancor. Em duas semanas tem folha nova.",
			"Obrigada. A vila continua de pé porque alguém ficou para segurar.",
		],
		"friend": [
			"Você tem jeito com os bichos. O Farfalho já olha para você de outro jeito.",
			"Um dia eu te ensino a enxertar. É mais fácil do que parece.",
		],
	},
}

const SHOP_STOCK := ["bread", "water", "tea", "seed", "cloth"]
const SHOP_PRICES := {"bread": 6, "water": 3, "tea": 5, "seed": 2, "cloth": 7}


func item(id: String) -> Dictionary:
	return ITEMS.get(id, {})


func item_name(id: String) -> String:
	return ITEMS.get(id, {}).get("name", id)


func item_color(id: String) -> Color:
	return Color(ITEMS.get(id, {}).get("color", "888888"))


func npc(id: String) -> Dictionary:
	return NPCS.get(id, {})


func npc_ids() -> Array:
	return NPCS.keys()


## Picks a line for the current context. Falls back gracefully so a villager
## always has something to say.
func npc_line(npc_id: String, context: String, index: int) -> String:
	var table: Dictionary = LINES.get(npc_id, {})
	var pool: Array = table.get(context, [])
	if pool.is_empty():
		pool = table.get("day", ["..."])
	if pool.is_empty():
		return "..."
	return pool[index % pool.size()]
