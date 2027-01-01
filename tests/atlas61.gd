extends "res://tests/turno53.gd"
const G=preload("res://src/geografia61.gd")
func _initialize():
	var e=base(1)
	var m=e.mapa
	var g=m.geo
	var dia={"weekday":1,"month":2,"day":3}
	var sab={"weekday":6,"month":2,"day":8}
	var feriado={"weekday":5,"month":5,"day":1}
	for t in 13:
		ok(G.permite(2,t,5,dia)==(t in [0,1,2,3,7]),"Bertioga "+str(t))
		ok(G.permite(-1,t,7,dia)==(t<10),"janela "+str(t))
		ok(G.permite(1,t,8,dia)==(G.classe(t)==1),"limite 08h")
		ok(not G.permite(2,t,6,dia,true),"inflamáveis")
	ok(not G.permite(1,4,0,sab) and not G.permite(1,5,6,feriado) and G.permite(-1,9,0,dia),"calendário")
	ok(G.tarifa([[0,0,1,"",8,[],1]],5,dia)==0 and G.tarifa([[0,0,1,"",8,[],-1]],5,dia)==43.3,"sentido de cobrança")
	var ex=[0,1,1,"Av.",40,PackedVector2Array([Vector2.ZERO,Vector2(500,0),Vector2(500,500)]),0,1,0.0]
	ok(G.local(ex,0.75)==Vector2(500,250) and G.ritmo(ex,7,dia,4,false)<G.ritmo(ex,10,dia,4,false),"interpolação e pico")
	if not g.info:
		ok("--exigir" not in OS.get_cmdline_user_args(),"base ausente")
		print("Somente regras locais | falhas ",erros.size())
		quit(int(not erros.is_empty()))
		return
	print("Nomes ",g.info.nomes," • nós ",g.info.nos," • arcos ",g.info.arcos," • origens ",g.indices.size())
	ok(g.indices.size()==m.nos.size(),"origens")
	ok(g.buscar("ana costa").size()>0 and g.buscar("anchieta").size()>0,"busca")
	ok(g.cota(m.xy(-46.33,-23.96))<100,"baixada")
	ok(g.cotas.size()==int(g.info.w*g.info.h*2),"altimetria")
	for k in ["uc","zee"]:
		ok(g.mascara(k).size()==int(g.info.w*g.info.h) and g.info.zonas[k].size()>3,"máscara "+k)
	var inicio=Time.get_ticks_msec()
	var balsas:={}
	for modo in ["leve","janela","terra"]:
		for par in [[0,9],[9,10],[9,0],[10,9],[0,7],[0,13],[0,3],[7,8]]:
			var a=m.cd[par[0]].no
			var b=m.cd[par[1]].no
			var via=g.rota(a,b,modo)
			var km=m.distancia(via)
			print(modo," ",par," • ",snappedf(km,0.01)," km")
			ok(km>0 and m.posicao(via,0)==m.nos[a] and m.posicao(via,km).distance_to(m.nos[b])<0.1,"extremos "+str(par))
			var prev=m.nos[a]
			for t in via:
				ok(prev==t[5][0],"continuidade")
				prev=t[5][-1]
				if t[6]:
					balsas[absi(t[6])]=true
					ok(modo!="terra" and (modo=="leve" or absi(t[6])==1),"restrição")
	var opcional=g.rota(m.cd[9].no,m.cd[10].no,"balsa")
	for t in opcional:
		if t[6]:balsas[absi(t[6])]=true
	e.cia.guia5.balsa61=true
	ok(e.mapa.viagem(e,m.cd[9].no,m.cd[10].no,1).any(func(t):return t[6]==2),"Bertioga opcional")
	ok(e.mapa.viagem(e,m.cd[9].no,m.cd[10].no,8).all(func(t):return absi(t[6])!=2),"nega pesados em Bertioga")
	ok(balsas.has(1) and balsas.has(2),"duas balsas")
	print("24 roteiros em ",Time.get_ticks_msec()-inicio," ms • falhas ",erros.size())
	quit(int(not erros.is_empty()))
