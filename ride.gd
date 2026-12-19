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

func ready_world():
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("98dbff")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff0fb")
	env.ambient_light_energy = 0.39
	env.fog_enabled = true
	env.fog_light_color = Color("ffe6cd")
	env.fog_density = 0.013
	eye.environment = env
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-46,-33,0)
	sun.light_color = Color("fff0ce")
	sun.light_energy = 0.50
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 23
	box(self,55,-0.15,-15,240,0.3,80,"99c661")
	box(self,55,0,0,200,0.03,4.2,"dca572")
	seed(78)
	for i in range(-4,26):
		var x = i*6
		ball(self,x,-1,-34,11,randf_range(4,11),9,["6eaa92","74bda8","8eb590"][i%3])
		ball(self,x,randf_range(7,12),-28,6,1.3,2,"fffbef")
		for j in 2:
			var z = -randf_range(10,21)
			tube(self,x+j*3,1.6,z,0.26,3.2,"865444",0.6)
			var col = ["62974d","e98899","ffabb3","498960"].pick_random()
			for k in 3:
				ball(self,x+j*3+k-1,3.5+sin(k*1.6),z,1.6,1.8,1.5,col)
		for j in 8:
			var fx = x+randf()*6
			var fz = -randf_range(2.4,4.4)
			ball(self,fx,0.12,fz,0.33,0.21,0.3,"679642")
			for k in 3:
				ball(self,fx+0.13*k-0.13,0.31+randf()*0.13,fz,0.07,0.08,0.07,["fff5cd","ff6596","ffc52e"].pick_random())
	for place in [village,palace]:
		add_child(place)
		place.position = Vector3(83,0,-13)
	for i in range(-2,3):
		var x = 4*i
		var h = 7-abs(i)*1.6
		tube(palace,x,h/2,0,1.65,h,CREAM)
		tube(palace,x,h,0,1.8,0.45,GOLD)
		tube(palace,x,h+1.6,0,2,3.2,"405c9d",0)
		ball(palace,x,h+3.3,0,0.21,0.21,0.21,GOLD)
		box(palace,x,h-1,1.63,0.57,1.25,0.1,"445379")
		box(village,x,1.7,3,3.9,3.4,4,["eca374","fac89a","ffebbf"][abs(i)])
		box(village,x,3.55,3,3.7,3.7,4.2,WINE).rotation.z = PI/4
		box(village,x,1,5,1,2,0.1,WOOD)
		for j in 9:
			box(village,x-1.6+j*0.4,2.4,5.5,0.4,0.18,1.6,CREAM if j%2 else SILK).rotation.x = 0.3
	box(palace,0,1.5,0,16,3,2,CREAM)
	box(palace,0,1.4,1.65,2,2.8,0.2,WOOD)
	village.hide()

func cabin():
	add_child(coach)
	coach.add_child(eye)
	eye.fov = 64
	eye.add_child(cup)
	eye.add_child(curls)
	box(coach,0,-1.03,-1,5,1.04,0.18,WOOD)
	box(coach,0,0.84,-1,5,0.8,0.2,WOOD)
	for y in [-0.5,0.44]:
		box(coach,0,y,-1,3,0.06,0.26,GOLD)
		box(coach,0,y,-0.856,3,0.024,0.035,"fff1a1")
	for s in [-1,1]:
		box(coach,s*1.58,0,-1,1.25,2.8,0.16,WOOD)
		for i in 8:
			ball(coach,s*(0.78+i*0.065),0.18,-0.86+i*0.004,0.097,0.71,0.1,WINE if i%2 else "9e294d").rotation.z = s*0.28
		ball(coach,s*0.86,-0.18,-0.84,0.27,0.043,0.16,GOLD)
		for i in 4:
			ball(coach,s*(0.22+i*0.27),0.49,-0.88,0.49,0.14+i*0.025,0.14,WINE)
		for j in 3:
			for i in 30:
				var x = 0.29+0.024*j+0.038*sin(i*0.27+j*0.55)
				ball(curls,s*x,0.14-i*0.017,-0.39-j*0.02,0.027,0.061,0.024,["be602c","ffbb55","ee9135"][j])
	ball(coach,0,-0.58,-0.42,0.69,0.29,0.53,SILK)
	for i in range(-5,6):
		ball(coach,i*0.094,-0.52,-0.48,0.09,0.23,0.38,"ef8091").rotation.y = -0.07*i
	for i in 25:
		ball(coach,(i-12)*0.024,-0.297+0.03*cos(i*0.52),-0.55,0.014,0.014,0.014,CREAM)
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
	ball(cup,0.2,-0.17,0.14,0.09,0.12,0.14,SILK)

func horse():
	add_child(pony)
	pony.position = Vector3(33,0,-5.7)
	ball(pony,0,1.19,0,0.93,0.43,0.37,CREAM)
	ball(pony,0.55,1.2,0,0.47,0.47,0.39,CREAM)
	for s in [-1,1]:
		for t in [-1,1]:
			var x = 0.62*s+0.09*t
			tube(pony,x,0.59,t*0.2,0.068,1.06,CREAM,1.75)
			ball(pony,x,0.94,t*0.2,0.18,0.35,0.15,CREAM)
			tube(pony,x,0.09,t*0.2,0.109,0.17,"54304a",0.74)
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
		ball(head,-0.33+i*0.09,0.96-i*0.12,0.19,0.12,0.28,0.136,RAINBOW[i]).rotation.z = 0.31
		ball(pony,0.95+i*0.064,0.84+i*0.045,0.04,0.104,0.63-i*0.022,0.14,RAINBOW[6-i]).rotation.z = 0.46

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
			state = "rest"
			menu("The wheels fall silent. A moment to yourself.",["Sip tea","Keep going"])
		"Keep going": ride()
		"Stop for her":
			state = "horse"
			menu("Keeper   “Her name is Iris. Would you like to meet her?”",["Stroke Iris","Buy for 50","Travel on"])
		"Stroke Iris":
			state = "pet"
			chime(620)
			menu("Iris leans into your palm.",["Buy for 50","Travel on"])
		"Buy for 50":
			if owned or coins < 50: return
			coins -= 50
			owned = true
			chime(860)
			state = "bought"
			menu("Keeper   “I’ll take Iris to the royal stables.”",["Travel on"])
		"Travel on":
			state = "fork"
			menu("Coachman   “The castle road or the market, Princess?”",["To the castle","Visit town"])
		"Visit town","To the castle":
			state = "town" if action == "Visit town" else "home"
			if state == "home" and road >= 82:
				palace.position.x = 118
			village.visible = state == "town"
			palace.visible = not village.visible
			look = Vector2.ZERO
			menu("The market road" if village.visible else "Homeward through the orchard",["Sip tea"])
		"Ribbon · 8","Pastry · 5":
			if action in goods: return
			goods.append(action)
			coins -= 8 if action.begins_with("Ribbon") else 5
			chime(740)
			shop()
		"Again":
			get_tree().reload_current_scene()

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

func _ready():
	sphere.radial_segments = 12
	sphere.rings = 7
	add_child(sound)
	ready_world()
	cabin()
	horse()
	interface()
	ride()

func _unhandled_input(event):
	if event is InputEventMouseButton:
		dragging = event.pressed
	if event is InputEventMouseMotion and dragging:
		look = (look+event.relative*0.002).clamp(Vector2(-0.56,-0.32),Vector2(0.56,0.28))

func _process(dt):
	clock += dt
	var moving = state in ["ride","town","home"]
	if moving:
		road += dt*3.0
		if int(road*1.6) != beat:
			beat = int(road*1.6)
			if sip == 0: chime(93 if beat%2 else 71)
		if state == "ride" and road >= 33:
			road = 33
			state = "sighting"
			look = Vector2.ZERO
			menu("A rainbow mane among the wildflowers!",["Stop for her","Travel on"])
		elif state == "town" and road >= 83:
			road = 83
			state = "shop"
			shop()
		elif state == "home" and road >= palace.position.x:
			road = palace.position.x
			state = "arrived"
			if owned: pony.position = Vector3(road-2,0,-6)
			menu("Welcome home, Princess."+(" Iris is waiting for you!" if owned else ""),["Again"])
	var bump = (sin(road*4.8)*0.016+pow(abs(sin(road*1.14)),16)*0.065) if moving else 0.0
	coach.position = Vector3(road,1.7+bump,0)
	coach.rotation.z = sin(road*1.8)*0.009
	eye.rotation = Vector3(-0.1+look.y,look.x,0)
	curls.position = Vector3(sin(clock*3)*0.009,-bump*0.9,0)
	head.rotation.z = 0.08*sin(clock*2)+ (0.65 if state == "pet" else 0.0)
	sip = maxf(0,sip-dt)
	var lift = sin(PI*sip/2.3)
	cup.position = Vector3(0.17,-0.208,-0.57).lerp(Vector3(0,-0.108,-0.205),lift)
	cup.position.y += sin(clock*2)*0.006-bump*0.23
	cup.rotation.x = 0.12 + lift*0.2
