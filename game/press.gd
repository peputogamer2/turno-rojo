extends Control
const INK=Color("#16273b")
const DEEP=Color("#101e30")
const PAPER=Color("#faf2dd")
const LIGHT=Color("#fffaf0")
const FADE=Color("#e5d8bc")
const MUTED=Color("#56616a")
const RED=Color("#bb3026")
const TOMATO=Color("#ef4a34")
const GOLD=Color("#ffbf4a")
const TEAL=Color("#136f65")
const BLUE=Color("#265b86")
const WHITE=Color("#fffdf6")
const QUIET=Color("#bfcbcf")
var fonts={}
var buttons=[]
var spacious=false

func weight(heavy):
	if not heavy in fonts:
		var f=FontVariation.new()
		f.base_font=ThemeDB.fallback_font
		f.variation_embolden=heavy
		fonts[heavy]=f
	return fonts[heavy]

func flat(c,r=0,border=Color.TRANSPARENT,thick=0,depth=0):
	var f=StyleBoxFlat.new()
	f.bg_color=c
	f.set_corner_radius_all(r)
	f.set_border_width_all(thick)
	f.border_color=border
	if depth:
		f.shadow_color=Color(0.08,0.09,0.10,0.16)
		f.shadow_offset=Vector2(0,depth)
		f.shadow_size=1
	return f

func add(p,n,expand=false):
	p.add_child(n)
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	if expand:n.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return n

func col(p,gap=0,expand=true):
	var n=add(p,VBoxContainer.new(),expand)
	n.add_theme_constant_override("separation",gap)
	return n

func row(p,gap=0,expand=true):
	var n=add(p,HBoxContainer.new(),expand)
	n.add_theme_constant_override("separation",gap)
	return n

func pad(p,x=0,y=0,bottom=-1):
	var n=add(p,MarginContainer.new(),true)
	for edge in ["left","right"]:n.add_theme_constant_override("margin_"+edge,x)
	n.add_theme_constant_override("margin_top",y)
	n.add_theme_constant_override("margin_bottom",y if bottom<0 else bottom)
	return n

func panel(p,c,r=0,border=Color.TRANSPARENT,thick=0):
	var n=add(p,PanelContainer.new(),true)
	n.add_theme_stylebox_override("panel",flat(c,r,border,thick))
	return n

func rule(p,c=FADE,h=2):
	var line=add(p,ColorRect.new(),true)
	line.color=c
	line.custom_minimum_size.y=h
	return line

func space(p,h=0,grow=false):
	var n=add(p,Control.new(),true)
	n.custom_minimum_size.y=h
	if grow:n.size_flags_vertical=Control.SIZE_EXPAND_FILL
	return n

func txt(p,t,sz=26,c=INK,bold=0.0,wrap=true,align=0):
	var n=add(p,Label.new(),wrap)
	n.text=str(t)
	n.add_theme_color_override("font_color",c)
	n.add_theme_font_size_override("font_size",sz)
	n.add_theme_font_override("font",weight(bold))
	n.add_theme_constant_override("line_spacing",1)
	if wrap:n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	n.horizontal_alignment=align
	n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	return n

func icon(p,id,sz=32,c=INK):
	var n=add(p,TextureRect.new())
	n.texture=load("res://art/"+id+".svg")
	n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	n.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	n.custom_minimum_size=Vector2(sz,sz)
	n.self_modulate=c
	return n

func button(p,cb,bg,stroke=Color.TRANSPARENT,r=10,depth=0,expand=true):
	var n=add(p,Button.new(),expand)
	n.mouse_filter=Control.MOUSE_FILTER_STOP
	n.focus_mode=Control.FOCUS_NONE
	n.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	n.add_theme_stylebox_override("normal",flat(bg,r,stroke,2 if stroke.a else 0,depth))
	n.add_theme_stylebox_override("hover",flat(bg.lerp(WHITE,0.06),r,stroke,2 if stroke.a else 0,depth))
	n.add_theme_stylebox_override("pressed",flat(bg.lerp(GOLD,0.22),r,stroke,2 if stroke.a else 0))
	n.add_theme_stylebox_override("disabled",flat(FADE,r))
	n.pressed.connect(cb)
	buttons.append(n)
	return n

func box(n,x=0,y=0):
	var m=pad(n,x,y)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.minimum_size_changed.connect(func():
		if is_instance_valid(n): n.custom_minimum_size.y=maxf(n.custom_minimum_size.y,m.get_combined_minimum_size().y))
	return m

func cta(p,title,cb,bg=RED,fg=WHITE):
	var b=button(p,cb,bg,Color.TRANSPARENT,10,3)
	b.custom_minimum_size.y=91
	var r=row(box(b,23,14),12)
	txt(r,title,29,fg,0.85)
	icon(r,"next",32,fg)
	b.accessibility_name=title
	return b

func meter(p,value,tint,h=10):
	var n=add(p,ProgressBar.new(),true)
	n.custom_minimum_size.y=h
	n.show_percentage=false
	n.value=clampi(value,0,100)
	n.add_theme_stylebox_override("background",flat(FADE,h/2))
	n.add_theme_stylebox_override("fill",flat(tint,h/2))
	return n

func eyebrow(p,t,c=RED):
	return txt(p,t,21,c,0.9)

func title(p,t):
	return txt(p,t,44,INK,1.14)

func body(p,t):
	return txt(p,t,28,INK,0.06)

func hint(p,t):
	return txt(p,t,23,MUTED,0.15)

func tag(p,t,bg,fg):
	var n=panel(p,bg,6)
	n.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	txt(pad(n,12,6),t,20,fg,0.88,false)
	return n

func banner(p,capital,location,stage,high=258):
	var cut=add(p,Control.new(),true)
	cut.custom_minimum_size.y=high
	cut.clip_contents=true
	var scene=add(cut,TextureRect.new())
	scene.texture=load("res://art/capital.png" if capital else "res://art/detroit.png")
	scene.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	scene.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	scene.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var strip=add(cut,HBoxContainer.new())
	strip.add_theme_constant_override("separation",0)
	strip.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	strip.grow_vertical=Control.GROW_DIRECTION_BEGIN
	strip.offset_left=26
	strip.offset_bottom=-17
	var r=row(pad(panel(strip,DEEP),13,8),8)
	icon(r,"pin",23,GOLD)
	txt(r,location.to_upper(),20,WHITE,0.85,false)
	txt(pad(panel(strip,RED),13,8),stage.to_upper(),20,WHITE,0.85,false)
	return cut

func note(p,heading,copy,accent=RED):
	var a=panel(p,LIGHT,10,FADE,2)
	var q=col(pad(a,20,17),6)
	txt(q,heading,25,accent,0.85)
	txt(q,copy,25,INK)
	return q
