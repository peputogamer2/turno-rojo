extends RefCounted
const Deck=preload("res://game/events.gd")
const World=preload("res://game/world.gd")
const LABELS={"org":"Organización","ap":"Apoyo","caja":"Fondos","pol":"Polarización","der":"Extrema derecha","red":"Atención","social":"Propiedad social","prod":"Producción","bien":"Bienestar","voz":"Control obrero","pacto":"Coalición","empresa":"Presión empresarial","infl":"Inflación","civil":"Autoridad civil","fatiga":"Cansancio","salud":"Salud","animo":"Ánimo","ahorro":"Ahorros","Mara":"Mara","Nina":"Nina","Leon":"Leon"}
const Life=preload("res://game/life.gd")
const PHASES=["Barrio","Michigan","Frente nacional","Gobierno","Socialismo","Comunas"]
const PROGRAMS=[
	["Red pública de energía",{"social":14,"prod":7,"caja":-17,"ca":7},"La red financia la electrificación de las fábricas."],
	["Consejos con voto vinculante",{"voz":16,"social":7,"org":4,"caja":-9},"Los planes de inversión pasan por los centros de trabajo."],
	["Servicio nacional de salud",{"bien":13,"social":7,"caja":-17,"in":8},"Las clínicas se financian por cobertura y dejan de facturar por consulta."],
	["Transporte de gestión obrera",{"prod":8,"social":10,"caja":-14,"mx":8},"Los sindicatos coordinan la entrega de alimentos."],
	["Red internacional de patentes",{"cn":12,"br":9,"za":10,"in":9,"caja":-13},"Se firman convenios de diseño e intercambio."],
	["Distribución por necesidad",{"social":11,"bien":9,"voz":8,"caja":-14},"Las comunas sustituyen la compra de bienes básicos por asignaciones de uso."],
	["Control público del crédito",{"social":13,"caja":8,"prod":-6,"pol":6},"El Estado capta los excedentes bancarios. El crédito se contrae durante el traspaso."],
	["Revocación y rotación de cargos",{"voz":13,"ap":6,"caja":-6},"Las bases pueden sustituir a sus delegados entre congresos."]
]
const ACTIONS=[
	["Cobrar cuotas",{"caja":12,"ap":-3},"La caja crece a costa de hogares con poco margen."],
	["Escuela de cuadros",{"org":6,"caja":-8,"red":-3},"El núcleo forma nuevos delegados."],
	["Periódico de barrio",{"ap":4,"der":-4,"caja":-9},"Las ediciones llegan a los barrios sin acceso digital."],
	["Clips para TikTok",{"red":20,"pol":9,"der":4},"Los clips ganan visibilidad y reacciones adversas."],
	["Mediación sindical",{"pol":-11,"der":-4,"caja":-6},"Los turnos vuelven a compartir asamblea."]
]
const MANAGEMENT=[
	["Cobrar renta extraordinaria",{"caja":14,"prod":-4,"ap":-3},"El presupuesto gana margen, pero se frena la inversión."],
	["Plan de abastecimiento",{"bien":6,"prod":4,"caja":-10},"Se recuperan entregas en las regiones con más escasez."],
	["Congreso de delegados",{"voz":8,"org":5,"caja":-7},"Una nueva delegación revisa las metas del plan."],
	["Cooperación técnica",{"mx":7,"ps":8,"eu":7,"za":7,"cl":7,"cu":8,"caja":-9},"Los socios preparan una red de apoyo mutuo."]
]
const FILE="user://turno-rojo-v1.json"
var rng=RandomNumberGenerator.new()
var s={}
var d={}
var disk=true
var path=""
var exists=false
var migrated=false
var error=""

func _init(on_disk=true,slot=1):
	disk=on_disk
	path="user://vida-%d.json"%slot
	reset(0,{},false)
	if disk: exists=restore(slot)

func reset(seed_value=0,person={},write=true):
	if seed_value: rng.seed=seed_value
	else: rng.randomize()
	var p=Life.DEFAULT.duplicate()
	p.merge(person,true)
	s={"ap":16,"org":12,"caja":42,"red":5,"pol":38,"der":29,"social":12,"prod":66,"bien":47,"voz":34,
		"pacto":42,"empresa":29,"civil":72,"infl":21,"fatiga":8,"salud":82,"ahorro":34,"animo":72,
		"Mara":42,"Leon":42,"Nina":42}
	World.start(s)
	for i in Life.REGION.size():s["zone"+str(i)]=0
	s["zone"+str(Life.region_of(Life.CITIES[p.city][3]))]=3
	modify(Life.CITIES[p.city][4])
	modify(Life.JOBS[p.job][1])
	modify(Life.CAUSES[p.cause][1])
	s[Life.CONTACTS[p.cause]]+=13
	s[Life.JOBS[p.job][3]]+=12
	d={"v":2,"person":p,"turn":0,"phase":0,"year":2026,"month":12,"card":0,"seen":[],"flags":[],"history":[],"result":false,
		"ended":"","won":false,"used":false,"laws":[],"years":0,"balance":0,"votes":0,
		"previous":s.duplicate(),"memo":"","seats":0,"last_date":"","seed":str(rng.state),"waves":[],
		"president":"Donald Trump","cycle":2025,"party":1,"opposition":1,"terms":2,"retired":[],"polls":[],"last_ballot":2026,"demhouse":0,"demsenate":56,"economy":42,"approval":36,"bulletin":"","senate":0,"alert":false,"attempts":0,
		"next_election":maxi(2032,ceili((2026+35-p.age)/4.0)*4),"personal":"","last_press":-1,"streak":0,"undo":{},"undo_life":{},
		"career":0,"ratified":0,"last_risk":0,"pending":-1}
	if write:
		exists=true
		migrated=false
		save()

func integers(o):
	if o is Dictionary:
		for k in o:o[k]=integers(o[k])
	elif o is Array:
		for i in o.size():o[i]=integers(o[i])
	elif o is float:return int(o)
	return o

func restore(slot):
	var paths=[path,path+".bak"]
	if slot==1:paths.append_array([FILE,FILE+".bak"])
	for file in paths:
		if not FileAccess.file_exists(file):continue
		var obj=JSON.parse_string(FileAccess.get_file_as_string(file))
		if not obj is Dictionary or not obj.get("d") is Dictionary or not obj.get("s") is Dictionary:continue
		integers(obj)
		var t=obj.d
		if t.get("v") not in [1,2] or not t.has_all(["card","seed","turn","phase","year","previous","history","laws","seen","flags"]):continue
		if t.card<0 or t.card>=Deck.CARDS.size() or t.phase<0 or t.phase>5:continue
		if not obj.s.has_all(["ap","org","caja","prod","bien","voz","social","pol","der","red"]):continue
		if t.v==2 and (not t.get("person") is Dictionary or not t.person.has_all(Life.DEFAULT.keys())):continue
		migrated=t.v==1
		d.merge(t,true)
		s.merge(obj.s,true)
		d.previous.merge(s)
		d.v=2
		if migrated:
			d.last_ballot=maxi(2026,int((d.year-1)/2)*2)
			if d.phase>=3:
				d.president=d.person.name if d.years<8 else FRONT[0]
				d.party=2
			d.next_election=maxi(2040,ceili(d.year/4.0)*4)
			d.attempts=clampi(int((d.next_election-2040)/4),0,2)
			d.senate=d.seats
			if d.used:d.undo={}
		rng.state=int(d.seed)
		return true
	return false

func save():
	if not disk or not exists:return
	error="No se pudo guardar. Revisa el espacio libre."
	d.seed=str(rng.state)
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f:return
	f.store_string(JSON.stringify({"d":d,"s":s}))
	f.flush()
	if f.get_error()!=OK:
		f.close()
		return
	f.close()
	var dir=DirAccess.open("user://")
	if dir.file_exists(path):
		if dir.file_exists(path+".bak"):dir.remove(path+".bak")
		if dir.rename(path,path+".bak")!=OK:return
	if dir.rename(path+".tmp",path)==OK:error=""

func dem():
	return d.person.route==1

func age():
	return d.person.age+d.year-2026

func stage():
	return (Life.DEM if dem() else Life.STAGES)[d.phase]

func job():
	if d.phase>=3:return "Presidencia" if d.years<8 else "Delegación nacional"
	if d.phase==2:return "Campaña federal"
	if d.career>=2:return ["Supervisión de planta","Jefatura de turno","Docencia","Cooperativa de reparto"][d.person.job]
	return Life.JOBS[d.person.job][0]

func intro():
	var p=d.person
	return "Tengo %d años y vivo en %s. %s %s Mi primera causa es %s."%[p.age,Life.CITIES[p.city][0],Life.JOBS[p.job][2],Life.CITIES[p.city][5],["la vivienda","el trabajo digno","la defensa de los derechos civiles"][p.cause]]

func date():
	return ["ENE","FEB","MAR","ABR","MAY","JUN","JUL","AGO","SEP","OCT","NOV","DIC"][d.month-1]+" "+str(d.year)

func scope():
	return [Life.CITIES[d.person.city][0],Life.CITIES[d.person.city][1],"Estados Unidos","Washington D. C.","Estados Unidos","Red internacional"][d.phase]

const DEM_NAMES=["Gretchen Whitmer","Gavin Newsom","Josh Shapiro","Alexandria Ocasio-Cortez","Wes Moore","María Ellis","Noah Kim","Amelia Lowe","Dante Howard","Camila Ford"]
const REP_NAMES=["JD Vance","Marco Rubio","Ron DeSantis","Nikki Haley","Glenn Youngkin","Lena Brooks","Richard Mills","Beth Martin","Clara Warren","Alan Mitchell"]
const FRONT=["Rosa Álvarez","Evan Campbell","Lina Kim"]
const PARTIES=["Demócrata","Republicano","Frente popular"]

func administration():
	return d.president

func political_climate():
	if d.phase>=3:return "Tu bloque tiene %d %% de la Cámara y %d de los 100 senadores. Cada dos años se renueva la Cámara y aproximadamente un tercio del Senado."%[d.seats,d.senate]
	if d.year<2029:return "Donald Trump y JD Vance ocupan la Casa Blanca. Los demócratas ganaron ambas cámaras en noviembre de 2026."
	if d.party==1:return "Gobierno republicano en esta partida. La oposición al partido aumenta y la organización sindical pierde terreno."
	return "Gobierno demócrata en esta partida. Hay más margen para organizarse, pero ambos movimientos compiten por votantes."

func bulletin():
	return d.bulletin

func nominee(party,y):
	if party==d.party and d.terms<2:return d.president
	var i=clampi(int((y-2028)/4),0,9)
	var names=DEM_NAMES if party==0 else REP_NAMES
	while names[i] in d.retired or names[i]==d.president:i=(i+1)%names.size()
	return names[i]

func noise():
	var shifts={}
	for state in World.MAP:shifts[state[0]]=rng.randi_range(-2,2)
	return shifts

func record_vote(year,left,right,r,winner,txt):
	d.polls.push_front({"year":year,"left":left,"right":right,"votes":r[0],"map":r[4],"winner":winner,"text":txt})
	if winner==d.president:d.terms+=1
	else:
		if d.president not in d.retired:d.retired.append(d.president)
		d.terms=1
	d.president=winner
	d.last_ballot=year

func majority(r):
	if r[0]!=269:return r[0]>=270
	var delegations=0
	for state in World.MAP:
		if state[0]!="DC" and r[4][state[0]]>state[1]*0.5:delegations+=1
	return delegations>=26

func annual_economy():
	d.economy=clampi(roundi(d.economy*0.72+14)+rng.randi_range(-9,9),20,85)
	d.approval=clampi(48+int((d.economy-50)*0.6)-int(maxi(0,s.pol-45)/6)+rng.randi_range(-3,3),20,77)

func federal_cycle(news):
	if d.phase>=3:return
	while d.last_ballot+2<d.year:
		var y=d.last_ballot+2
		annual_economy()
		var tilt=(d.approval-50)*0.25*(1 if d.party==0 else -1)
		var mid=y%4==2
		var house=clampi(roundi(218+tilt*4+rng.randi_range(-14,14)+((10 if d.party==1 else -10) if mid else 0)),140,300)
		d.demhouse=house
		d.demsenate=clampi(roundi((2*d.demsenate+house/4.35)/3.0)+rng.randi_range(-2,2),30,70)
		var congress="Cámara %d D · %d R. Senado %d D · %d R."%[house,435-house,d.demsenate,100-d.demsenate]
		if mid:
			d.last_ballot=y
			d.polls.push_front({"year":y,"text":congress})
			var impact={"pacto":3,"pol":-2} if house>=218 else {"pol":3,"der":2}
			modify(impact)
			news.append("Legislativas de %d. %s %s"%[y,congress,delta(impact)])
			continue
		var de=nominee(0,y)
		var re=nominee(1,y)
		var score=51.5+tilt+(s.org-35)*0.03-(s.der-30)*0.07+rng.randi_range(-3,3)
		var r=World.tally(score,{},noise())
		d.party=0 if majority(r) else 1
		var winner=de if d.party==0 else re
		var why="Economía %d/100 y aprobación saliente %d/100. "%[d.economy,d.approval]+congress
		record_vote(y,de,re,r,winner,why)
		var effects={"der":5,"pol":4,"org":-2} if d.party==1 else {"ap":-4,"org":4,"pol":-3}
		modify(effects)
		news.append("Elecciones de %d. %s gana la presidencia con %d electores. %s"%[y,winner,r[0] if d.party==0 else 538-r[0],delta(effects)])

func opposing_party():
	if d.party==2:return d.opposition
	return d.party if d.approval>=43 else 1-d.party

func projection(shift=0,shifts={}):
	if d.phase<3:
		var climate=clampi(roundi((50-d.approval)/6.0),-3,3)
		return World.election(s,shift+climate,shifts)
	var performance=50+(s.ap-48)*0.45+(s.bien-49)*0.18+(s.prod-50)*0.11+(s.pacto-45)*0.1-(s.infl-25)*0.09-(s.der-35)*0.1
	return World.tally(clampf(performance+shift,15,82),s,shifts)

func challenge(news):
	var rival=opposing_party()
	var other=nominee(rival,d.year)
	var result=projection(rng.randi_range(-4,4),noise())
	var win=majority(result)
	var who=d.person.name if win else other
	record_vote(d.year,d.person.name,other,result,who,"Dos bloques finales. Aprobación saliente %d/100. Las sedes regionales mantienen su influencia."%d.approval)
	d.party=2 if win else rival
	d.opposition=rival
	d.votes=result[0]
	news.append("Elecciones de %d. %s gana. %s %d · %s %d."%[d.year,who,d.person.name,d.votes,other,538-d.votes])
	if d.votes==269:news.append("Empate. El modelo resuelve la votación de la Cámara por delegaciones estatales.")
	return [result,win]

func renew(news):
	var y=d.year
	var house=clampi(roundi(48+(s.ap-48)*0.44+(s.bien-50)*0.14-(s.infl-25)*0.12)+rng.randi_range(-3,3)-int(y%4==2)*3,25,80)
	d.seats=house
	d.senate=clampi(roundi((d.senate*2+house)/3.0)+rng.randi_range(-2,2),25,78)
	var message="Tu bloque controla el %d %% de la Cámara y %d escaños del Senado."%[house,d.senate]
	news.append("Legislativas de %d. %s"%[y,message])
	if y%4!=0:
		d.last_ballot=y
		d.polls.push_front({"year":y,"text":message})
		return
	var candidate=d.person.name if d.years<8 else FRONT[clampi(int(d.years/8)-1,0,2)]
	var other=nominee(d.opposition,y)
	var r=projection(rng.randi_range(-3,3),noise())
	var win=majority(r)
	var who=candidate if win else other
	record_vote(y,candidate,other,r,who,"Bienestar %d, producción %d e inflación %d. "%[s.bien,s.prod,s.infl]+message)
	news.append("Elecciones de %d. Gana %s. %s %d · %s %d."%[y,who,candidate,r[0],other,538-r[0]])
	if not win:
		d.party=d.opposition
		finish("Derrota electoral. %s asume la presidencia. Tu frente recibió %d electores. El bienestar, los precios y el respaldo al gobierno pesaron en las urnas."%[other,r[0]])

func objective():
	match d.phase:
		0:return "Extiende el grupo a %s. Reúne 25 de apoyo y 25 de organización en ocho turnos. La primera asamblea estatal será en el turno 4."%Life.CITIES[d.person.city][1]
		1:return "Llega al frente nacional entre 2030 y 2034. Necesitas 39 de apoyo y 45 de organización"+(" y 50 de coalición." if dem() else ".")
		2:return "Consigue 270 electores en %d. La proyección puede cambiar. Tienes %d oportunidades."%[d.next_election,3-d.attempts]
		3:return "Usa Política para aprobar tres leyes. Llega a 50 de propiedad social y 45 de control obrero."
		4:return "Alcanza cinco leyes, 60 de propiedad social, 58 de bienestar y 55 de coalición." if dem() else "Entrega el poder a las comunas con 70 de propiedad social, 60 de control obrero y 55 de bienestar."
		_:return "Gana dos elecciones seguidas con 53 de apoyo, 55 de coalición, 58 de bienestar y 60 de propiedad social." if dem() else "Aprueba Distribución por necesidad. Sostén dos años con cuatro socios, 80 de propiedad social, 65 de bienestar, 60 de producción y 65 de control obrero."

func target():
	match d.phase:
		0:return "Apoyo %d/25   ·   Organización %d/25   ·   Turno %d/8"%[s.ap,s.org,d.turn+1]
		1:return "Apoyo %d/39   ·   Organización %d/45"%[s.ap,s.org]+("   ·   Coalición %d/50"%s.pacto if dem() else "")
		2:return "%d de 270 electores previstos para %d"%[projection()[0],d.next_election]
		3:return "Leyes %d/3   ·   Propiedad %d/50   ·   Control %d/45"%[d.laws.size(),s.social,s.voz]
		4:return "Leyes %d/5   ·   Bienestar %d/58   ·   Coalición %d/55"%[d.laws.size(),s.bien,s.pacto] if dem() else "Propiedad %d/70   ·   Control %d/60   ·   Bienestar %d/55"%[s.social,s.voz,s.bien]
		_:return "Elecciones ganadas %d/2   ·   Faltan %d años"%[d.ratified,4-d.years%4] if dem() else "Años estables %d/2   ·   Socios %d/4"%[d.balance,World.count(s)]

func localize(t):
	var city=Life.CITIES[d.person.city]
	return t.replace("Michigan",city[1]).replace("MICHIGAN",city[1].to_upper()).replace("Flint",city[2]).replace("Detroit",city[0])

func card():
	var c=Deck.CARDS[d.card].duplicate(true)
	if c[4]=="viral" and d.person.job==0:
		c[3]="Un vecino publicó en redes la grabación de la radio. Leon se reconoce al fondo. No quería que su jefe lo oyera. Pedir que se retire cuesta audiencia."
	if d.card==0:
		var h=Life.HEADLINES[d.person.job]
		c[1]=Life.JOBS[d.person.job][0].to_upper()
		c[2]=h[0]
		c[3]=h[1]
		for i in 3:
			c[5][i][0]=h[2+i]
			c[5][i][2]=["Veintitrés personas se quedan y eligen dos delegados. Leon te ayuda a ordenar las propuestas.","Mara reúne los primeros aportes. Alcanza para el primer mes.","El relato circula fuera de la ciudad. Una parte de tu vida privada empieza a hacerse pública."][i]
		c[5][1][1]={"caja":13,"ap":4,"org":4,"Mara":4}
		c[5][1][3]="fondo"
		c[5][2][1]={"red":22,"ap":7,"pol":5,"Nina":5}
		c[5][2][3]="viral"
	for i in [1,2,3]:c[i]=localize(c[i])
	for opt in c[5]:
		opt[0]=localize(opt[0])
		opt[2]=localize(opt[2])
		if d.phase>=3:
			var jump=opt[1].get("social",0)
			if jump>0:
				opt[1]["empresa"]=opt[1].get("empresa",0)+ceili(jump*0.85)
				if dem():opt[1]["pacto"]=opt[1].get("pacto",0)-2
		if opt[3]=="frente":opt[1]["pacto"]=9
		if opt[3]=="propia":opt[1]["pacto"]=-9
		if c[1]=="ALQUILER":opt[1]["Mara"]=6 if opt[1].get("ap",0)>0 else -10
		if c[1]=="SALUD":opt[1]["Leon"]=5 if opt[1].get("caja",0)<0 else -2
	return c

func label(key):
	if str(key).begins_with("zone"):return "Presencia regional"
	if key=="caja" and d.phase>=3: return "Presupuesto"
	return LABELS[key] if key in LABELS else World.text_name(key)

func delta(changes,limit=20):
	var parts=[]
	for k in changes:
		if changes[k]==0: continue
		parts.append("%s %+d" % [label(k),changes[k]])
		if parts.size()>=limit: break
	return "   ·   ".join(parts)

func modify(effects):
	for k in effects: s[k]=clampi(s[k]+effects[k],0,100)

func affordable(effects):
	return s.caja+effects.get("caja",0)>=0 and s.ahorro+effects.get("ahorro",0)>=0

func options():
	return card()[5]

func activities():
	var list=[
		["Descansar en casa",{"salud":11,"animo":7,"fatiga":-10},"Apagué el teléfono. Pude dormir una noche entera."],
		["Ver a mi familia",{"animo":14,"salud":4,"ahorro":-3,"fatiga":-6},"En la sobremesa hablamos de mi vida fuera del partido."],
		["Tomar otro turno",{"ahorro":14,"salud":-4,"animo":-3,"fatiga":4},"Acepté más horas. El dinero alcanza, aunque apenas veo a mi familia."],
		["Formarme en mi oficio",{"ahorro":-6,"animo":4,"org":3},"Volví a estudiar por las tardes."],
		["Acompañar a Mara",{"Mara":13,"animo":6,"ap":2},"Acompañé a Mara a una reunión de inquilinos."],
		["Visitar a Leon",{"Leon":13,"animo":5,"org":2},"Leon me contó lo que pasó en la asamblea del taller."],
		["Hablar con Nina",{"Nina":13,"pacto":3,"animo":4},"Nina me pidió que distinguiera los hechos de mis expectativas."]
	]
	if d.phase>=2:
		list[2]=["Ordenar mis cuentas",{"ahorro":9,"fatiga":3},"Dediqué la tarde a revisar los gastos de casa."]
		list[3]=["Estudiar política pública",{"ahorro":-4,"voz":3,"pacto":3},"Estudié las objeciones al programa con gente de otras corrientes."]
	elif d.career>=2:
		list[3]=["Enseñar el oficio",{"org":4,"animo":6},"Compartí lo aprendido con la siguiente generación."]
	return list

func personal(i):
	if d.result or d.ended or d.personal or i<0 or i>=activities().size():return false
	var a=activities()[i]
	if s.ahorro+a[1].get("ahorro",0)<0:return false
	modify(a[1])
	d.personal=a[2]
	if i==3 and d.phase<2 and d.career<2:
		d.career+=1
		if d.career==2:d.personal+=" Conseguí otro puesto en "+job().to_lower()+". Ahora gano más."
	save()
	return true

func private_life(news):
	var cost=[4,8,7,5][d.person.city]
	var income=[5,7,3,5][d.person.job]+d.career*3 if d.phase<2 else 8
	var stress=1+int(s.pol>=65)*2+int(s.fatiga>=65)*3+int(s.ahorro<=8)*3
	modify({"ahorro":income-cost,"salud":-stress,"animo":-stress+int(s.ap>45),"fatiga":-3 if not d.used else 3})
	if income!=cost:news.append("En casa entraron %d puntos de ingresos y gasté %d. Ahorros %+d."%[income,cost,income-cost])
	if s.ahorro==0:
		news.append("Me quedé sin ahorros. Trabajar o revisar mis cuentas aliviaría el estrés.")
		modify({"animo":-4})
	if s.salud<26 or s.animo<25 or s.fatiga>65:
		modify({"org":-4,"ap":-2})
		news.append("El agotamiento me obligó a cancelar reuniones. Perdimos 4 de organización y 2 de apoyo.")
	for i in 3:
		var k=Life.CONTACTS[i]
		var stat=["ap","org","pacto"][i]
		var dx=s[stat]-d.previous[stat]
		modify({k:clampi(int(dx/3.0),-4,3)-1})
		if s[k]>=70 and d.turn%2==0:
			modify({stat:3})
			news.append(["Mara movilizó la asociación de vecinos. Apoyo +3.","Leon cubrió mis reuniones. Organización +3.","Nina logró reunir a los aliados. Coalición +3."][i])
	if d.turn%4==0:
		news.append(["El dueño de mi departamento renovó el contrato. Mis gastos subieron.","En la cena familiar me preguntaron qué pasaría con mi trabajo si pierdo.","Un compañero de colegio me escribió después de años sin vernos.","Pasé mi cumpleaños corrigiendo el presupuesto."][int(d.turn/4-1)%4])
		if d.turn%16==4:modify({"ahorro":-4})
	if s.salud<=0 or s.animo<=0:finish("Tu salud ya no te permite dirigir el frente. Te retiras para recuperarte. En otra vida, reserva tiempo para descansar y ver a tu gente.")

func vote(n,deal):
	var friends=clampi(int((s.pacto-50)/5),-8,8)
	var hurdle=[3,1,2,1,0,4,5,1][n]
	return [d.seats+friends+deal*4-hurdle,d.senate+friends+deal*4-hurdle]

func plan(kind,args):
	var a=["",{},""]
	var why=""
	match kind:
		0:
			if args.size()!=3 or args.min()<0 or args[0]+args[1]+args[2]!=3:why="Reparte los tres bloques."
			else:a=["Agenda del grupo",{"ap":args[0]*3,"org":args[1]*3,"caja":args[2]*6-args[0]-args[1],"fatiga":3},"Repartimos el tiempo entre reuniones, formación y financiación."]
		1:
			var effects={}
			var score=0
			var names=[]
			for i in args:
				var term=Life.TERMS[i]
				names.append(term[0])
				score+=term[2]
				for k in term[1]:effects[k]=effects.get(k,0)+term[1][k]
			a=["Pacto de coalición",effects,"Firmamos el acuerdo de "+", ".join(names).to_lower()+"."]
			if args.size()<2 or args.size()>3:why="Elige dos o tres cláusulas."
			elif score<0:why="Faltan %d puntos de acuerdo."%(-score)
		2:
			var medium=args[0]
			var style=args[1]
			var wear=mini(3,d.streak) if d.last_press==medium else 0
			var reach=[22,12,8][medium]-wear*5
			a=[Life.PRESS[medium]+" · "+Life.ANGLE[style],{"red":maxi(1,reach)+int(style==2)*11,"ap":maxi(0,[3,5,4][medium]+int(style==0)*2-wear*2),"pol":[0,-6,9][style]+wear,"der":[0,-3,4][style],"pacto":int(medium==2)*4,"caja":-4},"Publicamos en "+Life.PRESS[medium]+". El público empieza a reconocer el formato." if wear else "Probamos un formato nuevo."]
		3:
			var k="zone"+str(args[0])
			a=["Sede en "+Life.REGION[args[0]][0],{k:mini(5,12-s[k]),"ap":3,"org":3,"caja":-6},"La nueva sede seguirá activa en las próximas elecciones."]
			if d.phase!=2 or s[k]>=12:why="La región ya está cubierta." if d.phase==2 else "Disponible en la campaña nacional."
		4:
			var country=World.NODES.keys()[args[0]]
			var e=[{"prod":6,"caja":-8},{"bien":6,"infl":-6,"caja":-8},{"voz":4,"pacto":4,"caja":-8}][args[1]]
			e[country]=[13,12,19][args[1]]
			a=[Life.TREATY[args[1]]+" · "+World.text_name(country),e,"El convenio llega al sector de "+World.NODES[country][3].to_lower()+"."]
			if d.phase<3:why="Disponible al gobernar."
		5:
			a=Life.CIVIC[args[0]]
			if d.phase<3:why="Disponible al gobernar."
		6:a=["Delegar tareas",{"fatiga":-29,"animo":5,"org":2},"El equipo descansó y compartió responsabilidades."]
		7:
			var n=args[0]
			var deal=args[1] if dem() else 0
			a=PROGRAMS[n].duplicate(true)
			var e=a[1]
			e["empresa"]=4+int(e.get("social",0)*0.9)+int(dem())*3-deal*4
			e["pacto"]=deal*3-4
			if deal:
				e["caja"]=e.get("caja",0)-3*deal
				if e.has("social"):e.social-=deal*2
				a[2]+=" Se acordó una aplicación gradual."
			var v=vote(n,deal)
			if d.phase<3:why="Necesitas ganar la presidencia."
			elif n in d.laws:why="Ley vigente."
			elif n==5 and d.phase<4:why="Primero completa las tres reformas iniciales."
			elif dem() and v.min()<51:why="Faltan votos. Negocia plazos o refuerza la coalición."
			elif not dem() and d.seats<50 and s.org<60:why="Necesitas 50 en la Cámara o 60 de organización."
		8:a=(MANAGEMENT if d.phase>=3 else ACTIONS)[args[0]]
	if why=="" and not affordable(a[1]):why="Faltan %d de fondos."%(-s.caja-a[1].caja)
	if d.used:why="Ya preparaste el turno."
	if d.result or d.ended:why="El turno ya terminó."
	return [a[0],a[1],a[2],why]

func prepare(kind,args):
	var a=plan(kind,args)
	if a[3]:return false
	d.undo={"personal":d.personal,"s":s.duplicate(),"laws":d.laws.duplicate(),"streak":d.streak,"last_press":d.last_press}
	modify(a[1])
	d.memo=a[0]+". "+a[2]
	d.used=true
	if kind==7:d.laws.append(args[0])
	if kind==2:
		d.streak=d.streak+1 if d.last_press==args[0] else 1
		d.last_press=args[0]
	else:d.streak=0
	save()
	return true

func undo():
	if d.undo.is_empty() or d.result or d.ended:return
	if d.personal and d.undo.get("personal","")!=d.personal:return
	s=d.undo.s
	d.laws=d.undo.laws
	d.streak=d.undo.streak
	d.last_press=d.undo.last_press
	d.undo={}
	d.used=false
	d.memo=""
	save()

func pick():
	if dem() and "democracia" not in d.flags:d.flags.append("democracia")
	if risk()>=39 and "militar" not in d.flags:d.flags.append("militar")
	if s.empresa>=55 and "paro" not in d.flags:d.flags.append("paro")
	var pool=[]
	var priority=[]
	for i in range(Deck.CARDS.size()):
		var c=Deck.CARDS[i]
		if c[0]!=mini(d.phase,3) or i==d.card: continue
		if c[4]!="" and not c[4] in d.flags: continue
		if not i in d.seen:
			if c[4]!="": priority.append(i)
			else:
				pool.append(i)
				if c[1] in [["ALQUILER","VIVIENDA","PODER LOCAL"],["SALUD","TRABAJO","AUTOMÓVIL"],["DERECHOS","DERECHOS CIVILES","MEMORIA"]][d.person.cause]:
					for j in 3:pool.append(i)
	if priority.size():
		priority.sort_custom(func(x,y):return int(Deck.CARDS[x][4]=="militar")>int(Deck.CARDS[y][4]=="militar"))
		d.card=priority[0]
		return
	if pool.is_empty():
		for i in range(Deck.CARDS.size()):
			if Deck.CARDS[i][0]==mini(d.phase,3) and i!=d.card and i>0 and Deck.CARDS[i][4]=="" and Deck.CARDS[i][2] not in ["Una bandera en Flint","Una sola candidatura","El lunes de los bancos"]: pool.append(i)
	d.card=pool[rng.randi_range(0,pool.size()-1)]

func finish(reason,won=false):
	d.won=won
	d.ended=reason

func tick(months):
	d.month+=months
	while d.month>12:
		d.year+=1
		d.month-=12

func campaign(news):
	var old=d.phase
	if d.turn==1:
		d.bulletin="Donald Trump sigue en la Casa Blanca. En enero los demócratas toman el control del Congreso después de las elecciones de noviembre. La mayoría partidaria no garantiza votos para las demandas del taller."
	elif d.turn==2:
		d.bulletin="En 2026, uno de cada cinco adultos de EE. UU. se informaba regularmente en TikTok. Tu audiencia baja al cambiar la tendencia. Solo la organización convierte parte de esas visitas en apoyo."
	elif d.turn==3:
		d.bulletin="En el debate de 2026, un 43 % tenía una opinión positiva del socialismo según Gallup. Tus vecinos distinguen entre esa idea, el comunismo y la confianza en tu partido."
	elif d.turn==4:
		d.bulletin="Mary Sheffield en Detroit y Zohran Mamdani en Nueva York ocupaban sus alcaldías al cierre de 2026. En el barrio se discute cuánto poder puede ejercer realmente una ciudad."
	var reach=s.red
	var recruits=mini(4,int(reach*s.org/1200.0))
	var backlash=mini(7,maxi(0,int((s.pol-48)/9.0)))
	var conversion=clampi(recruits-backlash-int(s.der>55)*2,-8,3)
	news.append("El trabajo diario consume 2 de apoyo y 2 de organización. El grupo recupera %d de fondos por aportes."%(2+int(s.org/25)))
	modify({"red":-int(ceil(reach*0.32)),"ap":conversion-2,"org":-2,"pol":-2,"der":backlash-int(s.org>=40),"caja":2+int(s.org/25)})
	if reach>=20 or backlash>0:
		news.append("La atención pasó de %d a %d. Las visitas y la reacción política cambiaron el apoyo en %+d antes del desgaste." % [reach,s.red,conversion])
	if old==0:
		tick(3)
		if d.turn>=4 and s.ap>=25 and s.org>=25:
			d.phase=1
			modify({"ap":-7,"red":6})
			d.card=Deck.CARDS.find_custom(func(e): return e[2]=="Una bandera en Flint")
			news.append(localize("Flint se une a Detroit. Al medir el apoyo en todo Michigan, el índice baja siete puntos."))
		elif d.turn>=8: finish("La cafetería se vació. Necesitabas 25 de organización y 25 de apoyo antes del octavo turno.")
	elif old==1:
		tick(6)
		if d.year>=2030 and s.ap>=39 and s.org>=45 and (not dem() or s.pacto>=50):
			d.phase=2
			d.year+=1
			d.month=11
			d.next_election=maxi(d.next_election,ceili(d.year/4.0)*4)
			modify({"ap":-14,"caja":8,"der":9,"pol":8})
			d.card=Deck.CARDS.find_custom(func(e): return e[2]=="Una sola candidatura")
			news.append("Se convoca un frente nacional. Fuera del estado se diluye el apoyo y crece la resistencia anticomunista.")
		elif d.year>=2034:finish("El movimiento sigue siendo regional. En 2034 tenías %d de 39 de apoyo y %d de 45 de organización."%[s.ap,s.org]+(" Tu coalición alcanzó %d de 50."%s.pacto if dem() else ""))
	else:
		modify({"ap":-1,"caja":-2})
		if d.year>=d.next_election:
			d.attempts+=1
			d.next_election+=4
			var race=challenge(news)
			var result=race[0]
			if race[1]:
				d.phase=3
				d.seats=clampi(48+int((result[2]-50)*0.65),43,67)
				d.senate=d.seats-5
				s.caja=60
				s.ap=clampi(result[2],50,72)
				s.voz+=int("revoca" in d.flags)*7
				s.org=mini(s.org,85)
				if "frente" in d.flags:
					d.seats=mini(80,d.seats+3)
					s.voz=mini(100,s.voz+5)
				if "propia" in d.flags:
					d.seats-=3
					s.org=mini(100,s.org+8)
				if "partido" in d.flags: s.caja+=5
				if dem():s.empresa+=9
				d.card=Deck.CARDS.find_custom(func(e): return e[2]=="El lunes de los bancos")
				news.append("En enero asumes la presidencia. La caja del partido deja paso al presupuesto público. Tu bloque reúne un %d %% de representación legislativa simulada."%d.seats)
			elif d.attempts>=3: finish("Tercera derrota federal. El frente elige otra dirección y tu ciclo como candidato termina.")
			else:
				modify({"org":-6,"red":9,"ap":4})
				news.append("La coalición sobrevive. La siguiente oportunidad llega en cuatro años.")
		d.year+=1
		if d.phase==3: d.month=1
	if not d.ended:
		federal_cycle(news)
		if old==d.phase:pick()

func risk():
	if d.phase<3:return 0
	return clampi(roundi((100-s.civil)*0.62+s.empresa*0.32+s.infl*0.20+s.pol*0.21+s.der*0.22-s.ap*0.19-s.pacto*0.18-6),0,95)

func crisis(news):
	var investment=maxi(0,int((s.empresa-45)/(11.0 if dem() else 15.0)))
	var flight=0
	if s.empresa>=55:
		investment=maxi(1,investment)
		flight=investment*2+int(dem())*2
		if 6 in d.laws or "banca" in d.flags:flight=ceili(flight*0.4)
		news.append("Los empresarios aplazan proyectos. Fuga de capitales −%d de presupuesto y −%d de producción. Una mesa con empresas puede frenar la salida."%[flight,investment])
	var shortage=maxi(0,ceili((50-s.prod)*0.35))
	var price=investment+shortage+int(s.caja<12)*4-2
	var friction=-int(s.empresa>=60)*5-int(s.pol>60)*4-int(s.pacto<40)*4-int(s.infl>50)*4+int(s.pacto>=55)*2
	modify({"caja":-flight,"prod":-investment,"infl":price,"civil":friction,"empresa":-3-int(s.voz>=60)*2,"pacto":-int(s.infl>42)*3+int(s.bien>=55)})
	if s.infl>40:
		var erosion=ceili((s.infl-40)/9.0)
		modify({"bien":-erosion,"ap":-erosion})
		news.append("Las alzas de precios reducen el poder de compra. Bienestar y apoyo −%d."%erosion)
	var chance=risk()
	d.last_risk=chance
	if chance>=48:
		if not d.alert:
			d.alert=true
			news.append("Alerta militar. Parte de la cúpula cuestiona la autoridad civil. Tienes un turno para reducir el riesgo por debajo de 48.")
		elif rng.randi_range(1,100)<=chance:
			var defense=s.civil+int(s.pacto*0.45)+int(s.ap*0.35)+rng.randi_range(-18,18)
			if defense<90:
				finish("Golpe de Estado. Una junta desconoce el resultado electoral. La división del Congreso y la debilidad de la autoridad civil impidieron una respuesta común.")
				news.append("La ruptura institucional pone fin al mandato.")
			else:
				news.append("Fracasa el intento de golpe de Estado. El Congreso y las instituciones civiles respaldan el resultado electoral. La crisis interrumpe la producción.")
				modify({"civil":18,"pacto":6,"prod":-8,"bien":-4})
				d.alert=false
		else:news.append("La tensión militar sigue abierta. El intento de ruptura no se concretó este año.")
	elif d.alert:
		news.append("Se retira la alerta de golpe. El mando reconoce la autoridad civil.")
		d.alert=false

func democratic(news):
	if d.phase==4 and d.laws.size()>=5 and s.social>=60 and s.bien>=58 and s.pacto>=55:
		d.phase=5
		news.append("El programa social entra en la fase de ratificación electoral.")
	if d.years%4==0:
		if s.ap<48 or s.pacto<40 or s.der>70:
			finish("La coalición se disuelve tras la elección. La vía democrática necesitaba 48 de apoyo, 40 de coalición y una extrema derecha de 70 o menos.")
			return
		if d.phase==5:
			if s.ap>=53 and s.pacto>=55 and s.bien>=58 and s.social>=60:
				d.ratified+=1
				news.append("Las urnas ratifican el programa. Llevas %d de dos victorias consecutivas."%d.ratified)
			else:
				d.ratified=0
				news.append("Retienes el poder sin el respaldo necesario para consolidar las reformas. Se reinicia la serie.")
	if d.ratified>=2:finish("Dos victorias consecutivas consolidan el socialismo democrático. Una nueva generación asume el gobierno con garantías de pluralismo y una mayoría de propiedad social.",true)
	elif d.years>=16:finish("Terminó el cuarto mandato del frente sin lograr ratificar dos veces el programa social.")

func govern(news):
	d.years+=1
	if d.years in [2,5,8,11,14]:
		if rng.randi_range(0,1)==1:
			var loss=2 if s.cn>=48 and s.mx>=48 else 9
			modify({"prod":-loss,"bien":-3})
			news.append("Retraso en los puertos. Producción −%d y bienestar −3. Cooperar con China y México amortigua el golpe."%loss)
		else:
			var loss=2 if s.voz>=60 else 9
			modify({"ap":-loss,"der":loss,"pol":loss})
			news.append("La oposición acusa al plan de favorecer a funcionarios. Apoyo −%d. Polarización y extrema derecha +%d. El control obrero limita el impacto."%[loss,loss])
	var income=roundi(s.prod*0.17)+int(s.social/25)-4
	var shortage=maxi(0,roundi((50-s.prod)*0.23))
	var bureau=2 if s.voz<40 else 0
	var transition=2 if s.social-s.voz>22 else 0
	modify({"caja":income,"prod":-2-transition-bureau+int(s.voz>=65),"bien":-2-shortage+int(s.social>=60),"ap":clampi(int((s.bien-50)/7.0),-6,4)-int(s.pol>66),"org":-1-bureau,"pol":-2,"der":int(s.bien<45)*4-1,"red":-8})
	news.append("Cierre anual. Presupuesto %+d después de servicios y recaudación. La infraestructura pierde dos puntos por desgaste. Con 65 de control obrero se recupera uno."%income)
	if bureau+transition>0: news.append("Falta control desde los talleres. La descoordinación resta %d de producción."%(bureau+transition))
	if shortage>0: news.append("La escasez resta %d de bienestar."%shortage)
	crisis(news)
	if d.ended:return
	var wave=[]
	World.advance(s,d.previous,wave)
	if wave.size():
		d.waves.push_front([date(),wave.duplicate()])
		news.append_array(wave)
	if d.years%2==0:
		renew(news)
		if d.ended:
			tick(12)
			return
	if d.phase==3 and d.laws.size()>=3 and s.social>=50 and s.voz>=45:
		d.phase=4
		news.append("Comienza la construcción socialista. La mayoría de la propiedad productiva del modelo pasa al sector social.")
	if not dem() and d.phase==4 and s.social>=70 and s.voz>=60 and s.bien>=55:
		d.phase=5
		d.flags.append("consejos")
		news.append("Los consejos asumen el plan. Tu papel cambia de la presidencia a la coordinación de las comunas.")
	if d.phase==5 and s.social>=80 and s.voz>=65 and s.bien>=65 and s.prod>=60 and World.count(s)>=4 and 5 in d.laws:
		d.balance+=1
	else: d.balance=0
	if s.prod<20 or s.bien<22: finish("Crisis de abastecimiento. El gobierno de emergencia suspende el plan y la coalición se disuelve.")
	elif s.voz<15: finish("El aparato sustituyó a los consejos. La propiedad estatal permanece, pero la clase trabajadora perdió el control del plan.")
	elif dem():democratic(news)
	elif d.years%4==0 and (s.ap<43 or s.der>74): finish("El frente se divide después de las elecciones. Los aliados suspenden el programa por falta de apoyo.")
	elif d.balance>=2: finish("Las comunas sostienen el reparto según las necesidades durante dos años. El excedente se decide en los centros de trabajo y circula por una red internacional. Alcanzaste el horizonte comunista de esta simulación.",true)
	elif d.years>=16: finish("Se cierra el cuarto ciclo. Quedan conquistas sociales, pero la producción y el reparto todavía dependen de instituciones que no lograste sustituir.")
	if d.years==4 and not d.ended: news.append("El bloque renueva su mandato después de cuatro años.")
	if d.years==8 and not d.ended: news.append("Concluye el segundo mandato. Una nueva presidencia asume y tú continúas como delegado del movimiento.")
	tick(12)
	if not d.ended: pick()

func choose(i):
	if d.ended or d.result or i<0 or i>2: return false
	var opt=options()[i]
	if not affordable(opt[1]): return false
	var title=card()[2]
	var was=d.phase
	d.bulletin=""
	d.last_date=date()
	var news=[]
	news.append(opt[2])
	if d.personal:news.append(d.personal)
	if d.memo: news.append(d.memo)
	d.undo={}
	if opt[3]: d.flags.append(opt[3])
	d.seen.append(d.card)
	modify(opt[1])
	d.turn+=1
	private_life(news)
	if d.ended:pass
	elif s.org<5 or s.ap<5: finish("La última asamblea se queda sin quórum. El movimiento ya no puede sostener su estructura.")
	elif s.der>=85 or s.pol>=98: finish("La polarización rompe la coalición. La extrema derecha capitaliza el conflicto y el frente pierde su base.")
	elif was<3: campaign(news)
	else: govern(news)
	var changes={}
	for k in LABELS:
		if d.previous[k]!=s[k]: changes[k]=s[k]-d.previous[k]
	d.history.push_front([d.last_date,title,opt[0],news,delta(changes),was,d.personal])
	d.result=true
	save()
	return true

func advance():
	if not d.result or d.ended: return
	d.result=false
	d.used=false
	d.memo=""
	d.personal=""
	d.previous=s.duplicate()
	save()
