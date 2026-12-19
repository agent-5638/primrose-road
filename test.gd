# SPDX-License-Identifier: GPL-3.0-only

extends SceneTree

func walk(n,delta):
	n.look = Vector2.ZERO
	n.stick = delta.normalized()
	n._process(delta.length()/2.15)
	n.stick = Vector2.ZERO

func board(n):
	walk(n,Vector2(0,-3.1-n.target.z))
	walk(n,Vector2(-n.target.x,0))
	walk(n,Vector2(0,1.3))
	assert(n.state=="return")
	n._process(2.4)
	assert(not n.outside and not n.standing and is_zero_approx(n.door.rotation.y))

func journey(n):
	var passed = false
	for i in 1000:
		n._process(0.06)
		if abs(n.road-124)<0.2:
			assert(abs(n.doors[0].rotation.y)>1.55)
			passed = true
		if n.state=="arrived": break
	assert(passed and n.in_court and n.road==154)

func _initialize():
	var game = load("res://Ride.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.toggle_walk()
	assert(game.standing and game.pad.visible)
	var touch = InputEventScreenTouch.new()
	touch.index = 0
	touch.position = Vector2(187,500)
	touch.pressed = true
	game._input(touch)
	game.move_body(2,0)
	assert(is_equal_approx(game.eye.position.x,1.04))
	touch.index = 1
	touch.position = Vector2(680,330)
	game._input(touch)
	var swipe = InputEventScreenDrag.new()
	swipe.index = 1
	swipe.relative = Vector2(-870,-600)
	game._input(swipe)
	assert(game.look.x > 3.1 and game.look.y > 1.5)
	game.move_body(2,0)
	assert(game.eye.position.x < -1)
	touch.pressed = false
	game._input(touch)
	touch.index = 0
	game._input(touch)
	assert(game.stick.is_zero_approx())
	game.toggle_walk()
	game.move_body(2,0)
	assert(game.eye.position.length()<0.001)
	game.act("Sip tea")
	assert(game.sip > 0)
	game.act("Call coachman")
	game.act("Stop here")
	var distance = game.road
	game._process(4)
	assert(game.road == distance)
	game.act("Keep going")
	game._process(12)
	assert(game.state == "sighting")
	assert(game.team.size()==2)
	var initial = game.road
	for i in 150: game._process(0.02)
	assert(game.road>initial and game.cruise<0.25)
	for i in 2000: game._process(0.02)
	assert(game.road>35 and game.pony.position.x==33)
	game.act("Drive back")
	for i in 450: game._process(0.02)
	assert(game.state=="horse" and abs(game.road-33)<0.01)
	game.act("Keep going")
	game._process(3)
	game.act("Stop here")
	game._process(1)
	var halt = game.road
	game._process(1)
	assert(game.road==halt and halt>33)
	game.act("Buy for 50")
	assert(not game.owned)
	var tap = InputEventScreenTouch.new()
	tap.index = 0
	tap.position = game.eye.unproject_position(game.handle.global_position)
	assert(tap.position.y>88 and tap.position.y<615)
	tap.pressed = true
	game._input(tap)
	tap.pressed = false
	game._input(tap)
	assert(game.state=="exit")
	game._process(2.2)
	assert(game.outside and game.standing and not game.close_enough)
	game.act("Buy for 50")
	assert(game.coins == 80)
	walk(game,Vector2(0,0.12))
	assert(game.outside)
	walk(game,Vector2(-3.3,0))
	walk(game,Vector2(0,5.4))
	assert(game.target.z>2.5)
	walk(game,Vector2(11.6,0))
	assert(game.target.x>8)
	walk(game,Vector2(0,-5.7))
	walk(game,Vector2(-8.3,0))
	assert(game.target.z<-2.9 and abs(game.target.x)<0.05)
	game.act("Approach Iris")
	for i in 170:
		game._process(0.02)
	assert(game.close_enough)
	game.act("Stroke Iris")
	assert(game.state == "pet")
	game.act("Buy for 50")
	assert(game.owned and game.coins == 30)
	board(game)
	game._process(2.3)
	assert(not game.outside and not game.standing and game.state == "fork")
	assert(is_zero_approx(game.door.rotation.y))
	game.act("Visit town")
	game._process(3)
	assert(abs(game.pony.position.x-game.road)<1.2)
	game.face_iris()
	assert(abs(game.look.x)<0.4)
	game._process(20)
	assert(game.state == "shop")
	game.act("Ribbon · 8")
	game.act("Pastry · 5")
	assert(game.coins == 17)
	game.act("To the castle")
	journey(game)
	assert(abs(game.pony.position.x-game.road)<1.2)
	assert(game.state == "arrived" and game.road == 154)
	var direct = load("res://Ride.tscn").instantiate()
	root.add_child(direct)
	direct._process(12)
	direct.road = 38
	direct.act("Stop here")
	direct._process(2)
	direct.try_handle(direct.eye.unproject_position(direct.handle.global_position))
	direct._process(2.5)
	assert(direct.outside)
	direct.look = Vector2.ZERO
	direct.stick = Vector2(-1,0)
	for i in 51: direct._process(0.05)
	direct.stick = Vector2(0,-1)
	for i in 13: direct._process(0.05)
	assert(direct.close_enough and direct.pony.position.x == 33)
	board(direct)
	direct._process(3)
	direct.act("To the castle")
	journey(direct)
	assert(direct.state == "arrived" and direct.coins == 80)
	assert(direct.pony.position.x == 33)
	game.act("Find door")
	game._process(2)
	game.try_handle(game.eye.unproject_position(game.handle.global_position))
	game._process(3)
	assert(game.outside and game.state=="court")
	board(game)
	assert(game.state=="arrived")
	game.sound.stop()
	direct.sound.stop()
	await create_timer(0.5).timeout
	print("Routes passed")
	quit()
