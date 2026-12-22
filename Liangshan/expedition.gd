extends RefCounted

const EDITION=5
const PAPER="f7e9ca"
const GOLD="f2ca81"
const INK="132c30"
const JADE="236359"
const RED="a6392b"
const DIM="b3c5b7"
const ARM=["弓兵","骑兵","步兵","山地步兵","水师"]
# Strength, strike, movement, range, counter
const TYPE=[[940,241,2,3,2],[1220,259,4,1,0],[1500,209,2,1,1],[1100,232,3,1,3],[1170,222,3,2,4]]
const IDS=[16,39,2,1,6,7,37,38,29,33,20,18,14,15,3,4,5,13,19,21,23,12,17,22,25,26,27,8,24,28,35,36,30,31,32,34,0]
const DIV=[[0,1,10,11,12,13],[2,3,14,15,16,17,18,19,20],[4,5,21,22,23,24,25,26],[6,7,27,28,29,30,31],[8,9,32,33,34,35]]
const STYLE=[0,1,2,3,4,5,6,7,8,9,1,0,6,7,3,2,5,3,2,3,5,4,8,6,5,3,4,7,6,7,5,6,9,8,9,8,10]
var ARTS=[]
var NAMES=[]
const BASE=[
 ["霹雳弦","射程 +2，伤害加五成"],["穿杨双发","命中后追射最近一敌"],
 ["回马枪","重创并震慑一轮"],["青龙破阵","劈击目标及四邻敌军"],
 ["禅杖护军","进攻后全军减伤四成一轮"],["玉环连踢","双倍伤害，夺回部分兵力"],
 ["伏虎索","隔两格缚敌，使其停战一轮"],["飞叉落石","对目标及邻敌落石，山上更强"],
 ["翻江引渡","攻击后全军补兵 150"],["浪里伏击","穿透防御，水上伤害翻倍"],["回风军阵","突击并为相邻友军恢复 120 兵力"]]
const WAR=["江南讨方腊","东京擒高俅","雁门退辽兵","黄河御金兵"]
const LORD=["方腊","高俅","耶律得重","完颜宗弼"]
const TAUNT=["你们替谁来取我的头？看看那些军粮袋上的官印再答我。","八十万禁军教头的旧案卷宗，烧起来，也不过一点火光。","你们若能辨清哪一路是真旗，我便让出关前这条道。","等冰面再厚一寸，我的铁浮屠便踏过黄河。"]
const EP=[
 ["涌金门夜渡","方天定","水门放弩","三更潮起，湖上灯船尽灭。张顺听见城墙下有人一声声敲着空瓮。那是被困船户在报水道深浅。","水门开了。船舱里藏着一册官仓拨粮簿，末页是帮源洞的山路图。",4,0,[0,4,2,3]],
 ["帮源洞断粮","方腊","山火燎原","方腊退入石洞，山道两侧埋着引火的松脂。洞口摆着两列空锅，一列给守军，一列给逃难的乡亲。","鲁智深解下腰绳押住方腊。缴获的粮簿上，批出军粮的竟是高太尉府。",3,1,[3,2,0,3]],
 ["梁山泊拒舰","刘梦龙","火舟冲阵","高俅调来战舰封住芦苇荡。五条小船押着证人往后泊去，须把敌船挡在寨门之外。","最后一名证人上了岸。刘梦龙弃船逃走，船楼里还挂着太尉亲书的灭口令。",4,2,[4,4,0,2]],
 ["御街夺诏","高俅","禁军合围","高俅将伪诏混入早朝的黄封。林冲把白虎堂的旧案卷在枪杆上，只说了一句，今日要走正门。","宫门前，证人逐个报出姓名。高俅被卸去金带，北边的烽报却连夜送进了京城。",2,1,[1,2,0,1]],
 ["白沟夺旗","兀颜光","连环骑突","白沟岸边插满一模一样的军旗。若能夺下东坡的号台，辽军伏骑便听不见进兵的号角。","号角倒转，伏骑走空。燕青从旗杆下拾起雁门守军的一枚铜哨。",1,0,[1,3,0,1,2]],
 ["雁门破阵","耶律得重","狼烟疑阵","山口立起三座假营，炊烟却只往一处飘。守关老卒认出了铜哨，愿领众人穿过乱石滩。","辽军收旗北返。两军以石为界，各遣车马接回阵前伤兵。西南天边又升起一线烽烟。",1,1,[1,0,3,2,1]],
 ["黄河守渡","完颜娄室","凿冰渡骑","河面结了薄冰，渡口仍有百姓等船。李俊把最后一条缆绳系在腰上，催众军守住西岸。","缆绳断时，最后一车百姓恰好上岸。对面重甲列阵，铁浮屠已到。",1,2,[1,1,4,0,2]],
 ["朱仙镇决战","完颜宗弼","铁浮屠","金兵以重甲居中，轻骑绕行两翼。村头传来打铁声，百姓把最后几片犁铧打成了钩镰。","拐子马从麦田尽头退去。梁山的旧旗破了七处，乡亲们取来针线，一人缝了一针。",1,1,[1,2,1,0,3]]]
const TERRAIN=[
 ["...~~....","..~~~~...","...~..~..","==~~~..==","...~~....",".^^.~..^.","..^~~...."],
 ["..^^^^...","..^..^^..","...^..^..","===..====","..^^.^...","..^...^^.","....^^..."],
 ["~~..~~~..","..~~~..~~","..~.~~~..","==..~..==","..~~~..~.",".~..~~~..","..~~~..~~"],
 ["...^..^..","..=...=..","..=.~.=..","=========","..=.~.=..","..=...=..","...^..^.."],
 ["...~~..^.","....~.^^.","..^.~....","===..====","..~~..^..",".~~..^^..","..~...^.."],
 [".^^...^^.","..^^.^^..","...^..^..","==..^..==","..^...^^.",".^^.~..^.","...~~...."],
 [".~~~~....","....~~...","..~..~~..","==.~~..==","..~~...^.","..~.~~...","...~~...."],
 ["..^...^..","..=..==..","...~~....","=========","..^...^..",".^^..~...","..=..==.."]]
# General indices, relationship, hidden story, paired bonus is applied in battle.
const PAIR=[[5,9,"钱塘之约","潮声有信","武松摸出一封给兄长的旧信，张顺替他装进油纸。两人把信放入钱塘潮中，转身去接困在水门里的船户。"],
 [2,4,"野猪林之恩","旧案重开","林冲把枪尖抵在太尉案头。鲁智深伸手按住枪杆，递过一支笔。天亮时，白虎堂的卷宗上多了两个活人的证词。"],
 [0,6,"弓猎相知","一箭还乡","花荣听见铜哨三短一长，解珍把回信系上箭尾。北风送箭过关，那头的老卒终于知道失散的儿子还活着。"],
 [3,8,"水陆同袍","沉舟留渡","关胜把大刀横在两条船间，李俊沿刀背抛过缆绳。拆下来的战船铺成浮桥，逃难的人第一次不用涉水过河。"]]
const DIR=[Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]
var g
var cards=[]
var state={}
var field=0
var roster=[0,2,4,6,8]
var army=[]
var current=0
var round_no=1
var special=false
var shield=false
var note=""
var back_to_map=false
var simulation=false
var outcome=0
var reward=""
var story=-1
var rescued=false
var decree_used=false
var migrated=false
var last_save=true
var limit=4 if EDITION==4 else 8
func _init(host):
	g=host
	for i in IDS.size():
		var id=IDS[i]
		NAMES.append(g.H[id][0])
		ARTS.append([BASE[STYLE[i]][0] if i<10 or i==36 else g.H[id][6],BASE[STYLE[i]][1]])
	cards=g.portraits_of("lord",4)
func commit():
	if simulation: return true
	g.s.war=state.duplicate(true)
	g.save_slot(0)
	last_save=g.safe
	return last_save
func enter(from_map=true):
	if not g.ready_for_wars(g.s): return
	back_to_map=true
	NAMES[36]=g.s.alias
	state=g.s.get("war",{}).duplicate(true)
	if state.is_empty(): state={"won":0,"secrets":[],"bond":[0,0,0,0],"line":[0,2,4,6,8],"done":[]}
	if not state.has("edict"): state.edict=-1
	if not state.has("stars"): state.stars={}
	roster=state.line.duplicate()
	select(min(state.won,limit-1))
func leave():
	if back_to_map: g.world()
	else: g.title()
func book(label):
	g.clear("expedition")
	g.pic(g.bg[0],0,0,1440,900,false)
	g.box(0,0,1440,900,"102829ed")
	g.txt("梁山兵书    /    "+label,58,18,980,70,34,GOLD)
	g.txt("主线终章    /    "+g.s.alias,1080,25,290,56,22,PAPER,2)
	g.box(60,92,1318,2,"b09261")
func select(k):
	field=k
	book("四方征战" if EDITION==5 else "江南与东京")
	var c=int(k/2)
	for i in int(limit/2):
		var y=117+i*161
		g.txt("卷"+["一","二","三","四"][i]+"    "+WAR[i],64,y,510,51,26,GOLD)
		for j in 2:
			var n=i*2+j
			var x=65+238*j
			if n<=state.won: g.btn((["胜 ","丙 ","乙 ","甲 "][state.get("stars",{}).get(n,0)] if n<state.won else "")+EP[n][0],x,y+57,221,68,select.bind(n),RED if k==n else JADE,21)
			else: g.txt("未至  "+EP[n][0],x,y+57,220,68,20,DIM,1)
	g.box(573,120,801,614,"091c21af")
	g.pic(cards[c],599,148,258,258)
	g.txt("敌方主帅    /    "+LORD[c],886,145,467,52,25,GOLD)
	g.txt("「"+TAUNT[c]+"」",886,211,444,175,26,PAPER,0,true)
	g.txt("%02d   %s    ·    守将 %s"%[k+1,EP[k][0],EP[k][1]],607,427,757,65,30,GOLD)
	g.txt(EP[k][3],609,501,719,123,24,PAPER,0,true)
	g.txt(goal()+"    /    "+EP[k][2],609,640,750,63,22,GOLD)
	g.btn("返回舆图" if back_to_map else "返回首页",62,787,196,65,leave)
	g.btn("人物志  %d / %d"%[state.secrets.size(),int(limit/2)],275,787,262,65,relations,JADE)
	if EDITION==4:
		g.box(65,476,458,253,"0c24278a")
		g.txt("沙场手札",91,493,406,64,26,GOLD)
		g.txt("五军各选一将。两卷皆有故人重逢，同阵并存活便可增长情义。\n\n出征时自动保存阵容，胜后保存战绩。",91,563,401,152,20,PAPER,0,true)
	g.btn(g.love.badge() if last_save else "存档失败",571,787,199,65,g.love.open.bind(select.bind(field)),"923b46",22)
	g.btn("点将出征",1020,783,351,71,muster,RED,26)
	if state.won==limit: g.btn("卷末",799,786,185,63,epilogue,JADE)
func goal():
	return ["十二轮内抵东侧或破主将","十二轮内击破主将","守西门六轮或击破主将"][EP[field][6]]
func relations():
	book("人物志   ·   并肩出战")
	for i in int(limit/2):
		var b=PAIR[i]
		var y=115+155*i
		g.pic(g.art[gid(b[0])],63,y,90,134)
		g.pic(g.art[gid(b[1])],151,y,90,134)
		g.txt(NAMES[b[0]]+"  与  "+NAMES[b[1]],262,y,375,55,26,GOLD)
		g.txt(b[2]+"   ·   情义 %d / 2"%state.bond[i],262,y+57,420,53,21,PAPER)
		g.txt(WAR[i]+"    /    "+(b[3] if i in state.secrets else "未揭晓"),667,y,620,53,23,GOLD)
		if i in state.secrets: g.btn("重读往事",669,y+61,245,56,read_story.bind(i),JADE)
		else: g.txt("本卷两关皆携两人取胜，须两人均未溃败。",666,y+55,680,68,22,PAPER)
	g.txt("情义一阶同阵各加兵 120，二阶两格内互助 +20%。重读隐卷可换军令，每战限用一次。",63,765,1070,82,21,GOLD)
	g.btn("返回",1147,774,213,65,select.bind(field),JADE)
func read_story(i):
	book("隐卷   /   "+PAIR[i][3])
	for j in 2: g.pic(g.art[gid(PAIR[i][j])],45+j*280,155,300,572)
	g.txt(PAIR[i][2],691,216,586,90,43,GOLD)
	g.txt(PAIR[i][4],690,345,598,256,29,PAPER,0,true)
	g.txt("军令    /    "+EDICT[i][1],685,605,685,65,21,GOLD)
	g.btn("携带  ·  "+EDICT[i][0],690,712,319,67,carry.bind(i),RED)
	g.btn("收起书卷",1038,712,244,67,relations,JADE)
const EDICT=[["潮生","全军立即补充 220 兵力"],["铁案","敌主将停战一轮，敌令照常"],["鸣镝","所有敌军立即损兵 140"],["归渡","全军专技冷却立即归零"]]
func carry(i):
	if i not in state.secrets: return
	state.edict=i
	commit()
	select(field)
func invoke():
	var i=state.get("edict",-1)
	if decree_used or not i in state.secrets: return
	decree_used=true
	for u in army:
		if u.hp<=0: continue
		if i==0 and u.id>=0: u.hp=min(u.max,u.hp+220)
		if i==1 and u.id==-1: u.stun=true
		if i==2 and u.id<0: u.hp=max(0,u.hp-140)
		if i==3 and u.id>=0: u.cd=0
	note=EDICT[i][0]+"  ·  "+EDICT[i][1]
	if check()!=0: return settle(check())
	board()
func epilogue():
	book("归舟")
	g.pic(g.bg[1],68,142,622,515)
	g.pic(g.art[0],172,103,407,603)
	g.txt(g.s.alias+"    /    归舟",68,716,622,66,29,GOLD,1)
	var full=state.secrets.size()==4
	g.txt("渡口长明" if full else "兵书未尽" if EDITION==4 else "风雪归舟",750,202,570,90,42,GOLD)
	g.txt("四封旧信摆在柳叶渡的桌上。武松替船户斟酒，林冲领回案卷。北地父子隔河相认，黄河的浮桥留给了两岸赶集的人。你把梁山的旗裁成船帆，从此渡人不收一文。" if full else "太尉伏法，江南的粮船终于抵达柳叶渡。北边来的军使未曾下马，只把一枚铜哨递到了你手上。" if EDITION==4 else "四路兵马各归故里。你在渡口翻开名册，几行字已被雪水浸得模糊。翻阅人物志，或许还能寻回那些没讲完的故事。",750,318,574,313,28,PAPER,0,true)
	g.btn("重温归隐",144,787,465,63,g.film.bind(true,epilogue),JADE)
	g.btn("回到军帐",750,694,255,68,select.bind(field),JADE)
	g.btn("同心后日谈" if g.love.data().mate>=0 else "姻缘 · 雁字书",1020,694,305,68,g.love.after.bind(epilogue),RED)
func gid(n):
	return IDS[n]
func swap(i):
	book("点将   /   "+ARM[i])
	for j in DIV[i].size():
		var n=DIV[i][j]
		var x=56+(j%3)*447
		var y=121+int(j/3)*207
		g.box(x,y,428,190,JADE if roster[i]==n else "0a1e22cf")
		g.pic(g.art[gid(n)],x+6,y+8,124,170)
		g.txt(NAMES[n]+"  ·  "+ARTS[n][0],x+132,y+7,283,45,21,GOLD)
		g.txt(ARTS[n][1],x+132,y+50,279,72,19,PAPER,0,true)
		g.btn("任命   /   第 %d 重"%(1+g.rank_of(gid(n))),x+134,y+126,260,50,appoint.bind(i,n),RED if roster[i]==n else JADE,19)
	g.btn("返回布阵",59,771,265,68,muster)
func appoint(i,n):
	roster[i]=n
	muster()
func partner(n):
	for i in int(limit/2):
		var b=PAIR[i]
		if n==b[0]: return b[1]
		if n==b[1]: return b[0]
	return -1
func difficulty():
	state.mode=(state.get("mode",1)+1)%3
	muster()
func muster():
	book(EP[field][0]+"   /   五军点将")
	for i in 5:
		var n=roster[i]
		var x=56+i*268
		g.box(x,130,253,496,"0a1e22cf")
		g.pic(g.troop_images[i],x+13,137,49,49)
		g.txt(ARM[i],x+63,141,177,48,25,GOLD,1)
		g.pic(g.art[gid(n)],x+18,191,217,219)
		g.txt(NAMES[n]+"  ·  "+ARTS[n][0],x,414,253,49,21,PAPER,1)
		g.txt(ARTS[n][1],x+13,467,226,76,19,DIM,1,true)
		g.btn("换将   /   %d 人"%DIV[i].size(),x+14,550,225,57,swap.bind(i),JADE,21)
	var b=PAIR[int(field/2)]
	g.txt("本卷因缘   /   "+NAMES[b[0]]+"与"+NAMES[b[1]]+"    ·    "+("已同阵" if b[0] in roster and b[1] in roster else "尚未同阵"),61,646,1100,52,25,GOLD)
	g.txt("弓克步，步克骑，骑克弓。六军全存、%d 轮内取胜可获甲等。"%[4,6,6,6,5,7,6,8][field],61,702,1210,54,22,PAPER)
	g.btn("返回军帐",61,783,223,67,select.bind(field))
	g.btn("兵法",307,783,178,67,guide.bind(false),JADE)
	g.btn("难度 · "+["初阵","常规","鏖战"][state.get("mode",1)],506,783,219,67,difficulty,JADE,21)
	g.txt("中军  "+g.s.alias,739,784,290,61,22,GOLD,1)
	g.btn("擂鼓  ·  出阵",1036,778,330,74,start,RED,26)

const EAST=Vector2i(8,3)
const WEST=Vector2i(0,3)
const ORDER=["全军遭弩击，损兵 60","山上损兵 170，其余损兵 65","水上损兵 180，其余损兵 60","敌军各补兵 155","敌骑本轮攻击提高五成","我军本轮全体损兵 110","西门三格内损兵 150","敌军全体补兵 110，骑兵强攻"]
func guide(in_game):
	book("行军要诀")
	g.txt("兵种          兵力            攻击            移动            射程            阵法",74,125,1240,50,24,GOLD)
	for i in 5:
		var y=196+78*i
		g.box(69,y,1299,67,"1e4344" if i%2==0 else "142e32")
		g.txt(ARM[i],90,y,160,67,23,PAPER)
		for j in 4: g.txt(TYPE[i][j],234+159*j,y,117,67,23,GOLD)
		g.txt(["克步兵，山上射程加一","克弓兵，山水行军较慢","克骑兵，常驻减伤 15%","山地健行，山上攻防提高","水路畅行，水上攻防提高"][i],873,y,490,67,22,PAPER)
	g.txt("青格移动，红格攻击。先点亮专技再选敌，冷却两轮。相克增伤 35%。山水通常耗两步，骑兵耗三步。山兵在山、水师在水只耗一步且增伤 30%、减伤 25%。",75,608,1275,105,23,PAPER,0,true)
	g.txt("中军每战可代两格内的友军抵挡一次致命攻击，自身承担 55% 伤害。",75,697,1230,50,21,GOLD)
	g.txt("敌令每三轮发动一次    /    "+EP[field][2]+"   ·   "+ORDER[field],75,753,1056,69,23,GOLD)
	g.btn("返回",1147,756,199,66,board if in_game else muster,JADE)
func make_unit(n,t,p,hp,atk,nm):
	return {"id":n,"type":t,"pos":p,"hp":hp,"max":hp,"atk":atk,"nm":nm,"done":false,"moved":false,"cd":0,"stun":false}
func start():
	army=[]
	decree_used=false
	rescued=false
	current=0
	round_no=1
	special=false
	shield=false
	outcome=0
	story=-1
	reward=""
	note="点青格行军，再选红格攻击。可先选专技。"
	state.line=roster.duplicate()
	commit()
	for t in 5:
		var n=roster[t]
		var hp=TYPE[t][0]
		for i in int(limit/2):
			if n in PAIR[i].slice(0,2) and partner(n) in roster and state.bond[i]>=1: hp+=120
		var atk=TYPE[t][1]
		atk+=3*g.rank_of(gid(n))
		army.append(make_unit(n,t,Vector2i(1,[2,1,3,5,4][t]),hp,atk,NAMES[n]))
	var st=g.stats(0)
	army.append(make_unit(36,2,Vector2i(0,3),900+min(300,st[0]),160+min(70,int(st[1]/2))+g.rank_of(0)*4,g.s.alias))
	var ep=EP[field]
	army.append(make_unit(-1,ep[5],EAST,1550+field*116,213+13*field,ep[1]))
	for j in ep[7].size():
		var t=ep[7][j]
		army.append(make_unit(-2,t,Vector2i(6+j%2,[2,4,1,5,3][j]),int(TYPE[t][0]*0.61)+field*41,151+field*11,["弩手","游骑","刀盾","山甲","艨艟"][t]))
	var scale=[0.86,1.0,1.18][state.get("mode",1)]
	for j in range(6,army.size()):
		var foe=army[j]
		foe.hp=roundi(foe.hp*scale*(1+0.016*field))
		foe.max=foe.hp
		foe.atk=roundi(foe.atk*scale*(1+0.011*field))
	board()
func terrain(p):
	return TERRAIN[field][p.y][p.x]
func dist(a,b):
	return abs(a.x-b.x)+abs(a.y-b.y)
func index(p):
	for j in army.size():
		if army[j].hp>0 and army[j].pos==p: return j
	return -1
func cost(t,p):
	var land=terrain(p)
	if land=="~" or land=="^":
		if (t==3 and land=="^") or (t==4 and land=="~"): return 1
		return 3 if t==1 else 2
	return 1
func area(u):
	var queue=[u.pos]
	var seen={u.pos:0}
	while queue.size()>0:
		var p=queue.pop_front()
		for d in DIR:
			var q=p+d
			if q.x<0 or q.y<0 or q.x>8 or q.y>6 or index(q)>=0: continue
			var weight=seen[p]+cost(u.type,q)
			if weight<=TYPE[u.type][2] and weight<seen.get(q,99):
				seen[q]=weight
				queue.append(q)
	return seen.keys()
func distance(u,spec):
	var r=2 if u.id==36 else TYPE[u.type][3]
	if u.type==0 and terrain(u.pos)=="^": r+=1
	if spec and STYLE[u.id]==0: r+=2
	if spec and STYLE[u.id]==6: r+=1
	return r
func strong(u):
	return (u.type==3 and terrain(u.pos)=="^") or (u.type==4 and terrain(u.pos)=="~")
func linked(u):
	if u.id<0: return false
	for i in int(limit/2):
		if state.bond[i]<2 or not u.id in PAIR[i].slice(0,2): continue
		for a in army:
			if a.id==partner(u.id) and a.hp>0 and dist(a.pos,u.pos)<=2: return true
	return false
func harm(u,v,ratio=1.0,pure=false):
	var value=u.atk*ratio
	if u.type<3 and TYPE[u.type][4]==v.type: value*=1.35
	if strong(u): value*=1.30
	if linked(u): value*=1.20
	if u.id<0 and u.type==1 and field in [4,7] and round_no%3==0: value*=1.5
	if v.type==2 and not pure: value*=0.85
	if strong(v) and not pure: value*=0.75
	if v.id>=0 and shield: value*=0.6
	if v.id>=0 and v.id!=36 and army[5].hp>0 and dist(v.pos,army[5].pos)<=2 and v.hp<=value and not rescued:
		rescued=true
		army[5].hp=max(1,army[5].hp-int(value*0.55))
		value=0
	var amount=min(v.hp,roundi(value))
	v.hp-=amount
	return amount
func enemy_face(u):
	if u.id==-1: return cards[int(field/2)] if field%2 else g.officer_images[int(field/2)]
	return g.combat_images[[7,3,1,8,5][u.type]]
func attack(j):
	var a=army[current]
	var b=army[j]
	if not simulation and not g.testing:
		board()
		await g.show_hit(a,b,[1,3,0,2,4][a.type] if a.id!=36 else 0,ARTS[a.id][0] if special else "进击",true,false)
	var n=STYLE[a.id] if special else -1
	var ratio=[1.5,1.15,1.4,1.4,1.1,2.0,1.3,1.7 if strong(a) else 1.25,1.15,2.0 if strong(a) else 1.6,1.45][n] if special else 1.0
	var dmg=harm(a,b,ratio,n==9)
	if special:
		a.cd=3
		if n in [2,6]: b.stun=true
		if n==4: shield=true
		if n==5: a.hp=min(a.max,a.hp+int(dmg/2))
		var another=-1
		for k in army.size():
			var v=army[k]
			if v.hp<=0 or k==j: continue
			if v.id>=0:
				if n==10 and dist(v.pos,a.pos)<=1: v.hp=min(v.max,v.hp+120)
				if n==8: v.hp=min(v.max,v.hp+150)
				continue
			if n in [3,7] and dist(v.pos,b.pos)==1: dmg+=harm(a,v,0.9 if n==3 else ratio*0.75)
			if n==1 and (another<0 or dist(v.pos,b.pos)<dist(army[another].pos,b.pos)): another=k
		if another>=0: dmg+=harm(a,army[another],0.85)
	note=a.nm+"使出"+(ARTS[a.id][0] if special else "普攻")+"，敌军折损 %d。"%dmg
	end_action()
func enemy():
	var order=round_no%3==0
	if order:
		for a in army:
			if a.hp<=0: continue
			if a.id<0:
				if field in [3,7]: a.hp=min(a.max,a.hp+(155 if field==3 else 110))
			else:
				var loss=[60,170 if terrain(a.pos)=="^" else 65,180 if terrain(a.pos)=="~" else 60,0,0,110,150 if dist(a.pos,WEST)<=3 else 0,0][field]
				a.hp=max(0,a.hp-loss)
	for j in range(6,army.size()):
		var a=army[j]
		if a.hp<=0: continue
		if a.stun:
			a.stun=false
			continue
		var march=EP[field][6]==2 and j!=6
		var dest=WEST
		var closest=100
		if not march:
			for u in army:
				if u.hp>0 and u.id>=0 and dist(u.pos,a.pos)<closest:
					dest=u.pos
					closest=dist(u.pos,a.pos)
		if j!=6 or (EP[field][6]==1 and round_no>=3):
			var best=a.pos
			for p in area(a):
				if dist(p,dest)<dist(best,dest): best=p
			a.pos=best
		if EP[field][6]==2 and a.pos==WEST: return
		var target=-1
		for k in 6:
			var v=army[k]
			if v.hp>0 and dist(v.pos,a.pos)<=distance(a,false) and (target<0 or v.hp<army[target].hp): target=k
		if target>=0:
			if not simulation and not g.testing:
				current=target
				board()
				await g.show_hit(a,army[target],[1,3,0,2,4][a.type],"敌军反击",true,true)
			harm(a,army[target])
	shield=false
	note=("敌令 · "+EP[field][2]+"。 " if order else "")+"敌军行动完毕。"
func check():
	if army[6].hp<=0: return 1
	var live=false
	for i in 6:
		if army[i].hp>0: live=true
	if not live: return -1
	var mode=EP[field][6]
	if mode==0:
		for i in 6:
			if army[i].hp>0 and army[i].pos.x==8: return 1
	if mode==2:
		if index(WEST)>=6: return -1
		if round_no>6:
			return 1
	if round_no>12: return -1
	return 0
func next_index():
	for i in 6:
		if army[i].hp>0 and not army[i].done: return i
	return -1
func end_action():
	army[current].done=true
	special=false
	if check()!=0: return settle(check())
	current=next_index()
	if current<0:
		await enemy()
		round_no+=1
		if check()!=0: return settle(check())
		for i in 6:
			army[i].done=false
			army[i].moved=false
			army[i].cd=max(0,army[i].cd-1)
		current=next_index()
	board()
func settle(status):
	var first_clear=status>0 and field==7 and state.won==7
	outcome=status
	if EP[field][6]==2 and round_no>6: round_no=6
	var c=int(field/2)
	reward="调整将领或路线后可再次出战。"
	var loot=""
	if status>0:
		if field==state.won and not simulation:
			g.s.gold+=40
			loot="银 +40    "+g.gain([0]+roster.map(gid),10,10)
		state.won=max(state.won,field+1)
		var pair=PAIR[c]
		var present=[]
		for a in army:
			if a.id>=0 and a.hp>0: present.append(a.id)
		reward="情义未增加，重战可补齐。"
		var rank=1
		if present.size()>=4: rank=2
		if present.size()==6 and round_no<=[4,6,6,6,5,7,6,8][field]: rank=3
		if not state.has("stars"): state.stars={}
		state.stars[field]=max(rank,state.stars.get(field,0))
		loot=["","丙等","乙等","甲等"][rank]+"  ·  %d 军存续    "%present.size()+loot
		if field in state.done: reward="本关情义已记录。"
		elif pair[0] in present and pair[1] in present:
			state.bond[c]+=1
			state.done.append(field)
			reward=pair[2]+"    情义 +1  ·  同阵各加兵 120"
			if state.bond[c]==2:
				state.secrets.append(c)
				story=c
				reward="隐卷解锁  ·  "+pair[3]+"    两格内互助 +20%"
		if not simulation and not commit(): reward+="  存档失败"
	if simulation: return
	if first_clear and (not g.testing or "--cinema" in OS.get_cmdline_user_args()):
		g.film(true,show_result.bind(status,c,loot))
		return
	show_result(status,c,loot)

func show_result(status,c,loot):
	g.effect("win" if status>0 else "loss")
	book("捷报" if status>0 else "收兵")
	g.pic(cards[c],62,153,518,518)
	g.txt(EP[field][0],649,168,713,89,44,GOLD)
	g.txt((g.s.alias+"收起令旗。"+EP[field][4]) if status>0 else "此战失利。部队已经撤回营地，原有战绩保留。留意兵种相克，每三轮须防敌将用计。",650,289,651,205,27,PAPER,0,true)
	g.txt(loot,650,590,752,63,18,PAPER,0,true)
	g.txt(reward,650,510,738,80,23,GOLD,0,true)
	g.btn("回到军帐",648,661,262,70,select.bind(field),JADE)
	if status>0 and g.love.badge()!="姻缘": g.btn(g.love.badge()+"  ·  拆信",648,747,262,60,g.love.open.bind(select.bind(field)),"923b46")
	if status<0: g.btn("重新点将",930,661,353,70,muster,RED)
	elif story>=0: g.btn("翻开隐卷",930,661,353,70,read_story.bind(story),RED)
	elif field+1==limit: g.btn("卷末",930,661,353,70,epilogue,RED)
	else: g.btn("下一关",930,661,353,70,select.bind(field+1),RED)

func order_skill():
	if army[current].cd==0: special=not special
	board()
func click(p):
	var a=army[current]
	var i=index(p)
	if i>=0 and i<6 and not army[i].done:
		current=i
		special=false
	elif i>=6 and dist(p,a.pos)<=distance(a,special): attack(i)
	elif i<0 and not a.moved and p in area(a):
		a.pos=p
		a.moved=true
		note=a.nm+"已移动，可攻击或待命。"
		if check()!=0: return settle(check())
	board()
func auto():
	var a=army[current]
	special=a.cd==0
	var best=a.pos
	var score=-10000
	var target=-1
	var reach=distance(a,special)
	for p in ([a.pos] if a.moved else area(a)):
		for i in range(6,army.size()):
			var b=army[i]
			if b.hp<=0: continue
			var d=dist(p,b.pos)
			var points=-10*d-dist(p,army[6].pos)*4
			if EP[field][6]==2 and a.id==36 and p==WEST: points+=2000
			if d<=reach:
				points+=200+(160 if i==6 else 0)+min(80,int(60000/b.hp))
				if EP[field][6]==2: points+=max(0,6-dist(WEST,b.pos))*75
			if a.type==1 and d<=reach: points-=p.x*5
			if a.type==0 and d<=reach: points+=d*19
			if EP[field][6]==0 and p.x==8: points+=1000
			if points>score:
				score=points
				best=p
				target=i
	a.pos=best
	if check()!=0: return settle(check())
	if target>=0 and dist(a.pos,army[target].pos)<=reach: attack(target)
	else: end_action()
func board():
	if simulation: return
	var a=army[current]
	var r=distance(a,special)
	var options=[] if a.moved else area(a)
	g.clear("army")
	g.pic(g.maps[int(field/2)],0,0,1440,900,false)
	g.box(0,0,1440,900,"0f262aeb")
	g.txt(EP[field][0]+"    /    第 %d 轮"%round_no,31,9,626,61,30,GOLD)
	g.txt(goal(),566,12,462,55,23,PAPER,2)
	for y in 7:
		for x in 9:
			var p=Vector2i(x,y)
			var i=index(p)
			var land=terrain(p)
			var color={".":"354c45","^":"625644","~":"244861","=":"625e52"}[land]
			var label={".":"原","^":"山","~":"水","=":"道"}[land]
			var px=27+x*112
			var py=86+y*97
			g.pic(g.lands[land],px,py,108,93,false)
			if x==8 and EP[field][6]==0: label="东"+label
			if p==WEST and EP[field][6]==2: label="西门"
			if i<0:
				if p in options: color="125c56b8"
				else:
					g.box(px,py,108,93,"10242455")
					g.txt(label,px,py,108,93,20,PAPER,1)
					continue
			else:
				color=("9d772a" if i==current else "374348" if army[i].done else "176459") if i<6 else (RED if dist(a.pos,p)<=r else "60372e")
			var cell=g.btn("",px,py,108,93,click.bind(p),color)
			if i<0:
				g.txt(label+" · 行",px,py,108,93,19,PAPER,1)
			else:
				var u=army[i]
				var icon=g.troop_images[5 if u.id==36 else u.type]
				g.pic(icon,px+3,py+27,49,49)
				g.txt(u.nm if u.nm.length()<=4 else "主角",px,py,108,27,19,PAPER,1)
				g.txt("止" if u.stun else label,px+52,py+28,54,23,15,GOLD,1)
				g.txt(str(u.hp),px+52,py+50,54,27,18,PAPER,1)
				if i>=6: g.hover_enemy(cell,enemy_face(u),u.nm,ARM[u.type]+"    兵力 %d / %d\n攻击 %d    射程 %d"%[u.hp,u.max,u.atk,distance(u,false)])
				g.box(px+9,py+82,90,5,INK)
				g.box(px+9,py+82,90.0*u.hp/u.max,5,"79e2b9" if i<6 else "f6926b")
	g.txt(note,32,777,772,48,21,PAPER)
	g.txt("中军救援已用" if rescued else "中军救援可用",798,777,230,48,20,DIM if rescued else GOLD,2)
	g.txt("第 %d 轮敌令    %s   ·   %s"%[int((round_no+2)/3)*3,EP[field][2],ORDER[field]],32,828,1000,48,21,GOLD)
	g.box(1056,0,384,900,"0e2429fa")
	g.txt(("中军" if a.id==36 else ARM[a.type])+"    /    "+a.nm,1083,21,329,56,25,GOLD,1)
	g.pic(g.art[gid(a.id)],1092,83,308,243)
	g.pic(g.troop_images[5 if a.id==36 else a.type],1085,252,76,76)
	g.txt("兵力 %d / %d    攻 %d"%[a.hp,a.max,a.atk],1071,333,350,48,21,PAPER,1)
	g.txt("移动 %d    射程 %d    %s"%[TYPE[a.type][2],r,"互助" if linked(a) else "已动" if a.moved else "可动"],1070,380,352,45,21,GOLD,1)
	g.txt(ARTS[a.id][1],1092,426,308,76,21,PAPER,1,true)
	g.btn(ARTS[a.id][0]+(" · 冷却 %d"%a.cd if a.cd else " · 取消" if special else " · 发动"),1086,513,319,62,order_skill,INK if a.cd else RED)
	g.btn("自动一步",1086,593,319,59,auto,JADE)
	g.btn("待命",1086,671,151,58,end_action)
	g.btn("兵法",1252,671,153,58,guide.bind(true))
	g.btn("退回点将",1086,757,151,61,muster,INK,20)
	var e=state.get("edict",-1)
	if e in state.secrets and not decree_used:
		g.btn("令 · "+EDICT[e][0],1252,757,153,61,invoke,RED,20)
	else: g.txt("军令已用" if decree_used else "隐卷启令",1252,757,153,61,18,DIM,1)
	g.txt(EDICT[e][1] if e in state.secrets and not decree_used else "金色当前   ·   红格可攻",1065,834,368,45,18,DIM,1)
func test_campaign():
	simulation=true
	NAMES[36]=g.s.alias
	var config=[[0,2,5,6,9],[0,2,4,6,8],[0,2,4,6,8],[0,3,4,6,8]]
	state={"won":0,"secrets":[],"bond":[0,0,0,0],"line":[],"done":[],"edict":-1}
	var clean=state.duplicate(true)
	for k in 8:
		field=k
		roster=config[int(k/2)].duplicate()
		start()
		if k>=2: state.edict=0 if k!=7 else 2
		for j in 90:
			if k==7 and current==1 and round_no==1:
				end_action()
				continue
			if outcome: break
			if k>=2 and not decree_used and round_no>=3:
				invoke()
				if outcome: break
			auto()
		print("WAR ",k," status ",outcome," round ",round_no," bond ",state.bond," troops ",army.slice(0,6).map(func(a):return a.hp))
		var copy=state.bond.duplicate()
		if outcome>0: settle(1)
		if state.bond!=copy: return false
	var result=state.duplicate(true)
	for mode in 3:
		var totals=[0,0,0,0,0,0,0,0]
		var top=0
		for k in 8:
			field=k
			for j in 12:
				state=clean.duplicate(true)
				state.mode=mode
				roster=[]
				for t in 5: roster.append(DIV[t][(j*(5 if t!=2 else 3)+t+k)%DIV[t].size()])
				start()
				for a in 84:
					if outcome: break
					auto()
				if outcome>0: totals[k]+=1
				if state.get("stars",{}).get(k,0)==3: top+=1
		print("BALANCE/12 ",mode," ",totals," top ",top)
	state=result
	for i in state.secrets:
		state.edict=i
		start()
		invoke()
		if not decree_used: return false
	var unique=[]
	for n in 37:
		if not g.playable(gid(n)) or gid(n) in unique: return false
		unique.append(gid(n))
		var pos=5
		for i in 5:
			if n in DIV[i]:
				pos=i
				roster[i]=n
		start()
		current=pos
		if army[current].id!=n: return false
		army[current].pos=Vector2i(7,3)
		special=true
		attack(6)
		if army[6].hp>=army[6].max: return false
	print("PASS 36 generals, hero, combat arts, orders")
	simulation=false
	if result.secrets.size()!=4 or result.done.size()!=8: return false
	if not commit(): return false
	var gold=g.s.gold
	state.won=7
	settle(1)
	settle(1)
	if g.s.gold!=gold+40: return false
	g.restore(0)
	enter()
	if state.won!=8 or state.secrets.size()!=4 or state.stars.size()!=8: return false
	relations()
	read_story(0)
	carry(0)
	epilogue()
	muster()
	for i in 5: swap(i)
	guide(false)
	start()
	order_skill()
	guide(true)
	board()
	click(Vector2i(2,2))
	invoke()
	settle(-1)
	select(field)
	print("PASS 8 wars, four stories, menu and save")
	return true
