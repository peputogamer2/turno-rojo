extends SceneTree
const Sim=preload("res://game/simulation.gd")
func check(x,msg):
	if not x:
		printerr("FALLO ",msg)
		quit(2)
		return false
	return true
func _initialize():
	var sum=0
	for data in Sim.World.MAP: sum+=data[1]
	if not check(sum==538,"colegio"):return
	var ends={}
	var wins=[0,0]
	var victories=0
	var max_turn=0
	var route=[]
	for run in range(400):
		var g=Sim.new(false)
		var pair=int(run/2)
		g.reset(pair+1,{"route":run%2,"city":int(run/2)%4,"job":int(run/8)%4,"cause":pair%3,"age":18+pair%17})
		var moves=[]
		for t in range(60):
			if g.d.ended:break
			var plan=-1
			if run<300:
				if g.s.salud<60 or g.s.animo<50 or g.s.fatiga>60:g.personal(0)
				elif g.s.ahorro<10:g.personal(2)
				elif g.d.career<2 and g.d.phase<2:g.personal(3)
				else:g.personal(6 if g.dem() else 5)
				if g.d.phase<3:
					if g.s.pacto<52 and g.dem():g.prepare(1,[0,2])
					elif g.s.pol>65:g.prepare(8,[4])
					elif g.s.caja<18:g.prepare(0,[1,0,2])
					elif g.s.org<g.s.ap+5:g.prepare(0,[1,2,0])
					elif g.d.phase==2:g.prepare(2,[t%3,1])
					else:g.prepare(0,[2,1,0])
				else:
					if g.risk()>=40:g.prepare(5,[1])
					if g.s.empresa>72:g.prepare(5,[0])
					if g.s.caja>=8:
						for i in [1,0,6,2,3,7,5,4]:
							for deal in 3:
								if g.prepare(7,[i,deal]):plan=i;break
							if plan!=-1:break
					if g.dem() and g.s.pacto<60:g.prepare(5,[3])
					if g.s.caja<14:g.prepare(0,[0,0,3])
					if g.s.prod<70 or g.s.bien<65:g.prepare(8,[1])
					if g.s.voz<70:g.prepare(8,[2])
					g.prepare(8,[3])
			var best=-9999
			var choice=-1
			for i in 3:
				var e=g.options()[i][1]
				if not g.affordable(e):continue
				var val=g.rng.randi_range(0,3)
				if run>=300: val=g.rng.randi_range(0,30)
				else:
					for k in e:
						var weights={"org":1.2 if g.s.org<60 else 0.4,"ap":1 if g.d.phase<3 else 0.3,"pol":-0.25,"der":-0.3,"caja":0.7 if g.s.caja<13 else 0.24,"prod":1.2 if g.s.prod<70 else 0.4,"voz":1.2 if g.s.voz<65 else 0.3,"bien":1.2 if g.s.bien<72 else 0.3,"social":1 if g.s.social<81 else 0.3,"red":0.15}
						val+=e[k]*weights.get(k,0.34)
				if val>best:choice=i;best=val
			moves.append([g.d.card,plan,choice])
			if not check(choice!=-1 and g.choose(choice),str([t,g.s,g.card()])):return
			if not check(not g.choose(0),"doble acción"):return
			if g.d.phase>=3 and g.d.years==0: victories+=1
			g.advance()
		max_turn=maxi(max_turn,g.d.turn)
		if not check(g.d.ended!="","sin final"):return
		if g.d.won:
			wins[run%2]+=1
			if route.is_empty():route=moves
		var k=g.d.ended.left(22)
		ends[k]=ends.get(k,0)+1
	print("RESULTS ",ends,"  victorias ",wins," en el gobierno ",victories," turnos ",max_turn)
	print("Turnos del ejemplo ",route.size())
	if not check(wins.min()>0 and wins.max()<200,"balance"):return
	quit()
