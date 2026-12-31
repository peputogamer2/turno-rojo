extends RefCounted
const ROUTES=["Marxismo-leninismo","Socialismo democrático"]
const CITIES=[
	["Detroit","Michigan","Flint","MI",{"org":5,"caja":-4},"Industria en retroceso. El sindicato ya conoce tu nombre."],
	["Nueva York","Nueva York","Buffalo","NY",{"ap":5,"caja":-9,"red":4},"Alquileres altos y una red de inquilinos activa."],
	["Los Ángeles","California","Oakland","CA",{"red":11,"pol":5,"ap":2},"Las redes dan visibilidad. La vivienda divide a la ciudad."],
	["Houston","Texas","Dallas","TX",{"caja":14,"der":8,"ap":-3},"Hay trabajo en la energía y fuerte oposición al partido."]
]
const JOBS=[
	["Fábrica",{"org":5},"Conoces a los delegados del turno de noche.","Leon"],
	["Enfermería",{"ap":4,"caja":3},"Las familias del hospital confían en ti.","Mara"],
	["Estudios",{"red":10,"caja":-5,"pacto":5},"Conoces a la prensa del campus. Pagas un préstamo.","Nina"],
	["Reparto",{"caja":8,"org":-2,"red":6},"Tienes ingresos flexibles y pocos compañeros fijos.","Leon"]
]
const CAUSES=[
	["Vivienda",{"ap":3,"caja":-3},"Mara organiza a los inquilinos. Una renta estable mejora su confianza."],
	["Trabajo",{"org":3,"pol":3},"Leon quiere salvar puestos de trabajo. Le importa la fuerza sindical."],
	["Derechos",{"pacto":6,"pol":-3},"Nina defiende la libertad de prensa y la rendición de cuentas."]
]
const CONTACTS=["Mara","Leon","Nina"]
const NAMES=["Álex Rivera","Avery Brooks","Eva Torres","Eli Johnson","Jae Park","Luz Vidal"]
const DEFAULT={"name":"Álex Rivera","age":21,"face":0,"city":0,"job":0,"cause":1,"route":0}
const STAGES=["Barrio","Estado","Campaña nacional","Gobierno","Transición","Comunas"]
const DEM=["Barrio","Coalición estatal","Frente electoral","Gobierno","Reformas","Ratificación"]
const REGION=[
	["Pacífico","AK CA HI OR WA"],["Montañas","AZ CO ID MT NV NM UT WY"],
	["Centro","IA KS MN MO NE ND OK SD TX"],["Grandes Lagos","IL IN MI OH WI"],
	["Sudeste","AL AR FL GA KY LA MS NC SC TN VA WV"],["Atlántico","DC DE MD NJ NY PA"],
	["Noreste","CT ME MA NH RI VT"]
]
const REASONS={
	"ap":"Respaldo popular. Tu alcance se vuelve a medir al cambiar de territorio.",
	"org":"Personas que mantienen el movimiento activo aunque pierdas atención.",
	"caja":"Fondos disponibles. Con cero siempre queda una respuesta sin costo.",
	"pol":"A partir de 49, la confrontación reduce la conversión de visitas en apoyo.",
	"der":"Influencia de la extrema derecha. A 85 se rompe el frente.",
	"red":"Atención de los medios. Cada turno se pierde cerca de un tercio.",
	"social":"Parte de la economía en manos públicas o cooperativas.",
	"prod":"Capacidad para producir y distribuir. Por debajo de 50 aparece escasez.",
	"bien":"Acceso a vivienda, bienes y servicios. Menos de 22 derrumba el plan.",
	"voz":"Poder real de los trabajadores sobre la planificación. El mínimo es 15.",
	"pacto":"Confianza de los aliados. Necesaria para sostener la vía democrática.",
	"empresa":"Resistencia empresarial. A partir de 55 cae la inversión privada.",
	"civil":"Respeto por la autoridad civil. Protege el orden constitucional.",
	"infl":"Presión sobre los precios. Depende de la oferta y las tensiones financieras.",
	"fatiga":"Cansancio del equipo. Al superar 65 perderás organización. Descansa o delega."
}
const HEADLINES=[
	["La asamblea del garaje","Una huelga municipal deja tu barrio sin buses. A la salida del taller nadie tiene cómo volver.","Coordinar coches compartidos","Negociar un bus del sindicato","Reclamar en la radio"],
	["El hospital sin camas","Una empresa quiere comprar el centro de salud del barrio. Mara reúne firmas a la salida.","Organizar una audiencia","Buscar un fondo comunitario","Pedir una auditoría pública"],
	["La beca cancelada","El campus cancela las becas de comedor. Nina encontró el acta que explica dónde fue el dinero.","Pedir una votación estudiantil","Abrir un comedor solidario","Publicar el acta"],
	["Un reloj que no perdona","Una aplicación descuenta el tiempo de espera de los repartos. Tres colegas traen sus recibos.","Comparar los recibos","Pactar una tarifa común","Contarlo en un directo"]
]
const TOOLS=[
	["Repartir tu tiempo","Divide tres bloques entre barrio, equipo y caja.","calendar"],
	["Negociar un acuerdo","Elige cláusulas hasta que los dos lados acepten.","party"],
	["Preparar una publicación","Combina un canal y un enfoque. Hay desgaste por repetición.","diary"],
	["Organizar una visita","Elige una región para abrir una sede duradera.","pin"],
	["Proponer un convenio","Elige un socio internacional y qué intercambiar.","world"],
	["Proteger las instituciones","Decide cómo responder a la presión civil y económica.","archive"],
	["Dar un respiro al equipo","Reduce el cansancio y devuelve tiempo a tus colaboradores.","heart"]
]
const TERMS=[
	["Actas públicas",{"pacto":5,"voz":4,"caja":-3},2],
	["Garantía salarial",{"ap":6,"caja":-6,"empresa":4},-2],
	["Delegados electos",{"org":6,"pacto":2,"pol":2},-2],
	["Aplicación gradual",{"empresa":-7,"org":-2,"pol":-3},3],
	["Control cooperativo",{"social":7,"voz":3,"empresa":6,"caja":-5},-3]
]
const PRESS=["TikTok","Radio local","Periódico"]
const ANGLE=["Testimonio","Datos","Polémica"]
const TREATY=["Intercambio técnico","Compras conjuntas","Fondo solidario"]
const CIVIC=[
	["Mesa con empresas",{"empresa":-13,"pacto":4,"social":-3,"caja":-4},"Los proveedores mantienen sus entregas a cambio de un calendario más lento."],
	["Supervisión civil",{"civil":12,"voz":5,"caja":-6},"Una comisión independiente revisa la cadena de responsabilidad institucional."],
	["Acuerdo de precios",{"infl":-13,"bien":4,"empresa":5,"caja":-5},"Un pacto temporal protege la canasta familiar y reduce márgenes."],
	["Sesión parlamentaria",{"pacto":8,"civil":5,"pol":-5,"org":-2},"Los aliados acuerdan garantías para debatir la próxima reforma."]
]
static func region_of(abbr):
	for i in REGION.size():
		if abbr in REGION[i][1].split(" "):return i
	return -1

static func origin(d):
	var p=d.person
	return "%s · %d años · %s\n%s. %s"%[p.name,p.age,CITIES[p.city][0],JOBS[p.job][0],JOBS[p.job][2]]
