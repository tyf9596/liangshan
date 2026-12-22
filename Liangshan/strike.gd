extends Control
# One combat beat, drawn in viewport coordinates.
var a=Vector2.ZERO
var b=Vector2.ZERO
var style=0
var actor=""
var caption=""
var phrase=""
var face
var font
var progress=0.0
var hostile=false
var amount=0
var golden=Color("f7c666")
var white=Color("fff3db")
func tick(v):
	progress=v
	queue_redraw()
func _draw():
	var t=progress
	var wave=clampf((t-0.18)/0.48,0,1)
	var d=(b-a).normalized()
	var ortho=Vector2(-d.y,d.x)
	var fade=clampf((1-t)*5,0,1)
	var power=sin(wave*PI)
	var tint=Color("fd8451") if hostile else Color("8af7da")
	if style==5: tint=Color("99ffa8")
	var launch=a.lerp(b,wave)
	var panel=Vector2(1072,74)
	draw_rect(Rect2(panel,Vector2(360,505)),Color("112529"))
	draw_rect(Rect2(panel,Vector2(360,505)),golden,false,2)
	draw_string(font,panel+Vector2(0,43),actor,HORIZONTAL_ALIGNMENT_CENTER,360,27,golden)
	draw_string(font,panel+Vector2(0,414),caption,HORIZONTAL_ALIGNMENT_CENTER,360,26,white)
	draw_string(font,panel+Vector2(0,475),phrase,HORIZONTAL_ALIGNMENT_CENTER,360,32,golden)
	draw_arc(a,40+sin(t*PI)*12,0,TAU,55,Color(tint,fade),3,true)
	if style==5:
		for j in 3:
			draw_arc(b,20+fmod(t*100+j*32,97),0,TAU,80,Color(tint,fade*.8),3,true)
		draw_line(b-Vector2(0,24),b+Vector2(0,24),white,7)
		draw_line(b-Vector2(24,0),b+Vector2(24,0),white,7)
	elif style in [6,7]:
		draw_weapon(launch,d,wave,power,fade)
	elif style==1:
		var high=minf(80,a.distance_to(b)*0.20)
		launch.y-=high*4*wave*(1-wave)
		var heading=(b-a+Vector2(0,-high*4*(1-2*wave))).normalized()
		var wing=heading.orthogonal()
		draw_line(launch-heading*89,launch,Color(golden,fade*.65),7,true)
		draw_line(launch-heading*64,launch,Color(white,fade),3,true)
		draw_colored_polygon(PackedVector2Array([launch+heading*12,launch-heading*10+wing*7,launch-heading*6,launch-heading*10-wing*7]),Color(white,fade))
	elif style==3:
		draw_line(a,launch,Color(golden,fade*.6),9,true)
		draw_line(a,launch,Color(white,fade),3,true)
		draw_colored_polygon(PackedVector2Array([launch+d*22,launch-d*14+ortho*8,launch-d*14-ortho*8]),Color(white,fade))
		for j in [-1,1]: draw_line(a+ortho*13*j,launch+ortho*5*j,Color(tint,power),2,true)
	else:
		for offset in [-1,1]:
			var points=PackedVector2Array()
			for k in 18:
				var ratio=k/17.0
				var v=maxf(0,wave-(1-ratio)*.5)
				points.append(a.lerp(b,v)+ortho*offset*52*sin(PI*v))
			draw_polyline(points,Color(tint,fade*.72),5,true)
		for j in (2 if style==2 else 1):
			var angle=d.angle()+j*PI
			var start=angle-2.0+wave*2.7
			draw_arc(launch,54,start-1.6,start+.65,32,Color(golden,power),13,true)
			draw_arc(launch,61,start-1.5,start+.6,32,Color(white,power),4,true)
	if t>=.57:
		var f=(t-.57)/.43
		draw_circle(b,36*(1-f),Color(white,(1-f)*.8))
		for j in 15:
			var ray=Vector2.from_angle(j*2.4)
			var p=b+ray*(11+f*(46+j%5*11))
			draw_line(p,p+ray*(1-f)*28,Color(golden if j%2 else tint,fade),3,true)
		if amount>0:
			var v=b+Vector2(-75,-15-28*f)
			var text=("+" if style==5 else "-")+str(amount)
			draw_string(font,v+Vector2(2,2),text,HORIZONTAL_ALIGNMENT_CENTER,150,32,Color("141918"))
			draw_string(font,v,text,HORIZONTAL_ALIGNMENT_CENTER,150,32,Color(white,fade))

func draw_weapon(center,d,wave,power,fade):
	var rod=style==6
	var angle=d.angle()-(1-wave)*(1.78 if rod else 0.97)
	var steel=Color("2a3336",fade)
	var rim=Color("c2d5d9",fade)
	var cord=Color("c43821" if actor=="吕方" else "fff5dd",fade)
	var radius=110 if rod else 129
	for j in 4:
		draw_arc(center,radius-j*6,angle-1.6*power-0.01,angle,32,Color(golden,power*(0.78-j*0.17)),5,true)
	draw_set_transform(center,angle)
	var width=16 if rod else 8
	draw_line(Vector2(-104,0),Vector2(103,0),steel,width+3,true)
	draw_line(Vector2(-104,-2),Vector2(103,-2),rim,width*0.28,true)
	if rod:
		for x in [-102,-94,94,102]:
			draw_line(Vector2(x,-10),Vector2(x,10),Color(golden,fade),4,true)
		draw_line(Vector2(105,-8),Vector2(105,8),rim,4,true)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(102,-9),Vector2(146,0),Vector2(102,9),Vector2(92,0)]),rim)
		for side in [-1,1]:
			for x in [57,86]:
				draw_line(Vector2(x,0),Vector2(x,19*side),Color(golden,fade),4,true)
			for k in 24:
				var u=k/24.0
				var v=(k+1)/24.0
				var p=Vector2(36+75*u,side*(37-20*sin(PI*u)))
				var q=Vector2(36+75*v,side*(37-20*sin(PI*v)))
				draw_line(p,q,rim,1+10*sin(PI*u),true)
			for k in 4:
				draw_line(Vector2(35,0),Vector2(-13-4*k,side*(7+k*4)+sin(wave*8)*10),cord,3,true)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
