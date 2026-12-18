class_name InputState
extends RefCounted
## Entrada do jogador num quadro: tudo que o jogador "quer fazer".
## Teclado, controle e botões de toque escrevem aqui; o Player só lê daqui.
## Na Fase 2 este mesmo pacote vira o "comando" enviado ao servidor.

# Contínuos (estado atual)
var move := Vector2.ZERO        # x = direita, y = frente (-1..1)
var sprint := false
var fire := false
var aim := false
var lean := 0                   # -1 esquerda, 0 nada, 1 direita

# Do toque (somados com teclado/controle pelo Player)
var touch_move := Vector2.ZERO
var touch_sprint := false
var touch_fire := false
var touch_aim := false
var touch_lean := 0
var look_pixels := Vector2.ZERO # arrasto acumulado na tela (px)

# Eventos de um toque só (o Player consome e zera)
var jump_pressed := false
var crouch_pressed := false
var prone_pressed := false
var reload_pressed := false
var switch_pressed := false
var pause_pressed := false


func clear_events() -> void:
	jump_pressed = false
	crouch_pressed = false
	prone_pressed = false
	reload_pressed = false
	switch_pressed = false
	pause_pressed = false
