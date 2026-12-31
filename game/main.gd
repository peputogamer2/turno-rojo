extends "res://game/press.gd"
const Sim=preload("res://game/simulation.gd")
const World=preload("res://game/world.gd")
const People=preload("res://game/roster.gd")
const PAPERS=preload("res://game/archive.gd")
var game
var page=10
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

const Life=preload("res://game/life.gd")
const FACES=preload("res://art/caras.png")
const CITIES=preload("res://art/ciudades.png")
var draft=Life.DEFAULT.duplicate()
var slot=1
var draft_slot=1
var chosen=-1
var kind=0
var args=[]
var detail=false
var tab=0
var active=false
var prior=0
var display_name
var pending_action=false

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if game==null:game=Sim.new(true,1)
	get_tree().auto_accept_quit=false
	get_viewport().size_changed.connect(rescale)
	draw_page()
	ready_view=true

func _notification(what):
	if not ready_view:return
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:back()
	elif what==NOTIFICATION_WM_CLOSE_REQUEST:get_tree().quit()
	elif what==NOTIFICATION_APPLICATION_PAUSED and active:game.save()

func _unhandled_key_input(ev):
	if ev.is_action_pressed("ui_cancel"):back()

func back():
	match page:
		10:
			if active:go(0)
			else:get_tree().quit()
		0:go(5)
		7:go(2)
		13,12:go(page-1)
		11,14:go(10)
		4:go(5)
		_:go(0)

func rescale():
	if ready_view and DisplayServer.virtual_keyboard_get_height()==0:draw_page.call_deferred()

func go(i):
	if page!=i:detail=false
	if i==6:chosen=-1
	if i==3:tab=0
	page=i
	draw_page()

func refresh():
	var y=scroll.scroll_vertical
	draw_page()
	restore_y.call_deferred(scroll,y)

func restore_y(node,y):
	await get_tree().process_frame
	if is_instance_valid(node) and scroll==node:scroll.scroll_vertical=y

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
	if game.error:txt(content,game.error,24,RED,0.8)
	match page:
		0:
			if game.d.result:result_page()
			else:home()
		1:personal_page()
		2:politics()
		3:stats_page()
		4:archive_page()
		5:menu_page()
		6:choose_page()
		7:tool_page()
		8:world_page()
		9:history_page()
		10:slots()
		11:identity()
		12:origin_page()
		13:routes()
		14:replace_page()
	if page in [0,1,2,3,8,9]:nav()
	scroll.scroll_vertical=0

func masthead():
	var r=row(pad(panel(stack,DEEP),23,8),10)
	r.custom_minimum_size.y=70
	icon(r,"spark",42,TOMATO)
	var word=row(r,6)
	txt(word,"TURNO",33,WHITE,1.3,false)
	txt(word,"ROJO",33,TOMATO,1.3,false)
	if page>=10:
		txt(r,"EDICIÓN  02" if page==10 else "NUEVA VIDA",21,GOLD,0.8,false)
	else:
		icon(r,"calendar",27,GOLD)
		txt(r,game.date(),23,PAPER,0.72,false)
	if active or page!=10:
		var b=button(r,back,DEEP,Color.TRANSPARENT,6,0,false)
		b.custom_minimum_size=Vector2(78,70)
		if page==0:
			b.accessibility_name="Menú"
			icon(box(b,16,13),"menu",35,WHITE)
		else:txt(box(b),"Atrás",24,WHITE,0.65,true,1)
	rule(stack,TOMATO,5)

func nav():
	var bar=row(panel(stack,DEEP))
	var names=["Diario","Mi vida","Política","Estado","Mundo"]
	for i in 5:
		var num=8 if i==4 else i
		var selected=num==page or (page==9 and num==0)
		var b=button(bar,go.bind(num),INK if selected else DEEP,Color.TRANSPARENT,0)
		b.custom_minimum_size.y=109
		b.accessibility_name=names[i]
		var v=col(box(b),4)
		rule(v,TOMATO if selected else DEEP,5)
		space(v,3)
		icon(v,["diary","heart","party","power","world"][i],36,GOLD if selected else QUIET)
		txt(v,names[i],22,GOLD if selected else QUIET,0.75,true,1)

func region(atlas,i,cols,rows):
	var tex=AtlasTexture.new()
	tex.atlas=atlas
	var dim=Vector2(atlas.get_size())/Vector2(cols,rows)
	tex.region=Rect2(dim*Vector2(i%cols,int(i/cols))+Vector2(3,4),dim-Vector2(6,8))
	tex.filter_clip=true
	return tex

func picture(p,tex,w,h,stretch):
	var img=add(p,TextureRect.new(),stretch)
	img.texture=tex
	img.custom_minimum_size=Vector2(w,h)
	img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if not stretch:img.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	return img

func face(p,idx,w):
	return picture(p,region(FACES,idx,3,2),w,w,false)

func landscape(p,city,h=150):
	picture(p,region(CITIES,city,1,4),0,h,true)

func pill(p,label,cb,on=false,h=79):
	var b=button(p,cb,INK if on else LIGHT,INK if on else FADE,10)
	b.custom_minimum_size.y=h
	b.accessibility_name=str(label)
	txt(box(b,6,9),label,24,WHITE if on else INK,0.74,true,1)
	return b

func fixed(label,cb,blocked="",color=RED):
	var q=pad(panel(stack,PAPER),26,10,18)
	if blocked:
		txt(pad(panel(q,FADE,10),18,17),blocked,25,INK,0.6,true,1)
	else:cta(q,label,cb,color)

func tile(p,heading,caption,cb,marked=false,symbol=""):
	var b=button(p,cb,INK if marked else LIGHT,INK if marked else FADE,12,1)
	b.accessibility_name=heading
	b.custom_minimum_size.y=94
	var r=row(box(b,18,14),15)
	if symbol:icon(r,symbol,36,GOLD if marked else RED)
	var v=col(r,4)
	txt(v,heading,27,WHITE if marked else INK,0.87)
	if caption:txt(v,caption,23,PAPER if marked else MUTED,0.15)
	if marked:icon(r,"star",29,GOLD)
	else:icon(r,"chev",24,RED)
	return b

func grid(p,n):
	var g=add(p,GridContainer.new(),true)
	g.columns=n
	for k in ["v_separation","h_separation"]:g.add_theme_constant_override(k,10)
	return g

func slots():
	banner(content,false,"Estados Unidos","Diciembre 2026",350 if spacious else 288)
	var v=col(pad(content,29,25,36),16)
	eyebrow(v,"SIMULADOR DE VIDA POLÍTICA")
	title(v,"Tus partidas")
	body(v,"Empieza en tu barrio. Organiza un movimiento, disputa la presidencia y decide cómo gobernar.")
	for i in range(1,4):
		var g=Sim.new(true,i)
		if g.exists:
			var b=button(v,open_slot.bind(i),LIGHT,FADE,12,2)
			var r=row(box(b,14,14),16)
			face(r,g.d.person.face,100)
			var t=col(r,4)
			eyebrow(t,"PARTIDA %d    /    %s"%[i,"FINAL" if g.d.ended else ("IMPORTAR V1" if g.migrated else "CONTINUAR")])
			txt(t,g.d.person.name,29,INK,0.9)
			hint(t,"%d años   ·   %s   ·   %d"%[g.age(),g.stage(),g.d.year])
			icon(r,"chev",29,RED)
		else:
			tile(v,"Nueva vida","Partida %d   ·   Disponible"%i,new_slot.bind(i),i==1,"turn")
	hint(v,"Guardado automático en este dispositivo. Las decisiones y los desenlaces son ficción política.")

func open_slot(i):
	game=Sim.new(true,i)
	slot=i
	active=true
	go(0)

func new_slot(i):
	draft_slot=i
	draft=Life.DEFAULT.duplicate()
	go(11)

func identity():
	var v=section("¿Quién eres?","PARTIDA %d     /     1 DE 3"%draft_slot)
	var g=grid(v,3)
	for i in 6:
		var b=button(g,set_face.bind(i),RED if draft.face==i else FADE)
		var cut=box(b,7,7)
		picture(cut,region(FACES,i,3,2),0,180,true)
		b.custom_minimum_size.y=194
	eyebrow(v,"NOMBRE")
	display_name=LineEdit.new()
	v.add_child(display_name)
	display_name.max_length=22
	display_name.custom_minimum_size.y=86
	display_name.text=draft.name
	display_name.placeholder_text="Escribe un nombre"
	display_name.select_all_on_focus=true
	display_name.add_theme_font_size_override("font_size",31)
	display_name.add_theme_color_override("font_color",INK)
	display_name.add_theme_color_override("caret_color",RED)
	display_name.add_theme_stylebox_override("normal",flat(LIGHT,10,FADE,2))
	display_name.add_theme_stylebox_override("focus",flat(LIGHT,10,RED,2))
	display_name.text_changed.connect(func(t):draft.name=t)
	display_name.text_submitted.connect(func(_t):display_name.release_focus())
	var r=row(v,14)
	pill(r,"−",step_age.bind(-1))
	txt(r,"%d años"%draft.age,30,INK,0.82,true,1)
	pill(r,"+",step_age.bind(1))
	hint(v,"Elige entre 18 y 34 años. Para la presidencia deberás cumplir 35 y ganar una elección nacional.")
	fixed("Elegir mi entorno",to_origin)

func to_origin():
	draft.name=draft.name.strip_edges()
	if draft.name.is_empty():draft.name=Life.NAMES[draft.face]
	go(12)

func set_face(i):
	if draft.name in Life.NAMES:draft.name=Life.NAMES[i]
	draft.face=i
	refresh()

func step_age(n):
	draft.age=clampi(draft.age+n,18,34)
	refresh()

func option_set(v,header,k,entries,n=2):
	eyebrow(v,header)
	var g=grid(v,n)
	for i in entries.size():pill(g,entries[i][0],select_draft.bind(k,i),draft[k]==i)
	var item=entries[draft[k]]
	hint(v,item[-1] if k=="city" else item[2])

func select_draft(k,i):
	draft[k]=i
	refresh()

func origin_page():
	landscape(content,draft.city,163)
	var v=col(pad(content,28,21,32),13)
	eyebrow(v,"TU ENTORNO    /    2 DE 3")
	option_set(v,"CIUDAD","city",Life.CITIES)
	option_set(v,"OCUPACIÓN","job",Life.JOBS)
	option_set(v,"¿QUÉ TE MOVILIZA?","cause",Life.CAUSES,3)
	fixed("Elegir mi vía política",go.bind(13))

func routes():
	var v=section("Tu camino al poder","TU MOVIMIENTO    /    3 DE 3")
	var p=draft
	var r=row(v,19)
	face(r,p.face,112)
	var q=col(r,5)
	txt(q,p.name,30,INK,0.9)
	hint(q,"%d años   ·   %s\n%s   ·   %s"%[p.age,Life.CITIES[p.city][0],Life.JOBS[p.job][0],Life.CAUSES[p.cause][0]])
	tile(v,"Marxismo-leninismo","Dificultad normal. Organiza el partido, socializa la producción y transfiere el poder a consejos obreros. Tu meta es el reparto según las necesidades.",select_draft.bind("route",0),p.route==0,"party")
	tile(v,"Socialismo democrático","Difícil. Vía electoral inspirada en Allende. Necesitas aliados y mayorías en ambas cámaras. Defiende las reformas en dos elecciones consecutivas.",select_draft.bind("route",1),p.route==1,"archive")
	note(v,"Tu primer objetivo","En ocho turnos reúne 25 de apoyo vecinal y 25 de organización. En el diario verás cuánto falta y cómo avanzar.",TEAL)
	hint(v,"Ambas vías son escenarios ficticios. La dificultad forma parte del diseño.")
	fixed("Empezar mi historia",begin)

func begin():
	slot=draft_slot
	game=Sim.new(true,slot)
	game.reset(0,draft)
	active=true
	go(0)

func replace_page():
	var v=section("¿Empezar de nuevo?","PARTIDA %d"%slot)
	body(v,"Vas a reemplazar la historia de "+game.d.person.name+". Se conservará hasta que confirmes el nuevo personaje.")
	cta(v,"Crear otro personaje aquí",new_slot.bind(slot))
	cta(v,"Usar otra partida",go.bind(10),INK)
	pill(v,"Cancelar",go.bind(0))

func profile():
	var p=game.d.person
	var r=row(pad(panel(content,LIGHT),26,16),18)
	face(r,p.face,100)
	var q=col(r,2)
	txt(q,p.name,31,INK,1.0)
	hint(q,"%d años   ·   %s"%[game.age(),game.job()])
	txt(q,game.scope()+"   /   "+game.stage(),22,RED,0.8)
	var funds=col(r,2,false)
	txt(funds,"FONDOS" if game.d.phase<3 else "PRESUP.",19,MUTED,0.75,false,2)
	txt(funds,str(game.s.caja),36,TEAL,1.0,false,2)
	rule(content)

func compact_stats(v):
	var g=grid(v,2)
	for k in ["salud","animo","ap","org"] if game.d.phase<3 else ["bien","prod","ap","social"]:
		var cell=row(g,9)
		cell.custom_minimum_size.y=35
		txt(cell,{"org":"Organiz.","ap":"Apoyo","salud":"Salud","animo":"Ánimo","bien":"Bienestar","prod":"Produc.","social":"Social"}[k],21,INK,0.67,false)
		var bar=meter(cell,game.s[k],TEAL if game.s[k]>=40 else RED,13)
		bar.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		txt(cell,game.s[k],22,INK,0.8,false)

func warning(v):
	if game.d.phase>=3 and (game.d.alert or game.risk()>=38):
		tile(v,"Alerta militar   ·   Riesgo %d/100"%game.risk(),"Baja de 48 antes del cierre. Toca para ver las opciones civiles." if game.d.alert else "Hay tensión en las instituciones. Revisa las causas.",go.bind(3),false,"power")
	elif game.s.salud<30 or game.s.animo<30 or game.s.ahorro<8:
		tile(v,"Necesitas tiempo personal","Revisa tu salud, ánimo y ahorros en Mi vida.",go.bind(1),false,"heart")

func home():
	var d=game.d
	profile()
	if d.phase<2:landscape(content,d.person.city,151 if spacious else 120)
	elif d.phase>=3:banner(content,true,"Washington",game.stage(),165 if spacious else 134)
	var v=col(pad(content,26,16,27),15)
	compact_stats(v)
	var q=col(pad(panel(v,INK,10),18,15),4)
	txt(q,["PRIMER OBJETIVO","FRENTE NACIONAL","RUMBO A LA PRESIDENCIA","PRIMERAS REFORMAS","TRANSFORMACIÓN","META FINAL"][d.phase],20,GOLD,0.87)
	txt(q,game.target(),23,WHITE,0.72)
	warning(v)
	if d.turn==0:
		hint(v,"Toca «Responder» para avanzar. Antes puedes hacer una actividad en Mi vida y otra en Política.")
	else:
		var last_event=d.history[0]
		eyebrow(v,"MI DIARIO    /    "+last_event[0])
		txt(v,last_event[3][0],25,INK,0.15)
		rule(v)
	var c=game.card()
	eyebrow(v,"AHORA    /    "+c[1])
	txt(v,c[2],37,INK,1.07)
	body(v,c[3])
	if d.personal:txt(v,d.personal,24,TEAL,0.55)
	if d.used:txt(v,d.memo,24,BLUE,0.55)
	if d.phase<=1 and not d.used and d.turn>0:
		var low="Barrio" if game.s.ap<game.s.org else "Equipo"
		if d.phase==1 and game.dem() and game.s.pacto<50:
			tile(v,"Sugerencia   ·   Negociar","Actas públicas y delegados electos mejoran la coalición.",open_tool.bind(1),false,"party")
		else:
			tile(v,"Sugerencia   ·   Repartir el tiempo","Revisa una agenda con más tiempo para "+low+".",smart_agenda,false,"calendar")
	elif d.phase>=1:hint(v,game.objective())
	if d.phase>=2:pill(v,"Ver elecciones",show_election)
	var links=row(v,12)
	pill(links,"Mi historia",go.bind(9))
	pill(links,"Ver objetivo",go.bind(3))
	fixed("Responder   ·   "+["3 meses","6 meses","1 año","1 año","1 año","1 año"][d.phase],go.bind(6))

func smart_agenda():
	kind=0
	args=[2,1,0] if game.s.ap<game.s.org else [1,2,0]
	if game.s.caja<10:args=[1,1,1]
	go(7)

func set_choice(i):
	chosen=i
	refresh()

func choose_page():
	var c=game.card()
	var v=col(pad(content,26,23,30),15)
	eyebrow(v,"¿QUÉ HACES?    /    "+c[1])
	txt(v,c[2],38,INK,1.05)
	body(v,c[3])
	txt(v,"Fondos %d   ·   Ahorros %d"%[game.s.caja,game.s.ahorro],24,TEAL,0.7)
	for i in 3:
		var o=c[5][i]
		if game.affordable(o[1]):
			tile(v,o[0],game.delta(o[1]),set_choice.bind(i),chosen==i)
		else:
			note(v,o[0]+"   ·   Sin fondos",game.delta(o[1]),MUTED)
	hint(v,"Ves los efectos inmediatos. Al avanzar también cambian la economía, la atención y tu vida personal.")
	if not game.d.used:pill(v,"Preparar algo en Política",go.bind(2))
	fixed("Confirmar y avanzar",decide,"Elige una respuesta para avanzar" if chosen<0 else "")

func decide():
	if game.choose(chosen):go(0)

func next_turn():
	game.advance()
	go(0)

func expand_report():
	detail=not detail
	refresh()

func result_page():
	var d=game.d
	var h=d.history[0]
	var v=col(pad(content,27,24,36),15)
	eyebrow(v,"%s    /    %d AÑOS"%[h[0],d.person.age+int(h[0].right(4))-2026])
	if d.ended:
		title(v,"Lo conseguiste" if d.won else "Fin de tu historia")
		body(v,d.ended)
		hint(v,"%s   ·   %d turnos   ·   %s"%[d.person.name,d.turn,Life.ROUTES[d.person.route]])
		cta(v,"Leer mi historia",go.bind(9),INK)
		pill(v,"Reintentar en esta partida",go.bind(14))
		fixed("Volver a mis partidas",go.bind(10))
	else:
		if d.phase!=h[5]:tag(v,"NUEVA ETAPA   /   "+game.stage().to_upper(),TEAL,WHITE)
		txt(v,h[2],36,INK,1.07)
		body(v,h[3][0])
		if d.personal:txt(v,d.personal,24,BLUE,0.45)
		if d.phase!=h[5]:
			for l in h[3]:
				if l.begins_with("Se convoca") or l.contains("se une a") or l.begins_with("En enero asumes"):txt(v,l,24,TEAL,0.6)
		warning(v)
		var r=grid(v,2)
		for k in ["ap","org","caja","animo"] if d.phase<3 else ["ap","bien","prod","social"]:
			var dif=game.s[k]-d.previous[k]
			var line=row(pad(panel(r,LIGHT,7,FADE,2),13,12),7)
			txt(line,game.label(k),22,INK,0.55)
			txt(line,game.s[k],26,INK,0.82,false)
			txt(line,"%+d"%dif,23,TEAL if dif>=0 else RED,0.9,false)
		note(v,"Siguiente paso   ·   "+game.stage(),game.objective(),TEAL)
		fixed("Seguir   ·   "+game.date(),next_turn)
	for line in h[3].slice(1):
		if line.begins_with("Elecciones de") or line.begins_with("Legislativas de") or line.begins_with("Fracasa") or line.begins_with("Se retira") or line.begins_with("Las urnas") or line.begins_with("Los empresarios"):txt(v,line,24,RED,0.5)
	if h[3].any(func(t):return t.begins_with("Elecciones de") or t.begins_with("Legislativas de")):pill(v,"Ver escrutinio",show_election)
	pill(v,"Ocultar detalles" if detail else "¿Por qué cambió?   +",expand_report)
	if detail:
		for line in h[3].slice(1):txt(v,line,25,INK)
		if d.bulletin:note(v,"Contexto",d.bulletin,BLUE)
		hint(v,h[4])

func history_page():
	var v=section("Mi historia",game.d.person.name.to_upper())
	hint(v,"Desde "+Life.CITIES[game.d.person.city][0]+"   /   "+Life.ROUTES[game.d.person.route])
	if game.d.ended:note(v,game.date(),game.d.ended)
	if game.d.personal and not game.d.result:body(v,game.d.personal)
	for h in game.d.history:
		rule(v)
		eyebrow(v,"%s    ·    %d AÑOS"%[h[0],game.d.person.age+int(h[0].right(4))-2026])
		txt(v,h[1],30,INK,0.87)
		txt(v,h[2],25,TEAL,0.65)
		for l in h[3]:
			if detail or (h.size()>6 and l==h[6]) or l==h[3][0] or l.contains(" mi ") or l.begins_with("Me ") or l.begins_with("Elecciones") or l.begins_with("Acepté"):txt(v,l,25,INK)
		if detail:hint(v,h[4])
	rule(v)
	eyebrow(v,"DIC 2026    /    MI PUNTO DE PARTIDA")
	body(v,game.intro())
	if game.d.history:fixed("Solo mi vida" if detail else "Incluir informes completos",expand_report,"",INK)

func personal_page():
	profile()
	var v=col(pad(content,27,19,29),14)
	eyebrow(v,"MI VIDA   /   "+Life.CAUSES[game.d.person.cause][0].to_upper())
	compact_stats(v)
	var p=game.d.person
	var pay=[5,7,3,5][p.job]+game.d.career*3 if game.d.phase<2 else 8
	note(v,"Ahorros %d   ·   Ingreso %d   ·   Gastos %d"%[game.s.ahorro,pay,[4,8,7,5][p.city]],"Tus ahorros son personales. En Política usas los fondos del movimiento. Las cifras se expresan en puntos.",TEAL)
	if game.d.result:hint(v,"Continúa desde el diario para empezar otro turno.")
	elif game.d.personal:note(v,"Hoy",game.d.personal)
	else:hint(v,"Toca una actividad para hacerla. Puedes hacer una por turno.")
	for i in game.activities().size():
		var a=game.activities()[i]
		if i==4:
			eyebrow(v,"MIS VÍNCULOS")
			hint(v,"Desde 70 de confianza, tus amistades colaboran cada dos turnos.")
		if i>=4:
			var k=Life.CONTACTS[i-4]
			stat(v,k)
			hint(v,["Compañera de piso   ·   Apoyo vecinal","Amigo sindicalista   ·   Organización","Periodista   ·   Coalición"][i-4])
		if game.d.result or game.d.personal:continue
		if game.affordable(a[1]):tile(v,a[0],game.delta(a[1]),do_personal.bind(i),false,"heart" if i>=4 else "turn")
		else:hint(v,a[0]+"   ·   Faltan ahorros")
		if i==3 and game.d.phase<2 and game.d.career<2:hint(v,"Formación %d/2. Al completarla mejoras tus ingresos."%game.d.career)
	fixed("Volver al diario",go.bind(0),"",INK)

func do_personal(i):
	if game.personal(i):go(0)

func politics():
	var d=game.d
	var v=section("Gobierno" if d.phase>=3 else "Movimiento",Life.ROUTES[d.person.route].to_upper())
	txt(v,"Fondos %d   ·   Cansancio %d   ·   Coalición %d"%[game.s.caja,game.s.fatiga,game.s.pacto],24,TEAL,0.7)
	if d.result or d.used:
		if d.used:note(v,"Medida tomada",d.memo,TEAL)
		if d.result:hint(v,"Vuelve al diario para iniciar un nuevo turno.")
		elif d.undo and d.personal==d.undo.personal:cta(v,"Deshacer la medida",undo_plan,INK)
		fixed("Volver al diario",go.bind(0))
		return
	hint(v,"Prepara una medida opcional antes de responder. Verás los cambios antes de confirmar.")
	var order=[0,1,2,8,6]
	if d.phase==2:order.push_front(3)
	if d.phase>=3:order=[7,5,4,8,1,0,2,6]
	for i in order:
		var item=Life.TOOLS[i] if i<7 else (["Presentar una ley","%d de 8 en vigor. Revisa los votos y ajusta el proyecto."%d.laws.size(),"archive"] if i==7 else ["Gestión pública" if d.phase>=3 else "Gestión del partido","Acciones rápidas para resolver un problema concreto.","party"])
		tile(v,item[0],item[1],open_tool.bind(i),false,item[2])

func undo_plan():
	game.undo()
	go(2)

func open_tool(i):
	kind=i
	args=[[1,1,1],[],[0,0],[0],[0,0],[0],[],[0,0],[0]][i].duplicate()
	if kind==7:
		for n in Sim.PROGRAMS.size():
			if n not in game.d.laws:
				args[0]=n
				break
	go(7)

func set_arg(n,i):
	args[n]=i
	refresh()

func adjust(i,n):
	if args[i]+n<0 or n>0 and args[0]+args[1]+args[2]>=3:return
	args[i]+=n
	refresh()

func term(i):
	if i in args:args.erase(i)
	elif args.size()<3:args.append(i)
	refresh()

func group(v,t,items,n,cols=2):
	eyebrow(v,t)
	var g=grid(v,cols)
	for i in items.size():pill(g,items[i],set_arg.bind(n,i),args[n]==i)

func tool_page():
	var d=game.d
	var title_text=Life.TOOLS[kind][0] if kind<7 else ("Presentar una ley" if kind==7 else "Gestión")
	var v=col(pad(content,26,23,32),15)
	eyebrow(v,"POLÍTICA    /    FONDOS %d"%game.s.caja)
	txt(v,title_text,38,INK,1.05)
	var a=game.plan(kind,args)
	match kind:
		0:
			hint(v,"Quita un bloque con − y asígnalo con +. Te quedan %d."%(3-args[0]-args[1]-args[2]))
			for i in 3:
				var r=row(v,13)
				txt(r,["Barrio","Equipo","Fondos"][i],26,INK,0.78)
				pill(r,"−",adjust.bind(i,-1))
				txt(r,args[i],30,INK,0.8,false)
				pill(r,"+",adjust.bind(i,1))
		1:
			var score=0
			for j in args:score+=Life.TERMS[j][2]
			hint(v,"Elige dos o tres cláusulas. El acuerdo debe sumar cero o más. Llevas %+d."%score)
			for i in Life.TERMS.size():
				var t=Life.TERMS[i]
				if i==4 and d.phase<3:continue
				tile(v,"%s    %+d"%[t[0],t[2]],game.delta(t[1]),term.bind(i),i in args)
		2:
			group(v,"CANAL",Life.PRESS,0,3)
			group(v,"ENFOQUE",Life.ANGLE,1,3)
			hint(v,"Repetir un canal reduce la atención. La polémica suma visitas y polariza. El exceso de polarización reduce el apoyo.")
		3:
			var forecast=game.projection()
			hint(v,"Suma 270 electores en %d. Hoy se proyectan %d. Una sede mejora la presencia regional hasta 12."%[d.next_election,forecast[0]])
			for i in Life.REGION.size():
				var count=0
				var won=0
				for state in World.MAP:
					if Life.region_of(state[0])!=i:continue
					count+=state[1]
					if state[0] in forecast[1]:won+=state[1]
				pill(v,"%s   ·   %d/%d   ·   Presencia %d"%[Life.REGION[i][0],won,count,game.s["zone"+str(i)]],set_arg.bind(0,i),args[0]==i)
			hint(v,Life.REGION[args[0]][1])
		4:
			group(v,"ACUERDO",Life.TREATY,1,3)
			group(v,"SOCIO",World.NODES.values().map(func(i):return i[0]),0,3)
		5:
			hint(v,"Riesgo militar %d/100   ·   Autoridad civil %d   ·   Presión empresarial %d   ·   Inflación %d"%[game.risk(),game.s.civil,game.s.empresa,game.s.infl])
			group(v,"RESPUESTA CIVIL",Life.CIVIC.map(func(x):return x[0]),0)
		7:
			if game.dem():
				var vote=game.vote(args[0],args[1])
				note(v,"Cámara %d   ·   Senado %d"%vote,"Necesitas 51 en ambas cámaras. Aplazar la aplicación mejora los votos a cambio de fondos y una reforma menor.",TEAL if vote.min()>=51 else RED)
				group(v,"APLICACIÓN",["Inmediata","En fases","Gradual"],1,3)
			else:hint(v,"Necesitas 50 en la Cámara o 60 de organización. Tienes %d y %d."%[d.seats,game.s.org])
			var names=[]
			for i in Sim.PROGRAMS.size():names.append(("✓ " if i in d.laws else "")+Sim.PROGRAMS[i][0])
			group(v,"PROYECTOS",names,0)
		8:group(v,"MEDIDAS",(Sim.MANAGEMENT if d.phase>=3 else Sim.ACTIONS).map(func(x):return x[0]),0)
	if a[0]:
		var q=col(pad(panel(stack,INK),24,12),4)
		txt(q,a[0],25,GOLD,0.8)
		txt(q,game.delta(a[1]) if a[1] else "Selecciona una cláusula.",23,WHITE,0.5)
		if kind in [4,5,6,7,8]:txt(v,a[2],25,INK)
	fixed("Confirmar medida",apply_plan,a[3])

func apply_plan():
	if game.prepare(kind,args):go(0)

func section(heading,sub):
	var v=col(pad(content,30,27,44),18)
	eyebrow(v,sub)
	title(v,heading)
	return v

func stat(v,k):
	var q=col(v,6)
	var r=row(q)
	var c=RED if k in ["der","pol","fatiga","infl","empresa"] else TEAL
	txt(r,game.label(k),25,INK,0.65)
	txt(r,game.s[k],25,c,0.9,false)
	meter(q,game.s[k],c,11)

func stats_page():
	var v=section(game.stage(),"ESTADO    /    "+game.date())
	var r=row(v,10)
	for i in 3:pill(r,["Mi meta","Elecciones","Indicadores"][i],change_tab.bind(i),tab==i)
	var d=game.d
	if tab==1:
		election_page(v)
		return
	if tab==2:
		hint(v,"Cada índice va de 0 a 100. El rojo señala presión o desgaste.")
		for k in Life.REASONS:
			if d.phase<3 and k in ["social","prod","bien","voz","empresa","civil","infl"]:continue
			stat(v,k)
			hint(v,Life.REASONS[k])
		return
	note(v,game.target(),game.objective(),TEAL)
	if d.phase>=3:
		eyebrow(v,"AÑO %d DE 16   /   PRÓXIMA ELECCIÓN EN %d AÑOS"%[d.years+1,4-d.years%4])
		for k in ["civil","empresa","infl","pacto","voz","social","prod","bien"]:stat(v,k)
		note(v,"Riesgo militar %d/100"%game.risk(),"La polarización, los precios y la presión empresarial aumentan el riesgo. La autoridad civil, la coalición y el apoyo lo reducen. Desde 48 hay una alerta. Si persiste otro año, el índice al cierre será la probabilidad de intento de golpe. El desenlace depende del respaldo institucional y popular.")
		if not d.result and not d.used:cta(v,"Proteger las instituciones",open_tool.bind(5),INK)
		hint(v,"Una crisis de producción por debajo de 20, bienestar bajo 22 o control obrero bajo 15 acaba con el gobierno. Hay cuatro mandatos para consolidar tu proyecto.")
		for i in d.laws:txt(v,"✓   "+Sim.PROGRAMS[i][0],24,TEAL,0.65)
	else:
		note(v,"Cómo avanzar","En Política elige Repartir tu tiempo. Barrio aumenta el apoyo, Equipo mejora la organización y Fondos permite pagar medidas. Luego vuelve al diario y responde.",BLUE)
		for k in ["ap","org","caja","pacto","red","pol","der","fatiga"]:stat(v,k)
		hint(v,"Si el apoyo o la organización caen por debajo de 5, el grupo se rompe. Evita llegar a 85 de extrema derecha o 98 de polarización.")
		if d.phase==2 and not d.result and not d.used:cta(v,"Visitar una región",open_tool.bind(3),INK)
	if d.bulletin:note(v,"Contexto",d.bulletin,BLUE)

func election_page(v):
	var d=game.d
	var yr=d.last_ballot+2
	var upcoming=yr if yr%4==0 else yr+2
	var subtitle="En enero de 2027 los demócratas asumen ambas cámaras." if d.year==2026 else "Próxima presidencial en noviembre de %d."%upcoming
	note(v,game.administration()+"   ·   "+Sim.PARTIES[d.party],subtitle,BLUE)
	if d.phase<2:
		hint(v,"Tu primera oportunidad es en %d si logras alcance nacional. Debes tener 35 años. Antes, el país sigue votando."%d.next_election)
		hint(v,"Para %d se perfilan %s y %s."%[upcoming,game.nominee(0,upcoming),game.nominee(1,upcoming)])
	else:
		var r=game.projection()
		var low=game.projection(-4)[0]
		var high=game.projection(4)[0]
		var q=note(v,"Proyección   ·   %d de 270"%r[0],"Con una variación de cuatro puntos, el frente obtendría entre %d y %d de los 538 electores."%[low,high],TEAL)
		meter(q,100.0*r[0]/538,TEAL,14)
		if r[3]:hint(v,"Estados ajustados   ·   "+", ".join(r[3]))
		if d.phase==2 and not d.result and not d.used:cta(v,"Organizar una visita",open_tool.bind(3),INK)
	if d.phase>=3:hint(v,"Tu bloque tiene %d %% de la Cámara y %d senadores."%[d.seats,d.senate])
	hint(v,"Cada dos años se elige la Cámara y cerca de un tercio del Senado. Cada cuatro, la presidencia. Desde 2028 las candidaturas y resultados son ficticios.")
	for p in d.polls:
		if "winner" not in p:
			note(v,"Legislativas de %d"%p.year,p.text,BLUE)
			continue
		var q=note(v,"%d    /    Gana %s"%[p.year,p.winner],"%s   %d\n%s   %d"%[p.left,p.votes,p.right,538-p.votes],TEAL)
		meter(q,p.votes*100.0/538,TEAL,13)
		hint(q,p.text)
		if p==d.polls.filter(func(x):return x.has("winner"))[0]:
			pill(q,"Ocultar estados" if detail else "Ver resultados por estado",expand_report)
			if detail:
				hint(q,"Electores de "+p.left+" y "+p.right+", en ese orden.")
				var cells=grid(q,3)
				for state in World.MAP:
					var n=p.map[state[0]]
					txt(cells,"%s  %d · %d"%[state[0],n,state[1]-n],22,TEAL if n>state[1]/2.0 else RED,0.75)
	note(v,"2026   /   Punto de partida","Donald Trump sigue en la Casa Blanca. Los demócratas ganan ambas cámaras en noviembre.",BLUE)

func show_election():
	page=3
	detail=false
	change_tab(1)

func change_tab(i):
	tab=i
	draw_page()

func menu_page():
	var v=section("Tu partida","TURNO ROJO   /   2.0")
	note(v,"Cómo jugar","Lee el diario y toca Responder. Cada turno puedes hacer una actividad personal y una medida política antes de responder. En Estado encontrarás tu meta, las elecciones y qué significa cada indicador.",TEAL)
	cta(v,"Continuar",go.bind(0))
	tile(v,"Mis partidas","Cambiar de vida o crear otra partida.",go.bind(10),false,"turn")
	tile(v,"Historia completa","Revisa las decisiones de tu personaje.",go.bind(9),false,"diary")
	tile(v,"Archivo de 2026","Contexto y directorio político de EE. UU.",go.bind(4),false,"archive")
	pill(v,"Reemplazar esta partida",go.bind(14))
	pill(v,"Guardar y salir",leave)
	hint(v,"Guardado automático local. Escenarios de ficción a partir de diciembre de 2026.")

func leave():
	game.save()
	if not game.error:get_tree().quit()
	else:draw_page()

func world_page():
	var d=game.d
	var v=section("Efecto dominó","INTERNACIONAL   /   "+game.date())
	note(v,"Casa Blanca   ·   "+game.administration(),game.political_climate(),BLUE)
	var n=World.count(game.s)
	note(v,"Red de intercambio   ·   %d de %d"%[n,World.NODES.size()],"Al llegar a 60 de fuerza local, los consejos se integran a la red. Cada nuevo socio transmite cuatro puntos a sus vecinos el año siguiente. La cooperación comercial modifica la producción y el bienestar en EE. UU.",TEAL)
	if d.phase>=3 and not d.used and not d.result:cta(v,"Proponer un convenio",open_tool.bind(4),INK)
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
	var projection=game.projection()
	if d.phase==2:
		note(v,"Proyección electoral   ·   %d / 538"%projection[0],"Territorios favorables en la simulación\n"+(", ".join(projection[1]) if projection[1].size() else "Todavía ninguno."),BLUE)
	elif d.phase>=3:hint(v,"Llegaste al gobierno con %d electores."%d.votes)
	cta(v,"Volver al turno",go.bind(0),INK)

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
