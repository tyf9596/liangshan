extends Control

const LENGTH=10.0
const GOLD=Color("f7ce87")
const CREAM=Color("fff1cf")
const INK=Color("09191d")
const LINES=[
	"往后你教步法，我教棍。那半步，你得手把手教我。",
	"弓就挂在铺里。今夜，我提着雁灯来接你。",
	"等门前的梅花开了，咱们再添一对茶盏。",
	"明早还去跑马？这回，我可不让你半个马头。",
	"走过那么多渡口，最想写的还是这两个字。到家。",
	"往后只唤我赵宁吧。屋里听雨，窗外听书。",
	"台前那张凳子空着也好。你上台，陪我唱一折。"
]
var g
var ending=false
var mate=-1
var person=""
var back:Callable
var t=0.0
var finished=false
var sprites=[]
var start_us=0
var marks=[]
var paired_face
var hero_face
var nick=""
var boat

func layer(tex,x,y,w,h,a,b,dx=0,dy=0,fade=0.32,fit=true,alpha=1.0):
	var item=g.pic(tex,x,y,w,h,fit)
	sprites.append([item,Vector2(x,y),Vector2(dx,dy),a,b,fade,alpha])
	return item

func start(game,last,callback):
	g=game
	ending=last
	back=callback
	g.clear("sunset" if ending else "overture")
	g.box(0,0,1440,900,"09191d")
	var war=g.paint("res://art/pass.png")
	if ending:
		mate=g.love.data().mate
		nick=g.s.alias
		layer(war,0,0,1440,900,-1,2.6,0,0,0.95,false,0.52)
		layer(g.paint("res://art/retreat.png"),0,0,1440,900,1.35,12,0,0,1.15,false)
		var water=Control.new()
		g.mount(water,0,0,1440,900)
		water.draw.connect(ferry)
		boat=water
		hero_face=layer(g.art[0],110 if mate>=0 else 450,83,540,705,2.1,7.85,-135,0,0.72)
		if mate>=0:
			person="赵宁" if mate==5 else g.love.PATHS[mate][0]
			paired_face=layer(g.love.face(mate),790,83,540,705,2.36,7.85,135,0,0.72)
	else:
		var old=g.read_slot(0)
		nick=old.get("alias","渡江客")
		layer(g.bg[1],0,0,1440,900,-1,3.38,0,0,0.4,false,0.63)
		for j in [0,2,1]:
			var id=[7,0,6][j]
			var tex=g.art[id] if id!=0 else (g.female if old.get("sex",0)==1 else g.male)
			var h=728-64*abs(j-1)
			layer(tex,471+(j-1)*431,780-h,498,h,0.10+0.20*abs(j-1),3.29,(j-1)*140,52,0.35)
		layer(g.bg[1],0,0,1440,900,2.99,5.48,0,0,0.31,false,0.55)
		layer(war,0,0,1440,900,5.02,8.35,0,0,0.35,false,0.81)
		layer(g.art[7],93,55,493,750,3.15,5.25,-270,38,0.31)
		layer(g.combat_images[15],858,183,545,545,3.21,5.22,285,-48,0.31)
		layer(g.art[6],55,71,510,705,5.17,7.15,-285,0,0.28)
		layer(g.front.cards[3],869,150,505,505,5.39,7.15,190,20,0.33)
		layer(g.title_art(old.get("sex",0)),0,0,1440,900,8.01,11,0,0,0.4,false)
		marks=[[3.63,0],[4.07,2],[4.29,-1],[5.75,2],[6.08,-1],[6.32,2],[6.63,-1],[7.47,2],[7.72,-1]]
	g.mount(self,0,0,1440,900)
	g.btn("跳过   Esc",1259,16,146,46,finish,"15252a",18)
	start_us=Time.get_ticks_usec()
	step(0.0)

func _process(_delta):
	if not finished and not g.testing:
		step((Time.get_ticks_usec()-start_us)*0.000001)

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ESCAPE,KEY_SPACE,KEY_ENTER]:
		get_viewport().set_input_as_handled()
		finish()

func finish():
	if finished or g.closing: return
	finished=true
	if "--cinema-live" in OS.get_cmdline_user_args(): print("Timeline end at ",t)
	g.air.stop()
	back.call()

func step(now):
	t=now
	if t>=LENGTH:
		finish()
		return
	if ending:
		boat.modulate.a=smoothstep(6.99,7.85,t)
		boat.queue_redraw()
	for p in sprites:
		var age=t-p[3]
		p[0].visible=age>=0 and t<p[4]
		if p[0].visible:
			p[0].position=p[1]+p[2]*pow(1.0-clampf(age/0.85,0,1),3)
			p[0].modulate.a=p[6]*smoothstep(0.0,p[5],age)*smoothstep(0.0,p[5],p[4]-t)
	while marks.size() and marks[0][0]<=t:
		var m=marks.pop_front()
		if not g.testing and t-m[0]<0.15:
			if m[1]<0: g.effect("hit")
			else: g.whoosh(m[1])
	queue_redraw()

func caption(line,x,y,z,color,a=1.0):
	if a<=0: return
	var pos=Vector2(x-g.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,z).x*0.5,y)
	draw_string(g.font,pos+Vector2(2,3),line,HORIZONTAL_ALIGNMENT_LEFT,-1,z,Color(INK,0.84*a))
	draw_string(g.font,pos,line,HORIZONTAL_ALIGNMENT_LEFT,-1,z,Color(color,a))

func sparks(center,age):
	if age<0 or age>0.52: return
	for j in 52:
		var d=Vector2.from_angle(j*2.4)
		var p=center+d*(age*(230+j%7*135))+Vector2(0,430*age*age)
		draw_line(p,p+d*(8+j%8*3),Color(GOLD,1-age/0.52),2.6,true)

func cut(age,side):
	if age<0 or age>0.54: return
	var a=1-smoothstep(0.18,0.54,age)
	for i in 40:
		var u=i*0.025
		if u>age*4.7: break
		var p=Vector2(395+u*737,427+(u-0.5)*530*side+sin(u*PI)*64)
		var q=p+Vector2(19,13.25*side+5*cos(u*PI))
		draw_line(p,q,Color("d76523",a*0.52),2+48*sin(u*PI),true)
		draw_line(p,q,Color(CREAM,a),1+16*sin(u*PI),true)
	sparks(Vector2(815,425),age-0.19)

func staff(age,side):
	if age<0 or age>0.56: return
	var u=smoothstep(0.0,0.37,age)
	var alpha=smoothstep(0.0,0.06,age)*(1.0-smoothstep(0.36,0.55,age))
	var pivot=Vector2(490+118*u,432)
	var angle=side*lerpf(-1.03,0.35,u)
	for k in 6:
		var prev=angle-side*(0.03+0.92*u)
		draw_arc(pivot,477-k*9,minf(prev,angle),maxf(prev,angle),32,Color(GOLD,alpha*(0.72-0.11*k)),7,true)
	draw_set_transform(pivot,angle)
	draw_line(Vector2(-125,0),Vector2(486,0),Color(INK,alpha),32,true)
	draw_line(Vector2(-125,-6),Vector2(486,-6),Color("8b9490",alpha),6,true)
	for x in [-120,-107,469,482]:
		draw_line(Vector2(x,-18),Vector2(x,18),Color(GOLD,alpha),5,true)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	sparks(Vector2(1055,432+side*98),age-0.286)

func birds():
	for j in (2 if mate>=0 else 1):
		var u=(t-1.6)/8.4
		var p=Vector2(85+u*951-j*65,152-45*u+sin(u*7+j)*16+j*18)
		var w=25-14*u
		for k in [-1,1]:
			var elbow=p+Vector2(w*0.47*k,-6)
			var tip=p+Vector2(k*w,sin(t*11+j)*w*0.65-4)
			draw_line(p,elbow,INK,w*0.16,true)
			draw_line(elbow,tip,INK,w*0.095,true)
	for j in 62:
		var p=Vector2(698+sin(j*3.1)*(90+j*2)+18*sin(t+j),546+j*3.85)
		draw_line(p,p+Vector2(7+5*cos(j+t),0),Color(CREAM,0.21+0.2*sin(t*3+j)),1.6,true)

func _draw():
	if ending:
		if t>2.42: birds()
		
	else:
		if t<8.12:
			for j in 74:
				var p=Vector2(fposmod(j*241+t*(70+j%8*15),1440),fposmod(j*143-t*(54+j%7*18),900))
				draw_line(p,p+Vector2(4,-3),Color(GOLD,0.65),1+j%3,true)
		cut(t-3.66,1)
		cut(t-4.1,-1)
		staff(t-5.78,1)
		staff(t-6.34,-1)
		cut(t-7.44,1)
		cut(t-7.58,-1)
	draw_rect(Rect2(0,0,1440,75),INK)
	draw_rect(Rect2(0,777,1440,123),INK)
	draw_line(Vector2(0,777),Vector2(1440,777),Color(GOLD,0.65),2)
	if ending:
		caption("终  卷     /     柳  叶  渡",720,49,22,GOLD)
		if t<2.4:
			caption("四 方 战 罢",720,418,84,CREAM,smoothstep(0.0,0.4,t)*(1-smoothstep(1.4,2.3,t)))
			caption("解甲还乡，旧旗裁作渡船帆。",720,851,35,GOLD)
		elif t<7.7:
			var a=smoothstep(2.4,2.76,t)*smoothstep(0.0,0.38,7.7-t)
			caption(nick+"   ·   "+person if mate>=0 else nick,720,818,28,GOLD,a)
			caption("「"+LINES[mate]+"」" if mate>=0 else "「我在这儿守渡口。故人若来，便摇一摇船铃。」",720,868,32,CREAM,a)
		else:
			caption("功成归隐    ·    "+(g.love.PATHS[mate][7] if mate>=0 else "一舟一蓑"),720,852,38,GOLD,smoothstep(7.7,8.12,t))
	else:
		caption("梁  山  志     /     风  雪  同  舟",720,49,22,GOLD)
		if t<3.13:
			for j in 3: caption(["武松",nick,"鲁智深"][j],720+(j-1)*431,850,35,GOLD if j==1 else CREAM,smoothstep(0,0.48,t))
		elif t<5.2: caption("景 阳 冈     /     武 松 伏 虎",720,852,34,CREAM)
		elif t<8.1: caption("鲁 智 深    ·    铁 棍 破 阵" if t<7.1 else "风 雷 三 杰",720,852,34,GOLD)
		else:
			var a=smoothstep(8.09,8.48,t)
			draw_rect(Rect2(0,75,640,702),Color(INK,a*0.72))
			caption("水浒群侠传",320,441,95,CREAM,a)
			caption("风   雪   同   舟",320,533,40,GOLD,a)
			caption("一 百 单 八 将    ·    共 赴 梁 山",720,851,28,CREAM,a)
	draw_rect(Rect2(0,0,1440,900),Color(INK,max(1.0-smoothstep(0,0.33,t),smoothstep(9.56,10.0,t))))
	draw_line(Vector2(0,898),Vector2(144*t,898),GOLD,3)

# The old banner becomes a sail. Each figure carries the colour of their route.
func ferry():
	var u=clampf((t-7.03)/3.0,0,1)
	var hull=Color("302521")
	var light=Color("ffd998")
	var cloth=Color("913b24")
	boat.draw_set_transform(Vector2(348+256*u,640-36*u+sin(t*3)*1.6),sin(t*2.7)*0.014,Vector2.ONE*(1.12-u*0.23))
	for i in 12:
		var x=-109-i*7.0+sin(i+t*2)*6
		boat.draw_line(Vector2(x,7+i*1.6),Vector2(x+60,6+i*1.6),Color(light,0.42-i*0.03),1.6,true)
	for j in 17:
		var dx=sin(j*3+t*4)*7
		boat.draw_line(Vector2(-77+j*3+dx,11+j*2),Vector2(71-j*4+dx,11+j*2),Color(hull,0.39-j*0.022),1.6,true)
	boat.draw_line(Vector2(-34,-8),Vector2(-34,-125),hull,3,true)
	boat.draw_line(Vector2(-89,-11),Vector2(-34,-113),hull,1,true)
	var sail=PackedVector2Array([Vector2(-36,-112),Vector2(-63,-99),Vector2(-82,-28),Vector2(-35,-23),Vector2(-8,-30),Vector2(-13,-85)])
	boat.draw_colored_polygon(sail,Color("c78043"))
	for i in 6:
		boat.draw_line(Vector2(-63-i*3.6,-98+i*13.8),Vector2(-14+i,-86+i*11),hull,1.4,true)
	for i in 16:
		var y=-120+sin(i*0.4+t*6)*2
		boat.draw_line(Vector2(-34-i*2,y),Vector2(-34-i*2,y+7-i*0.32),cloth,2.6)
	for i in (2 if mate>=0 else 1):
		var x=12+24*i
		var c=Color("233032") if i==0 else [cloth,Color("455264"),Color("eed7b0"),cloth,Color("44736a"),Color("c98243"),cloth][mate]
		boat.draw_colored_polygon(PackedVector2Array([Vector2(x-12,-9),Vector2(x-6,-37),Vector2(x+4,-39),Vector2(x+13,-9)]),c)
		boat.draw_circle(Vector2(x,-43),6,hull)
		boat.draw_circle(Vector2(x-2,-49),3.1,hull)
		boat.draw_arc(Vector2(x,-43),6,-1.7,-0.1,10,light,1.2,true)
	if mate>=0:
		boat.draw_line(Vector2(16,-33),Vector2(25,-25),hull,4,true)
		boat.draw_line(Vector2(25,-25),Vector2(32,-33),hull,4,true)
	boat.draw_colored_polygon(PackedVector2Array([Vector2(-102,-19),Vector2(-51,-12),Vector2(50,-12),Vector2(103,-25),Vector2(75,5),Vector2(-77,5)]),hull)
	boat.draw_line(Vector2(-83,-12),Vector2(56,-8),Color("ad7444"),2,true)
	boat.draw_line(Vector2(56,-8),Vector2(96,-21),light,1.5,true)
	boat.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
