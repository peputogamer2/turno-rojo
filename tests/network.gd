extends SceneTree

const Sim=preload("res://game/simulation.gd")
const World=preload("res://game/world.gd")
const People=preload("res://game/roster.gd")

func _initialize():
	var g=Sim.new(false)
	assert(People.PEOPLE.size()==630)
	assert(Sim.Deck.CARDS.size()==57)
	assert(World.NODES.size()==16)
	for ev in Sim.Deck.CARDS:
		assert(ev[5].size()==3)
		assert(ev[5].any(func(choice):return choice[1].get("caja",0)>=0))
		for choice in ev[5]:
			for key in choice[1]:assert(key in g.s)
	for place in World.NODES:
		for target in World.NODES[place][4]:assert(target in World.NODES)
	var news=[]
	# Un acuerdo en Chile cambia primero al productor y un año después a sus socios.
	g.s.base_cl=58
	var start=g.s.duplicate()
	g.s.cl+=22
	World.advance(g.s,start,news)
	assert(g.s.base_cl>=60 and g.s.wave_au==4)
	assert(g.s.base_au==start.base_au)
	assert(g.s.prod>start.prod)
	var middle=g.s.duplicate()
	World.advance(g.s,middle,news)
	assert(g.s.base_au==start.base_au+4)
	assert(g.s.wave_au==0)
	# Una reversión también se transmite.
	g.s.base_cl=60
	var previous=g.s.duplicate()
	g.s.cl-=35
	World.advance(g.s,previous,news)
	assert(g.s.base_cl<60 and g.s.wave_au==-4)
	g.reset(987)
	assert(g.choose(2))
	assert(g.card()[4]=="viral")
	assert(not g.choose(2))
	g.advance()
	assert(g.prepare(0,[1,1,1]))
	assert(not g.prepare(8,[1]))
	g.reset(988)
	assert(g.d.turn==0 and g.d.history.is_empty() and not g.d.used)
	print("OK. Directorio, eventos, cadena Chile-Australia, retroceso y reinicio.")
	quit()
