class_name DamageCalc
extends RefCounted
## Cálculo de dano — funções puras (sem estado), fáceis de testar.
## Regras da Parte 5 e 6 do prompt mestre.

const ZONE_MULTIPLIERS := {
	"cabeca": 4.0,
	"tronco": 1.0,
	"braco": 0.8,
	"perna": 0.7,
}
const HEAD_WITH_HELMET := 2.5


## Multiplicador da distância: dano cheio até o alcance efetivo, depois reduzido.
static func falloff_multiplier(weapon: WeaponData, distance: float) -> float:
	if distance <= weapon.effective_range:
		return 1.0
	return 1.0 - weapon.falloff


static func zone_multiplier(zone: String, has_helmet := false) -> float:
	if zone == "cabeca" and has_helmet:
		return HEAD_WITH_HELMET
	return ZONE_MULTIPLIERS.get(zone, 1.0)


## Dano final de UM projétil.
static func compute(weapon: WeaponData, zone: String, distance: float, has_helmet := false) -> float:
	return weapon.damage * falloff_multiplier(weapon, distance) * zone_multiplier(zone, has_helmet)
