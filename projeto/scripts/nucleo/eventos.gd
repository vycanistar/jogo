extends Node
## Eventos — barramento de sinais globais.
## Qualquer script pode emitir (Eventos.round_started.emit()) ou ouvir
## (Eventos.round_started.connect(_minha_funcao)) sem precisar conhecer quem emite.
## Os sinais abaixo serão usados a partir das próximas fases.

# --- Partida ---
signal match_started(mode_id: String)
signal match_ended(winner_team: int)
signal round_started(round_number: int)
signal round_ended(round_number: int, winner_team: int)

# --- Combate ---
signal player_damaged(victim_id: int, attacker_id: int, amount: float, hit_zone: String)
signal player_killed(victim_id: int, killer_id: int, weapon_id: String, headshot: bool)

# --- Rede ---
signal connected_to_server
signal disconnected_from_server
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
