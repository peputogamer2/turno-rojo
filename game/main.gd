extends "res://game/press.gd"
const Sim=preload("res://game/simulation.gd")
const World=preload("res://game/world.gd")
const People=preload("res://game/roster.gd")
const PAPERS=preload("res://game/archive.gd")
var game
var page=0
var scroll
var content
var stack
var filter="Gobierno"
var search=""
var index_box
var offset=0
var ready_view=false
var roster_mode=false
var show_all=false
var last=0

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if game==null:game=Sim.new()
	get_tree().auto_accept_quit=false
	get_viewport().size_changed.connect(rescale)
	draw_page()
	ready_view=true

func _notification(what):
	if not ready_view:return
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if page!=0:go(0)
		else:go(5)
	elif what==NOTIFICATION_WM_CLOSE_REQUEST:
		game.save()
		get_tree().quit()
	elif what==NOTIFICATION_APPLICATION_PAUSED:
		game.save()

func _unhandled_key_input(ev):
	if ev.is_action_pressed("ui_cancel"):go(0 if page else 5)

func rescale():
	if ready_view and DisplayServer.virtual_keyboard_get_height()==0:draw_page.call_deferred()

func go(i):
	page=i
	draw_page()

func draw_page():
	if not is_inside_tree():return
	for n in get_children():
		remove_child(n)
		n.queue_free()
	buttons.clear()
	var bg=add(self,ColorRect.new())
	bg.color=DEEP
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shell=pad(self)
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var inset=0
	var bottom=0
	var view=get_viewport_rect().size
	var side=maxi(0,roundi((view.x-850)*0.5))
	spacious=view.y>1410
	if OS.get_name()=="Android":
		var rect=DisplayServer.get_display_safe_area()
		var screen=DisplayServer.screen_get_size()
		var scale_y=view.y/maxf(screen.y,1)
		inset=roundi(rect.position.y*scale_y)
		bottom=roundi(maxi(0,screen.y-rect.end.y)*scale_y)
	shell.add_theme_constant_override("margin_top",inset)
	shell.add_theme_constant_override("margin_bottom",bottom)
	shell.add_theme_constant_override("margin_left",side)
	shell.add_theme_constant_override("margin_right",side)
	stack=col(shell)
	masthead()
	var surface=panel(stack,PAPER)
	surface.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll=ScrollContainer.new()
	surface.add_child(scroll)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.scroll_deadzone=12
	scroll.follow_focus=true
	content=col(scroll)
	content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	match page:
		0:
			if game.d.result:result_page()
			else:turn_page()
		1:party_page()
		2:world_page()
		3:diary_page()
		4:archive_page()
		5:settings_page()
		6:restart_page()
	nav()
	if is_instance_valid(scroll):scroll.scroll_vertical=0

func masthead():
	var r=row(pad(panel(stack,DEEP),24,9),11)
	r.custom_minimum_size.y=70
	icon(r,"spark",45,TOMATO)
	var word=row(r,6)
	txt(word,"TURNO",34,WHITE,1.3,false)
	txt(word,"ROJO",34,TOMATO,1.3,false)
	var date_box=row(r,9,false)
	icon(date_box,"calendar",28,GOLD)
	txt(date_box,game.d.last_date if game.d.result else game.date(),23,PAPER,0.72,false)
	var b=button(r,go.bind(0 if page==5 else 5),DEEP,Color.TRANSPARENT,6,0,false)
	b.custom_minimum_size=Vector2(72,68)
	b.accessibility_name="Menú"
	icon(box(b,16,14),"menu",35,WHITE)
	rule(stack,TOMATO,5)

func nav():
	var bar=row(panel(stack,DEEP))
	var names=["Turno","Partido" if game.d.phase<3 else "Plan","Mundo","Diario","Archivo"]
	for i in 5:
		var active=i==page
		var b=button(bar,go.bind(i),INK if active else DEEP,Color.TRANSPARENT,0)
		b.custom_minimum_size.y=112
		b.accessibility_name=names[i]
		var v=col(box(b),4)
		rule(v,TOMATO if active else DEEP,5)
		space(v,2)
		icon(v,["turn","party" if game.d.phase<3 else "power","world","diary","archive"][i],37,GOLD if active else QUIET)
		txt(v,names[i],21,GOLD if active else QUIET,0.75,true,1)

func dashboard():
	var r=row(pad(panel(content,LIGHT),28,17),28)
	var ids=["ap","org","caja"] if game.d.phase<3 else ["ap","social","caja"]
	for i in 3:
		var id=ids[i]
		var c=[RED,BLUE,TEAL][i]
		var v=col(r,7)
		var top=row(v,9)
		icon(top,["heart","party" if game.d.phase<3 else "power","coin"][i],27,c)
		txt(top,["Apoyo","Organización" if game.d.phase<3 else "Social","Caja" if game.d.phase<3 else "Fondos"][i],21,INK,0.65,false)
		var bottom=row(v,12)
		var m=meter(bottom,game.s[id],c,12)
		m.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		txt(bottom,game.s[id],29,c,1.1,false)
	rule(content,FADE)

func action_card(parent,idx,opt,cb,locked="",sigil="",long_text=false):
	var b=button(parent,cb,LIGHT,Color("#c9bda6"),12,3)
	b.custom_minimum_size.y=118 if spacious else 105
	b.accessibility_name=opt[0]
	b.disabled=locked!=""
	var r=row(box(b,19,14),17)
	var badge=panel(r,RED if not locked else MUTED,8)
	badge.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	badge.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	badge.custom_minimum_size=Vector2(53,53)
	txt(badge,sigil if sigil else ["A","B","C"][idx],28,WHITE,1.05,false,1)
	var v=col(r,4)
	txt(v,opt[0],27,INK,0.78)
	var msg=game.delta(opt[1])
	if not long_text and msg.length()>42:
		var compact=msg.replace("Organización","Org.").replace("Propiedad social","Social").replace("Polarización","Polariz.").replace("Presupuesto","Fondos").replace("Extrema derecha","Ext. derecha").replace("   ·   ","  ·  ")
		msg=compact if compact.length()<=47 else game.delta(opt[1],2)+"   …"
	txt(v,locked if locked else msg,21,RED if locked else MUTED,0.25)
	icon(r,"chev",29,RED if not locked else MUTED)
	return b

func turn_page():
	var d=game.d
	var c=game.card()
	var hero_size=291 if spacious else (190 if d.phase>=3 else 242)
	banner(content,d.phase>=2,game.scope(),Sim.PHASES[d.phase],hero_size)
	dashboard()
	var outer=pad(content,30,22,18)
	outer.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var v=col(outer,12 if spacious else 9)
	var r=row(v,10)
	eyebrow(r,"TURNO %02d   /   %s"%[d.turn+1,c[1]])
	txt(r,"ÁLEX  ·  %d AÑOS"%(d.year-2005),20,MUTED,0.62,false)
	title(v,c[2])
	body(v,c[3])
	space(v,4,true)
	if d.phase>=3 and not d.used:
		var btn=button(v,go.bind(1),INK)
		btn.custom_minimum_size.y=74
		txt(box(btn,16,13),"Abrir el plan anual   →   1 medida disponible",23,GOLD,0.7,true,1)
	if d.used:
		txt(v,"✓  "+d.memo,22,TEAL,0.65)
	var list=col(v,16 if spacious else 12)
	for i in 3:
		var opt=c[5][i]
		action_card(list,i,opt,decide.bind(i),"" if game.affordable(opt[1]) else "Faltan fondos", "",show_all)
	space(v,1,true)
	if d.phase<3 and not d.used:
		var b=button(v,go.bind(1),PAPER)
		b.custom_minimum_size.y=63
		txt(box(b,2,9),"Partido   →   1 medida opcional disponible",22,BLUE,0.65,true,1)

func decide(i):
	if game.choose(i):go(0)

func next_turn():
	game.advance()
	go(0)

func result_page():
	var d=game.d
	var h=d.history[0]
	var outcome=d.ended!=""
	var label="Victoria" if d.won else "Fin de partida"
	banner(content,d.phase>=2,game.scope(),label if outcome else "Consecuencias",225 if not outcome else 275)
	var v=col(pad(content,30,26,44),17)
	eyebrow(v,"TURNO %02d    /    %s"%[d.turn,h[0]])
	if outcome:
		title(v,"El horizonte comunista" if d.won else "El frente se rompe")
		body(v,d.ended)
		cta(v,"Nueva partida",reset)
	else:
		title(v,h[2])
		if d.phase!=h[5]:tag(v,"NUEVA ETAPA   /   "+Sim.PHASES[d.phase].to_upper(),INK,GOLD)
	for j in range(h[3].size()):
		var item=h[3][j]
		if j==0: body(v,item)
		else: txt(v,item,25,INK)
	if h[4]:note(v,"Balance del turno",h[4],TEAL)
	var headline=game.bulletin()
	if headline:note(v,"Prensa   /   "+h[0],headline,BLUE)
	if not outcome:
		cta(pad(panel(stack,PAPER),28,10,17),"Continuar   ·   "+game.date(),next_turn)
		hint(v,game.objective())
	else:
		hint(v,"El diario queda disponible hasta iniciar otra partida.")

func reset():
	game.reset()
	go(0)

func section(heading,sub):
	var v=col(pad(content,30,27,44),18)
	eyebrow(v,sub)
	title(v,heading)
	return v

func stat(v,k):
	var q=col(v,6)
	var r=row(q)
	var c=RED if k in ["der","pol"] else TEAL
	txt(r,game.label(k),25,INK,0.65)
	txt(r,game.s[k],25,c,0.9,false)
	meter(q,game.s[k],c,11)

func party_page():
	var d=game.d
	var gov=d.phase>=3
	var v=section("Plan anual" if gov else "Partido Comunista",game.scope().to_upper()+"   /   "+Sim.PHASES[d.phase].to_upper())
	note(v,"Objetivo actual",game.objective())
	if not gov:
		hint(v,"Atención %d   ·   Polarización %d   ·   Extrema derecha %d"%[game.s.red,game.s.pol,game.s.der])
	if gov:
		hint(v,"Años cumplidos %d/16   ·   Bloque legislativo %d %%   ·   %d/8 reformas"%[d.years,d.seats,d.laws.size()])
		hint(v,"Producción %d   ·   Bienestar %d   ·   Control obrero %d"%[game.s.prod,game.s.bien,game.s.voz])
		if d.phase>=4:hint(v,"Reparto por necesidad %s   ·   Socios %d/4   ·   Años sostenidos %d/2"%["aprobado" if 5 in d.laws else "pendiente",World.count(game.s),d.balance])
	elif d.phase==2:
		note(v,"Proyección de voto","%d de 538 electores. La primera candidatura de Álex es en 2040, a los 35 años. El voto indeciso puede mover el índice hasta cuatro puntos."%World.election(game.s)[0],BLUE)
	if not d.ended and not d.result:
		if d.used:
			note(v,"Medida adoptada",d.memo,TEAL)
			cta(v,"Volver al dilema",go.bind(0))
		else:
			eyebrow(v,"ELIGE UNA MEDIDA OPCIONAL")
			hint(v,"Se aplica de inmediato. Después resuelve el dilema del turno.")
			if gov:
				eyebrow(v,"REFORMAS ESTRUCTURALES",BLUE)
				for j in range(Sim.MANAGEMENT.size(),game.action_list().size()):
					action_card(v,0,game.action_list()[j],adopt.bind(j),game.lock(j),str(j-3),true)
				eyebrow(v,"GESTIÓN DEL AÑO",BLUE)
			for i in range(Sim.MANAGEMENT.size() if gov else Sim.ACTIONS.size()):
				action_card(v,0,game.action_list()[i],adopt.bind(i),game.lock(i),"+",true)
	rule(v)
	eyebrow(v,"INDICADORES   /   0 A 100")
	for k in Sim.LABELS:
		if gov or not k in ["prod","voz","bien","social"]:stat(v,k)
	hint(v,"La atención pierde un 32 % por turno. El trabajo local ayuda a convertirla en apoyo. La polarización alta fortalece la extrema derecha. Los índices son ficticios.")
	if gov:
		for i in d.laws:txt(v,"✓  "+Sim.PROGRAMS[i][0],24,TEAL,0.6)
	cta(v,"Volver al turno",go.bind(0),INK)

func adopt(i):
	if game.action(i):go(0)

func world_page():
	var d=game.d
	var v=section("Efecto dominó","INTERNACIONAL   /   "+game.date())
	note(v,"Casa Blanca   ·   "+game.administration(),game.political_climate(),BLUE)
	var n=World.count(game.s)
	note(v,"Red de intercambio   ·   %d de %d"%[n,World.NODES.size()],"Al llegar a 60 de fuerza local, los consejos se integran a la red. Cada nuevo socio transmite cuatro puntos a sus vecinos el año siguiente. La cooperación comercial modifica la producción y el bienestar en EE. UU.",TEAL)
	if d.phase<3:
		hint(v,"Hasta ganar la presidencia solo puedes cultivar vínculos. La red comenzará a transmitir cambios cuando gobiernes.")
	if d.waves.size():
		note(v,"Último informe   /   "+d.waves[0][0],"\n\n".join(d.waves[0][1]),BLUE)
	for id in World.NODES:
		var info=World.NODES[id]
		var current=game.s["base_"+id]
		var card=col(pad(panel(v,LIGHT,10,FADE,2),20,18),8)
		var r=row(card,8)
		txt(r,info[0],29,INK,0.9)
		if current>=60:tag(r,"SOCIO",TEAL,WHITE)
		txt(card,info[3]+"   ·   Cooperación "+str(game.s[id]),23,MUTED,0.4)
		meter(card,current,TEAL if current>=60 else RED,13)
		txt(card,"Consejos %d / 100    ·    Próxima onda %+d"%[current,game.s["wave_"+id]],22,INK,0.55)
		var links=[]
		for other in info[4]:links.append(World.text_name(other))
		hint(card,"Vínculos con "+", ".join(links)+".")
	eyebrow(v,"ESTADOS UNIDOS")
	var projection=World.election(game.s)
	if d.phase==2:
		note(v,"Proyección electoral   ·   %d / 538"%projection[0],"Territorios favorables en la simulación\n"+(", ".join(projection[1]) if projection[1].size() else "Todavía ninguno."),BLUE)
	elif d.phase>=3:hint(v,"Llegaste al gobierno con %d electores."%d.votes)
	cta(v,"Volver al turno",go.bind(0),INK)

func diary_page():
	var v=section("Diario de Álex","DETROIT   /   DESDE 2026")
	note(v,"30 de diciembre de 2026","Soy Álex Rivera. Nací en Detroit en 2005. Trabajo en una fábrica de autopartes y comparto un piso con Mara. Bajo el segundo gobierno de Donald Trump, quiero fundar un partido comunista y poner la producción en manos de quienes trabajan.",BLUE)
	if game.d.history.is_empty():hint(v,"Tus decisiones y sus consecuencias aparecerán aquí.")
	for h in game.d.history:
		var card=col(pad(panel(v,LIGHT,10,FADE,2),20,18),10)
		eyebrow(card,h[0]+"   /   "+Sim.PHASES[int(h[5])].to_upper())
		txt(card,h[1],31,INK,0.95)
		txt(card,h[2],24,TEAL,0.7)
		txt(card,"\n\n".join(h[3]),24,INK)
		if h[4]:hint(card,h[4])

func archive_page():
	var v=section("Archivo político","EE. UU.   /   30 DIC 2026")
	cta(v,"Contexto de partida" if roster_mode else "Directorio   ·   %d registros"%People.PEOPLE.size(),toggle_roster,INK)
	if not roster_mode:
		hint(v,"Hechos al inicio de la partida. Los dilemas, índices y resultados posteriores son ficción. Ninguna escena atribuye citas a personas reales.")
		for h in PAPERS.NEWS:
			var card=note(v,h[0],h[1])
			hint(card,h[2])
		return
	hint(v,"Los cargos corresponden al inicio de la historia. D demócrata, R republicano, I independiente. Las vacantes conservan el nombre del último titular.")
	var entry=LineEdit.new()
	v.add_child(entry)
	entry.placeholder_text="Buscar por nombre, cargo o estado…"
	entry.text=search
	entry.custom_minimum_size.y=88
	entry.add_theme_stylebox_override("normal",flat(LIGHT,8,INK,2))
	entry.add_theme_stylebox_override("focus",flat(LIGHT,8,RED,3))
	entry.add_theme_font_size_override("font_size",26)
	entry.add_theme_color_override("font_color",INK)
	entry.add_theme_color_override("caret_color",RED)
	entry.add_theme_color_override("font_placeholder_color",MUTED)
	entry.clear_button_enabled=true
	entry.text_changed.connect(find_people)
	var grid=add(v,GridContainer.new(),true)
	grid.columns=3
	grid.add_theme_constant_override("h_separation",9)
	grid.add_theme_constant_override("v_separation",9)
	for k in ["Gobierno","Senado","Cámara","Corte","Estados","Ciudades"]:
		var b=button(grid,change_filter.bind(k),RED if k==filter else INK)
		b.custom_minimum_size.y=77
		txt(box(b,4,10),k,24,WHITE,0.65,true,1)
	index_box=col(v,14)
	render_people()

func toggle_roster():
	roster_mode=not roster_mode
	go(4)

func find_people(s):
	search=s
	offset=0
	render_people()

func change_filter(k):
	filter=k
	search=""
	offset=0
	go(4)

func norm(t):
	return t.to_lower().replace("á","a").replace("é","e").replace("í","i").replace("ó","o").replace("ú","u").replace("ñ","n")

func render_people():
	for n in index_box.get_children():
		index_box.remove_child(n)
		n.queue_free()
	var results=[]
	var term=norm(search.strip_edges())
	for p in People.PEOPLE:
		if (term=="" and filter==p[1]) or (term!="" and term in norm(" ".join(p))):results.append(p)
	eyebrow(index_box,"%d RESULTADOS   /   %s"%[results.size(),filter.to_upper() if term=="" else "TODO EL ARCHIVO"])
	if results.is_empty():hint(index_box,"Prueba con otro apellido o el nombre del estado.")
	if results.size()>24:
		var r=row(index_box,12)
		if offset>0:cta(r,"Anterior",switch_page.bind(-24),INK)
		if offset+24<results.size():cta(r,"Siguiente",switch_page.bind(24),INK)
	for j in range(offset,mini(offset+24,results.size())):
		var p=results[j]
		var q=col(index_box,4)
		txt(q,p[0],27,INK,0.8)
		hint(q,p[1]+"   /   "+p[2])
		rule(q)

func switch_page(n):
	offset+=n
	render_people()
	scroll.scroll_vertical=0

func settings_page():
	var v=section("Cómo jugar","TURNO ROJO   /   0.1")
	body(v,"Empiezas como obrero de 21 años en Detroit. Tu meta es llegar al gobierno con un frente comunista y construir una sociedad sin clases.")
	cta(v,"Volver al turno",go.bind(0),INK)
	note(v,"Objetivo actual",game.objective(),TEAL)
	note(v,"Cada turno","Puedes tomar una medida en Partido o Plan antes de elegir una respuesta. La decisión cierra el turno. Los cambios mostrados son inmediatos. Después se calculan desgaste, reacción y comercio.")
	note(v,"Una lectura marxista-leninista","Organiza el partido de vanguardia, construye alianzas y transforma las relaciones de producción. La propiedad estatal sin control obrero puede terminar en burocratización. El final comunista es una hipótesis de juego.")
	note(v,"Calendario","Los turnos duran tres meses en Detroit, seis en Michigan y un año en la etapa federal. Se omiten las transiciones entre congresos. En 2040 puedes competir por la presidencia. Después de dos mandatos sigues desde los consejos.")
	note(v,"Riesgos","Apoyo u organización por debajo de 5, polarización de 98 o extrema derecha de 85 rompen el frente. En el poder necesitas 20 de producción, 22 de bienestar y 15 de control obrero. Cada cuatro años se revisa el mandato.")
	note(v,"Después de la victoria electoral","Abre Plan y aprueba reformas. El programa de distribución por necesidad es indispensable. La red internacional necesita cuatro socios. Hay un máximo de 16 años de gobierno colectivo.")
	cta(v,"Efectos completos   ·   "+("Sí" if show_all else "No"),toggle_all,BLUE)
	hint(v,"Autoguardado local tras cada acción. La partida se conserva al cerrar la aplicación.")
	cta(v,"Reiniciar partida",go.bind(6))
	cta(v,"Guardar y salir",leave,INK)
	hint(v,"Proyecto original en Godot 4.8. Arte de portada generado para Turno Rojo. Fuentes y límites del modelo en Archivo y en el repositorio.")

func toggle_all():
	show_all=not show_all
	go(5)

func leave():
	game.save()
	get_tree().quit()

func restart_page():
	var v=section("¿Volver al principio?","NUEVA PARTIDA")
	body(v,"Se reemplazarán esta campaña y su diario. Volverás a Detroit en diciembre de 2026.")
	cta(v,"Conservar la partida",go.bind(0),INK)
	cta(v,"Empezar de nuevo",reset)
