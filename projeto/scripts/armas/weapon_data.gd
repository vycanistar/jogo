class_name WeaponData
extends Resource
## Ficha de uma arma. Cada arma é um arquivo .tres em res://dados/armas/.
## Para balancear, abra o .tres na Godot (ou num editor de texto) e mude os números —
## não precisa mexer em código.

enum FireMode { SEMI, AUTO, BOLT }  # semiautomática, automática, ferrolho

@export_group("Identificação")
@export var id := ""
@export var display_name := ""
@export var category := ""                     # pistola, fuzil, sniper...

@export_group("Dano")
@export var damage := 30.0                     # dano base por projétil (tronco, sem colete)
@export var pellets := 1                       # escopeta: 9
@export var effective_range := 50.0            # metros; depois disso aplica a queda
@export_range(0.0, 1.0) var falloff := 0.25    # 0.25 = perde 25% depois do alcance efetivo

@export_group("Cadência e munição")
@export var fire_mode := FireMode.AUTO
@export var rpm := 600.0                       # tiros por minuto
@export var mag_size := 30
@export var reserve_mags := 4                  # pentes extras ao começar
@export var reload_time := 2.5                 # recarga com bala na câmara (s)
@export var reload_time_empty := 3.0           # recarga com pente vazio (mais lenta)
@export var draw_time := 0.45                  # tempo para sacar (s)

@export_group("Balística")
## Até esta distância o tiro é instantâneo (hitscan). 0 = sempre projétil.
@export var hitscan_range := 60.0
## Velocidade da bala para o trecho simulado como projétil (m/s).
@export var muzzle_velocity := 850.0

@export_group("Recuo (graus)")
## Padrão fixo: cada ponto = (sobe, lado) aplicado no tiro de mesmo índice.
## Depois do último ponto, repete o último. O jogador aprende a compensar.
@export var recoil_pattern: PackedVector2Array = PackedVector2Array([Vector2(0.6, 0.0)])
@export var recoil_recovery := 6.0             # graus por segundo devolvidos ao parar de atirar

@export_group("Dispersão (graus)")
@export var spread_hip := 2.0                  # sem mirar, parado, em pé
@export var spread_ads := 0.3                  # mirando, parado, em pé
@export var spread_per_shot := 0.25            # quanto cada tiro abre a mira
@export var spread_recovery := 4.0             # graus por segundo que a mira fecha

@export_group("Mira")
@export var ads_fov_multiplier := 0.8          # FOV ao mirar = FOV normal × isto
@export var ads_time := 0.2                    # segundos para mirar
@export var has_scope := false                 # luneta (tela preta com retículo)

@export_group("Visual e som")
@export var model_size := Vector3(0.06, 0.12, 0.45)   # caixa provisória da arma (m)
@export var model_color := Color(0.15, 0.15, 0.15)
@export var sound_kind := "fuzil"              # pistola / fuzil / sniper


func fire_interval() -> float:
	return 60.0 / rpm


func recoil_for_shot(shot_index: int) -> Vector2:
	if recoil_pattern.is_empty():
		return Vector2.ZERO
	return recoil_pattern[mini(shot_index, recoil_pattern.size() - 1)]
