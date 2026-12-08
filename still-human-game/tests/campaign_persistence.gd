extends "res://tests/campaign_playthrough.gd"
var configured := false
var restored_phases: Dictionary = {}
func load_world() -> void:
 await super.load_world()
 if not configured:
  root.get_node("GameFlow").configure_test_slot("user://tests/campaign_revision")
  configured = true
 root.get_node("GameFlow").active_game = true
 root.get_node("GameFlow").mode = ""

func interact(id: String, point: Vector2) -> void:
 await super.interact(id,point)
 if story.done("ending"): return
 var flow = root.get_node("GameFlow")
 var deadline := Time.get_ticks_msec()+12000
 while not flow.stable() and Time.get_ticks_msec()<deadline:
  if story.busy: await drain()
  await create_timer(0.1).timeout
 check(flow.save_now(),"checkpoint estável depois de "+id)
 if not flow.stable(): return
 var before: Dictionary = flow.snapshot()
 check(flow.store.validate(before).is_empty(),"schema aceita estado de "+id)
 await flow.load_checkpoint()
 world = current_scene
 story = world.get_node("Campaign")
 player = world.get_node("Actors/Player")
 world.get_node("CombatWorld").enemy_limit = 0
 session.game_minutes_per_second = 0
 for event in before.campaign.events:
  check(session.campaign.events.get(event)==before.campaign.events[event],"evento restaurado: "+event)
 check(session.documents==before.documents and session.campaign.choices==before.campaign.choices,"documentos e escolhas sem duplicação")
 if story.done("captured"):
  check(session.clock_blocks.has("captivity") and story.ruth.position==Vector2(1805,755),"cativeiro recompõe posição e bloqueio")
 if story.done("night_three") and not restored_phases.has("migration"):
  var legacy: Dictionary = before.duplicate(true)
  legacy.version = 1
  legacy.campaign.erase("ruth_spot")
  for key in flow.store.NEW_EVENTS: legacy.campaign.events.erase(key)
  legacy.campaign.choices.erase("keepsake")
  var result: Dictionary = flow.store.migrate(legacy)
  check(result.has("data") and result.data.version==2 and result.data.campaign.events.record_read,"migração v1 preserva terceira noite e preparação")
  var invalid: Dictionary = before.duplicate(true)
  invalid.campaign.events["unknown_event"] = true
  check(not flow.store.validate(invalid).is_empty(),"IDs desconhecidos continuam rejeitados")
  invalid = before.duplicate(true)
  invalid.campaign.events.erase("record_read")
  check(not flow.store.validate(invalid).is_empty(),"terceira noite sem preparação rejeitada")
  restored_phases.migration = true
