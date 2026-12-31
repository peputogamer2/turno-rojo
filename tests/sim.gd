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
	var wins=0
	var victories=0
	var max_turn=0
	var route=[]
	for run in range(240):
		var g=Sim.new(false)
		g.reset(run+1)
		var moves=[]
		for t in range(50):
			if g.d.ended:break
			var plan=-1
			if run<140:
				if g.d.phase<3:
					if g.s.caja<15: plan=0
					elif g.s.pol>58: plan=4
					elif g.s.org<g.s.ap+6: plan=1
					elif g.s.caja>=29: plan=2
				else:
					for i in [5,10,4,6,7,11,9,8]:
						if g.lock(i)=="":plan=i;break
					if plan==-1 or g.s.caja<10: plan=0 if g.s.caja<17 else 1
				if plan>=0 and g.lock(plan)=="":g.action(plan)
			var best=-9999
			var choice=-1
			for i in 3:
				var e=g.options()[i][1]
				if not g.affordable(e):continue
				var val=g.rng.randi_range(0,3)
				if run>=140: val=g.rng.randi_range(0,30)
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
			wins+=1
			if route.is_empty():route=moves
		var k=g.d.ended.left(22)
		ends[k]=ends.get(k,0)+1
	print("RESULTS ",ends,"  victorias ",wins," en el gobierno ",victories," turnos ",max_turn)
	print("Ejemplo ",route)
	if not check(wins>0 and wins<240,"balance"):return
	quit()
