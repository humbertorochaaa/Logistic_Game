extends "res://tests/build5.gd"

func _initialize():
	var e=novo()
	var s=e.cia
	s.automatico=false
	unidade(e,0,2)
	var u=e.pat.unidades[0]
	var x=P.locais(e,0)[0].x
	var oferta=M.gerar(s,e,9,0)
	P.configurar(e,0,x)
	ok(not O.aceitar(s,e,oferta),"somente recebimento")
	P.configurar(e,0,x)
	ok(not O.aceitar(s,e,oferta),"somente expedição")
	P.configurar(e,0,x)
	P.alternar(e,0,x)
	ok(not O.aceitar(s,e,oferta),"manutenção")
	P.alternar(e,0,x)
	P.alternar(e,0,x)
	u.equip[10]=0
	ok(not O.aceitar(s,e,oferta),"sem conferência")
	u.equip[10]=1
	ok(e.instalar(0,0,Vector2i(2,5)) and P.locais(e,0).size()==2,"ampliação pátio")
	s.contratar(e,0,1)
	s.contratar(e,0,2)
	var id=pedido(e,5)
	var c=s.ofertas[id]
	var antes=e.saldo
	ok(not c.ids and not u.volume and not O.fechar(s,e,c),"sem mercadoria")
	ok(not e.caixa.faturar(id,999,0,0) and e.saldo==antes and not s.xp,"fatura antecipada")
	var checados:=[]
	for n in 24000:
		if c.estado!="Ativo":break
		if c.fase not in checados:
			checados.append(c.fase)
			match c.fase:
				"Envio programado":
					O.emitir(s,e,c)
					ok(not c.docs and not O.embarcar(e,c,c.ids[0]) and not u.volume,"ainda no cliente")
				"Descarregando":
					ok(c.remessa.chegou and c.estacionado and c.carga.size()==5,"chegada externa")
					e.pat.equipe[c.aux].afastado=1
					for k in 40:e.passo()
					ok(c.carga.size()==5 and c.mao_id<0,"ausência auxiliar")
					e.pat.equipe[c.aux].afastado=0
				"Separação":
					e.passo()
					ok(c.aux>=0 and e.pat.equipe[c.aux].cargo==2,"separador designado")
				"Conferência":ok(c.conferente>=0 and not u.volume and c.pendentes.size()==5,"sem entrada antecipada")
				"Documentação":
					ok(u.volume.size()==5 and not c.externo and c.conferidos.size()==5,"estoque conferido")
					O.emitir(s,e,c)
				"Carregando":
					c.estacionado=false
					c.t=5
					O.manusear(e,c,u,false)
					ok(not c.carga and c.mao_id<0 and u.volume.size()==5,"fora da doca")
					c.estacionado=true
					var prova=c.conferidos[c.ids[0]]
					c.conferidos.erase(c.ids[0])
					O.manusear(e,c,u,false)
					ok(not c.carga and c.mao_id<0 and u.volume.size()==5,"sem conferência do volume")
					c.conferidos[c.ids[0]]=prova
					c.t=0
				"Aguardando saída":
					for teste in [["litros",0],["estacionado",false],["baia",-1],["motorista",-1],["docs",[]],["carga",[]],["carga",c.carga.slice(1)],["via",[]],["alvo_via",-1],["prazo",0]]:
						var anterior=c[teste[0]]
						c[teste[0]]=teste[1]
						ok(not O.autorizar(c,e) and not c.partidas,"bloqueio "+teste[0])
						c[teste[0]]=anterior
					ok(O.autorizar(c,e),"saída regular")
				"Em rota":
					var instante=c.t
					c.fase="Conciliação"
					c.t=3
					ok(not O.fechar(s,e,c) and not s.xp and e.saldo==antes,"sem entrega")
					c.fase="Em rota"
					c.t=instante
				"Entrega":
					var pos=c.posicao
					c.posicao+=Vector2(55,34)
					e.passo()
					ok(not O.chegou(e,c) and c.entregue==0,"destino incorreto")
					c.posicao=pos
				"Conciliação":
					var rec=c.recibos
					c.recibos={}
					c.t=3
					ok(not O.fechar(s,e,c) and not s.xp,"sem recibos")
					c.recibos=rec
		e.passo()
	ok(c.estado=="Concluído" and c.xp>0 and c.recibos.size()==5 and e.saldo>antes and s.xp==c.xp,"ciclo válido")
	print("Fluxo observado ",checados)
	var rt=recarga(e,"pagamento")
	ok(not rt.caixa.faturar(id,100,0,0) and not O.fechar(rt.cia,rt,rt.cia.ofertas[id]) and rt.saldo==e.saldo and rt.cia.xp==s.xp,"duplicação")
	ok(s.adquirir(e,3,false) and e.unidade==3,"segunda filial")
	var local=M.gerar(s,e,0,0)
	ok(P.minimo(e,3).size()>=6 and not O.aceitar(s,e,local) and not P.locais(e,3),"galpão vazio independente")
	var guarda=novo()
	var g=guarda.cia
	ok(g.adquirir(guarda,0,false),"depósito")
	for k in [11,16,10,0,9,5,7]:ok(guarda.instalar(0,k),"recepção sem frota")
	g.contratar(guarda,0,0)
	g.contratar(guarda,0,8)
	var servico=pedido(guarda,3,1)
	var arm=g.ofertas[servico]
	for n in 16000:
		if arm.estado!="Ativo":break
		guarda.passo()
	ok(not guarda.frota.carros and arm.estado=="Concluído" and arm.guarda_ok,"armazenagem sem frota")
	print("Cadeia 051 | falhas ",falhas)
	quit(int(falhas>0))

