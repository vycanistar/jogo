extends Node
## Teste automático da Fase 1: abre o Campo de Treino e simula o jogador.
## Confere velocidades, estamina, pulo, vault, posturas, dano de queda,
## tiros (hitscan e projétil com queda de bala), dano por zona e recarga.
## Rodar: ferramentas\rodar_testes.bat (abre a cena testes/teste_jogabilidade.tscn)

var level: Node
var player: Player
var failures := 0
var checks := 0


func _ready() -> void:
	level = load("res://cenas/mapas/campo_treino.tscn").instantiate()
	add_child(level)
	_run.call_deferred()


func _run() -> void:
	await _frames(10)
	player = level.player
	while player.weapon.weapons.is_empty():
		await get_tree().physics_frame
	await _test_movement()
	await _test_jump_and_stamina()
	await _test_stances()
	await _test_vault()
	await _test_fall_damage()
	await _test_rifle_hits()
	await _test_sniper_drop()
	await _test_reload()
	await _test_touch()
	print("\n[Teste] %d verificações, %d falha(s)." % [checks, failures])
	print("[Teste] %s" % ("PASSOU" if failures == 0 else "FALHOU"))
	get_tree().quit(0 if failures == 0 else 1)


# --- Utilidades -------------------------------------------------------------
func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _seconds(s: float) -> void:
	await _frames(int(s * Engine.physics_ticks_per_second))


func _check(name: String, ok: bool, detail := "") -> void:
	checks += 1
	if ok:
		print("  OK   %s %s" % [name, detail])
	else:
		failures += 1
		printerr("  FALHA %s %s" % [name, detail])


func _place(pos: Vector3, yaw := 0.0, pitch := 0.0) -> void:
	player.global_position = pos
	player.velocity = Vector3.ZERO
	player._yaw = yaw
	player._pitch = pitch
	player.recoil = Vector2.ZERO
	player.stamina = Player.STAMINA_MAX
	player.health = Player.MAX_HEALTH
	await _frames(5)


func _input_reset() -> void:
	var s := player.input_state
	s.touch_move = Vector2.ZERO
	s.touch_sprint = false
	s.touch_fire = false
	s.touch_aim = false


## Aponta a câmera para um ponto do mundo (ajusta yaw e pitch).
func _aim_at(target: Vector3) -> void:
	await _frames(2)
	var eye := player.camera.global_position
	var d := target - eye
	player._yaw = rad_to_deg(atan2(-d.x, -d.z))
	player._pitch = rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length()))
	await _frames(2)


func _dummy_at(pos: Vector3) -> TargetDummy:
	for c in level.get_children():
		if c is TargetDummy and c.global_position.distance_to(pos) < 0.5:
			return c
	return null


# --- Testes -----------------------------------------------------------------
func _test_movement() -> void:
	print("\n[Movimento]")
	await _place(Vector3(10, 0.05, 5))
	var start := player.global_position
	player.input_state.touch_move = Vector2(0, 1)
	await _seconds(1.0)
	var walked := start.distance_to(player.global_position)
	_check("andar ~4 m/s", walked > 3.4 and walked < 4.1, "(%.2f m em 1 s)" % walked)
	start = player.global_position
	player.input_state.touch_sprint = true
	await _seconds(1.0)
	var ran := start.distance_to(player.global_position)
	_check("correr ~6 m/s", ran > 5.5 and ran < 6.1, "(%.2f m em 1 s)" % ran)
	_check("correr gasta ~15 estamina/s", absf(player.stamina - 85.0) < 3.0, "(%.1f)" % player.stamina)
	_input_reset()
	await _seconds(2.5)
	_check("estamina recupera após 1 s", player.stamina > 99.0, "(%.1f)" % player.stamina)


func _test_jump_and_stamina() -> void:
	print("\n[Pulo]")
	await _place(Vector3(10, 0.05, 5))
	var y0 := player.global_position.y
	var top := y0
	player.input_state.jump_pressed = true
	for i in 60:
		await get_tree().physics_frame
		top = maxf(top, player.global_position.y)
	_check("altura do pulo ~0,9 m", absf((top - y0) - 0.9) < 0.12, "(%.2f m)" % (top - y0))
	_check("pulo gasta 20 de estamina", player.stamina < 95.0, "(%.1f)" % player.stamina)


func _test_stances() -> void:
	print("\n[Posturas]")
	await _place(Vector3(10, 0.05, 5))
	player.input_state.crouch_pressed = true
	await _frames(3)
	_check("agachar", player.stance == Player.Stance.CROUCH)
	var start := player.global_position
	player.input_state.touch_move = Vector2(0, 1)
	await _seconds(1.0)
	var d := start.distance_to(player.global_position)
	_check("agachado ~2 m/s", d > 1.6 and d < 2.1, "(%.2f m)" % d)
	_input_reset()
	player.input_state.prone_pressed = true
	await _frames(3)
	_check("deitar", player.stance == Player.Stance.PRONE)
	start = player.global_position
	player.input_state.touch_move = Vector2(0, 1)
	await _seconds(1.0)
	d = start.distance_to(player.global_position)
	_check("deitado ~0,8 m/s", d > 0.6 and d < 0.85, "(%.2f m)" % d)
	_input_reset()
	# Dentro do túnel de 0,9 m não pode levantar
	await _place(Vector3(-24, 0.05, -56))
	player._set_stance(Player.Stance.CROUCH)
	player._set_stance(Player.Stance.PRONE)
	await _frames(3)
	player.input_state.prone_pressed = true
	await _frames(3)
	_check("não levanta com teto baixo", player.stance == Player.Stance.PRONE)
	player.global_position = Vector3(10, 0.05, 5)
	await _frames(3)
	player._set_stance(Player.Stance.STAND)
	await _frames(3)
	_check("levanta em área livre", player.stance == Player.Stance.STAND)


func _test_vault() -> void:
	print("\n[Vault]")
	# Caixa de 1,2 m: centro z = -20, espessura 1 m (face em z = -19.5)
	await _place(Vector3(-24, 0.05, -18.9))
	player.input_state.jump_pressed = true
	await _frames(2)
	_check("inicia vault na caixa de 1,2 m", player._vaulting)
	await _seconds(0.7)
	_check("termina em cima da caixa", player.global_position.y > 1.1, "(y = %.2f)" % player.global_position.y)
	# Caixa de 1,6 m: não pode
	await _place(Vector3(-24, 0.05, -24.9))
	player.input_state.jump_pressed = true
	await _frames(2)
	_check("não faz vault em 1,6 m", not player._vaulting)
	await _seconds(1.0)


func _test_fall_damage() -> void:
	print("\n[Queda]")
	_check("fórmula: 4 m = 0 de dano", Player.fall_damage(4.0) == 0.0)
	_check("fórmula: 6 m = 20 de dano", is_equal_approx(Player.fall_damage(6.0), 20.0))
	# Topo da torre a 6 m; pisa fora da borda
	await _place(Vector3(-28.4, 6.05, -85))
	await _seconds(2.0)
	var lost := Player.MAX_HEALTH - player.health
	_check("cair da torre de 6 m tira ~20", lost > 15.0 and lost < 25.0, "(perdeu %.1f)" % lost)


func _test_rifle_hits() -> void:
	print("\n[Fuzil FA-7]")
	await _place(Vector3(0, 0.05, 0))
	player.weapon.switch_to(1)
	await _seconds(0.6)
	var dummy := _dummy_at(Vector3(0, 0, -10))
	_check("boneco a 10 m existe", dummy != null)
	player.input_state.touch_aim = true
	await _seconds(0.4)
	await _aim_at(dummy.global_position + Vector3(0, 1.16, 0))   # tronco
	player.input_state.touch_fire = true
	await _frames(2)
	player.input_state.touch_fire = false
	await _frames(3)
	_check("tronco a 10 m = 33 de dano", is_equal_approx(dummy.health, 67.0), "(vida %.1f)" % dummy.health)
	await _seconds(0.5)
	await _aim_at(dummy.global_position + Vector3(0, 1.63, 0))   # cabeça
	player.input_state.touch_fire = true
	await _frames(2)
	player.input_state.touch_fire = false
	await _frames(3)
	_check("tiro na cabeça derruba (33 × 4)", dummy.is_dead)
	# Queda de dano depois de 50 m: boneco a 100 m (trecho de projétil após 60 m).
	# O jogador vai para x = 2 para a linha de tiro passar entre os bonecos de 25 e 50 m.
	await _place(Vector3(2, 0.05, 0))
	var far := _dummy_at(Vector3(4, 0, -100))
	await _seconds(0.5)
	await _aim_at(far.global_position + Vector3(0, 1.2, 0))
	player.input_state.touch_fire = true
	await _frames(2)
	player.input_state.touch_fire = false
	await _seconds(0.3)
	_check("a 100 m: 33 × 0,75 = 24,75", is_equal_approx(far.health, 100.0 - 24.75), "(vida %.2f)" % far.health)
	_input_reset()


func _test_sniper_drop() -> void:
	print("\n[Sniper SR-90 — projétil com queda]")
	await _place(Vector3(0, 0.05, 0))
	player.weapon.switch_to(2)
	await _seconds(0.9)
	player.input_state.touch_aim = true
	await _seconds(0.5)
	var dummy := _dummy_at(Vector3(4, 0, -150))
	# Mirando no topo da cabeça a 150 m: a bala cai ~15 cm e acerta mais baixo
	await _aim_at(dummy.global_position + Vector3(0, 1.72, 0))
	player.input_state.touch_fire = true
	await _frames(2)
	player.input_state.touch_fire = false
	var flight_frames := 0
	while player.weapon.projectiles.active_count() > 0 and flight_frames < 60:
		await get_tree().physics_frame
		flight_frames += 1
	var t := flight_frames / float(Engine.physics_ticks_per_second)
	_check("bala leva tempo para chegar (~0,18 s a 150 m)", t > 0.12 and t < 0.3, "(%.3f s)" % t)
	_check("acertou e derrubou o boneco a 150 m", dummy.is_dead, "(vida %.1f)" % dummy.health)
	_check("ferrolho: não atira de novo na hora", player.weapon.state == WeaponController.State.CYCLING)
	_input_reset()


func _test_reload() -> void:
	print("\n[Recarga]")
	await _place(Vector3(10, 0.05, 5), 90.0)
	player.weapon.switch_to(0)
	await _seconds(0.6)
	var w := player.weapon
	w.mags[0] = 1
	player.input_state.touch_fire = true
	await _frames(2)
	player.input_state.touch_fire = false
	await _frames(15)   # recarga automática começa após o intervalo entre tiros (0,15 s)
	_check("pente vazio inicia recarga sozinho", w.state == WeaponController.State.RELOADING)
	_check("recarga vazia mais lenta (2,0 s)", is_equal_approx(w.reload_total, 2.0))
	await _seconds(2.1)
	_check("pente cheio após recarga", w.mags[0] == 15, "(%d)" % w.mags[0])


## Os eventos de toque chegam em coordenadas da JANELA; a Godot converte para a tela
## do jogo (1280x720 esticada). Aqui fazemos a conversão inversa.
func _to_window(pos: Vector2) -> Vector2:
	return get_viewport().get_final_transform() * pos


func _touch(index: int, pos: Vector2, pressed: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = index
	ev.position = _to_window(pos)
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _drag(index: int, pos: Vector2, relative: Vector2) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = index
	ev.position = _to_window(pos)
	ev.relative = get_viewport().get_final_transform().basis_xform(relative)
	Input.parse_input_event(ev)


## Simula o celular: tira os cliques de mouse das ações (como em Controles no Android)
## e usa toques na tela de verdade.
func _test_touch() -> void:
	print("\n[Toque na tela]")
	for action in InputMap.get_actions():
		for ev in InputMap.action_get_events(action):
			if ev is InputEventMouseButton:
				InputMap.action_erase_event(action, ev)
	var touch: TouchControls = null
	for c in level.get_children():
		if c is CanvasLayer:
			for cc in c.get_children():
				if cc is TouchControls:
					touch = cc
	touch.visible = true
	await _place(Vector3(10, 0.05, 5), 90.0)
	player.weapon.switch_to(1)
	await _seconds(0.6)
	var w := player.weapon
	var mag_before: int = w.mags[1]
	var size := touch.size
	# Joystick: toca na esquerda e arrasta para cima (frente)
	var start := player.global_position
	var joy := Vector2(220, size.y - 220)
	_touch(0, joy, true)
	await _frames(1)
	_drag(0, joy + Vector2(0, -60), Vector2(0, -60))
	await _seconds(0.6)
	_check("joystick move o jogador", start.distance_to(player.global_position) > 1.0,
		"(%.2f m)" % start.distance_to(player.global_position))
	_check("joystick NÃO atira", w.mags[1] == mag_before, "(pente %d)" % w.mags[1])
	# Arrastar na direita gira a câmera
	var yaw_before := player._yaw
	var look := Vector2(size.x * 0.6, size.y * 0.4)
	_touch(1, look, true)
	await _frames(1)
	_drag(1, look + Vector2(80, 0), Vector2(80, 0))
	await _frames(3)
	_check("arrastar na direita gira a câmera", absf(player._yaw - yaw_before) > 5.0,
		"(%.1f graus)" % absf(player._yaw - yaw_before))
	_check("arrastar a câmera NÃO atira", w.mags[1] == mag_before)
	_touch(1, look, false)
	_touch(0, joy, false)
	await _frames(3)
	# Botão ATIRAR
	var fire := Vector2(size.x - 205, size.y - 265)
	_touch(2, fire, true)
	await _seconds(0.3)
	_touch(2, fire, false)
	await _frames(3)
	_check("botão ATIRAR atira (rajada)", w.mags[1] < mag_before - 1, "(%d -> %d)" % [mag_before, w.mags[1]])
	# Botão PULAR
	var y0 := player.global_position.y
	var jump := Vector2(size.x - 95, size.y - 110)
	_touch(3, jump, true)
	await _frames(12)
	_touch(3, jump, false)
	_check("botão PULAR pula", player.global_position.y > y0 + 0.3)
