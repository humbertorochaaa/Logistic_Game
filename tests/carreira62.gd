extends SceneTree
const Empresa=preload("res://src/empresa.gd")
const Save=preload("res://src/partida.gd")
var erros=[]
func ok(v,n):
	if not v:
		erros.append(n)
		printerr("FALHA ",n)
func _initialize():
	var e=Empresa.new()
	var s=e.cia
	s.iniciar(e,{"fantasia":"Maré Sul","cor":3,"logo":1,"cidade":"Santos","secundaria":7},10500)
	ok(e.mapa.cd.size()==41 and not e.frota.carros and not e.pat.unidades and s.nivel==1,"fundação")
	ok(s.adquirir(e,14,false),"aluguel compacto")
	for a in [[0,3,5],[22,0,0],[12,6,2],[16,1,2],[17,5,3]]:
		ok(e.instalar(14,a[0],Vector2i(a[1],a[2])),"instalar "+str(a))
	s.contratar(e,14,0)
	s.contratar(e,14,8)
	s.comprar_veiculo(e,14,6)
	ok(e.pat.equipe.size()==1 and not e.frota.carros and not s.xp,"bloqueio de especialidades e pesados")
	for minutos in [37.5,75.0,112.5]:
		s.perfil.gestao62.minutos={37.5:60,75.0:120,112.5:180}[minutos]
		ok(s.P62.minutos_dia(s)==minutos,"duração real")
		for v in [1,5,10]:ok(is_equal_approx(s.P62.ritmo(s,v)*minutos*60.0/v,e.caixa.DIA),"relógio "+str(v))
	s.perfil.gestao62.minutos=120
	var caixa=e.saldo
	var c=s.ofertas.values().filter(func(o):return o.modo==1 and o.nivel==1)[0]
	print("Inicial ",caixa," ",c.id," ",s.Mercado.analisar(s,e,c).faltas)
	if not s.Ordem.aceitar(s,e,c.id):quit(1);return
	var fases=[]
	for i in 38000:
		if not c.fase in fases:
			fases.append(c.fase)
			if c.fase=="Guarda":
				ok(c.ids.all(func(id):return e.produtos.itens[id].has("vaga62")),"endereços físicos")
				ok(not s.Ordem.fechar(s,e,c),"fechamento antecipado")
			print(e.tempo," ",c.fase," ",c.bloqueio)
		if c.fase=="Documentação":s.Ordem.emitir(s,e,c)
		e.passo()
		if not s.ativos:break
		if s.xp>0:ok(false,"XP prematuro");break
	print(c.estado," ",c.fase," ",c.bloqueio," ",e.saldo," ",s.xp)
	ok(c.estado=="Concluído" and e.saldo>caixa and s.xp>0 and c.get("retirada_ok",false),"guarda remunerada")
	ok(not s.Ordem.fechar(s,e,c) and not e.pat.unidades[14].volume and s.xp==c.xp,"conciliação única")
	ok(Save.gravar(e,"user://teste62.sav"),"gravar operação")
	var l=Save.carregar("user://teste62.sav")
	ok(l and l.cia.xp==s.xp and l.saldo==e.saldo and l.mapa.cd.size()==41,"restaurar progresso")
	estrutura(e)
	risco()
	distribuir()
	print("Carreira 062 | falhas ",erros.size())
	quit(int(not erros.is_empty()))

func estrutura(e):
	var s=e.cia
	var u=e.pat.unidades[14]
	var p=Vector2i(8,0)
	ok(e.reposicionar(1,Vector2i(5,0),1),"rotação 90 graus")
	ok(not e.instalar(14,5,Vector2i(5,0)) and not e.reposicionar(1,Vector2i(8,0),2),"colisão e limites")
	ok(not e.Planta.piso(u,p) and not e.instalar(14,8),"expansão bloqueada")
	s.nivel=6
	ok(e.instalar(14,8) and not e.Planta.piso(u,p) and not e.instalar(14,8),"obra e intertravamento")
	for j in 370:e.passo()
	ok(e.Planta.piso(u,p) and not e.Planta.piso(u,p+Vector2i(0,2)) and e.instalar(14,5,p,1),"piso útil e nova instalação")
	s.nivel=2
	Save.gravar(e,"user://obra62.sav")
	var l=Save.carregar("user://obra62.sav")
	ok(l and l.Planta.piso(l.pat.unidades[14],p) and l.pat.unidades[14].planta[1].r==1,"persistência da obra e giro")
	var antes=e.saldo
	s.nivel=7
	s.comprar_veiculo(e,14,1,false,true)
	ok(e.frota.carros.size()==1 and e.frota.carros[0].divida==0 and e.saldo<antes,"locação de utilitário")

func risco():
	var e=Empresa.new()
	var s=e.cia
	s.iniciar(e,{"cidade":"Santos"},300000)
	s.nivel=12
	var d=s.perfil.gestao62
	var r=s.P62.Risco
	var c={"id":"TESTE","estado":"Ativo","ids":[1,2,3,4,5,6],"unidade":0,"veiculo":-1,"cliente":1,"regiao62":0,"valor":3000,"declarado":20000}
	var dia=r.prob(e,c,0,10,-1,false)
	ok(dia>0 and is_equal_approx(1.5*dia,r.prob(e,c,0,10,-1,true)),"multiplicador noturno")
	var inicial=r.cotar(e,0,1).mensal
	ok(r.registrar(e,c,1,"Extravio") and e.saldo==280000,"perda integral sem seguro")
	var caro=r.cotar(e,0,1).mensal
	ok(caro>inicial and r.assinar(e,0,1),"histórico sem cobertura e contratação")
	var saldo=e.saldo
	ok(not r.assinar(e,0,3) and not r.registrar(e,c,1,"Extravio") and saldo==e.saldo,"sem retroação ou pagamentos repetidos")
	r.registrar(e,c,2,"Extravio")
	ok(e.saldo==saldo-20000,"aceite anterior à apólice")
	c.police62=r.vigente(e)
	saldo=e.saldo
	r.registrar(e,c,3,"Extravio")
	ok(e.saldo==saldo-2000 and d.eventos.back().pago==18000,"franquia")
	c.declarado=80000
	r.registrar(e,c,4,"Extravio")
	ok(d.eventos.back().pago==0 and not d.apolice.restante,"limite agregado")
	ok(d.apolice.mensal==caro and r.cotar(e,0,1).mensal>caro,"vigência sem reajuste")
	e.caixa.dia=45
	var medio=r.cotar(e,0,1).mensal
	e.caixa.dia=91
	ok(not r.vigente(e) and inicial<medio and r.cotar(e,0,1).mensal==inicial,"recuperação gradual e vencimento")
	s.adquirir(e,14,false)
	var normal=r.cotar(e,0,1).mensal
	d.regioes[0]=1.95
	ok(r.cotar(e,0,1).mensal>normal,"risco regional")
	print("Seguro mensal • ",inicial," / perdas ",caro," / 45 dias ",medio," / região ",r.cotar(e,0,1).mensal)

func distribuir():
	var e=Empresa.new()
	var s=e.cia
	s.iniciar(e,{"cidade":"Santos"},300000)
	s.nivel=26
	s.adquirir(e,14,false)
	var u=e.pat.unidades[14]
	for a in [[0,3,5],[22,0,0],[10,2,0],[16,3,2],[5,7,0],[5,7,2],[17,3,4],[12,6,1]]:
		ok(e.instalar(14,a[0],Vector2i(a[1],a[2])),"estrutura B2C "+str(a))
	for k in [0,4,8,13]:s.contratar(e,14,k)
	u.manual=false
	s.comprar_veiculo(e,14,1)
	var c=s.ofertas[s.Mercado.gerar(s,e,1,2)]
	ok(not s.Ordem.aceitar(s,e,c.id),"sem esteira")
	ok(e.instalar(14,2,Vector2i(1,2)) and u.linha62==1,"conexão de esteira")
	ok(e.reposicionar(8,Vector2i(1,2),2) and not u.linha62 and e.reposicionar(8,Vector2i(1,2),0) and u.linha62==1,"reconectar saída")
	print("B2C ",s.Mercado.analisar(s,e,c).faltas)
	ok(s.Ordem.aceitar(s,e,c.id),"aceite B2C")
	if not s.ativos:return
	var estados:=[]
	for j in 68000:
		if not c.fase in estados:estados.append(c.fase)
		if c.fase=="Entrega" and c.t<0.02:e.aleatorio.seed=212
		e.passo()
		if not s.ativos:break
		if s.xp:ok(false,"XP por parada");break
	print(estados," ",c.estado," ",c.bloqueio," ",c.motivo)
	ok(c.estado=="Concluído" and c.recibos.size()==2 and c.recibos.values()[0].local!=c.recibos.values()[1].local and c.retorno==0,"endereços individuais e retorno")
	ok(e.pat.equipe[2].has("assento62") and e.pat.equipe[3].has("assento62"),"estações fiscal e financeira")
