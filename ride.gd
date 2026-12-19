# SPDX-License-Identifier: GPL-3.0-only

extends Node3D

const GOLD = "edb75c"
const WINE = "692441"
const WOOD = "421f32"
const SILK = "d45170"
const CREAM = "fff0cf"
const RAINBOW = ["ff4565","ff8936","ffda37","59da87","45bcff","8450de","ed74f2"]
var mats = {}
var sphere = SphereMesh.new()
var cube = BoxMesh.new()
var cylinders = {}
var coach = Node3D.new()
var eye = Camera3D.new()
var cup = Node3D.new()
var curls = Node3D.new()
var pony = Node3D.new()
var head = Node3D.new()
var village = Node3D.new()
var palace = Node3D.new()
var bar = HBoxContainer.new()
var line = Label.new()
var purse = Label.new()
var state = "ride"
var coins = 80
var owned = false
var goods = []
var road = 0.0
var clock = 0.0
var sip = 0.0
var look = Vector2.ZERO
var sound = AudioStreamPlayer.new()
var beat = 0
var dragging = false

func part(p,mesh,pos,size,color):
	var n = MeshInstance3D.new()
	p.add_child(n)
	n.mesh = mesh
	n.position = pos
	n.scale = size
	if not mats.has(color):
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(color)
		m.roughness = 0.72
		if color == GOLD:
			m.metallic = 0.32
			m.roughness = 0.33
		mats[color] = m
	n.material_override = mats[color]
	return n

func ball(p,x,y,z,a,b,c,col):
	return part(p,sphere,Vector3(x,y,z),Vector3(a,b,c)*2,col)

func box(p,x,y,z,a,b,c,col):
	return part(p,cube,Vector3(x,y,z),Vector3(a,b,c),col)

func tube(p,x,y,z,r,h,col,top=1.0):
	if not cylinders.has(top):
		var mesh = CylinderMesh.new()
		mesh.height = 1.0
		mesh.radial_segments = 16
		mesh.top_radius = top*0.5
		cylinders[top] = mesh
	return part(p,cylinders[top],Vector3(x,y,z),Vector3(2*r,h,2*r),col)

const GATE = 124.0
const ARRIVAL = 154.0
const STONE = "c1ac92"
const TRIM = "ebd6ae"
const TILE = "30496b"
const GLASS = "263749"
var doors = []
var fountains = []
var in_court = false
var castle_view = false
var lean = 0.0
var stage = 0

func turret(x,z,r,h):
	tube(palace,x,h/2,z,r,h,STONE)
	for y in [0.6,h*0.52,h-0.7,h]:
		tube(palace,x,y,z,r*1.065,0.31,TRIM)
	for j in 8:
		var a = j*PI/4
		for y in [h*0.36,h*0.77]:
			var px = x+r*cos(a)
			var pz = z+r*sin(a)
			box(palace,px,y,pz,0.13,1.93,0.65,GLASS).rotation.y = -a
			box(palace,px,y-1,pz,0.35,0.14,0.9,TRIM).rotation.y = -a
	tube(palace,x,h+r*1.1,z,r*1.28,r*2.2,TILE,0.02)
	for j in 3:
		tube(palace,x,h+r*0.58*j,z,r*(1.3-j*0.33),0.14,GOLD)
	tube(palace,x,h+2.2*r+0.8,z,0.056,2.1,GOLD)
	ball(palace,x,h+2.2*r+1.9,z,0.15,0.15,0.15,GOLD)
	box(palace,x+1,h+2.2*r+1.24,z,2,0.85,0.07,WINE)

func banner(x,y,z):
	box(palace,x,y,z,0.12,3.8,1.48,WINE)
	for s in [-1,1]:
		box(palace,x-0.08,y,z+s*0.67,0.06,3.8,0.07,GOLD)
	box(palace,x-0.095,y,z,0.08,0.75,0.75,GOLD).rotation.x = PI/4
	box(palace,x-0.1,y+1.92,z,0.18,0.16,1.9,GOLD)

var hall = Node3D.new()
var leaves = []
var opened = false
var zone = ""
var fitting = false
var gown = "Rose"
var silk = StandardMaterial3D.new()
var overskirt = StandardMaterial3D.new()
var reflection = Node3D.new()
var trims = {}
var saved_view = Vector2.ZERO
var saved_pos = Vector3.ZERO
const FABRICS = {"Rose":["ab305a","eb879c"],"Sapphire":["183c88","599ce8"],"Jade":["135952","45b397"],"Lilac":["6f418c","bc90d8"]}
const PANEL = "542e26"

func glow(x,y,z,reach):
	var lamp = OmniLight3D.new()
	hall.add_child(lamp)
	lamp.position = Vector3(x,y,z)
	lamp.light_color = Color("ffe0b6")
	lamp.light_energy = 1.24
	lamp.omni_range = reach

func rug(x,z,w,d,col):
	for i in 3:
		box(hall,x,0.023+0.006*i,z,w-i*0.16,0.012,d-i*0.16,[WOOD,GOLD,col][i])

func rooms():
	add_child(hall)
	hall.position = Vector3(ARRIVAL,1.8,0)
	box(hall,26.6,-0.17,0,20.8,0.34,33,"bb987a")
	box(hall,26.6,6.14,0,21,0.28,33,"59332c")
	box(hall,37,3,0,0.4,6,33,STONE)
	for j in 20:
		box(hall,17+j,0.005,0,0.025,0.01,33,"826244")
	for s in [-1,1]:
		var leaf = Node3D.new()
		hall.add_child(leaf)
		leaves.append(leaf)
		leaf.position = Vector3(16,0,s*2.8)
		box(leaf,0,2.7,-s*1.4,0.32,5.4,2.8,PANEL)
		for y in [1.32,3.98]:
			box(leaf,0,y,-s*1.4,0.38,2.21,2.35,GOLD)
			box(leaf,0,y,-s*1.4,0.41,2.10,2.24,WOOD)
			box(leaf,0,y,-s*1.4,0.45,0.78,0.78,GOLD).rotation.x=PI/4
			box(leaf,0,y,-s*1.4,0.46,0.59,0.59,WINE).rotation.x=PI/4
		for z in [0.09,2.71]:
			box(leaf,0,2.7,-s*z,0.42,5.4,0.09,GOLD)
		ball(leaf,-0.31,1.47,-s*2.4,0.14,0.16,0.14,GOLD)
		box(hall,16.25,3,s*9.68,0.5,6,13.76,STONE)
		box(hall,26.5,3,s*16.5,21,6,0.35,PANEL)
		for j in 2:
			var x = [19.5,32][j]
			var w = [7,10][j]
			box(hall,x,3,s*6,w,6,0.3,"c8aa89")
			for y in [0.32,1.31,5.74]:
				box(hall,x,y,s*6,w,0.14,0.43,GOLD)
		box(hall,25,5.25,s*6,4,1.5,0.4,PANEL)
		box(hall,25,5.18,s*5.77,3.97,0.12,0.12,GOLD)
		for x in [20,22.9,27.1,31,34.8]:
			tube(hall,x,3,s*5.55,0.29,6,CREAM)
			for y in [0.31,5.71]:
				tube(hall,x,y,s*5.55,0.43,0.48,GOLD)
		for x in [19,28,34]:
			box(hall,x,5.94,0,0.24,0.22,32,GOLD)
		for x in [20,30,34]:
			box(hall,x,3.55,s*5.8,1.17,3.22,0.09,WINE)
			box(hall,x,3.55,s*5.7,0.69,0.69,0.1,GOLD).rotation.z=PI/4
	box(hall,16,5.71,0,0.5,0.65,5.7,TRIM)
	rug(26,0,19,4,WINE)
	for x in [21,29,34]:
		glow(x,3.9,0,8)
		tube(hall,x,5.34,0,0.041,1.34,GOLD)
		tube(hall,x,4.64,0,0.94,0.14,GOLD)
		for i in 10:
			var a = TAU*i/10
			ball(hall,x+0.86*cos(a),4.85,0.86*sin(a),0.083,0.25,0.083,"fff4b1")
	# Throne and canopy.
	for j in 3:
		box(hall,35,0.11+j*0.18,0,3.5-j*0.48,0.2,5-j*0.7,TRIM)
	box(hall,35.9,2,0,0.39,3,2,GOLD)
	box(hall,35.68,2,0,0.18,2.64,1.72,WINE)
	box(hall,35.22,0.88,0,1.35,0.67,1.95,WINE)
	for s in [-1,1]:
		box(hall,35.12,1.36,s*0.92,1.44,0.2,0.23,GOLD)
		ball(hall,34.4,1.45,s*0.92,0.16,0.16,0.16,GOLD)
		ball(hall,36,3.2,s*2.35,0.48,3.2,0.87,WINE)
	# Private chambers.
	rug(25,-11,8,8,"9c5061")
	glow(25,3.1,-13.7,7.6)
	glow(31,3,-10,8)
	glow(19,3,-11,7)
	box(hall,31.9,0.39,-12,4.2,0.78,5,PANEL)
	box(hall,31.9,0.91,-12,4.25,0.34,5,CREAM)
	box(hall,31.9,1.11,-11.3,4.34,0.18,3.68,"ba526d")
	box(hall,31.9,4.3,-12,4.55,0.26,5.3,WINE)
	for s in [-1,1]:
		ball(hall,31.9+s,1.19,-13.65,0.92,0.26,0.6,CREAM)
		for z in [-9.55,-14.45]:
			tube(hall,31.9+s*2.08,2.23,z,0.105,4.5,GOLD)
			ball(hall,31.9+s*2.08,4.57,z,0.18,0.18,0.18,GOLD)
			ball(hall,31.9+s*2.08,2.43,z,0.33,1.92,0.29,"b4596b")
		box(hall,25+s*2.29,1.95,-15.58,2,3.9,1.24,PANEL)
		for k in [-1,1]:
			box(hall,25+s*2.29+k*0.47,1.96,-14.92,0.89,3.62,0.13,"88503c")
			ball(hall,25+s*2.29+k*0.15,1.94,-14.8,0.065,0.065,0.065,GOLD)
		box(hall,25+s*2.29,3.93,-15.58,2.14,0.15,1.39,GOLD)
	box(hall,25,1.77,-15.74,2.78,3.54,0.17,GOLD)
	box(hall,25,1.77,-15.6,2.56,3.34,0.15,"405365")
	for j in 5:
		ball(hall,25+(j-2)*0.27,3.56,-15.66,0.14,0.22+0.16*sin(j*PI/4),0.11,GOLD)
	for x in [17.5,19,20.5]:
		box(hall,x,2.5,-15.9,1.36,3.9,0.14,"96bbcd")
		box(hall,x,2.6,-15.78,1.36,0.06,0.12,TRIM)
	for j in 3:
		box(hall,18.9,0.38+j*0.42,-12,3.36,0.4,1.26,PANEL)
		ball(hall,18.9,0.38+j*0.42,-11.29,0.07,0.07,0.07,GOLD)
	# Library.
	rug(25,11,12,8,"285255")
	for x in [20,26,32]:
		glow(x,3.6,11,8)
		box(hall,x,2.28,15.78,5.84,4.56,1,PANEL)
		for j in 6:
			box(hall,x,0.21+j*0.71,15.4,5.82,0.1,0.88,"8c5534")
			for k in 21:
				var h = randf_range(0.39,0.61)
				box(hall,x-2.58+k*0.255,0.26+j*0.71+h/2,15.25,0.23,h,0.45,[WINE,TILE,"416956","936036"].pick_random())
	tube(hall,25,0.6,11.5,0.38,1.2,PANEL)
	tube(hall,25,1.16,11.5,1.83,0.15,PANEL)
	box(hall,25,1.28,10.38,1,0.1,0.69,CREAM)
	box(hall,25,1.34,10.38,0.035,0.025,0.69,WOOD)
	for x in [24,26]:
		tube(hall,x,1.48,11.35,0.08,0.55,CREAM)
		ball(hall,x,1.83,11.35,0.05,0.13,0.05,"ffbd5b")
	princess()
	batch_castle(hall)
	hall.hide()

func princess():
	hall.add_child(reflection)
	reflection.position = Vector3(25,0.14,-15.08)
	reflection.scale = Vector3.ONE*1.24
	var p = reflection
	var skin = "e9ad83"
	ball(p,1e-4,1.79,-0.096,0.235,0.285,0.184,"88411c")
	tube(p,0,1.55,0,0.076,0.23,skin)
	ball(p,0,1.79,0,0.186,0.236,0.184,skin)
	ball(p,0,1.761,0.178,0.019,0.022,0.012,skin)
	ball(p,0,1.698,0.168,0.046,0.012,0.012,"a94a55")
	tube(p,0,2,0,0.151,0.06,GOLD)
	for j in range(-2,3):
		tube(p,j*0.061,2.06,0.102,0.038,0.16-abs(j)*0.032,GOLD,0)
		ball(p,j*0.061,2.14-abs(j)*0.016,0.102,0.015,0.015,0.015,CREAM)
	for s in [-1,1]:
		ball(p,s*0.074,1.812,0.165,0.03,0.031,0.016,"383133")
		ball(p,s*0.074,1.826,0.178,0.009,0.009,0.009,CREAM)
		ball(p,s*0.077,1.862,0.153,0.048,0.009,0.012,"6e351d")
		ball(p,s*0.094,1.957,0.114,0.124,0.061,0.08,"ae5a22").rotation.z = -s*0.44
		for j in 4:
			ball(p,s*(0.187+j*0.012),1.69,0.023-j*0.027,0.049,0.289,0.089,["c27939","a45a29","89411e","793d1b"][j]).rotation.z=s*0.12
		ball(p,s*0.261,1.42,0,0.132,0.14,0.148,SILK).material_override=overskirt
		beam(p,Vector3(s*0.29,1.39,0),Vector3(s*0.335,1.14,0.05),0.073,SILK).material_override=silk
		beam(p,Vector3(s*0.335,1.14,0.05),Vector3(s*0.096,1.03,0.23),0.057,CREAM)
		ball(p,s*0.062,1.034,0.238,0.081,0.05,0.04,CREAM)
	tube(p,0,1.29,0,0.169,0.43,SILK,1.39).material_override=silk
	tube(p,0,1.1,0,0.201,0.061,GOLD)
	tube(p,0,0.56,0,0.709,1.06,SILK,0.25).material_override=silk
	for j in 20:
		var a = j*TAU/20
		var fold = ball(p,0.43*sin(a),0.54,0.43*cos(a),0.107,0.57,0.098,SILK)
		fold.rotation = Vector3(-0.45,a,0)
		fold.material_override = overskirt if j%4==0 else silk
	tube(p,0,0.064,0,0.745,0.064,GOLD)
	for j in 13:
		var a = (j-6)*0.194
		ball(p,0.235*sin(a),1.43+0.048*abs(a),0.237*cos(a),0.017,0.017,0.017,CREAM)
	for style in FABRICS:
		var trim = Node3D.new()
		trims[style] = trim
		p.add_child(trim)
	for i in 16:
		var a = TAU*i/16
		var petal = ball(trims.Rose,0.326*sin(a),0.79,0.326*cos(a),0.091,0.31,0.044,SILK)
		petal.rotation = Vector3(-0.49,a,0)
		petal.material_override = overskirt
		ball(trims.Rose,0.483*sin(a),0.52,0.483*cos(a),0.024,0.024,0.024,CREAM)
		for j in 3:
			var h = 0.18+j*0.26
			var r = 0.725-0.50*h
			var star = box(trims.Sapphire,r*sin(a),h,r*cos(a),0.038,0.038,0.018,GOLD)
			star.rotation = Vector3(-0.42,a,PI/4)
		var leaf = ball(trims.Jade,0.535*sin(a),0.43,0.535*cos(a),0.09,0.36,0.033,GOLD)
		leaf.rotation = Vector3(-0.55,a,0.27)
	for j in 3:
		var r = 0.744-0.114*j
		tube(trims.Lilac,0,0.18+0.22*j,0,r,0.24,SILK,0.79).material_override=overskirt
		tube(trims.Lilac,0,0.07+0.22*j,0,r,0.026,CREAM)
	for side in [-1,1]:
		ball(trims.Sapphire,side*0.24,1.42,0.11,0.046,0.047,0.053,GOLD)
		ball(trims.Jade,side*0.109,1.093,0.225,0.114,0.062,0.05,GOLD).rotation.z=side*0.35
		ball(trims.Lilac,side*0.296,1.36,0,0.15,0.169,0.148,SILK).material_override=overskirt
	change_gown("Rose")

func change_gown(choice):
	gown = choice
	for style in trims: trims[style].visible = choice == style
	silk.albedo_color = Color(FABRICS[choice][0])
	overskirt.albedo_color = Color(FABRICS[choice][1])
	silk.roughness = 0.43
	overskirt.roughness = 0.36

func palace_block(x,z):
	var a = absf(z)
	if x<10.5: return false
	if x<16.45:
		if a>4.54: return true
		if x>15.46 and (not opened or abs(leaves[0].rotation.y)<1.4 or a>2.31): return true
		return false
	if x<19.2 and a>2.31 and a<3.19: return true
	if x<16.97 and a>2.31: return true
	if a>15.82: return true
	if absf(a-6)<0.89 and (x<23.55 or x>26.45): return true
	if a>4.9 and a<6.56 and (x<23.55 or x>26.45): return true
	if a<3 and x>32.8: return true
	if z<-8.98 and x>29.15 and x<34.75: return true
	if z<-14.15 and x>21 and x<29: return true
	if x<21 and x>16.9 and absf(z+12)<1.1: return true
	if z>14.46 or Vector2(x-25,z-11.5).length()<2.26: return true
	return false

func room_info():
	var x = target.x
	var z = target.z
	var here = "court"
	if x>10.42: here = "steps"
	if x>12.75 and not opened: here = "entry"
	if x>15.85: here = "hall"
	if x>31 and abs(z)<3.35: here = "throne"
	if z<-6.3 and x>16: here = "suite"
	if z>6.3 and x>16: here = "library"
	if here == zone: return
	zone = here
	focus_button.visible = owned and x<11
	match zone:
		"court": menu("Fountain court   ·   Climb the palace stairs.",["Again"])
		"steps": menu("The palace steps" if not opened else "The palace entrance",[])
		"entry": menu("Tap the double doors to enter.",["Open doors"])
		"hall": menu("Great hall   ·   Bedroom to the left, library to the right.",["My room","Library","Throne"])
		"throne": menu("The royal throne",["My room","Library","Exit"])
		"suite": menu("Your bedroom   ·   "+gown+" gown",["Change dress","Great hall"])
		"library": menu("Royal library",["Read book","Great hall"])

func aim_at(x,z):
	look = Vector2(atan2(target.x-x,target.z-z),0.08)

func room_action(action):
	if action=="Open doors" and zone=="entry":
		opened = true
		chime(154)
		room_info()
	elif action=="Change dress" and zone=="suite":
		fitting = true
		saved_pos = target
		saved_view = look
		target = Vector3(25,1.8,-11.44)
		look = Vector2(0,-0.032)
		stick = Vector2.ZERO
		touch_move = -1
		touch_view = -1
		dragging = false
		pad.hide()
		curls.hide()
		menu("Dressing mirror   ·   "+gown,["Rose","Sapphire","Jade","Lilac","Done"])
	elif fitting and FABRICS.has(action):
		change_gown(action)
		line.text = "Dressing mirror   ·   "+gown
		chime(660)
	elif fitting and action=="Done":
		fitting = false
		target = saved_pos
		look = saved_view
		pad.show()
		curls.show()
		zone = ""
		room_info()
	elif action=="Read book":
		menu("“At dusk, the rainbow mare follows the river home.”",["Great hall"])
	elif action=="My room": aim_at(25,-6)
	elif action=="Library": aim_at(25,6)
	elif action=="Great hall": aim_at(25,0)
	elif action=="Throne": aim_at(35,0)
	elif action=="Exit": aim_at(16,0)


func castle():
	palace.position = Vector3.ZERO
	# Bridge, parapets and entrance towers.
	box(palace,111,0.012,0,22,0.012,66,"426d79")
	box(palace,112,0.02,0,24,0.07,13.4,"968375")
	for side in [-1,1]:
		box(palace,111,0.51,side*6.54,22,1,0.68,STONE)
		box(palace,111,1.03,side*6.54,22,0.18,0.84,TRIM)
		for j in 6:
			var x = 101+j*3.9
			box(palace,x,0.74,side*6.54,0.96,1.46,0.94,TRIM)
			ball(palace,x,1.65,side*6.54,0.29,0.32,0.29,GOLD)
		turret(GATE,side*9.8,3.6,15)
		turret(GATE,side*26,4.2,18)
		box(palace,GATE,4.4,side*18,3.8,8.8,16,STONE)
		box(palace,GATE,8.75,side*18,4,0.4,16,TRIM)
		for j in 10:
			box(palace,GATE,9.44,side*(11.2+j*1.56),3.7,1.25,0.91,STONE)
		banner(120.34,7.3,side*9.8)
		var hinge = Node3D.new()
		palace.add_child(hinge)
		hinge.position = Vector3(GATE,0,side*6.12)
		doors.append(hinge)
		for j in 9:
			box(hinge,0,3.35,-side*(0.34+j*0.68),0.36,6.7,0.665,"633e2e")
		for y in [0.4,2.8,5.8]:
			box(hinge,-0.21,y,-side*3.06,0.09,0.28,6.12,"342a2b")
			for j in 6:
				ball(hinge,-0.29,y,-side*(0.49+j),0.08,0.08,0.08,GOLD)
		box(hinge,-0.29,3.55,-side*0.55,0.09,0.63,0.63,GOLD).rotation.x=PI/4
		# Courtyard galleries, recessed windows and colonnades.
		box(palace,148,5,side*22,48,10,5,STONE)
		box(palace,148,10.5,side*22,48,1.4,6,TILE)
		for y in [0.48,5.2,9.83]:
			box(palace,148,y,side*19.25,47,0.32,0.64,TRIM)
		for j in 12:
			var x = 128+3.6*j
			box(palace,x,2.4,side*19.4,2.26,4.8,0.4,GLASS)
			box(palace,x,7.45,side*19.4,1.29,2.7,0.4,GLASS)
			box(palace,x,7.45,side*19.16,0.08,2.7,0.08,GOLD)
			tube(palace,x+1.8,2.65,side*18.7,0.34,5.3,TRIM)
		for x in [136,154]:
			var z = side*11.7
			tube(palace,x,0.32,z,2.5,0.62,TRIM)
			tube(palace,x,0.65,z,2.26,0.05,"528e9c")
			tube(palace,x,1.32,z,0.45,1.46,TRIM,0.5)
			tube(palace,x,2,z,0.53,0.42,TRIM,2.6)
			ball(palace,x,2.43,z,0.31,0.32,0.31,GOLD)
			for k in 8:
				var a = k*PI/4
				var stream = ball(palace,x+1.32*cos(a),1.42,z+1.32*sin(a),0.049,0.79,0.049,"82c6d6")
				fountains.append(stream)
		for x in [131,145,163]:
			for z in [8,15]:
				tube(palace,x,0.45,side*z,0.73,0.9,"a26551",1.24)
				tube(palace,x,2.3,side*z,1.12,4.1,"315640",0.04)
		turret(169,side*17,4.3,18)
		turret(170,side*6.9,2.8,16)
		banner(167,7,side*6.9)
	# Voussoirs follow a true semicircle over the moving leaves.
	for i in 25:
		var a = (i+0.5)*PI/25
		var z = 6.54*cos(a)
		var y = 6.7+6.54*sin(a)
		box(palace,124,y,z,5.3,1.04,0.86,TRIM).rotation.x = PI/2-a
		box(palace,124,(y+14.2)/2,z,4.88,14.2-y,0.89,STONE)
	# Raised iron grille and the royal crest.
	for i in range(-10,11):
		var z = i*0.55
		var h = sqrt(36-z*z)
		box(palace,123.5,6.65+h*0.5,z,0.13,h+0.2,0.13,"43353a")
	for y in [6.8,8.5,10.2]:
		box(palace,123.49,y,0,0.22,0.18,2*sqrt(36-pow(y-6.7,2)),"43353a")
	box(palace,123.24,9.3,0,0.22,2.4,2.4,GOLD).rotation.x=PI/4
	box(palace,123.10,9.3,0,0.16,2.05,2.05,WINE).rotation.x=PI/4
	for j in range(-2,3):
		box(palace,122.97,9.28,j*0.29,0.12,0.63+0.3*cos(j*PI),0.29,GOLD)
	box(palace,124,14.25,0,5.5,0.47,15,TRIM)
	for i in range(-4,5):
		box(palace,124,15,i*1.55,4.7,1.34,0.93,STONE)
	# Main hall and broad entrance stairs.
	box(palace,149,0.024,0,50,0.065,42,"ab9885")
	for i in 24:
		box(palace,125+i*2,0.061,0,0.041,0.006,39,"837263")
	for i in range(-9,10):
		box(palace,149,0.062,2*i,50,0.007,0.036,"837263")
	box(palace,181,11.93,0,21,8.14,39,STONE)
	for end in [-1,1]:
		box(palace,181,4,18*end,21,8,3,STONE)
	box(palace,175,16.3,0,10,1.5,40,TILE)
	var first = palace.get_child_count()
	turret(177,0,5.7,15)
	for i in range(first,palace.get_child_count()):
		palace.get_child(i).position.y += 8
	for i in range(-6,7):
		for h in [4.1,9.5,13.7]:
			if h<6 and abs(i)<=1: continue
			box(palace,170.45,h,i*2.85,0.34,2.87,1.38,GLASS)
			box(palace,170.21,h,i*2.85,0.12,2.87,0.12,GOLD)
			box(palace,170.21,h+0.36,i*2.85,0.12,0.11,1.38,GOLD)
	for i in 8:
		box(palace,165+i*0.42,0.15+i*0.21,0,0.46,0.28,9.8,TRIM)
	box(palace,169.25,0.9,0,2.3,1.8,9.8,TRIM)
	for i in 8:
		box(palace,165+i*0.42,0.13+i*0.105,0,0.46,0.26+0.21*i,9.75,STONE)
		box(palace,165+i*0.42,0.30+i*0.21,0,0.46,0.035,3.8,WINE)
	box(palace,169.2,1.82,0,2.4,0.036,3.8,WINE)
	box(palace,169.5,8,0,2,0.68,9.9,TRIM)
	banner(169,10.5,0)
	batch_castle(palace)
	rooms()

func batch_castle(container):
	var buckets = {}
	for n in container.get_children():
		if n is MeshInstance3D and not n in fountains:
			var key = [n.mesh,n.material_override,int(n.position.x/16)]
			if not buckets.has(key): buckets[key] = []
			buckets[key].append(n)
	for nodes in buckets.values():
		if nodes.size()<3: continue
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = nodes[0].mesh
		mm.instance_count = nodes.size()
		var batch = MultiMeshInstance3D.new()
		batch.material_override = nodes[0].material_override
		for i in nodes.size():
			mm.set_instance_transform(i,nodes[i].transform)
			nodes[i].free()
		batch.multimesh = mm
		container.add_child(batch)

func approach_castle(dt):
	hall.visible = road > 88
	if opened:
		leaves[0].rotation.y = move_toward(leaves[0].rotation.y,PI/2,1.4*dt)
		leaves[1].rotation.y = -leaves[0].rotation.y
	reflection.visible = fitting
	eye.environment.fog_density = 0.003 if in_court and target.x>16 else 0.018
	reflection.rotation.y = 0.12*sin(clock*1.6) if fitting else 0
	var opening = smoothstep(97,115,road)
	doors[0].rotation.y = opening*PI/2
	doors[1].rotation.y = -opening*PI/2
	if state != "home": return
	if stage == 0 and road >= 85:
		stage = 1
		castle_view = true
		menu("The royal bridge",["Sip tea"])
	if stage == 1 and road >= 118:
		stage = 2
		menu("Through the gatehouse",["Sip tea"])
	if stage == 2 and road >= 133:
		stage = 3
		menu("The fountain court",["Sip tea"])
	if castle_view:
		look.x = lerp_angle(look.x,-PI/2,1-exp(-2.2*dt))
		look.y = lerpf(look.y,0.38,1-exp(-2.2*dt))
	if road >= ARRIVAL:
		road = ARRIVAL
		state = "arrived"
		in_court = true
		castle_view = false
		menu("Welcome home! Tap the gold handle to step out.",["Find door","Again"])


func ready_world():
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var sky_noise = FastNoiseLite.new()
	sky_noise.frequency = 0.023
	sky_noise.fractal_octaves = 6
	var atmosphere = ShaderMaterial.new()
	atmosphere.shader = Shader.new()
	atmosphere.shader.code = """
shader_type sky;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;
void sky(){
 float h = max(0.0,EYEDIR.y);
 vec2 p = EYEDIR.xz/(h+0.07)*0.084;
 float density = texture(clouds,p).r*0.77+texture(clouds,p*3.1).r*0.23;
 vec3 air = mix(vec3(0.65,0.70,0.73),vec3(0.17,0.31,0.47),sqrt(h));
 vec3 mist = mix(vec3(0.53,0.59,0.64),vec3(0.9,0.85,0.76),smoothstep(0.42,0.77,density));
 COLOR = mix(air,mist,smoothstep(0.38,0.61,density)*smoothstep(0.01,0.25,h));
}"""
	atmosphere.set_shader_parameter("clouds",ImageTexture.create_from_image(sky_noise.get_seamless_image(512,512)))
	sky.sky_material = atmosphere
	env.sky = sky
	env.fog_sky_affect = 0.18
	env.background_color = Color("98dbff")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff0fb")
	env.ambient_light_energy = 0.32
	env.fog_enabled = true
	env.fog_light_color = Color("a0a9a7")
	env.fog_density = 0.018
	eye.environment = env
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-31,-39,0)
	sun.light_color = Color("fff0ce")
	sun.light_energy = 0.24
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 23
	seed(238)
	meadow_detail()
	box(self,28,0,0,144,0.03,4.2,"977653")
	seed(78)
	for i in range(-4,17):
		var x = i*6
		ball(self,x,-1,-34,11,randf_range(4,11),9,["526e65","607970","51675f"][i%3])
		
		for j in 2:
			var z = -randf_range(11,24)
			if abs(x+j*3-83)<8 or abs(x+j*3-118)<8: z -= 10
			tube(self,x+j*3,1.6,z,0.26,3.2,"865444",0.6)
			var col = ["425c35","855461","795941","335641"].pick_random()
			for branch in [-1,1]:
				tube(self,x+j*3+branch*0.51,2.77,z,0.14,2.1,"684638",0.31).rotation.z = -branch*0.61
			for k in 22:
				var a = k*TAU/22
				var shade = Color(col).lightened((k%4)*0.043).to_html(false)
				var h = randf_range(2.84,5.25)
				var r = randf_range(0.46,0.97)
				ball(self,x+j*3+2.16*cos(a),h,z+1.86*sin(a),r,r*0.76,r,shade)
			for k in 6:
				var a = k*TAU/6
				ball(self,x+j*3+1.67*cos(a),3.7+0.54*sin(k*3.4),z+1.3*sin(a),1.13,1.14,1.21,col)
			for k in 3:
				ball(self,x+j*3+k-1,3.5+sin(k*1.6),z,1.6,1.8,1.5,col)
		for j in 8:
			var fx = x+randf()*6
			var fz = -randf_range(2.4,3.8)
			ball(self,fx,0.12,fz,0.22,0.15,0.21,"679642")
			for k in 3:
				ball(self,fx+0.13*k-0.13,0.22+randf()*0.08,fz,0.031,0.028,0.031,["fff5cd","ff6596","ffc52e"].pick_random())
	for place in [village,palace]:
		add_child(place)
		place.position = Vector3(83,0,-13)
	for i in range(-2,3):
		var x = 4*i
		box(village,x,1.7,3,3.9,3.4,4,["eca374","fac89a","ffebbf"][abs(i)])
		box(village,x,3.55,3,3.7,3.7,4.2,WINE).rotation.z = PI/4
		box(village,x,1,5,1,2,0.1,WOOD)
		for j in 9:
			box(village,x-1.6+j*0.4,2.4,5.5,0.4,0.18,1.6,CREAM if j%2 else SILK).rotation.x = 0.3
	castle()
	village.hide()

var standing = false
var target = Vector3.ZERO
var focus_button = Button.new()
var walk_button = Button.new()
var pad = Panel.new()
var thumb = Panel.new()
var stick = Vector2.ZERO
var touch_move = -1
var touch_view = -1
var legs = []
var tail = Node3D.new()
var stride = 0.0
var sway = 0.0

# Sweep an elliptical cross section along each lock of hair.
func lock_mesh(parent, points, radii, color):
	var surface = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in points.size():
		for j in 10:
			var a = TAU*j/10
			surface.add_vertex(points[i]+Vector3(cos(a),0,0.65*sin(a))*radii[i])
			if i:
				var u = (i-1)*10+j
				var v = (i-1)*10+(j+1)%10
				for idx in [u,u+10,v,v,u+10,v+10]:
					surface.add_index(idx)
	surface.generate_normals()
	var n = part(parent,surface.commit(),Vector3.ZERO,Vector3.ONE,color)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED

func hair():
	# A continuous opaque curtain behind the individual curled highlights.
	for side in [-1,1]:
		var surf = SurfaceTool.new()
		surf.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 65:
			var v = i/64.0
			for j in 49:
				var u = j/48.0
				var a = 12*v+u*2.7
				var x = 0.302+u*0.43+0.021*sin(a)+0.011*cos(19*v+u*6)
				var z = -0.37+0.013*cos(a)+0.004*sin(j*0.95+v*5)
				var gold = 0.35+0.14*cos(22*v+u*5)+0.15*sin(j*0.96)+0.12*sin(j*2.7)
				surf.set_color(Color("482213").lerp(Color("ca7737"),gold).darkened(u*0.68))
				surf.add_vertex(Vector3(side*x,0.42-0.84*v,z))
				if i and j:
					var k = i*49+j
					for idx in [k-50,k-1,k,k-50,k,k-49]:
						surf.add_index(idx)
		var mass = part(curls,surf.commit(),Vector3.ZERO,Vector3.ONE,"582f1c")
		var mat = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mass.material_override = mat
		mass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for j in 26:
			var points = []
			var radii = []
			for i in 65:
				var v = i/64.0
				var u = j/100.0
				var a = 12*v+u*2.7
				var x = 0.286+0.51*u+0.020*sin(a)+0.010*cos(19*v+u*6)
				points.append(Vector3(side*x,0.42-0.84*v,-0.345+0.008*cos(a)+0.003*sin(j)))
				radii.append(0.0052+0.0015*sin(j*4.3))
			lock_mesh(curls,points,radii,["763619","a95928","b06426","dc9451","8c4220","bd7331","904521"][j%7])

var door = Node3D.new()
var outside = false
var crossing = 0.0
var close_enough = false
var walking_to_iris = false
var wheels = []

func exterior():
	coach.add_child(door)
	door.position = Vector3(-0.55,0,-1.22)
	box(door,0.55,-0.83,0,1.1,0.78,0.12,WOOD)
	box(door,0.55,-0.46,0,1.1,0.075,0.21,"864733")
	for side in [-1,1]:
		box(door,0.55,-0.82,side*0.071,0.96,0.56,0.018,GOLD)
		box(door,0.55,-0.82,side*0.085,0.92,0.52,0.016,WINE)
		box(door,0.55,-0.82,side*0.10,0.18,0.18,0.016,GOLD).rotation.z = PI/4
		box(door,0.93,-0.55,side*0.11,0.16,0.032,0.04,GOLD)
		box(coach,0,1.12,0,4.36,0.045,2.7,GOLD)
		box(coach,0,1.19,0,4.29,0.105,2.62,WOOD)
		for end in [-1,1]:
			var wheel = Node3D.new()
			coach.add_child(wheel)
			wheel.position = Vector3(end*1.49,-1.07,side*1.38)
			wheels.append(wheel)
			for i in 24:
				var a = TAU*i/24
				box(wheel,0.59*cos(a),0.59*sin(a),0,0.092,0.17,0.115,"372723").rotation.z = a
				if i%2 == 0:
					box(wheel,0.29*cos(a),0.29*sin(a),0,0.59,0.045,0.05,"805034").rotation.z = a
			tube(wheel,0,0,0,0.128,0.22,GOLD).rotation.x = PI/2
	for i in 2:
		box(coach,0,-1.33-i*0.18,-1.39-i*0.3,1.09,0.083,0.31,"70452d")
		box(coach,0,-1.33-i*0.18,-1.55-i*0.3,1.09,0.039,0.022,GOLD)

var driver = Node3D.new()
var team = []
var handle = Node3D.new()
var tap_start = Vector2(-500,-500)
var reverse_to = 0.0
var door_view = false
var cruise = 3.0

func beam(parent,a,b,r,color):
	var n = tube(parent,0,0,0,r,a.distance_to(b),color)
	n.position = (a+b)*0.5
	n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())
	return n

func hitch():
	door.add_child(handle)
	handle.position = Vector3(0.52,-0.53,0.19)
	tube(handle,0,0,-0.052,0.089,0.068,"855226").rotation.x = PI/2
	ball(handle,0,0,0,0.065,0.065,0.055,GOLD)
	box(handle,-0.102,0,0.028,0.204,0.048,0.052,GOLD)
	ball(handle,-0.201,0,0.028,0.041,0.041,0.04,GOLD)
	box(coach,2.38,-0.69,0,0.91,0.11,2.15,WOOD)
	box(coach,2.34,-0.57,0,0.63,0.16,2.08,WINE)
	box(coach,2.37,-0.65,0,0.94,0.028,2.19,GOLD)
	coach.add_child(driver)
	driver.position = Vector3(2.42,-0.50,0.50)
	var navy = "20314a"
	var skin = "ba7952"
	ball(driver,0,0.28,0,0.19,0.395,0.285,navy)
	tube(driver,0,0.57,0,0.144,0.13,GOLD)
	ball(driver,0.04,0.79,0,0.155,0.215,0.161,skin)
	ball(driver,0.174,0.782,0,0.058,0.045,0.041,skin)
	ball(driver,-0.035,0.84,0,0.138,0.181,0.171,"472f26")
	tube(driver,0.018,0.97,0,0.244,0.037,navy)
	tube(driver,0.018,1.08,0,0.171,0.22,navy,1.13)
	tube(driver,0.018,1.004,0,0.178,0.04,GOLD)
	for side in [-1,1]:
		ball(driver,0.14,0.825,side*0.095,0.017,0.016,0.019,WOOD)
		ball(driver,0.164,0.727,side*0.046,0.032,0.023,0.067,WOOD)
		ball(driver,0.008,0.764,side*0.154,0.037,0.049,0.028,skin)
		ball(driver,0.056,0.506,side*0.246,0.122,0.041,0.099,GOLD)
		beam(driver,Vector3(0,0.46,side*0.238),Vector3(0.16,0.2,side*0.274),0.081,navy)
		beam(driver,Vector3(0.16,0.2,side*0.274),Vector3(0.44,0.31,side*0.16),0.067,navy)
		ball(driver,0.45,0.31,side*0.16,0.07,0.07,0.072,CREAM)
		beam(driver,Vector3(0,0,side*0.13),Vector3(0.44,0,side*0.13),0.109,navy)
		beam(driver,Vector3(0.44,0,side*0.13),Vector3(0.41,-0.44,side*0.13),0.082,WOOD)
		ball(driver,0.48,-0.43,side*0.13,0.148,0.068,0.081,WOOD)
		beam(coach,Vector3(2.87,-0.19,0.5+side*0.16),Vector3(6.54,0.23,side*0.65),0.014,"482716")
		beam(coach,Vector3(1.86,-0.9,side*0.98),Vector3(5.67,-0.60,side*1.14),0.039,"5c3726")
		var draft = pony.duplicate()
		add_child(draft)
		draft.rotation.y = PI
		draft.scale = Vector3.ONE*1.08
		var coat = StandardMaterial3D.new()
		coat.albedo_color = Color("88462d" if side < 0 else "4e342d")
		var mane = StandardMaterial3D.new()
		mane.albedo_color = Color("271d1a")
		for n in draft.find_children("*","MeshInstance3D",true,false):
			if n.material_override == mats[CREAM]:
				n.material_override = coat
			elif n.material_override != mats[WOOD]:
				n.material_override = mane
		for flank in [-1,1]:
			beam(draft,Vector3(-0.49,1.58,flank*0.29),Vector3(-0.65,0.97,flank*0.32),0.065,"352023")
			ball(draft,-0.57,1.28,flank*0.35,0.081,0.081,0.039,GOLD)
			beam(draft,Vector3(-0.57,1.28,flank*0.35),Vector3(1.27,1.05,flank*0.41),0.024,"382124")
			beam(draft,Vector3(-1.06,2.34,flank*0.27),Vector3(-1.26,1.89,flank*0.24),0.027,WOOD)
			ball(draft,-1.26,1.89,flank*0.25,0.045,0.045,0.03,GOLD)
		team.append(draft)

func pull(dt,moving):
	driver.rotation.z = -0.07+0.021*sin(road*3.8)
	for i in team.size():
		var draft = team[i]
		draft.position = Vector3(road+5.23,0,1.36*i-0.68)
		var gait = road*3.05+i*0.75
		for j in 4:
			var upper = draft.get_child(2+j)
			var lower = upper.get_child(0)
			var phase = gait + (PI if j in [1,2] else 0)
			var bend = maxf(0,cos(phase))*0.53 if moving else 0.0
			upper.rotation.z = lerpf(upper.rotation.z,0.38*sin(phase) if moving else 0.0,minf(dt*18,1))
			lower.rotation.z = bend*(1 if j<2 else -1)
			upper.position.y = 0.5*cos(upper.rotation.z)+0.522*cos(upper.rotation.z+lower.rotation.z)+0.087+0.17*bend
		draft.get_child(6).rotation.x = 0.17*sin(clock*2.7+i)
		draft.get_child(7).rotation.z = 0.046*sin(gait*2)+0.034*sin(clock*2+i)

func stop_at_meadow():
	state = "horse"
	cruise = 0
	if standing: toggle_walk()
	door_view = true
	walk_button.hide()
	focus_button.hide()
	menu("Tap the gold handle to open the door.",["Drive back","Keep going","Travel on"])

func try_handle(pos):
	if outside and in_court and zone=="suite" and not fitting:
		var dir = eye.project_ray_normal(pos)
		if dir.z < -0.01:
			var hit = eye.global_position + dir*((-15.1-eye.global_position.z)/dir.z)
			if abs(hit.x-179)<3.38 and hit.y>1.8 and hit.y<5.8: room_action("Change dress")
		return
	if outside and in_court and zone=="entry":
		var ray = eye.project_ray_normal(pos)
		if ray.x>0.01:
			var hit = eye.global_position + ray*((170-eye.global_position.x)/ray.x)
			if abs(hit.z)<2.95 and hit.y>1.7 and hit.y<7.4: room_action("Open doors")
		return
	if not state in ["horse","arrived"] or eye.is_position_behind(handle.global_position): return
	var center = eye.unproject_position(handle.global_position)
	if absf(pos.x-center.x+44)<110 and absf(pos.y-center.y)<65:
		door_view = false
		chime(490)
		threshold(true)

func slow_ride():
	state = "sighting"
	door_view = false
	walk_button.show()
	focus_button.show()
	menu("Coachman   “Shall I stop for the rainbow mare?”",["Stop here","Drive back","Travel on"])

func drive(dt):
	if state == "ride":
		road += dt*3
		if road >= 28:
			road = 28
			slow_ride()
	elif state == "sighting":
		cruise = move_toward(cruise,0.21,1.5*dt)
		road += cruise*dt
		if road >= 43:
			road = 43
			stop_at_meadow()
	elif state == "reverse":
		road = move_toward(road,reverse_to,dt*minf(1.18,0.32+absf(road-reverse_to)))
		if is_equal_approx(road,reverse_to):
			road = reverse_to
			stop_at_meadow()
	elif state == "home":
		road += dt*minf(4.0,0.52+maxf(0,ARRIVAL-road)*0.63)
	else:
		road += dt*3

func threshold(leaving):
	standing = true
	state = "exit" if leaving else "return"
	crossing = 0
	transition_from = eye.position
	
	transition_look = look
	stick = Vector2.ZERO
	touch_move = -1
	walking_to_iris = false
	walk_button.hide()
	pad.hide()
	focus_button.hide()
	sip = 0
	menu("Stepping down…" if leaving else "Climbing back aboard…",[])

var transition_from = Vector3.ZERO
var transition_look = Vector2.ZERO

func cross_door(dt):
	crossing = minf(1,crossing+dt/2.1)
	var leaving = state == "exit"
	var start = Vector3(0,0.38,-0.55)
	var finish = Vector3(0,-0.12,-2.85 if leaving else -2.01)
	var approach = smoothstep(0,0.32,crossing)
	var pass_door = smoothstep(0.32,0.91,crossing)
	var direction = 0.0 if leaving else PI
	look.x = lerp_angle(transition_look.x,direction,approach)
	look.y = lerpf(transition_look.y,-0.19,approach)+0.19*pass_door
	door.rotation.y = 1.53*(smoothstep(0,0.28,crossing) if leaving else 1.0-smoothstep(0.78,1,crossing))
	var t = pass_door if leaving else 1-pass_door
	target = transition_from.lerp(start.lerp(finish,t),approach)
	target.y += sin(4*PI*t)*0.043
	eye.position = target
	if crossing >= 1:
		outside = leaving
		if leaving:
			if in_court: look = Vector2(-1.72,0.18)
			else: face_iris()
			drag_pad(pad.position+Vector2(87,87))
			pad.show()
			focus_button.visible = not in_court or owned
			state = "court" if in_court else "meadow"
			close_enough = false
			meadow_menu()
		else:
			toggle_walk()
			eye.position = Vector3.ZERO
			if in_court:
				state = "arrived"
				walk_button.show()
				menu("Welcome home! Tap the gold handle to step out.",["Again"])
			else:
				act("Travel on")

func meadow_menu():
	if in_court:
		zone = ""
		room_info()
	elif owned:
		menu("Iris is yours. Walk up the steps to board.",[])
	elif close_enough:
		menu("Iris lowers her head." if state == "pet" else "Keeper   “Her name is Iris.”",["Stroke Iris","Buy for 50"])
	else:
		menu("Walk up the carriage steps to get back in.",["Approach Iris"])

func blocked(x,z):
	# A passenger-sized margin around the wheels, the open door and harness.
	if x > -2.44 and x < 3.04 and abs(z)<1.76: return true
	if x >= 3.04 and x < 7.42 and abs(z)<1.58: return true
	if x > -0.78 and x < -0.34 and z > -2.53 and z < -1.5: return true
	if not in_court or owned:
		var offset = Vector2((road+x-pony.position.x)/2.12,(z-pony.position.z)/1.14)
		if offset.length_squared()<1: return true
	if in_court:
		if palace_block(x,z): return true
		if Vector2(x,abs(z)-11.7).length()<2.86: return true
		for tree in [-9,9]:
			if Vector2(x-tree,abs(z)-8).length()<1.46: return true
	return false

func wander(dt,step):
	if step.length()>0.08: walking_to_iris = false
	var motion = step*dt*2.15
	if walking_to_iris:
		var ix = 33-road
		var goal = Vector3(ix-0.64,-0.12,-4.16)
		if target.z > -2.72:
			if target.x > -2.6 and target.x < 7.6 and target.z > 0:
				goal = Vector3(-2.78 if target.x<2.5 else 7.87,-0.12,2.1)
			elif target.z>0 or target.x <= -2.45 or target.x >= 7.44:
				goal = Vector3(target.x,-0.12,-2.95)
			else:
				goal = Vector3(target.x,-0.12,-2.95)
		elif target.z < -4.43:
			var flank = ix+(-2.35 if target.x <= ix else 2.35)
			goal = Vector3(flank,-0.12,target.z if abs(target.x-ix)<2.2 else -4.3)
		motion = (goal-target).limit_length(dt*2.0)
		face_iris()
	var count = maxi(1,ceili(motion.length()/0.08))
	motion /= count
	for i in count:
		var x = clampf(target.x+motion.x,-12 if in_court else minf(-7,27-road),36.25 if in_court else maxf(10,39-road))
		var z = clampf(target.z+motion.z,-15.7 if in_court else -8.6,15.7 if in_court else 3.54)
		if not blocked(x,target.z): target.x = x
		if not blocked(target.x,z): target.z = z
		if abs(target.x)<0.48 and target.z >= -2.05 and target.z < -1.7 and motion.z>0 and not walking_to_iris:
			threshold(false)
			return
	target.y = -0.12+0.026*sin(clock*10)*step.length()
	if in_court:
		target.y += clampf((target.x-10.59)*0.5,0.06,1.80)
		room_info()
		return
	var near = Vector2(target.x+road-33+0.54,target.z+5.7).length()<1.94
	if near != close_enough:
		close_enough = near
		walking_to_iris = false
		if not near: state = "meadow"
		meadow_menu()

func meadow_detail():
	# One textured terrain material with irregular colour variation at three scales.
	var ground = box(self,55,-0.15,-15,240,0.3,100,"799645")
	var noise = FastNoiseLite.new()
	noise.frequency = 0.041
	noise.fractal_octaves = 5
	var tex = ImageTexture.create_from_image(noise.get_seamless_image(512,512))
	var mat = ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = """
shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=world.xz;
 float v=texture(grain,p/26.).r*0.65+texture(grain,p/3.).r*0.35;
 float grass=texture(grain,p/0.75).r;
 ALBEDO=mix(vec3(.13,.21,.115),vec3(.53,.58,.285),v)*(.74+.43*grass);
 ROUGHNESS=1.;
}"""
	mat.set_shader_parameter("grain",tex)
	ground.material_override = mat
	var grass = SurfaceTool.new()
	grass.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 11500:
		var pos = Vector3(randf_range(24,42),0,-randf_range(2.16,10.4))
		if abs(pos.x-33)<0.62 and pos.z > -3.2: continue
		var h = randf_range(0.055,0.24)
		var base = Color("3b512e").lerp(Color("909547"),randf())
		for j in 3:
			var side = Vector3(cos(j*2.1),0,sin(j*2.1))
			var tip = pos+Vector3.UP*h+side*randf_range(-0.15,0.15)
			for point in [pos-side*0.016,pos+side*0.016,tip]:
				grass.set_color(base.lightened(0.19) if point == tip else base.darkened(0.26))
				grass.add_vertex(point)
	grass.generate_normals()
	var blades = part(self,grass.commit(),Vector3.ZERO,Vector3.ONE,"526636")
	var leaf = StandardMaterial3D.new()
	leaf.vertex_color_use_as_albedo = true
	leaf.vertex_color_is_srgb = true
	leaf.cull_mode = BaseMaterial3D.CULL_DISABLED
	blades.material_override = leaf
	blades.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 140:
		var x = randf_range(25,41)
		var z = -randf_range(2.7,9.0)
		var y = randf_range(0.14,0.37)
		tube(self,x,y*0.5,z,0.005,y,"40582c")
		var petal = ["fff1d1","9676ad","e3b057","bb5873"].pick_random()
		for j in 5:
			ball(self,x+0.026*cos(j*TAU/5),y,z+0.026*sin(j*TAU/5),0.019,0.012,0.02,petal)
		ball(self,x,y+0.007,z,0.014,0.014,0.014,"c58931")
	for i in range(-4,6):
		var x = 33+i*2.7
		box(self,x,0.55,-9.4,0.145,1.1,0.14,"604632")
		for y in [0.44,0.86]:
			box(self,x+1.35,y,-9.4,2.7,0.098,0.063,"896342")
func landscape():
	for i in range(-5,20):
		var x = i*5
		ball(self,x,-2,32,12,randf_range(6,12),11,"618d83")
		var z = randf_range(8,18)
		tube(self,x,1.8,z,0.28,3.6,"674031",0.6)
		for j in 4:
			ball(self,x+cos(j*2)*1.3,3.1+j*0.47,z+sin(j*2),1.8,1.8,1.6,["477653","609653","89ad59","a9c577"][j])
		box(self,x,0.55,4,0.14,1.1,0.14,"846044")
		for y in [0.35,0.83]:
			box(self,x+2.5,y,4,5,0.12,0.08,"b08a5d")
		for j in 5:
			ball(self,x+j,0.2,5+randf(),0.89,randf_range(0.35,1.05),0.7,["759140","56763a","849f47"].pick_random())
	for z in [-1.25,1.25]:
		box(self,28,0.019,z,144,0.01,0.19,"af8054")

func cabin():
	add_child(coach)
	coach.add_child(eye)
	eye.fov = 64
	eye.near = 0.023
	eye.add_child(cup)
	eye.add_child(curls)
	hair()
	exterior()
	landscape()
	# Floor, inlaid carpet, ceiling and opposite windows.
	box(coach,0,-1.23,0,4.2,0.12,2.52,"523123")
	box(coach,0,1.1,0,4.2,0.14,2.52,"50212d")
	for i in 4:
		box(coach,0,-1.16+i*0.006,0,2.94-i*0.12,0.01,1.97-i*0.12,[WOOD,GOLD,WINE,"79263f"][i])
		box(coach,0,1.023-i*0.008,0,3.92-i*0.14,0.01,2.28-i*0.14,[GOLD,WOOD,GOLD,"693041"][i])
	for side in 2:
		var wall = Node3D.new()
		coach.add_child(wall)
		wall.rotation.y = side*PI
		for end in [-1,1]:
			box(wall,end*1.31,-0.83,-1.22,1.52,0.78,0.12,WOOD)
			box(wall,end*1.31,-0.46,-1.19,1.52,0.075,0.21,"864733")
		if side == 1:
			box(wall,0,-0.83,-1.22,1.1,0.78,0.12,WOOD)
		box(wall,0,0.9,-1.22,4.13,0.38,0.12,WOOD)
		for y in [0.72]:
			box(wall,0,y,-1.19,4.1,0.075,0.21,"864733")
			box(wall,0,y,-1.08,4.1,0.017,0.018,GOLD)
		for j in range(-3,4):
			if abs(j)<2 and side==0: continue
			box(wall,j*0.55,-0.81,-1.15,0.51,0.53,0.032,"8b553b")
			box(wall,j*0.55,-0.81,-1.125,0.465,0.49,0.024,"5a2c25")
			box(wall,j*0.55,-0.81,-1.1,0.08,0.08,0.025,GOLD).rotation.z = PI/4
		for s in [-1,1]:
			box(wall,s*1.71,0,-1.22,0.7,2.2,0.12,WOOD)
			for i in 10:
				var x = s*(1.17+i*0.047)
				var col = ["822444","a93350","69182e"][i%3]
				ball(wall,x,0.4,-1.09,0.074,0.63,0.075,col).rotation.z = s*0.32
				ball(wall,x+s*0.11,-0.3,-1.09,0.078,0.34,0.078,col).rotation.z = -s*0.3
			ball(wall,s*1.5,-0.075,-1.06,0.27,0.04,0.125,GOLD)
			for j in 6:
				ball(wall,s*(0.22+j*0.19),0.805,-1.095,0.48,0.13+j*0.022,0.1,WINE)
		# Tufted velvet benches and brass rails at both ends.
		if side == 1:
			box(wall,2,0,0,0.13,2.3,2.5,"562f27")
		else:
			box(wall,2,-0.83,0,0.13,0.66,2.5,WOOD)
			box(wall,2,0.92,0,0.13,0.38,2.5,WOOD)
			for edge in [-1,1]:
				box(wall,2,0,edge*1.14,0.16,2.1,0.22,WOOD)
				box(wall,1.9,0,edge*1.02,0.035,2.1,0.04,GOLD)
			box(wall,1.91,-0.5,0,0.16,0.065,2.2,GOLD)
			continue
		box(wall,1.78,-0.93,0,0.6,0.48,2.35,WOOD)
		box(wall,1.88,-0.36,0,0.14,0.87,2.27,WINE)
		for j in range(-3,4):
			ball(wall,1.73,-0.65,j*0.31,0.34,0.125,0.35,"9f3045")
			ball(wall,1.8,-0.31,j*0.31,0.12,0.46,0.215,"89213b")
			ball(wall,1.68,-0.24,j*0.31,0.022,0.022,0.022,GOLD)
		for y in [0.18,0.89]:
			box(wall,1.91,y,0,0.055,0.029,2.4,GOLD)
		for z in [-0.9,0.9]:
			tube(wall,1.78,0.47,z,0.09,0.31,"ffda91")
			for y in [0.29,0.65]:
				tube(wall,1.78,y,z,0.118,0.075,GOLD)
		for i in 5:
			ball(wall,1.925,0.51,0,0.02,0.24,0.062,GOLD).rotation.x = i*PI/5
		ball(wall,1.89,0.51,0,0.045,0.093,0.093,"c64155")
	for i in 12:
		var angle = TAU*i/12
		ball(coach,0.25*cos(angle),0.976,0.25*sin(angle),0.11,0.035,0.11,GOLD)
	tube(coach,0,0.96,0,0.23,0.046,WOOD)
	ball(coach,0,0.94,0,0.184,0.082,0.184,"ffedc1")
	var light = OmniLight3D.new()
	coach.add_child(light)
	light.position.y = 0.78
	light.light_color = Color("ffdda5")
	light.light_energy = 0.28
	light.omni_range = 3.8
	tube(cup,0,-0.06,0,0.13,0.009,CREAM,1.1)
	tube(cup,0,-0.055,0,0.143,0.003,GOLD)
	tube(cup,0,0,0,0.054,0.11,CREAM,1.57)
	tube(cup,0,0.055,0,0.085,0.006,GOLD)
	tube(cup,0,0.059,0,0.078,0.003,"953b13")
	for i in 12:
		ball(cup,0.075+0.038*sin(i*0.28),0.034*cos(i*0.28),0,0.009,0.011,0.009,GOLD)
		ball(cup,0.075*cos(i*PI/6),0.023,0.075*sin(i*PI/6),0.007,0.009,0.007,SILK)
	ball(cup,0.15,-0.073,0.046,0.055,0.06,0.1,CREAM)
	for i in 4:
		ball(cup,0.12,-0.014-i*0.018,0.02,0.042,0.013,0.019,CREAM)
	ball(cup,0.2,-0.17,0.14,0.09,0.12,0.14,SILK).material_override=silk

func horse():
	add_child(pony)
	pony.position = Vector3(33,0,-5.7)
	ball(pony,0,1.19,0,0.93,0.43,0.37,CREAM)
	ball(pony,0.55,1.2,0,0.47,0.47,0.39,CREAM)
	for s in [-1,1]:
		for t in [-1,1]:
			var upper = Node3D.new()
			pony.add_child(upper)
			upper.position = Vector3(0.62*s+0.06*t,1.09,t*0.2)
			var lower = Node3D.new()
			upper.add_child(lower)
			lower.position.y = -0.5
			legs.append(upper)
			ball(upper,0,-0.03,0,0.165,0.31,0.15,CREAM)
			tube(upper,0,-0.27,0,0.078,0.48,CREAM,1.48)
			ball(lower,0,0,0,0.09,0.094,0.085,CREAM)
			tube(lower,0,-0.234,0,0.061,0.49,CREAM,1.12)
			ball(lower,0,-0.45,0,0.082,0.088,0.08,CREAM)
			tube(lower,-0.018,-0.522,0,0.103,0.136,"54304a",0.73)
	pony.add_child(tail)
	tail.position = Vector3(0.79,1.45,0)
	pony.add_child(head)
	head.position = Vector3(-0.54,1.3,0)
	ball(head,-0.23,0.32,0,0.31,0.69,0.295,CREAM).rotation.z = 0.52
	ball(head,-0.53,0.82,0,0.35,0.35,0.29,CREAM)
	ball(head,-0.78,0.67,0,0.4,0.23,0.23,CREAM).rotation.z = 0.5
	ball(head,-1.02,0.53,0,0.19,0.165,0.22,"f5ac99")
	for s in [-1,1]:
		tube(head,-0.42,1.19,0.15*s,0.098,0.36,CREAM,0.08)
		ball(head,-0.7,0.86,0.25*s,0.066,0.082,0.038,WOOD)
		ball(head,-0.72,0.89,0.285*s,0.018,0.02,0.01,"ffffff")
		ball(head,-1.09,0.56,0.19*s,0.035,0.025,0.02,WOOD)
	for i in 7:
		for side in [-1,1]:
			ball(head,-0.33+i*0.09,0.96-i*0.12,side*0.19,0.12,0.28,0.136,RAINBOW[i]).rotation.z = 0.31
		ball(tail,0.16+i*0.064,-0.61+i*0.045,0.04,0.104,0.63-i*0.022,0.14,RAINBOW[6-i]).rotation.z = 0.46

func panel(bg):
	var style = StyleBoxFlat.new()
	style.bg_color = Color(bg)
	style.set_corner_radius_all(24)
	style.set_border_width_all(2)
	style.border_color = Color(GOLD)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	return style

func interface():
	var layer = CanvasLayer.new()
	add_child(layer)
	var ui = Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for label in [line,purse]:
		ui.add_child(label)
		label.add_theme_stylebox_override("normal",panel("381e35ee"))
		label.add_theme_font_size_override("font_size",24)
		label.add_theme_color_override("font_color",Color(CREAM))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.position = Vector2(22,20)
	ui.remove_child(purse)
	var wallet = HBoxContainer.new()
	ui.add_child(wallet)
	wallet.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	wallet.offset_right = -22
	wallet.offset_top = 20
	wallet.alignment = BoxContainer.ALIGNMENT_END
	wallet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wallet.add_child(purse)
	var strip = CenterContainer.new()
	ui.add_child(strip)
	strip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	strip.offset_top = -96
	strip.offset_bottom = -18
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(bar)
	bar.add_theme_constant_override("separation",12)
	controls(ui,wallet)

func menu(message,actions):
	line.text = message
	line.reset_size()
	purse.text = str(coins)+" gold"
	
	for child in bar.get_children():
		bar.remove_child(child)
		child.queue_free()
	for title in actions:
		var b = Button.new()
		b.text = title
		b.custom_minimum_size.y = 68
		b.add_theme_font_size_override("font_size",25)
		for mode in ["normal","hover","pressed","focus"]:
			b.add_theme_stylebox_override(mode,panel(WINE if mode == "normal" else "aa3954"))
		b.pressed.connect(act.bind(title))
		bar.add_child(b)
	

func ride():
	state = "ride"
	menu("Primrose Road   ·   Drag to look around",["Sip tea","Call coachman"])

func act(action):
	match action:
		"Sip tea":
			sip = 2.3
			chime(980)
		"Call coachman":
			state = "pause"
			menu("“Shall we stop here, Your Highness?”",["Stop here","Keep going"])
		"Stop here":
			if state in ["sighting","reverse"]:
				stop_at_meadow()
				return
			state = "rest"
			menu("The wheels fall silent. A moment to yourself.",["Sip tea","Keep going"])
		"Keep going":
			if state in ["horse","reverse"]: slow_ride()
			else: ride()
		"Drive back":
			door_view = false
			reverse_to = maxf(24,road-3.0) if road<=33.2 else 33.0
			state = "reverse"
			menu("Coachman   “Easy now… back we go.”",["Stop here","Keep going"])
		"Approach Iris":
			if outside: walking_to_iris = true
		"Find door":
			if standing: toggle_walk()
			door_view = true
		"Stroke Iris":
			if not outside or not close_enough: return
			state = "pet"
			face_iris()
			chime(620)
			meadow_menu()
		"Buy for 50":
			if not outside or not close_enough or owned or coins < 50: return
			coins -= 50
			owned = true
			chime(860)
			state = "bought"
			meadow_menu()
		"Travel on":
			door_view = false
			walk_button.show()
			focus_button.visible = owned
			state = "fork"
			menu("Coachman   “The castle road or the market, Princess?”",["To the castle","Visit town"])
		"Visit town","To the castle":
			state = "town" if action == "Visit town" else "home"

			focus_button.visible = owned
			village.visible = state == "town"
			palace.visible = true
			menu("The market road" if village.visible else "Homeward through the orchard",["Sip tea"])
		"Ribbon · 8","Pastry · 5":
			if action in goods: return
			goods.append(action)
			coins -= 8 if action.begins_with("Ribbon") else 5
			chime(740)
			shop()
		"Again":
			get_tree().reload_current_scene()
		_: room_action(action)

func shop():
	var items = ["Ribbon · 8","Pastry · 5","To the castle"]
	for item in goods: items.erase(item)
	menu("Market square   ·   Purchases: "+str(goods.size()),items)

func chime(hz):
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var data = PackedByteArray()
	data.resize(11024)
	for i in 5512:
		var t = i/22050.0
		data.encode_s16(i*2,int(2800*sin(TAU*hz*t)*exp(-t*24)))
	stream.data = data
	sound.stream = stream
	sound.play()

# Batch repeated static shapes in short sections for mobile rendering.
func group_scenery():
	var groups = {}
	for n in get_children():
		if n is MeshInstance3D and n.mesh == sphere:
			var key = Vector3i(floori(n.position.x/12),signi(int(n.position.z)),n.material_override.get_instance_id() & 0x7fffffff)
			if not groups.has(key):
				groups[key] = []
			groups[key].append(n)
	for nodes in groups.values():
		if nodes.size() < 4: continue
		var m = MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.mesh = sphere
		m.instance_count = nodes.size()
		var batch = MultiMeshInstance3D.new()
		batch.material_override = nodes[0].material_override
		for i in nodes.size():
			m.set_instance_transform(i,nodes[i].transform)
			nodes[i].free()
		batch.multimesh = m
		add_child(batch)

func _ready():
	sphere.radial_segments = 14
	sphere.rings = 10
	add_child(sound)
	ready_world()
	cabin()
	group_scenery()
	horse()
	hitch()
	interface()
	ride()

func face_iris():
	castle_view = false
	door_view = false
	var diff = pony.position - Vector3(road,1.7,0) - eye.position
	if outside:
		diff.x -= 1.49 if state == "pet" else 0.74
		diff.y += 0.32
	look.x = atan2(-diff.x,-diff.z)
	look.y = 0.1+atan2(diff.y+1.25,Vector2(diff.x,diff.z).length())

func toggle_walk():
	castle_view = false
	standing = not standing
	walk_button.text = "Sit down" if standing else "Stand up"
	pad.visible = standing
	stick = Vector2.ZERO
	touch_move = -1
	thumb.position = Vector2(59,59)
	if not standing:
		target = Vector3.ZERO
		look = Vector2.ZERO

func controls(ui,wallet):
	walk_button.text = "Stand up"
	walk_button.add_theme_font_size_override("font_size",24)
	walk_button.add_theme_stylebox_override("normal",panel(WINE))
	walk_button.pressed.connect(toggle_walk)
	wallet.add_child(walk_button)
	focus_button.text = "Iris"
	focus_button.add_theme_font_size_override("font_size",24)
	focus_button.add_theme_stylebox_override("normal",panel(WINE))
	focus_button.pressed.connect(face_iris)
	wallet.add_child(focus_button)
	focus_button.hide()
	wallet.add_theme_constant_override("separation",14)
	ui.add_child(pad)
	pad.position = Vector2(42,413)
	pad.size = Vector2(174,174)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(thumb)
	thumb.position = Vector2(59,59)
	thumb.size = Vector2(56,56)
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for node in [pad,thumb]:
		var style = panel("441c36aa" if node == pad else "fce5bcd9")
		style.set_corner_radius_all(90)
		node.add_theme_stylebox_override("panel",style)
	pad.hide()

func turn(delta):
	look -= delta*0.0036
	if delta.length()>0.5:
		door_view = false
		castle_view = false
	look.x = wrapf(look.x,-PI,PI)
	look.y = clampf(look.y,-0.45,1.58)

func drag_pad(pos):
	stick = ((pos-pad.position-Vector2(87,87))/58.0).limit_length()
	thumb.position = Vector2(59,59)+stick*58

func _input(event):
	if fitting: return
	if event is InputEventScreenTouch:
		if event.pressed:
			tap_start = event.position
			if standing and pad.get_rect().has_point(event.position):
				touch_move = event.index
				drag_pad(event.position)
			elif event.position.y > 88 and event.position.y < 615:
				touch_view = event.index
		else:
			if event.index == touch_move:
				touch_move = -1
				drag_pad(pad.position+Vector2(87,87))
			if event.index == touch_view:
				if tap_start.distance_to(event.position)<16: try_handle(event.position)
				touch_view = -1
	elif event is InputEventScreenDrag:
		if event.index == touch_move:
			drag_pad(event.position)
		elif event.index == touch_view:
			turn(event.relative)
	elif event is InputEventMouseButton and event.device != -1:
		if event.pressed: tap_start = event.position
		elif dragging and tap_start.distance_to(event.position)<16: try_handle(event.position)
		dragging = event.pressed and event.position.y > 88 and event.position.y < 615
		if dragging and standing and pad.get_rect().has_point(event.position):
			touch_move = -2
			drag_pad(event.position)
		elif not event.pressed and touch_move == -2:
			touch_move = -1
			drag_pad(pad.position+Vector2(87,87))
	elif event is InputEventMouseMotion and dragging and event.device != -1:
		if touch_move == -2:
			drag_pad(event.position)
		else:
			turn(event.relative)

func move_body(dt,bump):
	if door_view:
		look.x = lerp_angle(look.x,0.0,1-exp(-6*dt))
		look.y = lerpf(look.y,-0.30,1-exp(-6*dt))
	var dir = stick + Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	if state in ["exit","return"]:
		cross_door(dt)
	elif standing:
		var step = Vector3(dir.x,0,dir.y).limit_length().rotated(Vector3.UP,look.x)
		if outside:
			if not fitting: wander(dt,step)
		else:
			target += step*dt*1.35
			target.x = clampf(target.x,-1.04,1.04)
			target.z = clampf(target.z,-0.66,0.66)
			target.y = 0.39+0.013*sin(clock*11)*step.length()
	var viewing = castle_view and not standing
	lean = lerpf(lean,1.0 if viewing else 0.0,1-exp(-1.9*dt))
	eye.fov = 64+10*lean
	eye.position = eye.position.lerp(target+Vector3(1.26,0.105,-0.31)*lean,1-exp(-11*dt))
	eye.rotation = Vector3(-0.1+look.y,look.x,0)
	cup.visible = not state in ["horse","arrived"] and ((not standing and lean<0.25) or sip > 0) and abs(look.y) < 1.05
	sway = lerpf(sway,bump,1-exp(-9*dt))
	var vp = get_viewport().get_visible_rect().size
	curls.scale.x = vp.x/vp.y*0.54
	curls.position = Vector3(sin(clock*2)*0.006,sway-bump,0)
	curls.rotation.z = 0.024*sin(clock*1.6)+0.4*(sway-bump)

func trot(dt,moving):
	var running = owned and moving
	if owned and not outside:
		pony.rotation.y = lerp_angle(pony.rotation.y,PI,minf(1,dt*3.3))
		pony.position.x = move_toward(pony.position.x,road + (sin(road*0.44)-sin(33*0.44))*0.56,dt*4.8)
		pony.position.z = move_toward(pony.position.z,-4.95,dt*0.65)
	running = running or (owned and not outside and abs(pony.position.x-road)>1.2)
	if running:
		stride += dt*9.3
	pony.position.y = 0.045*abs(sin(stride)) if running else 0.0
	for i in legs.size():
		var phase = stride + (PI if i in [1,2] else 0.0)
		var upper = legs[i]
		var lower = upper.get_child(0)
		var angle = 0.39*sin(phase) if running else 0.0
		upper.rotation.z = lerpf(upper.rotation.z,angle,minf(1,dt*20))
		var bend = maxf(0,cos(phase))*0.58 if running else 0.0
		lower.rotation.z = lerpf(lower.rotation.z,bend*(1 if i < 2 else -1),minf(1,dt*20))
		var lower_angle = upper.rotation.z+lower.rotation.z
		upper.position.y = 0.5*cos(upper.rotation.z)+0.522*cos(lower_angle)+0.075+0.16*bend-pony.position.y
	tail.rotation.x = 0.21*sin(clock*3)
	tail.rotation.z = 0.12*sin(clock*4)+(0.23 if running else 0.0)
	head.rotation.z = 0.055*sin(clock*2)+(0.58 if state in ["pet","bought"] else 0.0)+(0.08*sin(stride*2) if running else 0.0)

func _process(dt):
	clock += dt
	var moving = state in ["ride","sighting","reverse","town","home"]
	if moving:
		drive(dt)
		if int(road*1.6) != beat:
			beat = int(road*1.6)
			if sip == 0: chime(93 if beat%2 else 71)
		if state == "town" and road >= 83:
			road = 83
			state = "shop"
			shop()
	approach_castle(dt)
	if road>119:
		for i in fountains.size():
			fountains[i].scale.y = 1.57+0.09*sin(clock*5+i)
	moving = moving and state != "arrived"
	var bump = (sin(road*4.8)*0.016+pow(abs(sin(road*1.14)),16)*0.065) if moving else 0.0
	coach.position = Vector3(road,1.7+bump,0)
	coach.rotation.z = sin(road*1.8)*0.009
	move_body(dt,bump)
	pull(dt,moving)
	for wheel in wheels: wheel.rotation.z = -road/0.636
	trot(dt,moving and state in ["ride","town","home"])
	sip = maxf(0,sip-dt)
	var lift = sin(PI*sip/2.3)
	cup.position = Vector3(0.17,-0.208,-0.57).lerp(Vector3(0,-0.108,-0.205),lift)
	cup.position.y += sin(clock*2)*0.006-bump*0.23
	cup.rotation.x = 0.12 + lift*0.2
