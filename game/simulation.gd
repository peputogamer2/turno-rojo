extends RefCounted
const Deck=preload("res://game/events.gd")
const World=preload("res://game/world.gd")
const LABELS={"org":"Organización","ap":"Apoyo","caja":"Caja","pol":"Polarización","der":"Extrema derecha","red":"Atención","social":"Propiedad social","prod":"Producción","bien":"Bienestar","voz":"Control obrero"}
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

func _init(on_disk=true):
	disk=on_disk
	if disk and restore(): return
	reset()

func reset(seed_value=0):
	if seed_value: rng.seed=seed_value
	else: rng.randomize()
	s={"ap":16,"org":12,"caja":42,"red":5,"pol":38,"der":29,"social":12,"prod":66,"bien":47,"voz":34}
	World.start(s)
	d={"v":1,"turn":0,"phase":0,"year":2026,"month":12,"card":0,"seen":[],"flags":[],"history":[],"result":false,
		"ended":"","won":false,"used":false,"laws":[],"access":0,"years":0,"balance":0,"votes":0,
		"previous":s.duplicate(),"memo":"","seats":0,"last_date":"","seed":str(rng.state),"waves":[],
		"president":"Donald Trump","cycle":2025,"bulletin":""}
	save()

func restore():
	for path in [FILE,FILE+".bak"]:
		if not FileAccess.file_exists(path): continue
		var obj=JSON.parse_string(FileAccess.get_file_as_string(path))
		if not obj is Dictionary or not obj.has("s") or not obj.has("d"): continue
		if not obj.d is Dictionary or obj.d.get("v")!=1 or not obj.s is Dictionary: continue
		var base={}
		World.start(base)
		var valid=true
		for key in base.keys()+LABELS.keys():
			if not obj.s.has(key): valid=false
		for key in ["card","turn","phase","seed","history","flags","seen","previous","laws","access","year","years","won","votes","last_date","memo","month","ended","result","balance","seats","used","waves"]:
			if not obj.d.has(key): valid=false
		if not valid: continue
		if obj.d.card<0 or obj.d.card>=Deck.CARDS.size(): continue
		d=obj.d
		s=obj.s
		for table in [s,d,d.previous]:
			for k in table:
				if typeof(table[k])==TYPE_FLOAT: table[k]=int(table[k])
		for a in [d.seen,d.laws]:
			for i in range(a.size()): a[i]=int(a[i])
		rng.state=int(d.seed)
		return true
	return false

func save():
	if not disk: return
	d.seed=str(rng.state)
	var f=FileAccess.open(FILE+".tmp",FileAccess.WRITE)
	if not f: return
	f.store_string(JSON.stringify({"d":d,"s":s}))
	f.close()
	var dir=DirAccess.open("user://")
	if dir.file_exists(FILE):
		if dir.file_exists(FILE+".bak"): dir.remove(FILE+".bak")
		dir.rename(FILE,FILE+".bak")
	dir.rename(FILE+".tmp",FILE)

func date():
	return ["ENE","FEB","MAR","ABR","MAY","JUN","JUL","AGO","SEP","OCT","NOV","DIC"][d.month-1]+" "+str(d.year)

func scope():
	return ["Detroit","Michigan","Estados Unidos","Washington D. C.","Estados Unidos","Red internacional"][d.phase]

func administration():
	if d.phase>=3:
		return "Álex Rivera" if d.years<8 else "Sucesión del frente"
	return d.get("president","Donald Trump")

func political_climate():
	if d.phase>=3: return "El frente controla el %d %% del bloque legislativo simulado. Las garantías obreras y el desempeño material ponen a prueba su mandato."%d.seats
	if d.year<2029:
		return "Segundo mandato de Trump con JD Vance en la vicepresidencia. La victoria demócrata en ambas cámaras en noviembre de 2026 cambia la relación de fuerzas a partir de enero."
	if administration()=="Bloque conservador": return "Escenario ficticio. El bloque conservador aprovecha la polarización y sube la presión sobre los sindicatos."
	return "Escenario ficticio. Una administración demócrata abre espacio sindical, pero compite con el frente por su base social."

func bulletin():
	return d.get("bulletin","")

func federal_cycle(news):
	if d.phase>=3 or d.year<2029: return
	var cycle=2029+int((d.year-2029)/4.0)*4
	if cycle<=d.get("cycle",2025):return
	d.cycle=cycle
	var right=s.der+int(s.pol*0.4)+rng.randi_range(-12,12)>=43
	d.president="Bloque conservador" if right else "Bloque demócrata"
	var effects={"der":5,"pol":4,"org":-2} if right else {"ap":-4,"org":4,"pol":-3}
	modify(effects)
	news.append("Washington, %d. %s %s"%[cycle,political_climate(),delta(effects)])

func objective():
	match d.phase:
		0: return "Llegar a Michigan con 25 de apoyo y 25 de organización. Plazo de ocho turnos."
		1: return "Formar el frente nacional con 39 de apoyo y 45 de organización antes de 2034."
		2: return "Ganar 270 electores en 2040, 2044 o 2048. La proyección varía con el voto indeciso."
		3: return "Aprobar tres reformas y alcanzar 50 de propiedad social y 45 de control obrero."
		4: return "Entregar el poder a las comunas con 70 de propiedad social, 60 de control obrero y 55 de bienestar."
		_: return "Sostener dos años el reparto por necesidad con cuatro socios, 80 de propiedad social, 65 de bienestar, 60 de producción y 65 de control obrero."

func card():
	return Deck.CARDS[d.card]

func label(key):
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
	return s.caja+effects.get("caja",0)>=0

func options():
	return card()[5]

func action_list():
	return ACTIONS if d.phase<3 else MANAGEMENT+PROGRAMS

func lock(i):
	if d.used: return "Ya tomaste una medida este turno."
	if d.ended or d.result: return "Disponible al iniciar el siguiente turno."
	if d.phase>=3 and i>=MANAGEMENT.size():
		var n=i-MANAGEMENT.size()
		if n in d.laws: return "En vigor"
		if n==5 and d.phase<4: return "Requiere la fase de socialismo."
		if d.seats<50 and s.org<60: return "Sin mayoría. Necesitas 60 de organización."
	if not affordable(action_list()[i][1]): return "Faltan fondos."
	return ""

func action(i):
	if i<0 or i>=action_list().size() or lock(i)!="": return false
	var opt=action_list()[i]
	modify(opt[1])
	d.memo=opt[0]+". "+opt[2]
	d.used=true
	if d.phase>=3 and i>=MANAGEMENT.size(): d.laws.append(i-MANAGEMENT.size())
	save()
	return true

func pick():
	var pool=[]
	var priority=[]
	for i in range(Deck.CARDS.size()):
		var c=Deck.CARDS[i]
		if c[0]!=mini(d.phase,3) or i==d.card: continue
		if c[4]!="" and not c[4] in d.flags: continue
		if not i in d.seen:
			if c[4]!="": priority.append(i)
			else: pool.append(i)
	if priority.size(): pool=priority
	if pool.is_empty():
		for i in range(Deck.CARDS.size()):
			if Deck.CARDS[i][0]==mini(d.phase,3) and i!=d.card and Deck.CARDS[i][4]=="": pool.append(i)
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
	modify({"red":-int(ceil(reach*0.32)),"ap":conversion-2,"org":-2,"pol":-2,"der":backlash-int(s.org>=40),"caja":2+int(s.org/25)})
	if reach>=20 or backlash>0:
		news.append("La atención pasó de %d a %d. Las visitas y la reacción política cambiaron el apoyo en %+d antes del desgaste." % [reach,s.red,conversion])
	if old==0:
		tick(3)
		if d.turn>=4 and s.ap>=25 and s.org>=25:
			d.phase=1
			modify({"ap":-7,"red":6})
			d.card=Deck.CARDS.find_custom(func(e): return e[2]=="Una bandera en Flint")
			news.append("Flint se une a Detroit. Al medir el apoyo en todo Michigan, el índice baja siete puntos.")
		elif d.turn>=8: finish("La cafetería se vació. Necesitabas 25 de organización y 25 de apoyo antes del octavo turno.")
	elif old==1:
		tick(6)
		if d.year>=2030 and s.ap>=39 and s.org>=45:
			d.phase=2
			d.year+=1
			d.month=11
			modify({"ap":-14,"caja":8,"der":9,"pol":8})
			d.card=Deck.CARDS.find_custom(func(e): return e[2]=="Una sola candidatura")
			news.append("Se convoca un frente nacional. Fuera de Michigan se diluye el apoyo y crece la resistencia anticomunista.")
		elif d.year>=2034: finish("El movimiento sigue siendo regional. Faltaron secciones para convertirlo en una alternativa federal.")
	else:
		modify({"ap":-1,"caja":-2})
		if d.year>=2040 and d.year%4==0:
			var result=World.election(s,rng.randi_range(-4,4))
			d.votes=result[0]
			news.append("Elecciones de %d. Lograste %d de 538 electores. Mayoría necesaria, 270. Estados y distrito ganados: %s." % [d.year,d.votes,", ".join(result[1]) if result[1].size() else "ninguno"])
			if d.votes>=270:
				d.phase=3
				d.seats=clampi(48+int((result[2]-50)*0.65),43,67)
				s.caja=56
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
				d.card=Deck.CARDS.find_custom(func(e): return e[2]=="El lunes de los bancos")
				news.append("En enero asumes la presidencia. La caja del partido deja paso al presupuesto público. Tu bloque reúne un %d %% de representación legislativa simulada."%d.seats)
			elif d.year>=2048: finish("Tercera derrota federal. El frente elige otra dirección y tu ciclo como candidato termina.")
			else:
				modify({"org":-6,"red":9,"ap":4})
				news.append("La coalición sobrevive. La siguiente oportunidad llega en cuatro años.")
		d.year+=1
		if d.phase==3: d.month=1
	if not d.ended:
		federal_cycle(news)
		if old==d.phase:pick()

func govern(news):
	d.years+=1
	if d.years in [2,5,8,11,14]:
		var price=rng.randi_range(0,2)
		if price==0:
			var loss=3 if 6 in d.laws or "banca" in d.flags else 11
			modify({"caja":-loss,"prod":-3})
			news.append("Salida de capitales. El Tesoro pierde %d puntos y la producción cae tres. El control público del crédito reduce la pérdida."%loss)
		elif price==1:
			var loss=2 if s.cn>=48 and s.mx>=48 else 9
			modify({"prod":-loss,"bien":-3})
			news.append("Retraso en los puertos. Producción −%d y bienestar −3. Cooperar con China y México amortigua el golpe."%loss)
		else:
			var loss=2 if s.voz>=60 else 9
			modify({"ap":-loss,"der":loss,"pol":loss})
			news.append("La oposición acusa al plan de favorecer a funcionarios. Apoyo −%d. Polarización y extrema derecha +%d. El control obrero limita el impacto."%[loss,loss])
	var income=roundi(s.prod*0.16)+int(s.social/25)-5
	var shortage=maxi(0,roundi((50-s.prod)*0.23))
	var bureau=3 if s.voz<40 else 0
	var transition=2 if s.social-s.voz>22 else 0
	modify({"caja":income,"prod":-3-transition-bureau,"bien":-3-shortage+int(s.social>=60),"ap":clampi(int((s.bien-50)/7.0),-6,4)-int(s.pol>66),"org":-1-bureau,"pol":-2,"der":int(s.bien<45)*4-1,"red":-8})
	news.append("Cierre anual. Presupuesto %+d después de servicios y recaudación. La infraestructura pierde tres puntos de producción por desgaste."%income)
	if bureau+transition>0: news.append("Falta control desde los talleres. La descoordinación resta %d de producción."%(bureau+transition))
	if shortage>0: news.append("La escasez resta %d de bienestar."%shortage)
	var wave=[]
	World.advance(s,d.previous,wave)
	if wave.size():
		d.waves.push_front([date(),wave.duplicate()])
		news.append_array(wave)
	if d.years%2==0:
		d.seats=clampi(48+int((s.ap-48)*0.45)+rng.randi_range(-3,3),25,80)
		news.append("Renovación legislativa. El bloque obrero queda en %d %%."%d.seats)
	if d.phase==3 and d.laws.size()>=3 and s.social>=50 and s.voz>=45:
		d.phase=4
		news.append("Comienza la construcción socialista. La mayoría de la propiedad productiva del modelo pasa al sector social.")
	if d.phase==4 and s.social>=70 and s.voz>=60 and s.bien>=55:
		d.phase=5
		d.flags.append("consejos")
		news.append("Los consejos asumen el plan. Tu papel cambia de la presidencia a la coordinación de las comunas.")
	if d.phase==5 and s.social>=80 and s.voz>=65 and s.bien>=65 and s.prod>=60 and World.count(s)>=4 and 5 in d.laws:
		d.balance+=1
	else: d.balance=0
	if s.prod<20 or s.bien<22: finish("Crisis de abastecimiento. El gobierno de emergencia suspende el plan y la coalición se disuelve.")
	elif s.voz<15: finish("El aparato sustituyó a los consejos. La propiedad estatal permanece, pero la clase trabajadora perdió el control del plan.")
	elif d.years%4==0 and (s.ap<43 or s.der>74): finish("La oposición gana las elecciones y congela las reformas. El mandato popular se perdió antes de consolidar la transición.")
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
	if d.memo: news.append(d.memo)
	news.append(opt[2])
	if opt[3]: d.flags.append(opt[3])
	d.seen.append(d.card)
	modify(opt[1])
	d.turn+=1
	if s.org<5 or s.ap<5: finish("La última asamblea se queda sin quórum. El movimiento ya no puede sostener su estructura.")
	elif s.der>=85 or s.pol>=98: finish("La polarización rompe la coalición. La extrema derecha capitaliza el conflicto y el frente pierde su base.")
	elif was<3: campaign(news)
	else: govern(news)
	var changes={}
	for k in LABELS:
		if d.previous[k]!=s[k]: changes[k]=s[k]-d.previous[k]
	d.history.push_front([d.last_date,title,opt[0],news,delta(changes),was])
	d.result=true
	save()
	return true

func advance():
	if not d.result or d.ended: return
	d.result=false
	d.used=false
	d.memo=""
	d.previous=s.duplicate()
	save()
