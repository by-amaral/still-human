extends RefCounted
# Definições compartilhadas nunca armazenam quantidades.
static var ITEMS: Dictionary = build_items()
static func build_items() -> Dictionary:
 var items := {
	"wood": {"name": "Tábuas", "category": "supplies", "description": "Utilizadas para reparar barricadas.", "icon": "res://assets/atlas/boards.tres", "stack_limit": 5},
	"food": {"name": "Mantimentos", "category": "supplies", "description": "Podem ser preparados no fogão do abrigo.", "icon": "res://assets/atlas/supplies.tres", "stack_limit": 5},
	"meal": {"name": "Refeição", "category": "supplies", "description": "Pode ser consumida à mesa do abrigo.", "icon": "res://assets/atlas/supplies.tres", "stack_limit": 5},
	"neighbor_note": {"name": "Anotação encontrada", "category": "documents", "description": "Um bilhete dobrado do antigo morador.", "icon": "res://assets/structure/note.svg", "text": "Troquei a ripa da cadeira. Ficou um pouco mais clara que as outras.\n\nDeixei as tábuas boas perto do quintal. Se a chuva voltar, preciso cuidar da janela antes de guardar as ferramentas.\n\nNão esquecer de recolher o pano do varal."}
}

 for id in preload("res://scripts/campaign_dialogue.gd").DOCUMENTS:
  var entry = preload("res://scripts/campaign_dialogue.gd").DOCUMENTS[id]
  items[id] = {"name":entry[0], "category":"documents", "description":"Registro guardado. Use Ler documento para consultar.", "text":entry[1], "icon":"res://assets/structure/note.svg"}
 return items
