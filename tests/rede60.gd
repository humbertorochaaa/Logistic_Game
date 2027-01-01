extends "res://tests/turno53.gd"
const Luz=preload("res://src/carroceria53.gd")
const E=preload("res://src/estrutura.gd")
func _initialize():
	var inicio=Time.get_ticks_msec()
	for t in 13:
		var pares=Luz.ancoras(t)
		for par in pares:
			ok(absf(par[0].x)<=V.FORMA[t][0]*0.5 and absf(par[1].x)<=V.FORMA[t][0]*0.5,"largura")
			ok(par[0].y== (12 if t==0 else V.FORMA[t][1]+V.FORMA[t][3]) and par[1].y==(0 if t else -2),"extremos")
		for n in 81:
			var ang=n*PI/160
			var eixo=Vector2(2*(sin(ang)-cos(ang)),sin(ang)+cos(ang))
			var lado=Vector2(2*(cos(ang)+sin(ang)),cos(ang)-sin(ang))
			ok(absf(eixo.cross(lado)+4)<0.001,"orientação")
			ok(Luz.sinais({"fase":"Aproximação","t":2.9},ang).re,"luz de ré")
			ok(Luz.sinais({"fase":"Estacionando de volta","t":1.6},ang).freio,"frenagem")
			ok(Luz.sinais({"fase":"Fechando","t":1.5},ang).seta==(1 if ang<1.56 else 0),"seta")
	var e=base(1)
	var s=e.cia
	var u=e.pat.unidades[0]
	for i in [2,3,7,8,9,10,11,12,13]:
		var no=e.mapa.cd[i].no
		if i>=7:ok(e.mapa.territorios.any(func(t):return t.nome==e.CIDADES[e.mapa.cd[i].cidade] and Geometry2D.is_point_in_polygon(e.mapa.nos[no],t.pontos)),"município "+str(i))
		ok(e.mapa.caminho(0,no) and e.mapa.caminho(no,0),"grafo "+str(i))
		ok(e.mapa.caminho(0,no,true).all(func(a):return a[4]!=8),"pesado sem balsa")
	ok(e.mapa.caminho(0,e.mapa.cd[9].no).any(func(a):return a[4]==8),"travessia leve")
	s.contratar(e,0,8)
	s.contratar(e,0,13)
	ok(not u.equip[9] and not e.instalar(0,9) and not T.fiscal(e,0),"estação completa")
	var antes=e.saldo
	ok(E.construir(e,0,0) and not E.construir(e,0,1) and e.saldo==antes-4800,"obra")
	for j in 1802:e.passo()
	ok(u.andares==1 and u.mezanino,"mezanino")
	u.vista=1
	ok(not e.instalar(0,0,Vector2i(1,5)) and not e.instalar(0,5,Vector2i(1,4)),"limites do andar")
	ok(e.instalar(0,5,Vector2i(1,0)) and not e.instalar(0,5,Vector2i(1,0)),"sobreposição")
	u.vista=0
	var pc=u.planta.find_custom(func(p):return p.k==5)
	ok(s.comercial(e,0,-1,Vector2i.ZERO,pc),"estação superior única")
	var id=s.Mercado.gerar(s,e,9,0)
	var c=s.ofertas[id]
	c.pg=30
	c.q=3
	ok(s.Ordem.aceitar(s,e,id),"contrato D+30")
	var viagem=false
	var salvo=false
	var subiu=false
	var teste=false
	for n in 24000:
		if c.estado!="Ativo":break
		u.vista=(n/30)%2
		if e.pat.equipe[2].has("subida"):subiu=true
		if c.fase=="Aguardando saída" and not teste:
			teste=true
			u.suspensa=true
			for j in 120:e.passo()
			ok(c.fase=="Aguardando saída" and not s.Ordem.autorizar(c,e),"suspensão")
			u.suspensa=false
			ok(not s.Ordem.autorizar(c,e),"sem pular validação")
			c.cliente_ok=false
			for j in 90:e.passo()
			ok(not c.partidas,"pendência")
			c.cliente_ok=true
		if c.get("financeiro_id",-1)>=0 and not salvo:
			ok(Save.gravar(e,"user://financeiro60.sav"),"salvar")
			e=Save.carregar("user://financeiro60.sav")
			s=e.cia
			c=s.ofertas[id]
			u=e.pat.unidades[0]
			salvo=true
		if c.fase=="Em rota":viagem=true
		ok(not s.xp,"XP parcial")
		e.passo()
	ok(c.estado=="Concluído" and teste and subiu and salvo and viagem,"viagem automática "+c.fase+" "+c.bloqueio)
	ok(c.get("analista",-1)==3 and c.emissor==2 and e.caixa.aberto()==c.receita and c.receita>0 and e.pat.equipe[3].andar==1,"parecer e contas a receber")
	ok(not s.Ordem.fechar(s,e,c) and s.xp==c.xp,"XP único")
	ok(s.adquirir(e,7,true),"Cubatão")
	var d=e.pat.unidades[7]
	d.central=0
	for k in [11,10,16,17,0]:ok(e.instalar(7,k),"estrutura remota")
	s.contratar(e,7,0)
	s.contratar(e,7,4)
	ok(E.remanejar(e,0,7,"frota",0) and e.frota.carros[0].unidade==-1,"trânsito de veículo")
	for n in 9000:e.passo()
	ok(e.frota.carros[0].unidade==7 and not T.fiscal(e,7),"central remota")
	var industrial=s.ofertas[s.Mercado.gerar(s,e,2,0)]
	industrial.q=3
	industrial.nivel=1
	industrial.conf=0
	industrial.prazo=800
	ok(s.Ordem.aceitar(s,e,industrial.id),"distribuição de insumos")
	e.visitar(0)
	for n in 39000:
		if not s.ativos:break
		e.passo()
	ok(industrial.estado=="Concluído" and industrial.emissor==2 and industrial.analista==3,"filial autônoma")
	u.vista=0
	ok(e.instalar(0,13),"arquivo")
	ok(E.remanejar(e,0,7,"item",u.planta.size()-1) and not u.equip[13] and not d.equip[13],"transferência em trânsito")
	for n in 9000:e.passo()
	ok(d.equip[13]==1 and not u.has("frete"),"transferência única")
	u.equip[9]=1
	u.planta.append({"k":9,"c":Vector2i(4,3)})
	u.valor+=350
	var valor=u.valor
	E.migrar(u,0)
	E.migrar(u,0)
	ok(u.mobiliario==350 and u.valor==valor and u.equip[9]==0,"investimento preservado")
	for cargos in [[],[8],[13],[8,13]]:
		var op=base(1)
		var cia=op.cia
		var filial=op.pat.unidades[0]
		filial.manual=cargos.is_empty()
		for cargo in cargos:cia.contratar(op,0,cargo)
		var ct=cia.ofertas["CT-00011"]
		ct.q=1
		ct.pg=0
		ct.antecipado=true
		var capital=op.saldo
		ok(cia.Ordem.aceitar(cia,op,ct.id),"aceite "+str(cargos))
		for n in 20000:
			if ct.estado!="Ativo":break
			if ct.fase=="Documentação" and 8 not in cargos:cia.Ordem.emitir(cia,op,ct)
			if ct.fase=="Aguardando saída" and 13 not in cargos:cia.Ordem.autorizar(ct,op)
			op.passo()
		ok(ct.estado=="Concluído" and op.saldo==capital+ct.receita-ct.custo and ct.adiantamento==ct.valor,"adiantamento único "+str(cargos))
		ok((ct.get("analista",-1)>=0)==(13 in cargos) and (ct.get("emissor",-1)>=0)==(8 in cargos),"responsáveis")
	print("Rede 060 | ",Time.get_ticks_msec()-inicio," ms | falhas ",erros.size())
	quit(int(erros.size()>0))
