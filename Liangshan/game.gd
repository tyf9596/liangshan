extends Control
const B=preload("res://book.gd")
var H=B.H.duplicate(true)
const W=B.WAR
const INK="192d30"
const PAPER="f6e8c9"
const RED="a53623"
const GOLD="edc580"
const JADE="29655b"
var font
var art=[]
var bg=[]
var maps=[]
var s={}
var screen=""
var hero
var disc
var goal=Vector2.ZERO
var walking=false
var destination=-1
var music
var sound=true
var safe=true
var testing=false

var soundtrack
var fx
var music_on=true
var songs={}
var playing=""
var cover
var lady_cover
func title_art(gender):
	return lady_cover if gender==1 else cover
var lands={}
func paint(path):
	if FileAccess.file_exists(path):
		var img=Image.new()
		img.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
		var tex=ImageTexture.create_from_image(img)
		if "--portraits" in OS.get_cmdline_user_args() and path.begins_with("res://art/cast/"):
			tex.set_meta("portrait_path",path)
		return tex
	return load(path)
func prepare():
	cover=paint("res://art/cover.png")
	lady_cover=paint("res://art/cover_f.png")
	var land=paint("res://art/land.png")
	for i in 4:
		var tile=AtlasTexture.new()
		tile.atlas=land
		tile.region=Rect2(Vector2(i%2,int(i/2))*land.get_size()/2.0,land.get_size()/2.0)
		tile.filter_clip=true
		lands[".^~="[i]]=tile
	soundtrack=AudioStreamPlayer.new()
	fx=AudioStreamPlayer.new()
	add_child(soundtrack)
	add_child(fx)
	soundtrack.volume_db=-10
	fx.volume_db=-7
	for key in ["letter","lake","road","march","hit","loss","win"]:
		var clip=AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes("res://audio/"+key+".dat"))
		clip.loop=key in ["letter","lake","road","march"]
		songs[key]=clip
func score(key):
	if closing or testing or not music_on or playing==key: return
	playing=key
	soundtrack.stream=songs[key]
	soundtrack.play()
func effect(key):
	if not closing and sound and not testing:
		fx.stream=songs[key]
		fx.play()
func toggle_music():
	music_on=not music_on
	soundtrack.stop()
	playing=""
	title()
func playable(i):
	return i>=0 and i<=39 and i not in [9,10,11]
func cast_only(ids):
	return ids.filter(playable)
func ready_for_wars(d):
	return d.stage==20 and d.read.size()==36
func assembly(d):
	if ready_for_wars(d):
		for id in range(1,55):
			if id not in d.owned: d.owned.append(id)
func dispatch():
	if not ready_for_wars(s): return
	assembly(s)
	if s.get("war",{}).is_empty():
		clear("dispatch")
		pic(title_art(s.sex),0,0,1440,900,false)
		box(65,86,675,720,"102a2bf1")
		txt("聚义之后    /    梁山泊",117,134,567,61,25,GOLD)
		txt("一封带水的军报",111,222,590,96,46,PAPER)
		txt("石碣前的酒还温着，张顺把一卷湿透的粮簿摊在桌上。江南断粮，运走赈米的船上，竟有柳叶渡那半截绳结。\n\n宋江将令旗递给"+s.alias+"。三十六天罡听你点将，七十二地煞留守接应。你亲领中军，明早发船。",116,336,565,305,24,PAPER,0,true)
		btn("接令出征",116,671,247,70,front.enter.bind(true),RED)
		btn("整备行装",390,671,235,70,world,JADE)
	else: front.enter(true)
func npc_info(nm):
	clear("npc")
	pic(bg[0],0,0,1440,900,false)
	var msg=""
	var id=-1
	for i in range(1,55):
		if H[i][0]==nm:
			id=i
			msg=H[i][10] if i in s.owned else "前往"+B.LOC[H[i][8]]+"，寻访这位好汉。"
	for k in B.GROUP.size():
		if nm in B.GROUP[k].split(" "):
			msg=("第 %d 战   ·   "%(k+1))+W[k][1]+("\n\n"+B.REPORT[k] if s.stage>k else "    /    尚未归位")
	if id>=0: pic(art[id],34,71,519,725)
	else: pic(bg[1],43,194,510,495,false)
	box(581,108,775,675,"12282bf6")
	txt("地煞   /   剧情人物",643,167,624,52,25,GOLD)
	txt(nm,641,237,641,92,51,PAPER)
	txt(msg,645,351,625,224,27,PAPER,0,true)
	btn("返回名册",644,632,300,67,roster.bind(int(B.ROSTER.split(" ").find(nm)/36)),JADE)
	if id in [45,46]:
		txt("方天画戟   /   "+H[id][6],645,557,630,56,24,GOLD)
		btn("演示招式",970,632,300,67,rehearse.bind(id,npc_info.bind(nm)),RED)
var love
var combat_images=[]
var troop_images=[]
var officer_images=[]
var voices
var air
var busy=false
var inspect_card
var shouts=true
var quick=false
const FOES=["刀手","甲士","弓手","铁骑","监粮使","水鬼","禁军","弩手","猎手","守仓使","伏兵","护卫","牢头","监斩官","守将","吊睛虎"]
const VOICE=preload("res://calls.gd").CLIPS
const BASIC=["迎风斩","追风箭","裂地击","突阵枪","破阵式","回春","伏魔棍","横扫千军"]
const ORDERS=["神臂齐射","铁骑突阵","列盾进击","山岳崩","怒涛破阵"]
func move_name(label,kind,army_mode,attacker):
	if label not in ["普攻","进击","敌军反击","反击"]: return label
	if kind==6: return BASIC[6]
	if army_mode: return ORDERS[attacker.type]
	return BASIC[kind]
func voice_key(move,id,nm,enemy):
	if screen=="rehearse" and id==0: return ("f" if nm=="女侠" else "m")+move
	var woman=nm in ["扈三娘","顾大嫂","孙二娘","阎婆惜","潘金莲","花小妹","赵宁"] if enemy else (id in [47,52,53] or (id==0 and s.get("sex",0)==1))
	return ("f" if woman else "m")+move
func speak_move(move,id,nm,enemy):
	var key=voice_key(move,id,nm,enemy)
	if not VOICE.has(key):
		push_error("Missing voice "+key)
		return 0.0
	return speak_clip(VOICE[key],key.begins_with("f"),id,nm)
func speak_clip(clip,lady,id,nm):
	voices.stream=songs[clip]
	voices.pitch_scale=1.0 if lady or id==0 else 0.985 if id in [6,26] else 1.035 if id in [8,16,39,46] else 1.0+float(abs(nm.hash())%5-2)*0.012
	voices.play()
	return voices.stream.get_length()/voices.pitch_scale
# 普攻与反击不报招名，改喊一声短喝。音色：a 猛将、b 少年、c 儒将、f 女侠、e 敌兵。
const CRY=preload("res://calls.gd").CRIES
const WEAPON_CRY=["看刀","看箭","看打","看枪","","","吃洒家一棍","看戟"]
const BOLD=[1,3,4,6,7,13,19,21,23,25,26,27,28,30,31,35,40,41,43,48,49,54]
const CALM=[2,9,11,12,14,15,17,18,22,29,51]
var last_cry=""
func cry_tone(id,nm,enemy):
	if voice_key("",id,nm,enemy)=="f": return "f"
	if enemy:
		id=-1
		for i in range(1,H.size()):
			if H[i][0]==nm: id=i
		if id<0: return "e"
	return "a" if id in BOLD else "c" if id in CALM else "b"
func pick_cry(kind,id,nm,enemy):
	var tone=cry_tone(id,nm,enemy)
	var pool=["受死","拿下","休走"] if tone=="e" else ["看招","接招","休走"]
	var own=WEAPON_CRY[kind] if kind>=0 and kind<WEAPON_CRY.size() else ""
	if CRY.has(tone+own):
		pool.append(own)
		pool.append(own)
	pool=pool.filter(func(c): return c!=last_cry)
	last_cry=pool[randi()%pool.size()]
	return [last_cry,CRY[tone+last_cry]]
func sheet(name,cols,rows,margin=4):
	var atlas=paint("res://art/"+name+".png")
	var size=atlas.get_size()/Vector2(cols,rows)
	var results=[]
	for i in cols*rows:
		var tile=AtlasTexture.new()
		tile.atlas=atlas
		tile.region=Rect2(Vector2(i%cols,int(i/cols))*size,size).grow(-margin)
		tile.filter_clip=true
		results.append(tile)
	return results
func portraits_of(group,count):
	var result=[]
	for i in count:
		result.append(paint("res://art/cast/%s%02d.png"%[group,i]))
	return result

func prepare_fight():
	combat_images=portraits_of("foe",16)
	troop_images=sheet("troops",3,2)
	officer_images=portraits_of("officer",9)
	voices=AudioStreamPlayer.new()
	air=AudioStreamPlayer.new()
	add_child(voices)
	add_child(air)
	voices.volume_db=-2
	air.volume_db=-8
	var keys=["swish","bow","cleave"]
	keys.append_array(VOICE.values())
	keys.append_array(CRY.values())
	for key in keys:
		songs[key]=AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes("res://audio/"+key+".dat"))
func foe(n):
	if n in ["猛虎","吊睛虎"]: return combat_images[15]
	if n in ["江盗","巡船","牢头","刽子手","守将"]:
		return officer_images[["江盗","刽子手","牢头","巡船","守将"].find(n)+4]
	if n in FOES: return combat_images[FOES.find(n)]
	for i in range(1,H.size()):
		if H[i][0]==n: return art[i]
	for i in 36:
		if NPC[i][0].ends_with(n): return faces[i]
	return combat_images[11]
func inspect_enemy(tex,nm,detail_text):
	if busy or testing: return
	uninspect()
	inspect_card=Control.new()
	mount(inspect_card,1072,72,360,518)
	inspect_card.z_index=8
	var nodes=[box(1072,72,360,518,"301e20"),txt("敌阵    /    "+nm,1081,81,342,58,25,GOLD,1),pic(tex,1090,145,324,315),txt(detail_text,1095,468,309,111,21,PAPER,1,true)]
	for item in nodes:
		item.reparent(inspect_card)
func uninspect():
	if is_instance_valid(inspect_card):
		inspect_card.hide()
		inspect_card.queue_free()
	inspect_card=null
func hover_enemy(button,tex,nm,description):
	button.mouse_entered.connect(inspect_enemy.bind(tex,nm,description))
	button.mouse_exited.connect(uninspect)
func call_style(id):
	if id==6: return 6
	if id in [45,46]: return 7
	if id==16: return 1
	if id in [0,1,7,18,21,25,35,36]: return 0
	if id in [2,5,13,22,23,37,38]: return 3
	if id in [3,4,26,28]: return 2
	return 4
func toggle_shout():
	shouts=not shouts
	title()
func toggle_speed():
	quick=not quick
	title()
func rehearse(id=6,leave=Callable()):
	if not leave.is_valid(): leave=title
	clear("rehearse")
	pic(bg[2],0,0,1440,900,false)
	box(0,0,1440,900,"0d22284d")
	box(0,0,1440,102,"0c2428f5")
	txt("梁 山 演 武 场",48,19,388,66,34,GOLD)
	txt("点选人物，再按下方招式试演。演武不改变队伍和存档。",413,21,817,60,21,PAPER)
	btn("返回",1245,22,148,57,leave,JADE)
	var actor="女侠" if id==-1 else "少侠" if id==0 else H[id][0]
	var tex=female if id==-1 else male if id==0 else art[id]
	pic(tex,46,130,471,584)
	box(1063,111,366,581,"142729ee")
	txt("试 招 人 选",1077,136,331,58,27,GOLD,1)
	for i in 5:
		var n=[6,45,46,0,-1][i]
		btn(["鲁智深","吕方","郭盛","男主角","女主角"][i],1104,211+85*i,283,66,rehearse.bind(n,leave),RED if id==n else JADE)
	var move=H[max(id,0)][6]
	box(0,730,1440,170,"102327f5")
	txt(actor+"    /    "+("大铁棍" if id==6 else "方天画戟" if id>0 else "刀法"),49,744,500,67,30,GOLD)
	txt("报招已开启" if shouts and sound else "人声已关闭，可在首页开启音效及吆喝",49,812,640,52,20,PAPER)
	btn("试招    ·    "+move,673,772,389,80,try_move.bind(id,actor,tex,move),RED,26)
	if id==6: btn("战役    ·    禅杖护军",1080,772,317,80,try_move.bind(id,actor,tex,"禅杖护军"),JADE)
func try_move(id,nm,tex,move):
	var attacker={"id":maxi(0,id),"nm":nm,"p":Vector2i(3,3),"tex":tex}
	await show_hit(attacker,{"p":Vector2i(7,3)},call_style(attacker.id),move,false,false)
func show_hit(attacker,victim,kind,label,army_mode,enemy,damage=0):
	if testing or closing: return
	busy=true
	uninspect()
	var overlay=preload("res://strike.gd").new()
	mount(overlay,0,0,1440,900)
	overlay.mouse_filter=Control.MOUSE_FILTER_STOP
	overlay.z_index=30
	var id=attacker.id if not army_mode or enemy else front.gid(attacker.id)
	var nm=attacker.nm
	if (not enemy and id==6) or (enemy and nm=="鲁智深"): kind=6
	if enemy and nm in ["郭盛","吕方"]: kind=7
	var grid=Vector2(112,97) if army_mode else Vector2(115,100)
	var origin=Vector2(81,132) if army_mode else Vector2(81,154)
	overlay.a=origin+Vector2(attacker.pos if army_mode else attacker.p)*grid
	overlay.b=origin+Vector2(victim.pos if army_mode else victim.p)*grid
	overlay.font=font
	overlay.style=kind
	overlay.hostile=enemy
	overlay.caption=label if label in ["普攻","进击","敌军反击","反击"] else "方天画戟" if id in [45,46] else "大铁棍" if id==6 else "军阵专技" if army_mode else "绝技"
	overlay.actor=nm
	overlay.amount=damage
	var silent=nm in ["吊睛虎","猛虎","巡船","艨艟"]
	var move=move_name(label,kind,army_mode,attacker)
	var cry=pick_cry(kind,id,nm,enemy) if label in ["普攻","反击"] and not silent else []
	overlay.phrase=("猛扑" if "虎" in nm else "破浪") if silent else (move if cry.is_empty() else cry[0])+"！"
	var tex=attacker.tex if attacker.has("tex") else front.enemy_face(attacker) if army_mode and enemy else foe(nm) if enemy else art[id]
	var portrait=pic(tex,1093,136,315,307)
	portrait.reparent(overlay)
	var fast=quick and screen!="rehearse"
	var t=0.39 if fast else 0.55 if enemy else 0.76
	if sound and not fast and shouts and not silent:
		var duration=speak_move(move,id,nm,enemy) if cry.is_empty() else speak_clip(cry[1],cry_tone(id,nm,enemy)=="f",id,nm)
		t=maxf(t,duration+0.026)
		soundtrack.volume_db=-15
		air.volume_db=-14
		fx.volume_db=-13
	var tw=create_tween()
	tw.tween_method(overlay.tick,0.0,1.0,t)
	tw.parallel().tween_callback(whoosh.bind(kind)).set_delay(t*.43)
	if kind!=5: tw.parallel().tween_callback(effect.bind("hit")).set_delay(t*.64)
	await tw.finished
	soundtrack.volume_db=-10
	air.volume_db=-8
	fx.volume_db=-7
	overlay.queue_free()
	busy=false
func whoosh(kind):
	if sound and not closing:
		air.stream=songs["bow" if kind==1 else "cleave" if kind in [2,6,7] else "swish"]
		air.pitch_scale=1.5 if kind==5 else 1.0
		air.play()

var front
func _ready():
	get_tree().auto_accept_quit=false
	font=load("res://song.otf")
	art=portraits_of("hero",57)
	for i in 3: bg.append(load("res://art/b%d.png"%i))
	maps.append(bg[1])
	for i in 5: maps.append(load("res://art/m%d.png"%i))
	prepare_people()
	load_scrolls()
	music=AudioStreamPlayer.new()
	add_child(music)
	music.stream=load("res://string.wav")
	music.volume_db=-12
	prepare()
	prepare_fight()
	love=preload("res://letters.gd").new(self)
	front=preload("res://expedition.gd").new(self)
	testing="--check" in OS.get_cmdline_user_args() or "--wars" in OS.get_cmdline_user_args()
	if "--portraits" in OS.get_cmdline_user_args():
		test_portraits()
		return
	if "--moves" in OS.get_cmdline_user_args():
		test_moves()
		return
	if "--cinema-live" in OS.get_cmdline_user_args():
		play_timed_test()
		return
	if "--cinema" in OS.get_cmdline_user_args():
		testing=true
		test_film()
		return
	if "--effects" in OS.get_cmdline_user_args():
		test_effects()
		return
	if "--love" in OS.get_cmdline_user_args():
		testing=true
		var ok=love.test()
		get_tree().quit(0 if ok else 1)
		return
	if "--wars" in OS.get_cmdline_user_args():
		new_game()
		s.stage=20
		s.read=range(36)
		assembly(s)
		var passed=front.test_campaign()
		get_tree().quit(0 if passed else 1)
		return
	if not testing and not "--listen" in OS.get_cmdline_user_args():
		overture()
		return
	title()
	if testing: check_game()
	if "--listen" in OS.get_cmdline_user_args(): check_audio()

func clear(page):
	screen=page
	score("march" if page=="overture" else "letter" if page in ["letters","sunset"] else "lake" if page in ["title","builder","intro","dispatch","result"] else "march" if page in ["army","battle"] else "road")
	walking=false
	for n in get_children():
		if n not in [music,soundtrack,fx,air,voices]:
			remove_child(n)
			n.queue_free()

func mount(o,x,y,w,h):
	o.position=Vector2(x,y)
	o.size=Vector2(w,h)
	o.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(o)
	return o

func box(x,y,w,h,c):
	var o=ColorRect.new()
	o.color=Color(c)
	return mount(o,x,y,w,h)

func pic(tex,x,y,w,h,fit=true):
	var o=TextureRect.new()
	o.texture=tex
	o.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	if fit: o.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return mount(o,x,y,w,h)

func txt(t,x,y,w,h,z=24,c=INK,align=0,wrap=false):
	var o=Label.new()
	o.add_theme_font_override("font",font)
	o.add_theme_font_size_override("font_size",z)
	o.add_theme_color_override("font_color",Color(c))
	o.horizontal_alignment=align
	o.vertical_alignment=1
	if wrap: o.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
	o.text=str(t)
	return mount(o,x,y,w,h)

func style(c):
	var a=StyleBoxFlat.new()
	a.bg_color=Color(c)
	a.border_color=Color("dfbd8088")
	a.set_border_width_all(1)
	a.set_corner_radius_all(4)
	return a

func btn(t,x,y,w,h,fn,c=INK,z=22):
	var o=Button.new()
	o.text=t
	o.add_theme_font_override("font",font)
	o.add_theme_font_size_override("font_size",z)
	o.add_theme_color_override("font_color",Color(PAPER))
	o.add_theme_stylebox_override("normal",style(c))
	o.add_theme_stylebox_override("hover",style("885633" if c!=RED else "bc472e"))
	o.add_theme_stylebox_override("pressed",style("733321"))
	o.focus_mode=Control.FOCUS_NONE
	mount(o,x,y,w,h)
	o.mouse_filter=Control.MOUSE_FILTER_STOP
	o.pressed.connect(func():
		if busy or closing: return
		if sound: music.play()
		fn.call())
	return o

func title():
	clear("title")
	var old_save=read_slot(0)
	art[0]=female if old_save.get("sex",0) else male
	pic(title_art(old_save.get("sex",0)),0,0,1440,900,false)
	txt("梁 山 志    /    百 回 本 改 编",105,166,520,50,26,RED)
	txt("水浒群侠传",94,213,700,140,106)
	txt("风 雪 同 舟",106,362,530,68,42)
	box(106,451,460,2,RED)
	btn("初 入 江 湖",106,505,310,68,builder,RED,28)
	if not read_slot(0).is_empty(): btn("再 续 前 缘",106,589,310,68,restore.bind(0),JADE,28)
	btn("读 取 存 档",106,673 if not read_slot(0).is_empty() else 589,310,64,slots.bind(false))
	btn("重温序幕",579,810,178,54,overture)
	btn("演武场",401,810,157,54,rehearse,RED)
	txt("墨影    /    V4.6",106,809,435,40,22)
	btn("快战 开" if quick else "快战 关",780,810,140,54,toggle_speed,JADE)
	btn("吆喝 开" if shouts else "吆喝 关",940,810,140,54,toggle_shout)
	btn("配乐 开" if music_on else "配乐 关",1100,810,140,54,toggle_music,JADE)
	btn("音效 开" if sound else "音效 关",1260,810,140,54,toggle)
func toggle():
	sound=!sound
	title()

func start_dialog():
	clear("intro")
	pic(bg[0],0,0,1440,900,false)
	pic(art[0],65,50,540,805)
	box(639,110,735,675,"14282cf4")
	txt("序    /    柳叶渡",700,164,580,55,26,GOLD)
	txt("空船吃水浅",700,240,600,90,54,PAPER)
	txt("腊月，济州大雪。你叫"+char_alias+"，替乡亲押送一船赈粮。天亮时，船还在，粮却没了。\n\n岸上有人大喊「山贼劫粮」。你低头一看，雪地里两行深深的车辙，直通官道。\n\n背棍少年一脚踩住车辙。这半步，你在史家庄见过。",700,332,605,275,26,PAPER,0,true)
	btn("忆起史家庄",700,658,284,64,new_game.bind(char_alias,sex),RED)
	btn("返回",1010,658,170,64,title)
	if not read_slot(0).is_empty(): txt("新开局会替换自动存档，手动存档保留。",700,730,634,42,19,GOLD)
func new_game(user_name="沈砚",gender=0):
	s={"stage":0,"pos":[164,663],"loc":0,"team":[0],"owned":[0],"gear":[-1,-1,-1,-1],"gold":0,"power":0,"xp":0}
	upgrade(s)
	s.alias=user_name
	s.sex=gender
	identify()
	save_slot(0)
	meet(0) if not testing else world()
func slot(k):
	return "user://"+("check46" if testing or "--effects" in OS.get_cmdline_user_args() else "volume46")+str(k)+".sav"
func save_slot(k):
	var f=FileAccess.open(slot(k)+".tmp",FileAccess.WRITE)
	if not f:
		safe=false
		return
	f.store_var(s)
	f.close()
	safe=DirAccess.rename_absolute(slot(k)+".tmp",slot(k))==OK
func read_slot(k):
	var path=slot(k)
	if not FileAccess.file_exists(path) and not testing: path="user://volume45%d.sav"%k
	if not FileAccess.file_exists(path) and not testing: path="user://volume44%d.sav"%k
	if not FileAccess.file_exists(path) and not testing: path="user://volume43%d.sav"%k
	if not FileAccess.file_exists(path) and not testing: path="user://volume42%d.sav"%k
	if not FileAccess.file_exists(path) and not testing: path="user://volume41%d.sav"%k
	if not FileAccess.file_exists(path) and not testing: path="user://volume40%d.sav"%k
	if not FileAccess.file_exists(path) and not testing: path="user://volume37%d.sav"%k
	if not FileAccess.file_exists(path) and not testing: path="user://volume36%d.sav"%k
	if not FileAccess.file_exists(path) and not testing: path="user://volume35%d.sav"%k
	if not FileAccess.file_exists(path) and not testing: path="user://volume04%d.sav"%k
	if not FileAccess.file_exists(path) and not testing: path="user://volume03%d.sav"%k
	if not FileAccess.file_exists(path) and not testing: path="user://story%d.sav"%k
	var f=FileAccess.open(path,FileAccess.READ)
	if not f: return {}
	var data=f.get_var()
	if typeof(data)!=TYPE_DICTIONARY or not data.has_all(["stage","team","owned","pos","gear","gold","power","xp","loc"]): return {}
	return upgrade(data)
func restore(k):
	var data=read_slot(k)
	if data.is_empty(): return
	s=data
	identify()
	world()
func slots(playing=true):
	clear("slots")
	pic(bg[0],0,0,1440,900,false)
	txt("江湖纪事",115,83,660,100,60)
	for k in 4:
		var y=220+k*136
		var d=read_slot(k)
		box(115,y,1210,114,INK)
		txt("自动" if k==0 else "卷  "+str(k),152,y,142,114,27,GOLD)
		txt("空白" if d.is_empty() else "%s  %s  /  %d 战  ·  章回 %d  ·  征战 %d"%[d.alias,"女" if d.sex else "男",d.stage,d.read.size(),d.get("war",{}).get("won",0)],292,y,650,114,21,PAPER)
		if not d.is_empty(): btn("读取",1130,y+23,152,66,restore.bind(k),JADE)
		if playing and k>0: btn("写入" if d.is_empty() else "覆盖",945,y+23,152,66,write_manual.bind(k),RED)
	btn("返回",115,788,200,60,world if playing else title)
	if not safe: txt("写入失败，请检查存储权限",330,780,560,60,24,RED)
func write_manual(k):
	save_slot(k)
	slots()
func point(i):
	return Vector2(B.POS[i%9][0],B.POS[i%9][1])
# Positive requirements identify a companion, negative numbers identify side quests.
const NEED={13:39,16:12,18:14,22:10,26:24,27:29,28:19,32:30,33:31,34:32,36:35,38:37,43:42,44:43,46:45,50:49,52:51,53:41,54:49,15:-12,17:-11,23:-6,47:-5,40:-9,48:-7}
func missing(id):
	var req=NEED.get(id,0)
	if req>0 and not req in s.owned: return "先寻"+H[req][0]
	if req<0 and not (-req-1) in s.quests: return B.Q[-req-1][3]
	return ""
func waiting(id):
	return not id in s.owned and s.stage>=H[id][9] and missing(id)==""
func level():
	return 1+int(s.xp/100)
func upgrade(d):
	if not d.has("read"):
		d.read=[]
		d.next=0
	if not d.has("region"):
		d.region=0
		d.quests=[]
		d.active=[]
		d.manual=[]
		d.gear.resize(26)
		for k in range(4,26): d.gear[k]=-1
		d.power=min(d.power,5)
	if not d.has("alias"):
		d.alias="沈砚"
		d.sex=0
		for i in d.read:
			if i>=0 and i<36: add_companions(d,i)
	if not d.has("practice"):
		d.practice={}
		d.xp=min(2400,d.xp+20*d.read.size())
	d.team=cast_only(d.team)
	for k in d.gear.size():
		if d.gear[k]>=0 and not playable(d.gear[k]): d.gear[k]=-1
	assembly(d)
	if not d.has("war"):
		d.war={}
		if ready_for_wars(d) and not testing:
			for v in [5,4]:
				var f=FileAccess.open("user://campaign0%d.sav"%v,FileAccess.READ)
				if f:
					var old=f.get_var()
					if old is Dictionary and old.has_all(["won","done","secrets","line","bond"]):
						d.war=old
						break
	if not d.has("letters"):
		d.letters=[]
		for _sex in 2: d.letters.append({"answers":{},"friends":[],"mate":-1,"sent":[]})
	if not d.has("letters42"):
		var f=d.letters[1]
		if f.mate==2: f.mate=-1
		f.answers.erase(2)
		f.sent.erase(2)
		f.friends.erase(2)
		d.letters42=true
	return d

# Number of story episodes needed before each campaign battle and the ending.
const STEPS=[1,4,6,7,7,7,8,11,13,16,20,20,20,20,21,22,28,30,32,35,36]
const THREAD=[
	"少年把棍横在车辙上。我认出那半步，是当年王进在史家庄教他的。",
	"香纸上沾着火灰。史进说，上回见这样大的火，还是在自家庄上。",
	"老艄公说，押船的解差曾押送过林教头。林冲把我拉到火边，细说旧事。",
	"仓图上的刀印深浅不一。要认这把刀，得问当年在汴京卖刀的杨志。",
	"","",
	"水底三道拦江索，寻常船家解不开。我想起石碣村那张渔网。",
	"白胜指着铅封直摇头。那一担酒打哪儿来，我比押车的人清楚。",
	"当票上有阳谷药铺的押记。我同武松在阳谷查过一桩人命案。",
	"教头被锁在巷里。武松摸了摸腕上旧伤，说枷锁也有松动的时候。",
	"三庄共用一枚印，偏有两封信。要分真假，先得认清独龙冈的路。",
	"","","",
	"契书上写着登州。那年解家兄弟追一只虎，也追进了一场官司。",
	"断锁上刻着牢城的字号。顾大嫂把门一关，提起那回劫牢的险事。",
	"海商说，白纸黑字抵得过人命。柴进听了冷笑，提起家传的丹书铁券。",
	"欠粮册上赫然写着卢俊义。燕青说，卢家头一回遭祸，也始于几行字。",
	"西牢递来一截折箭。石秀认得这记号，催我赶在灯市开前动身。",
	"两本账只差一行。开仓前，众人先把晁天王那笔旧账说个分明。",
	"欠条烧尽，乡亲们捧来一碗新米。梁山钟响，该给一路同行的人排座了。"]
func pending():
	for i in STEPS[s.stage]:
		if i not in s.read: return i
	return -1
func next_main():
	if pending()>=0: meet(pending())
	elif s.stage<W.size(): go(W[s.stage][0])
	elif ready_for_wars(s): dispatch()
	else: world()

func total():
	var n=s.owned.size()-1
	for k in s.stage: n+=B.GROUP[k].split(" ").size()
	return n
func opened():
	return min(5,1+int((s.stage-5)/3.0)) if s.stage>=5 else 0
func region_name(i):
	return B.REG[int(i/9)]
func go(i):
	if i<0 or int(i/9)>opened(): return
	if int(i/9)!=s.region:
		s.region=int(i/9)
		s.loc=-1
		s.pos=[530,420]
	world()
	travel(i)

func world():
	flash=false
	clear("world")
	if testing: return
	pic(maps[s.region],0,0,1080,900,false)
	box(1080,0,360,900,"14272b")
	box(0,0,1080,75,"14272bf4")
	if ready_for_wars(s): btn("四方征战",25,11,190,51,dispatch,RED)
	else: txt("梁山志",25,11,184,51,28,GOLD)
	txt("等级 %d   归位 %d   银 %d"%[level(),total(),s.gold],223,6,291,60,19,PAPER)
	btn("主线章回",514,11,135,51,contents,RED,21)
	btn(love.badge(),657,11,108,51,love.open.bind(world),"923b46",20)
	btn("行箧",773,11,90,51,bag.bind(0,0),JADE)
	btn("存读",871,11,90,51,slots)
	btn("首页",969,11,90,51,title)
	for i in range(s.region*9,s.region*9+9):
		var p=point(i)
		var fresh=false
		for j in range(1,H.size()):
			if H[j][8]==i and waiting(j): fresh=true
		var primary=pending()<0 and s.stage<W.size() and W[s.stage][0]==i
		var mark="◆ " if primary else "＋ " if fresh else "◇ " if quest_at(i)>=0 else ""
		btn(mark+B.LOC[i],p.x-91,p.y+18,182,53,go.bind(i),RED if primary else JADE if fresh else INK,23)
	disc=Panel.new()
	var medallion=style("ffebbae8")
	medallion.set_corner_radius_all(52)
	medallion.set_border_width_all(4)
	medallion.border_color=Color(RED)
	disc.add_theme_stylebox_override("panel",medallion)
	mount(disc,s.pos[0]-51,s.pos[1]-93,102,102)
	hero=pic(art[0],0,0,87,130)
	hero.position=Vector2(s.pos[0],s.pos[1])-Vector2(43,110)
	box(0,793,1080,107,"14272bf2")
	txt("◆ 主线    ＋ 好汉    ◇ 支线     /     点击地名行走，抵达后在右侧交互" if safe else "写入失败，请检查存储权限",15,792,1050,41,20,PAPER,1)
	for k in 6:
		if k<=opened(): btn(B.REG[k],20+174*k,835,165,54,go.bind(k*9),RED if k==s.region else JADE)
		else: txt("%s · %d战"%( [B.REG[k],5+(k-1)*3]),20+174*k,835,165,54,20,"b5b4a1",1)
	txt(B.CH[opened()]+"    /    %d 战"%s.stage,1111,17,316,49,22,GOLD)
	if pending()>=0:
		var n=pending()
		txt(TALE[n][1],1110,65,315,65,31,PAPER)
		txt(THREAD[s.stage] if THREAD[s.stage]!="" else TALE[n][6].left(40)+"…",1111,129,296,145,21,PAPER,0,true)
		btn("续主线   ·   第 %d 篇"%(n+1),1112,289,296,57,next_main,RED)
	elif s.stage<W.size():
		var w=W[s.stage]
		txt(w[1],1110,65,315,65,38,PAPER)
		txt(w[2],1111,129,296,145,22,PAPER,0,true)
		btn(region_name(w[0])+" · "+B.LOC[w[0]],1112,289,296,57,go.bind(w[0]),RED)
	else:
		var n=s.get("war",{}).get("won",0)
		txt("四方征战",1111,66,310,65,39,PAPER)
		txt("天罡三十六将听令。"+("四方已定，可重返军帐翻阅隐卷。" if n==8 else "下一战  ·  "+front.EP[n][0]),1111,135,291,132,22,PAPER,0,true)
		btn("军帐    /    %d 战告捷"%n,1112,289,296,57,dispatch,RED)
	box(1110,367,297,1,"ad9065")
	txt("所在    /    "+(B.LOC[s.loc] if s.loc>=0 else "野外"),1112,376,304,58,25,GOLD)
	var y=440
	for j in range(1,H.size()):
		if H[j][8]==s.loc and waiting(j):
			btn("拜访  "+H[j][0],1112,y,296,51,talk.bind(j),JADE)
			y+=57
	var q=quest_at(s.loc)
	if q>=0:
		btn("◇ "+B.Q[q][3],1112,y,296,51,quest.bind(q),"845129")
		y+=57
	if pending()<0 and s.stage<W.size() and s.loc==W[s.stage][0]:
		btn("出战   ·   %d 人"%s.team.size(),1112,y,296,51,battle,RED)
	elif y==440: txt("此处暂无新消息",1112,y,300,54,21,PAPER)
	btn("聚义厅   /   编队与武学",1112,681,296,55,party.bind(0),JADE)
	btn("名册   /   寻访好汉",1112,747,296,55,roster.bind(0))
	btn("支线   /   %d 已完"%s.quests.size(),1112,813,296,55,journal)

func quest_at(loc):
	for k in 12:
		var q=B.Q[k]
		if k in s.quests or s.stage<q[2]: continue
		if loc==q[int(k in s.active)]: return k
	return -1
func journal():
	clear("journal")
	pic(bg[0],0,0,1440,900,false)
	txt("江湖逸事    /    %d · 12"%s.quests.size(),62,38,800,73,43)
	btn("返回舆图",1141,40,229,61,world)
	for k in 12:
		var q=B.Q[k]
		var x=62+(k%2)*669
		var y=140+int(k/2)*118
		box(x,y,642,104,INK)
		var pos=q[int(k in s.active)]
		txt(B.REG[int(pos/9)]+"    "+q[3],x+22,y+6,363,50,25,PAPER)
		txt(("武学" if k%2 else "装备")+" · "+q[6],x+22,y+52,375,41,20,GOLD)
		if k in s.quests: txt("已完成",x+405,y+18,215,68,22,GOLD,1)
		elif s.stage<q[2]: txt("第 %d 战后"%q[2],x+405,y+18,215,68,22,PAPER,1)
		else: btn(("交付 " if k in s.active else "接取 ")+B.LOC[pos],x+393,y+21,228,62,go.bind(pos),JADE)
func quest(k):
	clear("quest")
	var q=B.Q[k]
	var done=k in s.active
	pic(maps[s.region],0,0,1440,900,false)
	box(226,171,988,555,"14272bf5")
	txt("江湖逸事    /    "+B.LOC[q[0]]+" 至 "+B.LOC[q[1]],299,211,800,62,23,GOLD)
	txt(q[3],299,288,833,75,46,PAPER)
	txt(q[5] if done else q[4],299,366,806,119,27,PAPER,0,true)
	txt("酬谢     银 30 两    ·    "+q[6],299,497,808,62,24,GOLD)
	btn("收下酬谢" if done else "接取并前往",299,598,288,64,advance_quest.bind(k),RED)
	btn("返回",623,598,182,64,world)
func advance_quest(k):
	if k in s.quests: return
	if k in s.active:
		s.active.erase(k)
		s.quests.append(k)
		s.gold+=30
		save_slot(0)
		world()
	else:
		s.active.append(k)
		save_slot(0)
		go(B.Q[k][1])

func travel(i):
	if walking: return
	goal=point(i)
	destination=i
	walking=true
func _unhandled_input(e):
	if screen=="world" and e is InputEventMouseButton and e.pressed and e.button_index==1 and e.position.x<1080 and e.position.y>75 and not walking:
		goal=e.position.clamp(Vector2(50,108),Vector2(1025,800))
		destination=-1
		walking=true
		for i in range(s.region*9,s.region*9+9):
			if goal.distance_to(point(i))<80:
				goal=point(i)
				destination=i
	if e.is_action_pressed("ui_cancel"):
		if screen=="rehearse" and not busy: title()
		elif screen=="letters": love.leave()
		elif screen=="builder": cancel_hero()
		elif screen in ["leaf","meet","reply","lotus"]: contents(int(chapter/9))
		elif screen=="contents": world()
		elif screen in ["dojo","party","talk","roster","journal","quest","bag"]: world()
		elif screen=="intro": title()
func _process(dt):
	if not walking: return
	var p=Vector2(s.pos[0],s.pos[1]).move_toward(goal,dt*710)
	s.pos=[p.x,p.y]
	if not testing: disc.position=p-Vector2(51,93)
	if not testing: hero.position=p-Vector2(43,110+abs(sin(Time.get_ticks_msec()/80.0))*6)
	if p==goal:
		s.loc=destination
		save_slot(0)
		world()

func talk(id):
	clear("talk")
	pic(bg[0],0,0,1440,900,false)
	pic(art[id],48,45,555,805)
	box(654,116,720,670,"14272bf5")
	txt(B.LOC[H[id][8]]+"    /    "+H[id][1],718,162,540,58,26,GOLD)
	txt(H[id][0],714,224,580,95,60,PAPER)
	txt(H[id][10],719,336,588,178,28,PAPER,0,true)
	txt(("绝技    "+H[id][6]+"    ·    "+H[id][7]) if playable(id) else "地煞    /    剧情人物",719,547,610,62,24,GOLD)
	btn("相识留名" if not playable(id) else "一同上路" if s.team.size()<6 else "结义并入后备",720,656,270,64,recruit.bind(id),RED)
	btn("稍后再会",1014,656,236,64,world)
func recruit(id):
	if waiting(id):
		s.owned.append(id)
		if playable(id) and s.team.size()<6: s.team.append(id)
		save_slot(0)
	if total()==108 and pending()<0: ending()
	else: world()

func stats(i):
	var a=H[i]
	var v=[a[2]+(level()-1)*6,a[3]+2*(level()-1)+2*s.power,a[4],a[5]]
	for k in s.gear.size():
		if s.gear[k]==i: v[B.GEAR[k][0]]+=B.GEAR[k][1]
	if 0 in s.manual: v[3]+=1
	if 1 in s.manual: v[1]+=6
	if 3 in s.manual: v[0]+=40
	if 4 in s.manual: v[2]+=1
	return v
func item(k):
	return W[k][5] if k<20 else B.Q[(k-20)*2][6]
func bonus(k):
	return ["体力","攻击","射程","移动"][B.GEAR[k][0]]+" +"+str(B.GEAR[k][1])
func unlocked(k):
	return s.stage>k if k<20 else ((k-20)*2 in s.quests)
func bag(i,page):
	clear("bag")
	pic(bg[0],0,0,1440,900,false)
	txt("行箧   /   "+H[i][0],66,24,496,72,41)
	txt("体力 %d    攻 %d    射程 %d    移动 %d"%stats(i),553,32,566,63,23)
	btn("返回聚义厅",1148,31,222,63,party.bind(i))
	for k in range(page*10,min(26,page*10+10)):
		var x=65+667*(k%2)
		var y=125+133*int((k%10)/2)
		var owner=s.gear[k]
		box(x,y,638,117,JADE if owner==i else INK)
		txt(item(k),x+27,y+9,252,58,27,PAPER)
		txt(bonus(k),x+27,y+63,242,43,21,GOLD)
		if unlocked(k):
			txt(H[owner][0] if owner>=0 else "闲置",x+245,y+25,187,68,22,PAPER,1)
			btn("卸下" if owner==i else "转交" if owner>=0 else "装备",x+450,y+25,161,67,equip.bind(i,k),RED)
		else: txt("第 %d 战后"%(k+1) if k<20 else B.Q[(k-20)*2][3],x+317,y+25,290,67,22,GOLD,2)
	txt("每人至多三件，装备满时请先卸下。",66,798,800,65,23)
	for k in 3: btn(str(k+1),1020+121*k,799,107,64,bag.bind(i,k),RED if k==page else INK)
func equip(i,k):
	if s.gear[k]==i: s.gear[k]=-1
	elif s.gear.count(i)<3: s.gear[k]=i
	save_slot(0)
	bag(i,int(k/10))
func study(k,i):
	if k in s.manual: s.manual.erase(k)
	elif s.manual.size()<2: s.manual.append(k)
	save_slot(0)
	party(i)
func party(i):
	if not playable(i): return npc_info(H[i][0])
	var crew=cast_only(s.owned)
	clear("party")
	pic(bg[0],0,0,1440,900,false)
	box(0,0,385,900,INK)
	txt("聚义厅    %d / 6"%s.team.size(),28,15,350,68,34,GOLD)
	var page=int(crew.find(i)/10)
	for j in range(page*10,min(crew.size(),page*10+10)):
		var id=crew[j]
		btn(("出阵    " if id in s.team else "后备    ")+H[id][0],28,92+(j%10)*57,324,52,party.bind(id),RED if id==i else JADE if id in s.team else INK)
	for k in int(ceil(crew.size()/10.0)):
		btn(str(k+1),28+k*55,673,51,55,party.bind(crew[10*k]),RED if page==k else INK)
	if s.stage>0: btn("演武   ·   重战上关",28,740,324,54,battle.bind(true),JADE)
	btn("返回舆图",28,809,324,62,world)
	pic(art[i],392,86,468,716)
	box(865,0,575,900,"14272bf6")
	txt(H[i][1]+("   /   等级 25 · 圆满" if level()==25 else "   /   等级 %d   ·   经验 %d / 100"%[level(),s.xp%100]),901,19,517,46,22,GOLD)
	txt(H[i][0],901,74,286,80,39 if i==0 else 48,PAPER)
	if i==0: btn("修改名帖",1205,84,190,57,builder.bind(2),JADE)
	if i!=0:
		if i in s.team or s.team.size()<6: btn("转为后备" if i in s.team else "编入队伍",1205,84,190,57,swap.bind(i),RED)
		else: txt("请先撤下一人",1200,84,220,57,22,GOLD)
	txt("体力 %d    攻击 %d    射程 %d    移动 %d"%stats(i),901,157,528,50,21,PAPER)
	txt("绝技   /   "+H[i][6]+" · "+H[i][7],901,213,528,53,24,GOLD)
	txt(detail(i),901,264,495,72,21,PAPER,0,true)
	btn("行箧    /    穿戴 %d 件    ·    更换装备"%s.gear.count(i),901,347,491,58,bag.bind(i,0),JADE)
	txt("全队心法   /   启用 %d · 2    支线解锁"%s.manual.size(),901,421,511,62,23,GOLD)
	for k in 6:
		var x=901+k%2*250
		var y=490+int(k/2)*61
		var q=B.Q[k*2+1]
		if k*2+1 in s.quests: btn(q[6]+" "+B.PASSIVE[k],x,y,242,55,study.bind(k,i),RED if k in s.manual else JADE,19)
		else: txt(q[6]+" · "+q[3],x,y,242,53,19,"b4bdb4",1)
	txt("银 %d 两    /    全队武学 %d 阶    /    绝技 %d 重"%[s.gold,s.power,rank_of(i)+1],901,690,510,51,22,GOLD)
	btn("修炼   ·   "+H[i][6]+"    /    全队练武",901,758,491,70,dojo.bind(i),RED,23)

func rank_of(i):
	return min(4,int(s.practice.get(i,0)/40))
func focus(i):
	return 40+rank_of(i)*6
func cooldown(i):
	return 2 if rank_of(i)==4 else 3
func gain(ids,amount,points):
	var lv=level()
	var before=s.xp
	s.xp=min(2400,s.xp+amount)
	var line="经验 +%d"%(s.xp-before) if before<2400 else "等级已满"
	if level()>lv: line+=" · 升至 %d 级"%level()
	var raised=[]
	for id in ids:
		var old=rank_of(id)
		s.practice[id]=min(160,s.practice.get(id,0)+points)
		if rank_of(id)>old: raised.append(H[id][0])
	if raised.size(): line+="  /  "+"、".join(raised)+"绝技突破"
	elif points: line+="  /  出战熟练 +%d"%points
	return line
var progress_line=""
func dojo(i):
	clear("dojo")
	pic(bg[0],0,0,1440,900,false)
	pic(art[i],26,59,506,773)
	box(536,48,836,804,"12282bf6")
	txt("演武堂    /    "+H[i][0],594,86,540,67,35,GOLD)
	txt("银 %d 两"%s.gold,1076,88,232,60,24,PAPER,2)
	var n=rank_of(i)
	var pts=s.practice.get(i,0)
	txt(H[i][6]+"   ·   "+["入门","小成","纯熟","精通","化境"][n]+"     熟练 %d / 160"%pts,595,173,710,52,27,PAPER)
	for j in 4:
		box(596+j*178,241,168,10,"445456")
		if pts>40*j: box(596+j*178,241,168*min(40,pts-40*j)/40.0,10,GOLD)
	txt(("群疗 %d 点"%focus(i) if H[i][7]=="疗伤" else "绝技伤害 +%d%%"%(n*8))+"    /    冷却 %d 轮"%(cooldown(i)-1),596,267,720,48,23,GOLD)
	txt("每 40 点升一重，化境冷却减一轮。首胜出战 +10，演武 +5。",596,317,734,48,21,PAPER)
	if n<4 and s.gold>=20: btn("单练  ·  熟练 +%d    /    20 两"%min(20,160-pts),596,382,422,60,polish.bind(i),RED)
	else: txt("绝技已至化境" if n==4 else "单练需 20 两",596,382,500,60,23,GOLD)
	if n<4: txt("下重群疗 %d"%(focus(i)+6) if H[i][7]=="疗伤" else "下重伤害 +%d%%"%((n+1)*8),1035,382,278,60,21,GOLD)
	box(596,468,706,1,GOLD)
	txt("全队等级 %d / 25    ·    武学 %d / 12 阶"%[level(),s.power],596,492,710,56,28,PAPER)
	txt("每升一级体力 +6、攻击 +2。"+("等级已满" if level()==25 else "距下一级还需 %d 经验"%(100-s.xp%100)),596,554,710,55,22,GOLD)
	if s.gold>=60 and s.power<12: btn("合练  ·  全队攻击 +2    /    60 两",596,628,459,60,train.bind(i),JADE)
	else: txt("合练已圆满" if s.power==12 else "合练需 60 两",596,628,500,60,23,GOLD)
	btn("返回聚义厅",596,739,301,64,party.bind(i))
	btn("返回舆图",990,739,310,64,world,JADE)
func polish(i):
	if s.gold<20 or rank_of(i)>=4: return
	s.gold-=20
	gain([i],0,20)
	save_slot(0)
	dojo(i)

func detail(i):
	return {"穿云":"攻击目标与其身后一格的敌人，造成一倍半伤害。","汲血":"攻击目标，并按伤害的一半恢复体力。","震慑":"攻击目标并使其下次行动完全停顿。","重击":"对单个目标造成双倍攻击伤害。","横扫":"攻击目标，并对其四邻敌军造成等量伤害。","护阵":"攻击目标，本轮全队所受伤害减半。","定身":"攻击目标，使其下一回合无法移动，仍可攻击。","疗伤":"无需选目标，全队恢复 %d 点体力。"%focus(i)}[H[i][7]]
func swap(i):
	if not playable(i) or not i in s.owned or i==0: return
	if i in s.team: s.team.erase(i)
	elif s.team.size()<6: s.team.append(i)
	save_slot(0)
	party(i)

func train(i):
	if s.gold<60 or s.power>=12: return
	s.gold-=60
	s.power+=1
	save_slot(0)
	dojo(i)
func roster(page):
	clear("roster")
	pic(bg[0],0,0,1440,900,false)
	box(0,0,1440,900,"f7e9cbdc")
	txt("聚义名册    /    "+["天罡","地煞 · 上","地煞 · 下"][page],63,23,900,77,43)
	btn("返回舆图",1160,34,214,60,world)
	var names=B.ROSTER.split(" ")
	for j in 36:
		var k=j+page*36
		var nm=names[k]
		var line=""
		var c=INK
		var fn=Callable()
		for i in range(1,H.size()):
			if H[i][0]==nm:
				line="已结义" if i in s.owned else B.LOC[H[i][8]] if waiting(i) else "%d战后"%H[i][9]
				c=JADE if i in s.owned else RED if waiting(i) else INK
				if waiting(i): fn=go.bind(H[i][8])
				elif i in s.owned: fn=party.bind(i)
				elif s.stage>=H[i][9] and missing(i)!="":
					line=missing(i)
					c="734f38"
					var need=NEED[i]
					if need<0: fn=journal
					elif waiting(need): fn=go.bind(H[need][8])
		for a in B.GROUP.size():
			if nm in B.GROUP[a].split(" "):
				line="已归位" if s.stage>a else "随第%d战"%(a+1)
				c="695333" if s.stage>a else INK
		var x=65+j%4*331
		var y=122+int(j/4)*70
		if page>0 and (not fn.is_valid() or c==JADE): fn=npc_info.bind(nm)
		if page>0 and line=="已结义": line="已相识"
		if fn.is_valid(): btn("",x,y,316,61,fn,c)
		else: box(x,y,316,61,c)
		txt("%03d   %s"%[k+1,nm],x+13,y,163,61,22,PAPER)
		txt(line,x+159,y,144,61,20,GOLD,2)
	txt("归位 %d / 108    天罡 %d / 36    地煞仅参与剧情"%[total(),cast_only(s.owned).size()-1],67,773,941,78,22)
	for k in 3: btn(str(k+1),1050+110*k,778,94,62,roster.bind(k),RED if k==page else INK)

var drill=false
var field=0
var units=[]
var turn=1
var sel=0
var skill=false
var shield=false
var logline=""
const DIR=[Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT]
func add_unit(id,nm,v,p):
	units.append({"id":id,"nm":nm,"hp":v[0],"cap":v[0],"atk":v[1],"reach":v[2],"step":v[3],"p":p,"done":false,"moved":false,"cd":0,"root":false,"stun":false})
func battle(practice=false):
	flash=false
	drill=practice
	field=max(0,s.stage-1) if drill else s.stage
	clear("battle")
	units=[]
	turn=1
	sel=0
	skill=false
	shield=false
	logline="先点青格移动，再点红格攻击。也可直接选择队友。"
	for j in s.team.size():
		var i=s.team[j]
		add_unit(i,H[i][0],stats(i),Vector2i(1-j%2,[3,2,4,5,1,6][j]))
	for j in W[field][3].size():
		var a=B.ENEMY[W[field][3][j]]
		var v=a.slice(1)
		var rank=max(0,field-4)+(2 if drill else 0)
		v[0]+=rank*(11 if j==3 else 7)
		v[1]+=int(rank*1.35)
		add_unit(-1,a[0],v,Vector2i(6+j%2,[3,2,4,1,5,0,6][j]))
	draw_board()
func barrier(p):
	if field<5: return false
	var obstacles=[[Vector2i(4,1),Vector2i(4,5)],[Vector2i(3,3),Vector2i(5,3)],[Vector2i(4,2),Vector2i(4,4)]]
	return p in obstacles[field%3]
func at(p):
	for j in units.size():
		if units[j].hp>0 and units[j].p==p: return j
	return -1
func dist(p,q):
	return abs(p.x-q.x)+abs(p.y-q.y)
func moves(u):
	var queue=[u.p]
	var seen={u.p:0}
	for p in queue:
		if seen[p]>=u.step: continue
		for d in DIR:
			var q=p+d
			if q.x>=0 and q.x<9 and q.y>=0 and q.y<7 and not seen.has(q) and not barrier(q) and at(q)<0:
				queue.append(q)
				seen[q]=seen[p]+1
	return queue
func alive(friendly):
	var a=[]
	for j in units.size():
		if units[j].hp>0 and (units[j].id>=0)==friendly: a.append(j)
	return a
func can_hit(u,p):
	return dist(u.p,p)<=u.reach
func select_skill():
	var u=units[sel]
	if u.cd>0: return
	if H[u.id][7]=="疗伤":
		if not testing: await show_hit(u,u,5,H[u.id][6],false,false,focus(u.id))
		for j in alive(true): units[j].hp=min(units[j].cap,units[j].hp+focus(u.id))
		u.cd=cooldown(u.id)
		logline="杏林春暖，全队恢复 %d 点体力。"%focus(u.id)
		finish()
	else:
		skill=!skill
		draw_board()
func click_cell(p):
	var u=units[sel]
	var j=at(p)
	if j<0:
		if not u.moved and p in moves(u):
			u.p=p
			u.moved=true
			draw_board()
	elif units[j].id>=0:
		if not units[j].done:
			sel=j
			skill=false
			draw_board()
	elif can_hit(u,p):
		strike(j)
func strike(j):
	var u=units[sel]
	var victim=units[j]
	var effect=H[u.id][7] if skill else ""
	var dmg=u.atk*(2 if effect=="重击" else 1)
	if not flash and not skill and 2 in s.manual: dmg+=10
	if effect=="震慑": victim.stun=true
	if effect=="汲血": u.hp=min(u.cap,u.hp+int(dmg/2))
	if effect=="穿云": dmg=int(dmg*1.5)
	if skill: dmg=roundi(dmg*(1.0+0.08*rank_of(u.id)))
	if not testing:
		draw_board()
		await show_hit(u,victim,call_style(u.id),H[u.id][6] if skill else "普攻",false,false,dmg)
	var delta=victim.p-u.p
	var behind=victim.p+(Vector2i(sign(delta.x),0) if abs(delta.x)>=abs(delta.y) else Vector2i(0,sign(delta.y)))
	if skill: u.cd=cooldown(u.id)
	if effect=="护阵": shield=true
	if effect=="定身": victim.root=true
	for k in alive(false):
		if k==j or (effect=="穿云" and units[k].p==behind) or (effect=="横扫" and dist(units[k].p,victim.p)==1):
			units[k].hp-=dmg
	logline="%s 使出%s，%s 受到 %d 点伤害。"%[u.nm,H[u.id][6] if skill else "普攻",victim.nm,dmg]
	finish()
func finish():
	skill=false
	units[sel].done=true
	if alive(false).is_empty():
		win()
		return
	for j in alive(true):
		if not units[j].done:
			sel=j
			draw_board()
			return
	var hurt=0
	for k in alive(false):
		var e=units[k]
		if e.stun:
			e.stun=false
			e.root=false
			continue
		var friends=alive(true)
		if friends.is_empty(): break
		var target=units[friends[0]]
		for j in friends:
			var a=units[j]
			if dist(a.p,e.p)*1000+a.hp<dist(target.p,e.p)*1000+target.hp: target=a
		if not e.root and not can_hit(e,target.p):
			var best=e.p
			for p in moves(e):
				if dist(p,target.p)<dist(best,target.p): best=p
				if dist(best,target.p)<=e.reach: break
			e.p=best
		e.root=false
		if can_hit(e,target.p):
			var damage=int(e.atk/2) if shield else e.atk
			if not testing:
				sel=friends[0]
				draw_board()
				var kind=1 if e.nm in ["弓手","弩手","猎手"] else 3 if e.nm in ["铁骑","护卫","禁军","董平"] else 2 if e.nm in ["蒋门神","猛虎","吊睛虎","郑屠","江盗","伏兵"] else 0 if e.nm in ["刀手","刽子手","水鬼","甲士"] else 4
				await show_hit(e,target,kind,"反击",false,true,damage)
			target.hp-=damage
			hurt+=damage
	if alive(true).is_empty():
		if flash:
			effect("loss")
			leaf(chapter,3)
		else: result(false)
		return
	turn+=1
	shield=false
	logline="敌军行动完毕，我方共受 %d 点伤害。"%hurt
	for j in alive(true):
		if not flash and 5 in s.manual: units[j].hp=min(units[j].cap,units[j].hp+12)
		units[j].done=false
		units[j].moved=false
		units[j].cd=max(0,units[j].cd-1)
	sel=alive(true)[0]
	draw_board()
func win():
	if flash:
		close_leaf()
		return
	if drill:
		s.gold+=15
		progress_line=gain(s.team,10,5)
		save_slot(0)
		result(true)
		return
	s.stage+=1
	progress_line=gain(s.team,80,10)
	s.gold+=60
	save_slot(0)
	result(true)
func ending():
	progress_line=""
	drill=false
	result(true)
func result(victory):
	effect("win" if victory else "loss")
	clear("result")
	if testing: return
	pic(bg[0],0,0,1440,900,false)
	var last=s.stage==W.size()
	var united=total()==108 and pending()<0 and not drill
	var heading="百八聚义" if united else "战捷   ·   "+W[s.stage-1][1]
	if united: pic(art[12],836,70,491,760)
	txt("水 浒 群 侠 传    /    %d 战"%s.stage,106,99,780,58,27,RED)
	if drill: heading="演武胜出"
	txt(heading if victory else "暂避锋芒",101,175,1020,110,59)
	var line="雪停了。宋江向晁盖灵前敬酒，揭开石碣上的红绸，三十六天罡、七十二地煞，一个不少。"+s.alias+"把那半张香纸放在案头，端起了第一碗酒。" if united else W[s.stage-1][4]
	if drill: line="鼓声三通，双方收兵。今日演武的赏银已经交到你手里。"
	txt(line if victory else "众人退回了落脚处。拜访好汉，换上新兵器，练好心法再来一战。",109,284,631,183,28,INK,0,true)
	if victory and progress_line!="": txt(progress_line,110,581,1060,36,19,JADE)
	if drill and victory: txt("赏银 +15",110,526,450,50,24,RED)
	elif victory:
		txt("归位   "+B.REPORT[s.stage-1],110,476,773,52,23,INK)
		txt("本战所得    银 +60    "+W[s.stage-1][5],110,538,762,56,25,RED)
	txt("天罡 %d / 36    ·    归位 %d / 108"%[cast_only(s.owned).size()-1,total()],110,610,760,55,23)
	if victory and not drill and pending()>=0:
		txt(THREAD[s.stage],788,334,525,206,26,JADE,0,true)
		btn("续主线 · "+TALE[pending()][1],110,708,265,68,next_main,RED,20)
	else: btn("继续游历" if last else "返回舆图",110,708,253,68,world,RED)
	btn("聚义厅",390,708,205,68,party.bind(0))
	if united: btn("四方征战",621,708,239,68,dispatch,JADE)

func draw_board():
	if testing: return
	clear("battle")
	pic(bg[2],0,0,1440,900,false)
	box(0,0,1440,81,INK)
	txt(("主线 · "+TALE[chapter][1]) if flash else ("演武 %d    /    %s" if drill else "第 %d 战    /    %s")%[field+1,W[field][1]],33,0,430,81,28,GOLD)
	txt("回合 %d      我方 %d 人    ·    敌军 %d 人"%[turn,alive(true).size(),alive(false).size()],460,0,440,81,23,PAPER)
	var u=units[sel]
	var area=[] if u.moved else moves(u)
	for r in 7:
		for col in 9:
			var p=Vector2i(col,r)
			var j=at(p)
			var x=25+115*col
			var y=105+100*r
			var c="452d1d39"
			if p in area: c="236d68aa"
			if j>=0 and units[j].id<0: c="ae321dea" if can_hit(u,p) else "52211ebd"
			if j==sel: c="f4c161ee"
			if j>=0 and units[j].done: c="2633319e"
			if barrier(p):
				box(x,y,113,98,"342822db")
				txt("栅",x,y,113,98,38,GOLD,1)
				continue
			var cell=btn("",x,y,113,98,click_cell.bind(p),c)
			if j<0: continue
			var a=units[j]
			if a.id>=0:
				pic(art[a.id],x+1,y+1,60,88)
				box(x+52,y+4,59,80,"112c2adf")
				txt(a.nm if a.nm.length()<=3 else "主角",x+53,y+7,57,38,18,PAPER,1)
				txt(str(a.hp),x+54,y+41,55,36,19,GOLD,1)
			else:
				var tex=foe(a.nm)
				pic(tex,x+3,y+5,54,76)
				txt(a.nm,x+57,y+4,55,33,17,PAPER,1)
				txt(str(a.hp),x+57,y+33,55,30,18,GOLD,1)
				txt("晕" if a.stun else "封" if a.root else "敌",x+57,y+59,55,22,15,PAPER,1)
				hover_enemy(cell,tex,a.nm,"体力 %d / %d    攻击 %d\n射程 %d    移动 %d"%[a.hp,a.cap,a.atk,a.reach,a.step])
			box(x+6,y+86,101,6,INK)
			box(x+6,y+86,101.0*a.hp/a.cap,6,"ef8057" if a.id<0 else "7ae0ba")
	box(0,831,1080,69,INK)
	txt(logline,30,831,1028,69,23,PAPER)
	box(1080,0,360,900,"14272bf9")
	txt("我方行动    /    "+("已移动" if u.moved else "可移动"),1111,17,311,55,22,GOLD)
	pic(art[u.id],1110,81,299,290)
	txt(u.nm,1110,374,300,59,35,PAPER,1)
	txt("体力 %d/%d   攻 %d   射程 %d"%[u.hp,u.cap,u.atk,u.reach],1091,441,337,49,21,GOLD,1)
	txt(detail(u.id),1114,493,294,93,20,PAPER,0,true)
	btn(H[u.id][6]+("  ·  "+str(u.cd)+" 回合" if u.cd>0 else "  ·  取消" if skill else "  ·  发动"),1111,602,298,59,select_skill,INK if u.cd>0 else RED)
	if field>=5: txt("栅挡路可穿射",910,0,164,81,18,GOLD,1)
	txt("请选择亮红色敌军" if skill else "青格移动   /   亮红格攻击",1100,672,320,49,21,GOLD,1)
	btn("待命",1111,736,139,56,finish,JADE)
	btn("自动一步",1260,736,149,56,auto_step,JADE)
	btn("重选主线路线" if flash else "撤回舆图",1111,812,298,56,withdraw)

func auto_step():
	var u=units[sel]
	skill=false
	if H[u.id][7]=="疗伤" and u.cd==0:
		for j in alive(true):
			if units[j].cap-units[j].hp>=35:
				select_skill()
				return
	var targets=alive(false)
	var best=targets[0]
	for k in targets:
		if dist(u.p,units[k].p)<dist(u.p,units[best].p): best=k
	if not u.moved and not can_hit(u,units[best].p):
		var next=u.p
		for p in moves(u):
			if dist(p,units[best].p)<dist(next,units[best].p): next=p
			if can_hit_from(next,units[best].p,u.reach): break
		u.p=next
		u.moved=true
	if can_hit(u,units[best].p):
		skill=u.cd==0 and H[u.id][7]!="疗伤"
		strike(best)
	else: finish()
func can_hit_from(p,q,r):
	return dist(p,q)<=r
const TALE=preload("res://chronicle.gd").EP
var chapter=0
var route=0
var flash=false
var painted=[]
func load_scrolls():
	var page=load("res://art/tales.png")
	for k in 4:
		var frame=AtlasTexture.new()
		frame.atlas=page
		frame.region=Rect2((k%2)*768,int(k/2)*512,768,512)
		frame.filter_clip=true
		painted.append(frame)
	painted.append_array([maps[2],maps[1],maps[5],maps[0]])
var male
var female
var faces=[]
var naming
var preview
var warning
var sex=0
var create_mode=0
var sexes=[]
var char_alias="沈砚"
var report=""
var reached=false
const NPC=preload("res://encounters.gd").CAST
func prepare_people():
	male=art[0]
	female=paint("res://art/cast/heroine00.png")
	faces=portraits_of("guest",36)
	lotus=paint("res://art/cast/pan00.png")
func identify():
	H[0][0]=s.alias
	art[0]=female if s.sex==1 else male
func builder(mode=0):
	create_mode=mode
	clear("builder")
	pic(bg[0],0,0,1440,900,false)
	box(681,62,685,773,"12282bf6")
	sex=s.sex if mode==2 else 0
	preview=pic(female if sex else male,54,46,581,806)
	txt("江 湖 名 帖    /    "+("改名换装" if mode==2 else "渡江客"),740,102,533,56,25,GOLD)
	txt("敢问阁下尊姓大名？",737,167,595,84,47,PAPER)
	naming=LineEdit.new()
	naming.add_theme_font_override("font",font)
	naming.add_theme_font_size_override("font_size",34)
	naming.add_theme_color_override("font_color",Color(INK))
	naming.add_theme_color_override("caret_color",Color(RED))
	naming.add_theme_stylebox_override("normal",style(PAPER))
	naming.add_theme_stylebox_override("focus",style("fff2d6"))
	naming.alignment=HORIZONTAL_ALIGNMENT_CENTER
	naming.max_length=6
	naming.text=s.alias if mode==2 else "沈砚"
	mount(naming,742,274,560,71)
	naming.mouse_filter=Control.MOUSE_FILTER_STOP
	naming.text_submitted.connect(func(_value): submit_hero())
	txt("一至六个汉字、字母或数字    /    可混用",743,353,565,50,21,GOLD)
	sexes=[btn("男侠",742,427,267,69,set_sex.bind(0)),btn("女侠",1033,427,269,69,set_sex.bind(1))]
	set_sex(sex)
	txt("女侠四段、男侠三段姻缘，进度分开保存。\n可在聚义厅更改名帖，切回后续接旧缘。",742,511,558,106,23,PAPER,0,true)
	warning=txt("",742,613,570,54,21,GOLD)
	btn(["前往柳叶渡","前往柳叶渡","保存名帖"][mode],742,691,324,74,submit_hero,RED,25)
	btn("返回",1089,691,211,74,cancel_hero)
	naming.grab_focus()
	naming.select_all()
func set_sex(value):
	sex=value
	preview.texture=female if sex else male
	for i in 2:
		sexes[i].text=(["男侠","女侠"][i])+("   ◆" if i==sex else "")
		sexes[i].add_theme_stylebox_override("normal",style(JADE if i==sex else INK))
func valid_alias(t):
	if t.length()<1 or t.length()>6: return false
	for i in t.length():
		var c=t.unicode_at(i)
		if not ((c>=19968 and c<=40959) or (c>=48 and c<=57) or (c>=65 and c<=90) or (c>=97 and c<=122)): return false
	return true
func cancel_hero():
	if create_mode==2: party(0)
	else: title()
func submit_hero():
	char_alias=naming.text.strip_edges()
	if not valid_alias(char_alias):
		warning.text="请用一至六个汉字、英文字母或数字。"
		return
	if create_mode==2:
		s.alias=char_alias
		s.sex=sex
		identify()
		save_slot(0)
		party(0)
	elif create_mode==1:
		new_game(char_alias,sex)
		contents()
	else:
		art[0]=preview.texture
		start_dialog()
func add_companions(d,n):
	var added=[]
	for id in NPC[n][2]:
		if id in d.owned: continue
		d.owned.append(id)
		if not playable(id): added.append(H[id][0]+"·相识")
		elif d.team.size()<6:
			d.team.append(id)
			added.append(H[id][0]+"·出战")
		else: added.append(H[id][0]+"·后备")
	return added
func reward_names(i):
	var labels=[]
	for id in NPC[i][2]: labels.append(H[id][0])
	return "、".join(labels)
var lotus
func meet(i):
	if i not in s.read and i!=pending(): return
	if i==12: pan_scene(-1)
	else: encounter(i)
func pan_scene(k):
	chapter=12
	clear("lotus")
	pic(painted[0],0,0,1440,900,false)
	box(0,0,1440,900,"12242894")
	pic(lotus,61,57,523,786)
	box(584,57,795,786,"102429f7")
	txt("阳谷县   /   武家楼上",645,106,600,52,24,GOLD)
	txt("潘金莲",641,172,600,90,54,PAPER)
	box(646,278,660,2,GOLD)
	var words=["二叔走时，大郎还挑着担子。如今只剩下这副空担。你若也来问他是怎么死的，街坊自会说我一百样不好。","那卖梨的孩子只看见大郎进了茶坊。他可曾上过这楼，见过我手里这碗药？","何九叔收了谁的银子，你去问他。大郎咽气那晚，王干娘一直守在灶下。"]
	var clues=["竹帘轻响。她把一只粗瓷碗翻扣在桌上，碗底磕掉了一角。","我没提过药。她转身去卷竹帘，半晌又把帘子放了下来。楼下传来一声卖梨的吆喝。","她把碗推到我跟前。灶灰早已扫净，倒是何九叔家门口，昨夜多了一双官靴印。"]
	txt("「"+words[k+1]+"」",645,300,658,185,28,PAPER,0,true)
	txt(clues[k+1],645,490,658,147,24,GOLD,0,true)
	if k<0:
		btn("问茶坊里的争执",645,675,313,72,pan_scene.bind(0),RED)
		btn("问谁收殓了武大",982,675,316,72,pan_scene.bind(1),JADE)
	else:
		btn("请郓哥作证  ·  先手" if k==0 else "找何九叔验骨  ·  稳守",645,675,409,72,pan_evidence.bind(k),RED)
		btn("再问一句",1079,675,219,72,pan_scene.bind(-1),JADE)
	btn("篇目",1140,106,160,52,contents.bind(1))
func pan_evidence(k):
	route=k
	encounter(12)
func encounter(i):
	chapter=i
	s.next=i
	save_slot(0)
	clear("meet")
	var ep=TALE[i]
	var person=NPC[i]
	pic(painted[ep[2]],0,0,1440,900,false)
	box(0,0,1440,900,"0c242859")
	box(94,83,1252,735,"10282bed")
	txt("风 雪 同 舟    /    第 %02d 篇"%(i+1),151,119,656,57,23,GOLD)
	txt(ep[1],149,196,854,76,48,PAPER)
	btn("篇目",1134,128,154,58,contents.bind(int(i/9)))
	box(151,303,1134,1,GOLD)
	box(152,352,274,274,PAPER)
	pic(faces[i],156,356,266,266)
	txt(person[0]+"    ·    "+person[1],120,634,337,53,22,GOLD,1)
	txt(ep[6],485,322,794,180,25,PAPER,0,true)
	txt("「"+person[3]+"」",485,507,787,143,28,GOLD,0,true)
	txt("相逢    /    "+reward_names(i),153,714,737,65,24,PAPER)
	if i==12: btn("带郓哥见武松" if route==0 else "带骨殖见武松",921,708,360,68,choose.bind(route),RED,24)
	else: btn(s.alias+"入局",921,708,360,68,leaf.bind(i),RED,24)
func reply_card(i):
	clear("reply")
	var ep=TALE[i]
	pic(painted[ep[2]],0,0,1440,900,false)
	box(0,0,1440,900,"1524254a")
	pic(art[0],30,42,542,814)
	box(570,97,805,704,"102429f5")
	txt(ep[1]+"   /   "+ep[9+route*2],624,146,707,70,30,GOLD)
	txt(s.alias+"   ·   "+("女侠" if s.sex else "少侠"),624,255,711,58,25,PAPER)
	txt("「"+NPC[i][4+route]+"」",624,329,679,163,29,PAPER,0,true)
	box(627,528,677,1,GOLD)
	txt("同行  /  "+reward_names(i),625,552,707,62,23,GOLD)
	btn("继续",625,656,340,68,leaf.bind(i,1),RED)
	btn("重选",994,656,294,68,meet.bind(i) if i==12 else leaf.bind(i))
func signed_by(i):
	return s.alias+("女侠" if s.sex else "少侠")+"，"+NPC[i][6]

func contents(page=-1):
	flash=false
	clear("contents")
	if page<0: page=int(max(0,pending() if pending()>=0 else STEPS[s.stage]-1)/9)
	pic(bg[0],0,0,1440,900,false)
	box(0,0,1440,900,"f5e8cacc")
	txt("主线章回",61,20,444,88,49)
	txt("读毕  %d / 36    ·    天罡可出阵，地煞留名册"%s.read.size(),419,33,682,61,23,INK)
	btn("返回舆图",1141,31,230,62,world)
	for k in 4:
		btn(["一   风雪出东京","二   黄泥与浔阳","三   三打祝家庄","四   大名府风云"][k],63+332*k,125,317,62,contents.bind(k),RED if k==page else INK)
	for j in 9:
		var i=9*page+j
		var ep=TALE[i]
		var x=63+j%3*444
		var y=211+int(j/3)*180
		var read=i in s.read
		if read or i==pending(): btn("",x,y,426,161,meet.bind(i),JADE if read else RED)
		else: box(x,y,426,161,"485354")
		txt("第 "+ep[0]+" 回",x+22,y+10,218,40,20,GOLD)
		txt("回看" if read else "当前" if i==pending() else "未至",x+290,y+10,111,40,20,GOLD,2)
		txt(ep[1],x+21,y+49,397,64,32,PAPER)
		txt("相逢 · "+reward_names(i),x+23,y+109,385,38,19,PAPER)
	txt("朱红为当前篇章，青色可回看。首通得经验 20、银 10 两。",65,771,835,84,22)
	btn("续篇 · "+TALE[pending()][1] if pending()>=0 else "返回舆图",920,779,461,68,next_main if pending()>=0 else world,RED,24)
func leaf(i,part=0):
	chapter=i
	var ep=TALE[i]
	flash=false
	clear("leaf")
	if part==0:
		s.next=i
		save_slot(0)
	if testing: return
	pic(painted[ep[2]],0,0,1440,900,false)
	box(0,0,1440,900,"151f2830")
	box(552,54,831,792,"102429f5")
	box(574,77,2,745,GOLD)
	pic(art[ep[3]],12,57,531,773)
	txt("主线章回    /    第 "+ep[0]+" 回",614,89,502,50,24,GOLD)
	btn("篇目",1192,89,139,52,contents.bind(int(i/9)))
	txt(ep[1],612,145,730,89,46,PAPER)
	box(615,245,712,1,"bc935e")
	if part==0:
		txt(s.alias+"   /   "+("女侠" if s.sex else "少侠"),616,273,700,52,25,GOLD)
		txt(preload("res://encounters.gd").BRIDGE[i],616,325,700,132,26,PAPER,0,true)
		txt(ep[7],616,470,700,49,26,GOLD)
		txt(ep[8],616,517,700,136,25,PAPER,0,true)
		btn(ep[9],616,676,342,70,choose.bind(0),RED,23)
		btn(ep[11],980,676,343,70,choose.bind(1),JADE,23)
		txt("选择影响本篇经过"+("和战斗加成" if ep[5]!="-" else "")+"，原著结局保留。",616,762,711,50,19,GOLD)
	elif part==1:
		txt(ep[10+route*2],616,275,695,188,28,PAPER,0,true)
		if ep[5]!="-":
			var crew=[s.alias]
			for id in cast_only(ep[4]): crew.append(H[id][0])
			txt("出阵    /    "+"、".join(crew),616,472,700,69,24,GOLD)
			txt("敌手    /    "+ep[5],616,544,700,61,24,PAPER)
			txt("先手    全员攻击 +8" if route==0 else "稳守    全员体力 +40",616,609,700,53,22,GOLD)
			btn("迎 战",617,699,350,68,reenact,RED,26)
		else:
			btn("看下文",617,699,350,68,close_leaf,RED)
		btn("重新选择",994,699,307,68,meet.bind(i) if i==12 else leaf.bind(i))
	elif part==2:
		txt(ep[13],616,255,700,182,24,PAPER,0,true)
		txt(signed_by(i),616,448,704,104,23,GOLD,0,true)
		txt(report,616,552,700,92,22,PAPER,0,true)
		var label="下篇  "+TALE[pending()][1] if pending()>=0 else "前往  "+W[s.stage][1] if s.stage<W.size() else "接令 · 四方征战" if ready_for_wars(s) else "返回舆图"
		btn(label,615,672,397,69,next_main,RED,22)
		btn("回看本篇",1035,672,281,69,meet.bind(i))
		btn("聚义厅 · 调整队伍",617,757,285,58,party.bind(0),JADE,20)
		if love.badge()!="姻缘": btn(love.badge()+"  ·  有新信",924,757,390,58,love.open.bind(leaf.bind(i,2)),"923b46",21)
		else: txt("天罡 %d 人   /   银 %d 两"%[cast_only(s.owned).size()-1,s.gold],946,757,367,58,21,GOLD,2)
	else:
		txt("此战未成。重试或返回篇目，战胜后记入名册。",615,321,700,176,27,PAPER,0,true)
		btn("再战",615,625,311,65,reenact,RED)
		btn("返回篇目",955,625,331,65,contents.bind(int(chapter/9)),JADE)
func choose(k):
	route=k
	if not testing: reply_card(chapter)
func close_leaf():
	effect("win")
	var new_names=add_companions(s,chapter)
	report="已相识 · "+reward_names(chapter) if new_names.is_empty() else "同行  /  "+"   ".join(new_names)
	if not chapter in s.read:
		s.read.append(chapter)
		report+="    银 +10"
		s.gold+=10
		report+="\n"+gain([0]+cast_only(TALE[chapter][4]),20,10 if TALE[chapter][5]!="-" else 0)
	assembly(s)
	s.next=min(chapter+1,35)
	if chapter==35:
		for n in 36:
			if not n in s.read:
				s.next=n
				break
	save_slot(0)
	leaf(chapter,2)
func reenact():
	clear("battle")
	flash=true
	drill=false
	field=0
	turn=1
	units=[]
	skill=false
	shield=false
	sel=0
	var ep=TALE[chapter]
	logline="主线 · "+ep[1]+("    攻击 +8" if route==0 else "    体力 +40")
	var group=[0]+cast_only(ep[4])
	for j in group.size():
		var id=group[j]
		var a=H[id]
		var hp=a[2]+2*(level()-1)
		var atk=a[3]+int((level()-1)/2)+int(s.power/2)
		if id==0:
			var v=stats(0)
			hp=min(145+2*(level()-1),v[0])
			atk=min(40+int(level()/2)+int(s.power/2),v[1])
		add_unit(id,a[0],[hp+(40 if route==1 else 0),atk+(8 if route==0 else 0),a[4],a[5]],Vector2i(1,[3,2,4,1,5][j]))
	var party_size=group.size()
	var beast="虎" in ep[5]
	var archer=chapter in [15,26,34]
	var elite=chapter in [13,19,23,24,32,33]
	var boss_hp=115+chapter*2+party_size*19+(42 if elite else 0)
	add_unit(-1,ep[5],[boss_hp,30 if beast else 24 if elite else 21,4 if archer else 2 if elite else 1,4 if beast else 2],Vector2i(6,3))
	if not beast and chapter not in [0,5,6,12,13,29,30,32]:
		for n in party_size-1:
			add_unit(-1,"弓手" if n==1 else "护卫",[68,16,3 if n==1 else 1,2],Vector2i(7,[2,4,1,5][n]))
	draw_board()
func withdraw():
	if flash: leaf(chapter,1)
	else: world()

func check_join():
	assert(valid_alias("柳青禾") and valid_alias("Raven") and not valid_alias(" ") and not valid_alias("1234567"))
	new_game("柳青禾",1)
	for n in 36:
		leaf(n)
		choose(0)
		if TALE[n][5]!="-":
			reenact()
			for a in units: assert(a.id<0 or playable(a.id))
			assert(units[0].id==0 and units[0].nm=="柳青禾")
			for step in 90:
				if not flash: break
				auto_step()
		else: close_leaf()
		for who in NPC[n][2]: assert(who in s.owned)
		assert(s.team.size()==min(6,cast_only(s.owned).size()))
	assert(s.read.size()==36 and s.gold==360 and s.team.size()==6)
	var first=s.owned.duplicate()
	restore(0)
	assert(art[0]==female and H[0][0]=="柳青禾" and s.owned==first)
	var legacy=s.duplicate(true)
	legacy.erase("practice")
	legacy.xp=400
	upgrade(legacy)
	upgrade(legacy)
	assert(legacy.xp==1120 and legacy.practice.is_empty())
	var old=s.duplicate(true)
	old.erase("alias")
	old.erase("sex")
	old.team=[0]
	old.owned=[0]
	upgrade(old)
	assert(old.owned==first and old.team.size()==6)
	print("JOIN PASS ",s.owned.size()-1," unique companions, name/gender, autosave, migration")
func check_path():
	new_game()
	for stage in 21:
		while pending()>=0:
			var n=pending()
			if n==12:
				for k in 2:
					meet(12)
					assert(screen=="lotus")
					pan_scene(k)
					pan_evidence(k)
					assert(route==k and screen=="meet")
			leaf(n)
			choose(n%2)
			if TALE[n][5]=="-": close_leaf()
			else:
				reenact()
				for step in 120:
					if not flash: break
					auto_step()
			if n not in s.read:
				print("FAIL integrated episode ",n)
				get_tree().quit(1)
				return false
		if stage==20: break
		battle()
		for step in 200:
			if screen!="battle": break
			auto_step()
		if s.stage!=stage+1:
			print("FAIL integrated war ",stage)
			get_tree().quit(1)
			return false
		if s.power<12: train(0)
	assert(s.read.size()==36 and s.xp==2320 and rank_of(0)==4)
	var gold=s.gold
	polish(0)
	assert(s.gold==gold)
	polish(4)
	assert(s.gold==gold-20)
	restore(0)
	assert(s.practice[4]>=20 and pending()==-1)
	var old_xp=s.xp
	var old_pts=s.practice.duplicate()
	leaf(12)
	close_leaf()
	assert(s.xp==old_xp and s.practice==old_pts and s.gold==gold-20)
	assert(cast_only(s.owned).size()==37 and total()==108)
	var fake=s.duplicate(true)
	fake.team=[0,54,10,11,2,6]
	fake.gear[0]=54
	upgrade(fake)
	assert(fake.team==[0,2,6] and fake.gear[0]==-1)
	dispatch()
	front.enter(true)
	var check_ok=front.test_campaign()
	if not check_ok:
		push_error("War test failed")
		get_tree().quit(1)
		return false
	print("PASS integrated campaign, Pan routes, mastery and save")
	return true
func check_game():
	for i in range(1,55):
		assert(playable(i)==(H[i][0] in B.ROSTER.split(" ").slice(0,36)))
	for key in songs:
		assert(songs[key].get_length()>0.3)
	print("PASS roster and audio streams")

	if not check_path(): return
	check_join()
	assert(H.size()==55 and B.ROSTER.split(" ").size()==108)
	assert(art.size()==57 and maps.size()==6)
	new_game()
	var old={"stage":5,"pos":[888,647],"loc":8,"team":[0,8],"owned":[0,8],"gear":[8,-1,-1,0],"gold":140,"power":3,"xp":400}
	var converted=upgrade(old)
	assert(converted.stage==5 and converted.gear[0]==8 and converted.gear.size()==26)
	world()
	for stage in range(21):
		assert(s.stage==stage)
		for i in range(1,H.size()):
			if waiting(i):
				go(H[i][8])
				_process(3)
				assert(s.loc==H[i][8])
				talk(i)
				recruit(i)
		for k in 12:
			if not k in s.quests and stage>=B.Q[k][2]:
				go(B.Q[k][0])
				_process(3)
				assert(quest_at(s.loc)==k)
				quest(k)
				advance_quest(k)
				_process(3)
				assert(quest_at(s.loc)==k)
				advance_quest(k)
				if k in [3,7]: study(int(k/2),0)
		if stage==20:
			for pass_id in 3:
				for id in range(1,H.size()):
					if waiting(id):
						go(H[id][8])
						_process(3)
						recruit(id)
			break
		go(W[stage][0])
		_process(3)
		save_slot(1)
		restore(1)
		assert(s.stage==stage and s.loc==W[stage][0])
		battle()
		var count=0
		while screen=="battle" and count<180:
			auto_step()
			count+=1
		print("Battle ",stage+1," actions ",count," rounds ",turn," result ",s.stage)
		if s.stage!=stage+1:
			get_tree().quit(1)
			return
		equip(s.team[stage%6],stage)
		if s.power<12: train(0)
	assert(total()==108 and s.owned.size()==55 and s.quests.size()==12)
	save_slot(3)
	for k in 3: roster(k)
	for nm in B.ROSTER.split(" ").slice(36): npc_info(nm)
	slots()
	journal()
	for i in cast_only(range(55)):
		party(i)
		s.stage=15
		s.team=[i,0] if i>0 else [0,1]
		battle()
		units[0].p=Vector2i(5,3)
		select_skill()
		if skill: click_cell(Vector2i(6,3))
		assert(units[0].cd==cooldown(i))
	restore(3)
	assert(total()==108)
	battle(true)
	for z in 150:
		if screen=="battle": auto_step()
	assert(s.stage==20 and screen=="result" and s.gold==read_slot(3).gold+15)
	var prev=s.gold
	assert(H[54][0]=="樊瑞" and art[30].get_size()==Vector2(1024,1536))
	for n in 36:
		for choice in 2:
			leaf(n)
			choose(choice)
			if TALE[n][5]=="-": close_leaf()
			else:
				reenact()
				for step in 90:
					if not flash: break
					auto_step()
				if flash or not n in s.read or s.next!=min(35,n+1):
					print("FAIL episode ",n," choice ",choice)
					get_tree().quit(1)
					return
	restore(0)
	assert(s.gold==prev+360 and s.read.size()==36 and s.stage==20)
	print("PASS 36 episodes both branches, new roster and no duplicate reward")
	print("PASS 36 heroes, 72 NPCs, 20 battles, 12 quests, 37 skills, migration")
	get_tree().quit()

var closing=false
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		close_cleanly()
func close_cleanly():
	if closing: return
	closing=true
	for track in [soundtrack,fx,music,air,voices]:
		track.stop()
		track.stream=null
	songs.clear()
	await get_tree().create_timer(0.18).timeout
	get_tree().quit()
func check_audio():
	for key in ["letter","lake","road","march"]:
		score(key)
		await get_tree().create_timer(0.17).timeout
		if not soundtrack.playing: push_error("No audio "+key)
	for key in ["hit","win","loss"]:
		effect(key)
		await get_tree().create_timer(0.13).timeout
		if not fx.playing: push_error("No effect "+key)
	print("Audio playback check completed")
	close_cleanly()

func wait_until_idle():
	for i in 1200:
		await get_tree().process_frame
		if not busy: return
	push_error("Combat did not resume")
func test_effects():
	new_game("明月",1)
	s.team=[0,16,6,2,8,33]
	s.owned=s.team.duplicate()
	for ep in TALE:
		if ep[5]!="-" and foe(ep[5])==null: push_error("Missing "+ep[5])
	for e in B.ENEMY:
		if not foe(e[0]): push_error("Missing "+e[0])
	for k in songs:
		if songs[k]==null or songs[k].get_length()<=0: push_error("No audio "+k)
	print("Media ",songs.size()," streams and ",troop_images.size()," unit icons")
	battle()
	units[6].p=Vector2i(2,3)
	units[6].hp=5000
	units[6].cap=5000
	inspect_enemy(foe("刀手"),"刀手","检查")
	await get_tree().process_frame
	uninspect()
	for i in 6:
		sel=i
		skill=true
		draw_board()
		if i==5: select_skill()
		else: strike(6)
		await wait_until_idle()
	if turn<2: push_error("Enemy turn did not finish")
	print("PASS hero strike, arrow, heavy, thrust, staff, heal, counter")
	s.stage=20
	s.read=range(36)
	assembly(s)
	front.enter()
	front.start()
	for i in 6:
		front.current=i
		front.special=true
		front.army[6].hp=5000
		front.army[6].max=5000
		front.attack(6)
		await wait_until_idle()
	if front.round_no<2: push_error("Campaign turn did not finish")
	print("PASS six army strikes, turn handoff")
	close_cleanly()

func film(last,callback):
	var reel=preload("res://cinema.gd").new()
	reel.start(self,last,callback)
	return reel

func overture():
	return film(false,title)

func test_film():
	if title_art(0)==title_art(1) or title_art(1).get_width()<1200: return film_error()
	var intro=overture()
	if intro.sprites[1][0].texture!=art[7] or intro.sprites[2][0].texture!=art[6] or intro.sprites[3][0].texture!=male: return film_error()
	print("PASS two covers, hero and Wu Song and Lu Zhishen")
	for frame in 300:
		intro.step(frame/30.0)
		if frame%15==0: await get_tree().process_frame
	if screen!="overture" or intro.marks.size()!=0: return film_error()
	intro.step(10.0)
	if screen!="title": return film_error()
	var skip=overture()
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_ESCAPE
	skip._input(key)
	if screen!="title": return film_error()
	print("PASS opening 300 frames / 10 s and escape")
	for i in [-1,0,1,2,3,4,5,6,-1]:
		var gender=1 if i in [0,1,2,6] or (i==-1 and not s.is_empty() and s.get("sex",0)==1) else 0
		new_game("柳叶渡上听风",gender)
		love.data().mate=i
		var outro=film(true,title)
		if outro.mate!=i or outro.hero_face.texture!=art[0]: return film_error()
		if i>=0 and outro.paired_face.texture!=love.face(i): return film_error()
		for frame in 300:
			outro.step(frame/30.0)
			if frame%30==0: await get_tree().process_frame
		if screen!="sunset": return film_error()
		outro.step(10)
		if screen!="title": return film_error()
		print("PASS ending 10 s ",gender," / ",outro.person)
	new_game("柳舟",1)
	s.stage=20
	s.read=range(36)
	assembly(s)
	love.data().mate=2
	front.enter()
	front.state.won=7
	front.field=7
	front.start()
	var coins=s.gold
	front.settle(1)
	if screen!="sunset" or read_slot(0).war.won!=8 or s.gold!=coins+40: return film_error()
	get_child(-2).finish()
	if screen!="expedition": return film_error()
	front.settle(1)
	if screen!="expedition" or s.gold!=coins+40: return film_error()
	front.epilogue()
	film(true,front.epilogue).step(10)
	if screen!="expedition" or s.gold!=coins+40: return film_error()
	print("PASS first victory / saved before skip / no repeat reward / replay")
	get_tree().quit()

func film_error():
	push_error("Film regression")
	get_tree().quit(1)
	return false

func play_timed_test():
	testing=true
	new_game("归舟",1)
	love.data().mate=6
	testing=false
	for last in [false,true]:
		var reel=film(last,title)
		var start_time=reel.start_us
		while screen!="title":
			await get_tree().process_frame
		var elapsed=(Time.get_ticks_usec()-start_time)*0.000001
		print("Real clock ending=",last," seconds=",elapsed)
		if elapsed<10.0 or elapsed>10.5: return film_error()
	close_cleanly()

func test_moves():
	if VOICE.size()!=96 or art[6].get_width()!=1024: return film_error()
	for key in VOICE:
		var clip=songs[VOICE[key]]
		if not clip or clip.get_length()<0.25 or clip.get_length()>2.0:
			print(key,clip.get_length())
			return film_error()
	for key in CRY:
		var clip=songs[CRY[key]]
		if not clip or clip.get_length()<0.2 or clip.get_length()>2.0:
			print(key,clip.get_length())
			return film_error()
	for id in H.size():
		if not VOICE.has(voice_key(H[id][6],id,H[id][0],false)): return film_error()
	for i in front.ARTS.size():
		if not VOICE.has(voice_key(front.ARTS[i][0],front.gid(i),front.NAMES[i],false)): return film_error()
	for sex in [0,1]:
		s.sex=sex
		for move in [H[0][6],front.ARTS[36][0]]:
			if not VOICE.has(voice_key(move,0,"渡江客",false)): return film_error()
	print("PASS 96 audio files, 55 moves, 37 military arts, both protagonists")
	for id in [6,45,46,0,-1,6]:
		rehearse(id)
		var nm="女侠" if id==-1 else "少侠" if id==0 else H[id][0]
		var move=H[maxi(id,0)][6]
		await try_move(id,nm,female if id==-1 else male if id==0 else art[id],move)
		if voices.stream!=songs[VOICE[voice_key(move,maxi(id,0),nm,false)]] or busy: return film_error()
		print("PASS ",nm,move)
	await try_move(6,"鲁智深",art[6],"禅杖护军")
	if voices.stream!=songs[VOICE["m禅杖护军"]]: return film_error()
	# 普攻与反击改喊短喝：逐个音色各试一次
	var seen={}
	for trial in [[6,"鲁智深",false,6,"a"],[16,"花荣",false,1,"b"],[2,"林冲",false,3,"c"],[47,"扈三娘",false,4,"f"],[-1,"刀手",true,0,"e"],[-1,"董平",true,3,"b"],[-1,"潘金莲",true,4,"f"]]:
		for n in 3:
			var hitter={"id":trial[0],"nm":trial[1],"p":Vector2i(3,3)}
			if trial[0]>=0: hitter["tex"]=art[trial[0]]
			var before=last_cry
			await show_hit(hitter,{"p":Vector2i(7,3)},trial[3],"反击" if trial[2] else "普攻",false,trial[2],9)
			if last_cry==before or not CRY.has(trial[4]+last_cry) or voices.stream!=songs[CRY[trial[4]+last_cry]] or busy:
				print("Bad cry ",trial," ",last_cry)
				return film_error()
			seen[trial[4]+last_cry]=true
		print("PASS ",trial[1]," ",("反击" if trial[2] else "普攻")," 喝声 ",trial[4])
	print("PASS ",CRY.size()," battle cries, ",seen.size()," heard")
	title()
	close_cleanly()

func test_portraits():
	var textures=art+[female,lotus]+faces+combat_images+officer_images+front.cards+love.portraits
	print("Portrait textures ",textures.size())
	if textures.size()!=126: return film_error()
	var seen={}
	for i in textures.size():
		var tex=textures[i]
		if not tex or tex is AtlasTexture: return film_error()
		var path=tex.get_meta("portrait_path",tex.resource_path)
		if seen.has(path):
			print("Duplicated ",path)
			return film_error()
		seen[path]=true
		var img=Image.new()
		if FileAccess.file_exists(path):
			if img.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: return film_error()
		else: img=tex.get_image()
		if not img or img.get_format()!=Image.FORMAT_RGBA8 or img.get_size()!=Vector2i(tex.get_size()):
			print("Invalid portrait ",i," ",path," img=",img.get_size()," texture=",tex.get_size()," fmt=",img.get_format()," pixel=",img.get_pixel(0,0))
			return film_error()
		var clear_samples=0
		var solid_samples=0
		for y in range(0,img.get_height(),9):
			for x in range(0,img.get_width(),9):
				var alpha=img.get_pixel(x,y).a
				if alpha<0.03: clear_samples+=1
				if alpha>0.85: solid_samples+=1
		if clear_samples<50 or solid_samples<80:
			print("Invalid alpha ",i)
			return film_error()
	print("PASS alpha and subject coverage on ",textures.size()," independent character textures")
	for j in 7:
		if not love.face(j) in textures: return film_error()
	if love.face(2)!=art[46] or love.face(6)!=art[45]: return film_error()
	print("PASS seven romance routes and both halberd portraits")
	close_cleanly()
