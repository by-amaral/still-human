extends RefCounted
# IDs persistentes; dados pertencem à sessão, não à instância do cenário.
const TITLES = ["Antes de escurecer", "O que restou", "Não é superstição", "Alguém à luz do dia", "Duas pessoas à mesa", "Quem teme quem?"]
const RULES = {
 "shelter": {"requires": [], "complete": ["cortman", "first_rest"]},
 "neighbors": {"requires": ["first_rest"], "complete": ["neighbor_note", "sample", "chair_record"]},
 "research": {"requires": ["sample", "chair_record"], "complete": ["research"]},
 "contact": {"requires": ["research"], "complete": ["arrival"]},
 "companionship": {"requires": ["arrival"], "complete": ["night_one", "revisit", "night_two", "night_three"]},
 "revelation": {"requires": ["night_three"], "complete": ["exam", "letter_read", "medicine", "departure", "ending"]}
}
static func initial() -> Dictionary:
 return {"chapter":1, "objective":"shelter", "events":{}, "choices":{}, "evidence":{}, "rests":0, "last_rest":-1, "last_night":-1, "ruth":"absent"}
