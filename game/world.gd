extends RefCounted
# [nombre, cooperación, fuerza de los consejos, sector, vínculos, evento de adhesión]
const NODES = {
	"mx":["México",48,36,"Autopartes",["ca","br","cu"],"Los sindicatos del norte pactan un fondo común para fábricas recuperadas."],
	"ca":["Canadá",55,32,"Acero y energía",["mx","eu"],"Los talleres de Ontario coordinan su plan con los de Michigan."],
	"br":["Brasil",42,37,"Alimentos",["mx","za","in","cl","cu"],"Las cooperativas rurales crean un circuito de intercambio sin intermediarios."],
	"eu":["Unión Europea",46,27,"Maquinaria",["ca","za","il","ua"],"Los consejos ferroviarios europeos acuerdan licencias comunes."],
	"za":["Sudáfrica",39,31,"Minerales",["br","in","eu","au"],"Las cooperativas mineras negocian tecnología a cambio de suministros."],
	"in":["India",41,26,"Medicamentos",["za","cn","br","ir"],"Una red de laboratorios comparte licencias con clínicas de tres continentes."],
	"cn":["China",36,43,"Equipos y chips",["in","br","jp","ru"],"Un consorcio industrial comparte los diseños de una nueva línea de producción."],
	"ps":["Palestina",34,29,"Reconstrucción",["il","za","ir"],"Los comités locales coordinan hospitales y cooperativas de construcción."],
	"il":["Israel",43,19,"Tecnología médica",["ps","eu"],"Una red de trabajadores sanitarios amplía los intercambios regionales."],
	"cl":["Chile",46,32,"Cobre y litio",["br","cn","au"],"Los consejos mineros del norte ligan el precio del cobre a un fondo para la industria local."],
	"cu":["Cuba",22,45,"Salud y alimentos",["mx","br"],"Una red de policlínicos coordina intercambios con hospitales del Caribe."],
	"jp":["Japón",50,24,"Robótica",["cn","au"],"Los trabajadores de la robótica negocian una reducción coordinada de la jornada."],
	"au":["Australia",49,25,"Minerales y transporte",["cl","jp","za"],"Los puertos del Pacífico ajustan las rutas al nuevo convenio minero."],
	"ru":["Rusia",24,21,"Gas y fertilizantes",["cn","in"],"Los sindicatos del sector energético se incorporan al acuerdo de suministros."],
	"ua":["Ucrania",42,28,"Grano y ferrocarril",["eu","za"],"Una federación de cooperativas abre un corredor de distribución agrícola."],
	"ir":["Irán",20,24,"Energía y medicamentos",["in","ps"],"Las redes de salud y los consejos petroleros acuerdan un canje de insumos."]
}
const SUPPLY = ["cn","ca","mx","eu","cl","jp","au","ru"]
const CARE = ["br","in","ps","il","ua","cu","ir"]
static func start(s):
	for i in NODES:
		s[i]=NODES[i][1]
		s["base_"+i]=NODES[i][2]
		s["wave_"+i]=0

static func count(s):
	var n=0
	for i in NODES:
		if s["base_"+i]>=60: n+=1
	return n

static func text_name(i):
	return NODES[i][0]

# Doble búfer. Una onda tarda un año en cruzar cada enlace, sin depender del orden del diccionario.
static func advance(s,prior,news):
	var pending={}
	var trade=0
	var welfare=0
	for i in NODES: pending[i]=0
	for i in NODES:
		var k="base_"+i
		var direct=s[i]-prior[i]
		var old=s[k]
		var echo=s["wave_"+i]
		var demo=2 if s.social>=40 and s.bien>=55 and s.voz>=40 else 0
		if s.bien<30 or s.prod<30: demo=-3
		var move=roundi(direct*0.38)+echo+demo+int(s[i]>=52)-int(s[i]<25)
		s[k]=clampi(old+move,0,100)
		if echo!=0:
			news.append("En %s, los acuerdos de sus socios cambian la fuerza de los consejos en %+d." % [text_name(i),echo])
		if old<60 and s[k]>=60:
			news.append(text_name(i)+" se suma a la red. "+NODES[i][5])
			for to in NODES[i][4]: pending[to]+=4
		elif old>=60 and s[k]<60:
			news.append(text_name(i)+" se retira de la red de intercambio.")
			for to in NODES[i][4]: pending[to]-=4
		elif abs(direct)>=12:
			for to in NODES[i][4]: pending[to]+=int(sign(direct))*2
		if direct!=0:
			news.append("%s · %s. Cooperación %+d, consejos %+d." % [text_name(i),NODES[i][3],direct,s[k]-old])
		var balance=int(s[i]>=60)-int(s[i]<25 and (prior[i]>=25 or direct<0))
		if i in SUPPLY: trade+=balance
		if i in CARE: welfare+=balance
		if i=="za": trade+=balance
	for i in NODES:
		s["wave_"+i]=clampi(pending[i],-7,7)
	if trade!=0 or welfare!=0:
		news.append("El intercambio internacional repercute en EE. UU. Producción %+d y bienestar %+d." % [trade,welfare])
	s.prod=clampi(s.prod+trade,0,100)
	s.bien=clampi(s.bien+welfare,0,100)

# El reparto 2024–28 se mantiene constante en la ucronía. Inclinaciones creadas para el juego.
const MAP = [
	["AL",9,-16],["AK",3,-10],["AZ",11,-3],["AR",6,-17],["CA",54,8],["CO",10,4],["CT",7,6],
	["DE",3,5],["DC",3,20],["FL",30,-10],["GA",16,-3],["HI",4,9],["ID",4,-17],["IL",19,7],
	["IN",11,-10],["IA",6,-7],["KS",6,-11],["KY",8,-14],["LA",8,-12],["ME",4,3],["MD",10,10],
	["MA",11,12],["MI",15,4],["MN",10,5],["MS",6,-14],["MO",10,-10],["MT",4,-11],["NE",5,-12],
	["NV",6,-1],["NH",4,2],["NJ",14,5],["NM",5,4],["NY",28,9],["NC",16,-3],["ND",3,-20],
	["OH",17,-5],["OK",7,-20],["OR",8,7],["PA",19,0],["RI",4,8],["SC",9,-9],["SD",3,-17],
	["TN",11,-14],["TX",40,-8],["UT",6,-17],["VT",3,15],["VA",13,2],["WA",12,8],["WV",4,-17],
	["WI",10,0],["WY",3,-22]
]
# Reparto 2024–28 constante. Los sesgos por territorio y por distrito son parámetros lúdicos.
static func tally(score,s,noise={}):
	var votes=0
	var won=[]
	var close=[]
	var result={}
	for region in MAP:
		var ab=region[0]
		var bonus=s.get("zone"+str(preload("res://game/life.gd").region_of(ab)),0)
		var local=score+region[2]+bonus+noise.get(ab,0)
		var count=region[1] if local>=50 else 0
		if ab in ["ME","NE"]:
			count=2 if local>=50 else 0
			for offset in ([6,-6] if ab=="ME" else [-1,9,-8]):
				if local+offset>=50:count+=1
		if absf(local-50)<=3:close.append(ab)
		votes+=count
		result[ab]=count
		if count>0:won.append(ab)
	return [votes,won,roundi(score),close,result]

static func election(s,shock=0,noise={}):
	var score=clampf(14.0+0.50*s.ap+0.19*s.org+0.05*s.red-0.12*s.der-0.085*s.pol+shock,10,85)
	return tally(score,s,noise)
