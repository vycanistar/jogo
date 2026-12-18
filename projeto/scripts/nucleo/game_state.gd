extends Node
## GameState — estado da partida atual (modo, placar, tempo, times).
## Na Fase 0 guarda apenas a versão e valores vazios; cresce nas próximas fases.

const GAME_VERSION := "0.1.0"

enum Team { NONE = -1, VOLANTES = 0, CANGACEIROS = 1 }

var mode_id := ""
var score := {Team.VOLANTES: 0, Team.CANGACEIROS: 0}
var time_left := 0.0
var players := {}  # peer_id -> dicionário com nome, time, abates, mortes...


func reset() -> void:
	mode_id = ""
	score = {Team.VOLANTES: 0, Team.CANGACEIROS: 0}
	time_left = 0.0
	players.clear()
