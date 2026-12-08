extends RefCounted
# Formato fechado: JSON de dados, nunca recursos, scripts ou objetos serializados.
const VERSION := 2
const SCENE := "res://scenes/neighborhood.tscn"
const ITEMS = preload("res://scripts/item_catalog.gd")
const DATA = preload("res://scripts/campaign_data.gd")
const EVENTS = ["cortman","first_rest","chair","research","contact","arrival","door","night_one","revisit","night_two","night_three","exam","wake","letter_read","medicine"]
const NEW_EVENTS = ["sample_examined","sample_compared","family_seen","family_question","day_exit","day_radio","day_rest","return_notice","table_set","record_read","absence","departure","bag_packed","hesitation","capture","captured"]
const PICKUPS = {"yard_boards_a":2,"street_boards_b":4,"neighbor_food_a":2,"neighbor_note_a":1}
const TIPS = ["movement","interact","inventory","attack"]
var path := "user://checkpoint.json"
var last_message := ""

func number(value: Variant, minimum: float, maximum: float, integer := false) -> bool:
 if typeof(value) not in [TYPE_INT,TYPE_FLOAT]: return false
 return is_finite(float(value)) and value>=minimum and value<=maximum and (not integer or value==floor(value))
func point(value: Variant) -> bool:
 return value is Array and value.size()==2 and number(value[0],16,2288) and number(value[1],16,1520)
func flags(value: Variant, allowed: Array) -> bool:
 if not value is Dictionary: return false
 for key in value:
  if key not in allowed or typeof(value[key])!=TYPE_BOOL: return false
 return true
func validate(value: Variant, legacy: bool = false) -> String:
 if not value is Dictionary: return "Estrutura de checkpoint inválida."
 for key in ["version","scene","position","health","minutes","energy","stacks","documents","remaining","repaired","doors","campaign","tutorial","enemies","flashlight"]:
  if not value.has(key): return "Checkpoint incompleto: "+key
 if value.version!=(1 if legacy else VERSION): return "Versão de checkpoint incompatível."
 if value.scene!=SCENE or not point(value.position): return "Local de retomada inválido."
 if not number(value.health,1,100,true) or not number(value.minutes,0,14400000) or not number(value.energy,0,100,true): return "Estado do jogador inválido."
 if typeof(value.flashlight)!=TYPE_BOOL: return "Lanterna inválida."
 if not value.stacks is Array or value.stacks.size()>4 or not value.documents is Array: return "Inventário inválido."
 for stack in value.stacks:
  if not stack is Dictionary or not stack.has_all(["id","amount"]): return "Pilha incompleta."
  if not ITEMS.ITEMS.has(stack.id) or ITEMS.ITEMS[stack.id].category!="supplies" or not number(stack.amount,1,ITEMS.ITEMS[stack.id].stack_limit,true): return "Pilha desconhecida."
 var documents: Array = []
 for id in value.documents:
  if not id is String or not ITEMS.ITEMS.has(id) or ITEMS.ITEMS[id].category!="documents" or id in documents: return "Documento desconhecido ou duplicado."
  documents.append(id)
 if not value.remaining is Dictionary: return "Coletáveis inválidos."
 for id in value.remaining:
  if not PICKUPS.has(id) or not number(value.remaining[id],0,PICKUPS[id],true): return "Coletável desconhecido."
 if not flags(value.repaired,["shelter_north_window"]) or not flags(value.doors,["shelter_main","neighbor_main"]) or not flags(value.tutorial,TIPS): return "Estado do mundo inválido."
 var c: Variant = value.campaign
 if not c is Dictionary or not c.has_all(["chapter","objective","events","choices","evidence","rests","last_rest","last_night","ruth"]): return "Campanha incompleta."
 if not number(c.chapter,1,6,true) or c.objective!=DATA.STAGES[int(c.chapter)-1]: return "Objetivo inválido."
 if not flags(c.events,EVENTS if legacy else EVENTS+NEW_EVENTS) or not flags(c.evidence,documents): return "Eventos ou evidências inválidos."
 if not number(c.rests,0,10000,true) or not number(c.last_rest,-1,c.rests,true) or not number(c.last_night,-1,10000,true): return "Progressão noturna inválida."
 if c.ruth not in ["absent","outside","shelter","gone"] or not c.choices is Dictionary: return "Personagem inválida."
 if not legacy and (not c.has("ruth_spot") or c.ruth_spot not in DATA.SPOTS): return "Posição narrativa desconhecida."
 var options := {"approach":["distance","insist"],"gesture":["water","space"],"music":["lower","off"]}
 if not legacy: options.keepsake = ["photo","book"]
 for id in c.choices:
  if not options.has(id) or c.choices[id] not in options[id]: return "Escolha desconhecida."
 var prerequisites := {"first_rest":"cortman","research":"first_rest","arrival":"research","door":"arrival","night_one":"door","revisit":"night_one","night_two":"revisit","night_three":"night_two","exam":"night_three","wake":"exam","letter_read":"wake","medicine":"letter_read"}
 if not legacy:
  prerequisites.merge({"sample_examined":"first_rest","sample_compared":"sample_examined","research":"sample_compared","revisit":"research","table_set":"revisit","night_two":"table_set","record_read":"night_two","absence":"wake","letter_read":"absence","departure":"medicine","bag_packed":"medicine","hesitation":"bag_packed","capture":"hesitation","captured":"hesitation"},true)
  if c.events.get("night_three",false) and (not c.events.get("family_seen",false) or not c.events.get("record_read",false)): return "Preparação da terceira noite ausente."
  if c.events.get("bag_packed",false) and not c.choices.has("keepsake"): return "Lembrança não escolhida."
  if c.events.get("captured",false) and c.ruth_spot!="captive": return "Retomada do cativeiro inválida."
  if not c.events.get("captured",false) and c.ruth_spot=="captive": return "Cativeiro prematuro."
 for id in prerequisites:
  if c.events.get(id,false) and not c.events.get(prerequisites[id],false): return "Sequência narrativa inconsistente."
 for chapter in range(2,7):
  if c.chapter>=chapter and not c.events.get({2:"first_rest",3:"first_rest",4:"research",5:"arrival",6:"night_three"}[chapter],false): return "Pré-requisito do capítulo ausente."
 if c.chapter>=3:
  for id in ["sample","chair_record","neighbor_note"]:
   if id not in documents: return "Evidência obrigatória ausente."
 if c.events.get("exam",false) and not c.events.get("wake",false): return "Exame ainda em transição."
 var expected_ruth := "gone" if c.events.get("exam",false) else ("shelter" if c.events.get("arrival",false) else ("outside" if c.events.get("research",false) else "absent"))
 if c.ruth!=expected_ruth: return "Local de personagem inconsistente."
 if not value.enemies is Dictionary or value.enemies.size()>20000: return "Ameaças inválidas."
 var pattern := RegEx.new()
 pattern.compile("^[1-9][0-9]{0,4}:[01]$")
 for id in value.enemies:
  var enemy: Variant = value.enemies[id]
  if not id is String or pattern.search(id)==null or not enemy is Dictionary or not enemy.has_all(["position","health","home","retired"]): return "Ameaça desconhecida."
  if not point(enemy.position) or not point(enemy.home) or not number(enemy.health,0,60,true) or typeof(enemy.retired)!=TYPE_BOOL: return "Estado de ameaça inválido."
 return ""

func read_file(file_path: String) -> Dictionary:
 if not FileAccess.file_exists(file_path): return {"error":"Nenhum checkpoint encontrado."}
 var file := FileAccess.open(file_path,FileAccess.READ)
 if not file: return {"error":"Não foi possível ler o checkpoint."}
 if file.get_length()>4000000: return {"error":"Arquivo de checkpoint excede o limite."}
 var json := JSON.new()
 if json.parse(file.get_as_text())!=OK: return {"error":"Checkpoint corrompido (JSON inválido)."}
 var result := migrate(json.data)
 if result.has("error"): return result
 return result

func read_checkpoint() -> Dictionary:
 var primary := read_file(path)
 if primary.has("data"):
  last_message = primary.get("warning", "")
  return primary
 var backup := read_file(path+".bak")
 if backup.has("data"):
  last_message = primary.error+" A cópia anterior será usada."
  backup["warning"] = last_message
  return backup
 last_message = primary.error
 return primary

func write_checkpoint(snapshot: Dictionary, new_campaign := false) -> bool:
 last_message = validate(snapshot)
 if not last_message.is_empty(): return false
 var temporary := path+".tmp"
 var file := FileAccess.open(temporary,FileAccess.WRITE)
 if not file:
  last_message = "Não foi possível criar o arquivo temporário."
  return false
 file.store_string(JSON.stringify(snapshot,"\t"))
 file.flush()
 var error := file.get_error()
 file.close()
 if error!=OK or not read_file(temporary).has("data"):
  last_message = "A escrita do checkpoint não pôde ser confirmada."
  return false
 # Uma cópia inválida nunca substitui um backup válido. Nova campanha cria backup dela mesma.
 var backup_source := temporary if new_campaign or not read_file(path).has("data") else path
 if DirAccess.copy_absolute(backup_source,path+".bak.tmp")!=OK:
  last_message = "Não foi possível preparar o backup."
  return false
 if not replace(path+".bak.tmp",path+".bak"): return false
 if not replace(temporary,path): return false
 last_message = ""
 return true

func replace(source: String, destination: String) -> bool:
 if DirAccess.rename_absolute(source,destination)==OK: return true
 # Plataformas que recusam rename sobre destino existente: backup já está confirmado.
 if FileAccess.file_exists(destination) and DirAccess.remove_absolute(destination)==OK and DirAccess.rename_absolute(source,destination)==OK: return true
 last_message = "Não foi possível substituir o checkpoint. A cópia anterior foi preservada."
 return false

func migrate(value: Variant) -> Dictionary:
 if not value is Dictionary: return {"error":"Estrutura de checkpoint inválida."}
 if value.get("version",0)!=1:
  var error := validate(value)
  return {"data":value} if error.is_empty() else {"error":error}
 var legacy_error := validate(value,true)
 if not legacy_error.is_empty(): return {"error":legacy_error}
 var result: Dictionary = value.duplicate(true)
 result.version = VERSION
 var c: Dictionary = result.campaign
 c.ruth_spot = "absent" if c.ruth in ["absent","gone"] else ("outside" if c.ruth=="outside" else "table")
 if c.events.get("research",false):
  c.events.sample_examined = true
  c.events.sample_compared = true
 if c.events.get("night_two",false): c.events.table_set = true
 if c.events.get("night_three",false):
  c.events.family_seen = true
  c.events.record_read = true
  if "hunt_record" not in result.documents: result.documents.append("hunt_record")
  c.evidence.hunt_record = true
 if c.events.get("letter_read",false): c.events.absence = true
 var error := validate(result)
 if not error.is_empty(): return {"error":error}
 return {"data":result,"warning":"Checkpoint anterior atualizado para a revisão narrativa. Seu progresso foi preservado."}
