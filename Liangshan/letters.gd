extends RefCounted

# Every character has two shared memories, a confession and a postwar scene.
# Gates refer to completed chapters, then to the number of campaign victories.
const PATHS=[
["史进","华阴旧院",8,1,6,1,"半截枣木","并肩授艺",
["半步","史家庄的打谷场上，史进拿脚尖抹平了地上的两行印子。「教头说我输在多走了半步。你站得近，瞧见没有？」他耳根发红，还是把手里那根好棒递了过来。","陪他把那半步重走一遍","你踩住他的影子。他退了半步，棍尖恰好停在你的袖边。日落时，你们谁也没提胜负。","替他画张步法图","他把图叠了四折塞进护腕。「下回再见，你可得考我。」",0],
["焦木","史进带回来半截烧黑的枣木。「从前院子里有棵树。夏天我爹就坐在底下，看我一招一招地练。」他抽出短刀，问该削个什么。","削一枚护身符","他刻了一枚小小的平安扣，拴在行囊上。","做两把孩子用的木刀","他把短刀递给你。两人一人刻一把，刀背上还各留了半行焦痕。",1],
"涌金门的水退了。史进把两条长凳并在一处，空出你的位置。「我想回华阴教孩子们练武。可每回想到往后的事，院子里总还有一个你。你愿意留下来么？」",
"「那我教棍，你教步法。」他想了想又笑，「也不一定，往后我还有得跟你学。」",
"春日的史家庄多了一间武馆。史进当着一院孩子的面，又走错了那半步。你伸手去纠正，他却借势握住了你的手。孩子们一齐起哄，他这回连耳根都没红。"],
["花荣","清风灯影",16,16,20,5,"白翎短箭","双雁归林",
["一盏空灯","清风寨散了灯市，花荣在桥下捡起一盏破灯。灯芯浸了水，灯面上有两只没画完的雁。「今晚人人都问我能射中什么。你呢？」","请他再试一回百步穿杨","他笑着射灭了远处的残烛。喝彩声里，你听见他轻轻叹了口气。","问他想把灯放到哪里","「随水去吧。」你们补好灯面。他给左边的雁添了一笔，你给右边那只添上归路。",1],
["弦外","祝家庄外风硬，花荣摘下护指，指尖还在发颤。「今夜若是差了半寸，箭下就是自己人。」他没再拿弓。","把手炉放进他掌心","他捧了半晌，把手炉往你这边挪了一半。「明日练箭，你还来么？」","替他重新校准弓弦","他试了试弦音，向你点头。「这下准了。」",0],
"白沟风起，花荣把一支无镞的白翎箭放在你手里。「我原想写封信，可写到『平安』两个字就写不下去了。我盼着每回收弓，都能见你站在灯下。」",
"「好。下一回，换我提着灯来接你。」他取下护指，郑重地牵住了你的手。",
"清风桥头又逢上元。你和花荣合开了一间小小的箭铺，门前挂着那对补过的雁灯。有人来请小李广献艺，他隔窗一指你：「得问问我家掌柜，今晚可有空？」"],
["郭盛","对影山雪径",46,16,24,2,"白缨银扣","雪尽开门",
["一箭解绦","花荣一箭射断两杆方天画戟间的绒绦。吕方先去牵马，白衣青年却在草窠里找着什么。「我叫郭盛。这枚银扣是家母留下的。刚才人多，没好意思说。」","把灯压低，沿着马蹄印找","银扣在浅浅的蹄印里映出一点光。郭盛松了口气，抬头才看见你袖口全是泥。「这下可好，咱俩都穿不成白衣了。」","先替他换一根新绦","他把新绦绕在腕上，向你道了谢。入夜你再经过山口，他还在低头找。",0],
["一车碎瓷","高唐州外，几个卖瓷器的脚夫垂头丧气地坐在沟边。郭盛捡起一片碎瓷：「当年我贩水银翻了船，也是这样坐着，不知明天往哪儿去。」","留下银钱，催他回营","他点点头，临走还是把自己的车马留给了脚夫。","与他拼好还能卖的几只碗","你扶着碗沿，郭盛钻孔下锔。最后一只碗上歪歪斜斜排着五颗铜钉。「咱们留着吧，盛两碗热汤总够。」",1],
"帮源洞外，郭盛端来一碗热汤。碗沿那五颗铜钉，你一摸便认出来了。「我想重开一间铺子。这回不走远路，门前栽两株梅花。你可愿同我住在那儿？」",
"他把白缨上的银扣解下，穿进你的衣带。「钥匙先放你这里。至于铺子卖什么，等明日咱们一块儿想。」",
"雪停了，你和郭盛在渡口开了一家锔瓷铺。门前两株梅树还没长高，他已在树间牵好一根绳，晾着洗净的白衣和你那件沾泥的旧袍。"],
["扈三娘","独龙冈马场",47,20,25,2,"红绳双结","春草试马",
["松缰","独龙冈的马受惊挣断了缰。扈三娘抬手拦住追兵：「它怕的是背后的鼓声。」她将一根绳子抛给你。「敢不敢同我赌一把？」","骑快马把它拦下","她翻身卸了鞍，亲自上前安抚。你替她牵着坐骑，等到了日落。","请人停鼓，和她绕到上风口","枣红马自己走了回来。她得意地挑起眉：「你听得懂我的话，也听得懂它的。」",1],
["谁的名帖","扈三娘把一封说亲的帖子放在桌上。「人人都要替我挑一个好归宿。你若也有主意，今日不妨说来听听。」","把纸笔推给她，请她自己回信","她大笔一挥，写了四个字『我自作主』。「这封信劳你送。送完了，一起去跑马。」","替她挡下送信人","她谢你解围，又亲自追了出去。有些话，她要当面说清。",0],
"江南收兵，她在两匹马上各系了半截红绳。「我选定的日子，是春天养马，冬天走镖。若你也愿意，咱俩并骑。谁也不必牵着谁的缰。」",
"「明日天亮就走。」她系好双结，回头一笑，「慢了我可不等你。」",
"独龙冈春草齐膝。你和扈三娘带着镖队回来，两匹马几乎同时蹿过山口。她赖你抢了半个马头，罚你明早再陪她跑一回。"],
["花小妹","清风箭坊", -1,16,24,3,"青羽书签","尺素千里",
["错羽","清风寨箭坊里，一个青衣女子正往箭杆上粘翎羽。「我是花荣的妹妹。哥哥只管射，射偏了却老怪我。」她把三支箭推过来：「替我验验？」","陪她在风口逐支试射","你跑了好几趟捡箭，她在纸上记了满满一页。末尾另添一行『今日有人肯信我的手艺』。","去请花荣来掌眼","「下回我亲自教你看。」她递来一支箭，示意你留心翎羽的旋向。",0],
["家书","高唐州传来一摞无人认领的家信。花小妹拿出自绘的水路图：「我想办个捎信的行当。只是人人都说，兵荒马乱，谁还顾得上写信？」","替她备一笔盘缠","她认真开了借据，连还款的日子都标在了纸上。","写下第一封信交给她","她拆开写给自己的信，念到『盼你平安』时顿住了。下一日，你枕旁多了一封回信。",1],
"梁山泊的火舟熄了。她从袖口抽出一封写了又改的信。「这回我不捎别人的话。等兵事一了，你愿不愿同我沿着这张图走下去？」",
"「那便说好，路上你替我磨墨，我替你写家书。咱们寄给谁呢？」她低头笑了。",
"清风箭坊的半面墙换成了信柜。你和花小妹走过三十七座渡口，每回都往家里寄一张短笺。春末归家，两个人关上铺门，拆足了一个下午。"],
["大宋公主","汴京旧卷",-2,32,36,4,"素绢燕扇","城南听雨",
["一柄旧扇","翠云楼散场，一位自称赵宁的女子请你把一册灾民名簿送出城。她拿袖子遮住扇柄上的宫印。「你若先问我的来历，我也只好先说谎。」","先问她是谁家的女儿","她收起团扇：「等这本册子平安出城，我自会告诉你。」","先核对名簿上的人家","你们连夜走了七条巷子。她脱下绣鞋涉过积水，在册子上补回了三个被抹去的名字。",1],
["宫门之外","梁山聚义，赵宁遣人送来半柄扇骨。再见时她卸去金钗，坦言自己是大宋公主。「那天在泥水里，你叫我阿宁。今日要改口么？」","仍唤阿宁，请她一同查账","她把官印收进匣子，挽起袖子研墨。「你念，我记。还同那晚一样。」","按礼相迎，递交证词","她郑重还礼，接过证词，悄悄把那柄旧扇留在你的案头。",0],
"高俅伏法，赵宁在宫门外等你。「我打算把城南别院改作义学。进了那道门，我还得担着自己的身份。出了门，我想牵你的手。你可愿意？」",
"她把团扇交给你，自己提起了那盏灯。「今夜的路我认得。你跟我来。」",
"城南义学落成那天，雨水打得屋瓦叮当响。赵宁把学生的名册翻到末页，那里夹着你们初见时的旧账纸。她在纸背添了两个小人，挤在一把伞下。"],
["吕方","对影山晚照",45,16,26,3,"半幅红绦","人间好戏",
["小温侯","对影山下，红衣青年独自对着溪水亮出方天画戟。见你走来，他把戟一横，摆了个戏台上的架势。「我叫吕方。方才花荣解围那一箭，可把我的风头抢尽了。」","称赞他戟法胜过郭盛","他一怔，摇头笑道：「白衣那位也有真功夫。我只是没来得及把最后一招使完。」","捡两块竹片，替他打起拍子","你敲了三下，他踏着拍子转身收戟。这一回，山谷里只有你一个人叫好，他却规规矩矩地谢了幕。",1],
["没有锣鼓的夜","三山人马归寨，孩子们围着吕方要看戏。等人散去，他把画着脸谱的木片翻过来。「人人都叫我小温侯。若是不扮他，你还认得我么？」","喊一声吕方，邀他陪你走走","他把木片塞进腰间，伸手替你拨开树枝。你一路唤了他好几声，他每一次都答得很快。","替他把脸谱重新描好","他收下你描的脸谱，轻声说：「等有一天，我也给自己画一张。」",0],
"梁山泊火舟燃尽，吕方从怀里取出两截红绦。「我排了一出新戏，头一场写对影山。最后一场还没敢写。等仗打完，你肯不肯和我一起走？」",
"「那我往后就用本名了。」他把一截红绦系在你的手腕上，另一截留给自己。「第一排正中那张凳子，永远归你。」",
"柳叶渡搭起了小戏台。台上写着『吕方』两个大字。你躲在帘后敲了三下竹片，他一转身把你也牵到台前。满堂喝彩里，你听清了他那句『这一场，咱们一起谢幕』。"]
]

const INK="132c30"
const RED="983d35"
const JADE="29655b"
const PAPER="fff0d4"
const GOLD="f2ca81"
var g
var portraits=[]
var back=Callable()
func _init(host):
	g=host
	portraits=g.portraits_of("letter",2)
func routes():
	return [0,1,2,6] if g.s.sex else [3,4,5]
func data():
	return g.s.letters[g.s.sex]
func choices(i):
	return data().answers.get(i,[])
func score(i):
	var a=choices(i)
	var v=0
	for j in a.size():
		v+=2 if PATHS[i][8+j][6]==a[j] else 1
	return v+(1 if i in data().sent else 0)
func face(i):
	var id=PATHS[i][2]
	return g.art[id] if id>=0 else portraits[-id-1]
func won():
	return g.s.get("war",{}).get("won",0)
func phase(i):
	if i not in routes(): return -1
	var a=choices(i).size()
	if a<2:
		return a if (PATHS[i][3+a]-1) in g.s.read else -1
	if data().mate!=-1 or i in data().friends: return -1
	if score(i)<3: return 2
	return 3 if won()>=PATHS[i][5] else -1
func badge():
	var n=0
	for i in routes():
		if phase(i)>=0: n+=1
	return "姻缘 "+str(n) if n else "姻缘"
func status(i):
	var a=choices(i).size()
	var t=PATHS[i]
	if data().mate==i: return "同心  ·  "+t[6]
	if a<2:
		if phase(i)<0: return "读完第 %d 篇开启"%t[3+a]
		return "赴约  ·  "+t[8+a][0]
	if i in data().friends or data().mate!=-1: return "江湖知己"
	if score(i)<3: return "一封迟到的信"
	return "有话相告" if phase(i)==3 else "终章第 %d 战后相见"%t[5]
func open(callback):
	back=callback
	hub()
func leave():
	if back.is_valid(): back.call()
	else: g.world()
func hub():
	g.clear("letters")
	g.pic(g.bg[0],0,0,1440,900,false)
	g.box(0,0,1440,900,"10272bf0")
	g.txt("雁 字 书    /    "+g.s.alias,65,21,895,78,38,GOLD)
	g.btn("返回",1177,31,188,58,leave)
	var j=0
	for i in routes():
		var w=312 if g.s.sex else 413
		var x=65+(w+int((1310-w*routes().size())/(routes().size()-1)))*j
		j+=1
		var hidden=choices(i).is_empty() and not g.s.sex
		g.box(x,124,w,577,"f6e8cd")
		if hidden:
			g.txt("未 署 名",x,165,w,60,31,RED,1)
			g.txt(["红绳","箭羽","团扇"][i-3],x,238,w,195,66,INK,1)
			g.txt(PATHS[i][1],x,433,w,57,24,INK,1)
		else:
			g.pic(face(i),x+13,135,w-26,289)
			g.txt(PATHS[i][0],x,433,w,57,31,INK,1)
		g.txt(status(i),x+10,490,w-20,47,22,RED,1)
		g.txt("待拆封" if hidden else "心意   %d / 4"%score(i),x,543,w,47,21,INK,1)
		if phase(i)>=0: g.btn("拆信" if hidden else "赴约",x+20,608,w-40,63,visit.bind(i),RED)
		elif data().mate==i and won()==8: g.btn("后日谈  ·  "+PATHS[i][7],x+14,608,w-28,63,ending.bind(i),JADE)
		elif choices(i).size()>0: g.btn("重读往事",x+20,608,w-40,63,replay.bind(i,0),JADE)
		else: g.txt("尚未相逢",x,608,w,63,22,INK,1)
	g.txt("两次相处后，心意达到三点可在终章定情。心意不足时可补寄一封信。",66,737,1320,56,23,GOLD)
	g.txt("同一身份只能与一人定情，其他人可结为知己。所有邀约均可稍后再赴。姻缘选择不影响战力。" if g.safe else "自动存档写入失败，请检查存储权限。",66,798,1330,60,21,PAPER)
func page(i,title,body):
	g.clear("letters")
	g.pic(g.bg[0],0,0,1440,900,false)
	g.box(31,47,545,808,"f2e3c9df")
	g.pic(face(i),42,59,524,784)
	g.box(576,47,827,808,"10282bf6")
	g.txt("雁字书    /    "+PATHS[i][1],629,83,540,60,23,GOLD)
	g.btn("信笺",1192,83,148,55,hub)
	g.txt(PATHS[i][0]+"    ·    "+title,625,166,733,86,37,PAPER)
	g.box(628,269,708,2,"c29965")
	g.txt(body,628,304,707,272,27,PAPER,0,true)
	g.txt(g.s.alias+"     /     心意  %d / 4"%score(i),628,582,725,56,22,GOLD)
func visit(i):
	var n=phase(i)
	if n<0: return hub()
	var t=PATHS[i]
	if n<2:
		var a=t[8+n]
		page(i,a[0],a[1])
		for j in 2:
			g.btn(a[2+2*j],628,653+82*j,708,68,choose.bind(i,n,j),RED if j==0 else JADE,23)
	elif n==2:
		page(i,"迟来的信","案头留着一张空白信纸。你记起那一日没有说出口的话。落笔之前，又将那两次相遇在心里过了一遍。")
		g.btn("写下心意，托人捎去",629,665,705,67,send.bind(i),RED)
		g.btn("暂且搁笔",629,747,705,62,hub,JADE)
	else:
		page(i,"灯下相问",t[10])
		g.btn("我愿意  ·  确认心意",629,667,708,66,confirm.bind(i,true),RED)
		g.btn("只愿做知己",629,746,333,64,confirm.bind(i,false),JADE)
		g.btn("容我想一想",985,746,352,64,hub)
func choose(i,n,j):
	if n not in [0,1] or phase(i)!=n or j not in [0,1]: return
	var a=choices(i).duplicate()
	a.append(j)
	data().answers[i]=a
	g.save_slot(0)
	replay(i,n)
func replay(i,n):
	if i not in routes() or n>=choices(i).size(): return
	var a=PATHS[i][8+n]
	var j=choices(i)[n]
	page(i,a[0],"你选择了「"+a[2+j*2]+"」。\n\n"+a[3+j*2])
	if n+1<choices(i).size(): g.btn("下一封",630,672,332,68,replay.bind(i,n+1),RED)
	elif phase(i)>=0: g.btn("继续赴约",630,672,332,68,visit.bind(i),RED)
	else: g.btn("返回信笺",630,672,332,68,hub,RED)
	g.btn("继续主线",983,672,350,68,leave,JADE)
func send(i):
	if phase(i)!=2: return
	data().sent.append(i)
	g.save_slot(0)
	page(i,"回音","「那天我也有话想说。下回相见，咱们慢慢讲。」\n\n落款是"+PATHS[i][0]+"。你把回信折好，收进贴身的口袋。")
	g.btn("收好回信",630,677,705,67,hub,JADE)
func confirm(i,yes):
	if phase(i)!=3: return
	page(i,"再问一次",("与"+PATHS[i][0]+"定情后，本身份的其他路线只保留知己故事。") if yes else "若选知己，本身份与此人便不再定情。其他人的邀约照常。")
	g.btn("确认定情" if yes else "确认结为知己",630,679,340,65,resolve.bind(i,yes),RED)
	g.btn("返回",994,679,340,65,visit.bind(i),JADE)
func resolve(i,yes):
	if phase(i)!=3: return
	if yes: data().mate=i
	else: data().friends.append(i)
	g.save_slot(0)
	page(i,PATHS[i][6] if yes else "知己",PATHS[i][11] if yes else "你将话说清，两人各自斟了一杯茶。今日以后，仍能并肩走这一程。")
	g.btn("收录雁字书",630,676,703,69,hub,JADE)
const NOTES=[
"我把那两把枣木刀挂在梁上了。你说教头当年若没笑我，咱俩还得绕多远，才能走到一处？",
"桥头的雁灯我补了三次。右边那只翅膀有些歪，我从没舍得改。那一笔是你画的。",
"银扣我找回来了，那件沾了泥的衣裳却一直舍不得洗。今早你把它晾在梅树下，我才想起，原来往后的日子还长。",
"实话告诉你，头一回赛马，我是回头看你才输的。明早那一回，我可要认真跑了。",
"捎信人走过三十七座渡口，最想送的仍是头一封。『盼你平安。』这回换我写给你。",
"从前大家只问我该坐哪一席。只有你递来一支笔，问我漏了谁的名字。今日名册末尾，留给我们两个。",
"你总问我那天的最后一招叫什么。其实我早忘了招式，只记得竹片响了三声，一抬头你就在笑。"]
func note(i):
	page(i,"枕边短笺","致"+g.s.alias+"：\n\n"+NOTES[i]+"\n\n—— "+PATHS[i][0])
	g.btn("再看后日谈",631,672,331,68,ending.bind(i),JADE)
	g.btn("合上信笺",986,672,346,68,leave,RED)
func ending(i):
	if i not in routes() or data().mate!=i or won()!=8: return
	page(i,PATHS[i][7],PATHS[i][12])
	if score(i)==4: g.btn("满心意  ·  枕边短笺",630,754,704,64,note.bind(i),RED)
	g.btn("重读初遇",630,671,325,68,replay.bind(i,0),JADE)
	g.btn("返回",984,671,350,68,leave,RED)
func after(callback):
	back=callback
	if data().mate>=0: ending(data().mate)
	else: hub()

func test():
	for i in 7:
		var t=PATHS[i]
		var gender=1 if i<3 or i==6 else 0
		for bits in 4:
			g.new_game("明月",gender)
			if phase(i)!=-1 or not i in routes(): return false
			g.s.read=range(t[3])
			if phase(i)!=0: return false
			open(g.world)
			visit(i)
			choose(i,0,bits%2)
			choose(i,0,1)
			if phase(i)!=-1 or choices(i).size()!=1: return false
			g.s.read=range(t[4])
			visit(i)
			choose(i,1,int(bits/2))
			if score(i)==2:
				visit(i)
				send(i)
				send(i)
			if score(i)<3 or score(i)>4 or phase(i)!=-1: return false
			g.s.read=range(36)
			g.s.stage=20
			g.assembly(g.s)
			g.s.war={"won":t[5],"secrets":[],"bond":[0,0,0,0],"line":[0,2,4,6,8],"done":[]}
			if phase(i)!=3: return false
			visit(i)
			confirm(i,true)
			resolve(i,true)
			if data().mate!=i: return false
			g.s.war.won=8
			for other in routes():
				if other!=i:
					choose(other,0,0)
					choose(other,1,1)
					resolve(other,true)
			g.save_slot(2)
			g.restore(2)
			if data().mate!=i or not g.s.team==[0]: return false
			g.s.sex=1-gender
			if i in routes() or data().mate!=-1: return false
			g.s.sex=gender
			g.front.enter()
			g.front.epilogue()
			after(g.front.epilogue)
			if g.screen!="letters": return false
			if score(i)==4: note(i)
			g.s.letters[gender].mate=-1
			confirm(i,false)
			resolve(i,false)
			if not i in data().friends or phase(i)!=-1: return false
			var old=g.s.duplicate(true)
			old.erase("letters")
			g.upgrade(old)
			if old.letters[gender].mate!=-1 or old.war.won!=8: return false
		print("PASS ",t[0]," four paths, friend, ending, slot, identity")
	var legacy=g.s.duplicate(true)
	legacy.erase("letters42")
	legacy.letters[1]={"mate":2,"answers":{2:[1,1],1:[0]},"friends":[2],"sent":[2]}
	g.upgrade(legacy)
	var f=legacy.letters[1]
	if f.mate!=-1 or 2 in f.answers or 2 in f.friends or 2 in f.sent or not 1 in f.answers: return false
	print("PASS 28 romance combinations and legacy migration")
	return true
