extends SceneTree
const Sim=preload("res://game/simulation.gd")
const World=Sim.World
var errors=0
func check(ok,msg):
	if not ok:
		printerr(msg)
		errors+=1
func _initialize():
	var g=Sim.new(false)
	for i in 4:
		g.reset(333,{"city":i,"job":i,"age":18+i,"route":i%2})
		check(g.scope()==Sim.Life.CITIES[i][0],"ciudad")
		check(g.card()[2]==Sim.Life.HEADLINES[i][0],"historia")
		check(g.d.next_election%4==0 and g.d.next_election-2026+g.d.person.age>=35,"edad")
		var s=g.s.duplicate()
		check(g.prepare(0,[3,0,0]),"plan")
		g.undo()
		check(g.s==s and not g.d.used,"deshacer")
		check(g.personal(0) and not g.personal(1),"vida")
		check(g.prepare(1,[0,2]),"pacto")
		check(not g.prepare(2,[1,1]),"doble gasto")
		g.d.year=2041
		g.federal_cycle([])
		check(g.d.polls.size()==7,"calendario")
		var terms={}
		for p in g.d.polls:
			if not p.has("winner"):continue
			check(p.year%4==0 and p.map.size()==51,"escrutinio")
			check(p.map.values().reduce(func(a,b):return a+b,0)==p.votes,"suma")
			check(p.winner!="Donald Trump","límite")
			terms[p.winner]=terms.get(p.winner,0)+1
			check(terms[p.winner]<=2,"mandatos")
		g.d.phase=3
		g.d.alert=false
		g.s.merge({"ap":20,"pol":80,"infl":80,"civil":8,"empresa":95,"pacto":20},true)
		g.crisis([])
		check(g.d.alert and not g.d.ended,"aviso")
		g.s.merge({"ap":70,"pol":30,"infl":25,"civil":80,"empresa":30,"pacto":70},true)
		g.crisis([])
		check(not g.d.alert and not g.d.ended,"desescalada")
	for state in World.MAP:check(Sim.Life.region_of(state[0])>=0,"región")
	var r=World.tally(51,{})
	check(r[4].ME==3 and World.tally(54,{})[4].NE==1,"distritos")
	var outcomes=[0,0]
	for n in 50:
		g.reset(n+1)
		g.d.phase=3
		g.d.alert=true
		g.s.merge({"ap":70 if n%2 else 15,"pol":90,"infl":90,"der":78,"civil":50 if n%2 else 2,"empresa":98,"pacto":80 if n%2 else 16},true)
		g.crisis([])
		if g.d.ended:outcomes[0]+=1
		elif not g.d.alert:outcomes[1]+=1
	check(outcomes.min()>0,"desenlaces de golpe")
	g=Sim.new(false)
	g.disk=true
	g.path="user://test-v2-"+str(Time.get_ticks_usec())+".json"
	g.reset(81,{"name":"Prueba Ñ","route":1})
	g.personal(3)
	g.prepare(2,[0,0])
	var other=Sim.new(false)
	other.path=g.path
	check(other.restore(2) and other.d.person==g.d.person and other.s==g.s and other.d.undo==g.d.undo,"persistencia")
	check(g.choose(0) and other.choose(0) and g.s==other.s and g.d.history==other.d.history,"continuidad")
	var dir=DirAccess.open("user://")
	dir.remove(g.path)
	dir.remove(g.path+".bak")
	print("Gobierno y guardado. Desenlaces ",outcomes,". Errores ",errors)
	quit(0 if not errors else 1)
