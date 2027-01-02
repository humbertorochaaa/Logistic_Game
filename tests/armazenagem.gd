extends "res://tests/interface4.gd"
const Empresa=preload("res://src/empresa.gd")
const Save=preload("res://src/partida.gd")
const A=preload("res://src/armazenagem.gd")
var erros:=0

func verificar(teste,motivo):
	if not teste:
		erros+=1
		printerr("FALHA • ",motivo)

func empresa():
	var e=Empresa.new()
	var s=e.cia
	s.iniciar(e,{"cidade":"Santos","cor":1,"logo":0,"fantasia":"Estuário"},10500)
	s.adquirir(e,14,false)
	for a in [[0,3,5],[16,1,2],[17,5,3],[22,0,0]]:
		verificar(e.instalar(14,a[0],Vector2i(a[1],a[2])),str(a))
	s.contratar(e,14,0)
	return e

func seguir():
	var e=empresa()
	var s=e.cia
	var u=e.pat.unidades[14]
	var c=s.ofertas.values().filter(func(v):return s.Mercado.diaria(v))[0]
	var ct=c.id
	verificar(A.capacidade(e,14).disponivel==0 and not s.Ordem.aceitar(s,e,ct),"sem máquina")
	verificar(e.instalar(14,12,Vector2i(6,2)),"paleteira no nível 1")
	for cel in [Vector2i.ZERO,Vector2i(0,1),Vector2i(3,5),Vector2i(6,4),Vector2i(1,2),Vector2i(5,3)]:
		verificar(not e.instalar(14,22,cel),"colisão, doca ou manobra "+str(cel))
	verificar(A.capacidade(e,14).disponivel==1 and A.vagas(u)[0].nivel==0,"capacidade de piso")
	var grande=c.duplicate(true)
	grande.q=17
	verificar(s.Mercado.analisar(s,e,grande).faltas.size()>0,"17 volumes exigem duas vagas")
	verificar(e.instalar(14,22,Vector2i(1,0)),"ampliar")
	verificar(s.Ordem.aceitar(s,e,ct),"aceite")
	verificar(A.capacidade(e,14).reservadas==1 and not u.volume and not c.ids,"reserva sem mercadoria")
	var salvo:=false
	var mudou:=false
	var terminou:=false
	var etapas:=[]
	for passo in 110000:
		if not s.ativos:break
		if c.mao_id!=-1:verificar(false,"carga manual");break
		if c.transporte:
			var t=c.transporte
			if t.acao not in etapas:etapas.append(t.acao)
			if t.k!=12 or c.paleteiro!=0:verificar(false,"operador e paleteira");break
			if t.acao=="guardar" and t.passo<7 and u.volume:verificar(false,"estoque antes da entrega");break
			if t.acao=="mudar" and t.passo==5 and not salvo:
				verificar(not A.capacidade(e,14).ocupadas and A.capacidade(e,14).reservadas==2,"palete no equipamento")
				verificar(Save.gravar(e,"user://em_movimento.sav"),"salvar em rota")
				var l=Save.carregar("user://em_movimento.sav")
				verificar(l and l.cia.ofertas[ct].transporte==t,"restaurar trajeto")
				if not l:break
				e=l
				s=e.cia
				u=e.pat.unidades[14]
				c=s.ofertas[ct]
				salvo=true
		if c.fase=="Documentação":s.Ordem.emitir(s,e,c)
		if c.fase=="Guarda" and not mudou:
			verificar(A.buscar(u,"CH-001").ids==c.ids,"volume certo")
			verificar(not e.reposicionar(3,Vector2i(3,0)) and not s.comercial(e,14,-1,Vector2i.ZERO,3),"não remover ocupada")
			verificar(A.mover_para(e,14,"CH-001","CH-002"),"reorganizar")
			verificar(A.buscar(u,"CH-001").palete!="","sem teletransporte")
			mudou=true
		if mudou and not c.has("mudanca") and not terminou:
			verificar(A.buscar(u,"CH-002").ids==c.ids and not A.protegido(u.planta[3]),"baixa física")
			verificar(s.comercial(e,14,-1,Vector2i.ZERO,3),"reduzir após retirada")
			terminou=true
		e.passo()
	verificar(terminou and salvo and c.estado=="Concluído" and c.recibos.size()==c.q,"fechar após recarga")
	verificar(etapas==["descarregar","guardar","mudar","separar","embarcar"],"etapas "+str(etapas))
	verificar(not u.volume and A.capacidade(e,14).disponivel==1,"liberar vaga")
	print("Movimentação ",etapas," • ",c.estado)
	vertical()
	await relogio()
	print("Armazenagem | falhas ",erros)
	quit(int(erros>0))

func vertical():
	var e=empresa()
	var s=e.cia
	var u=e.pat.unidades[14]
	s.nivel=22
	e.caixa.movimentar("Capital de ensaio",40000)
	e.saldo=e.caixa.saldo
	for a in [[12,6,2],[1,2,0],[6,7,0]]:
		verificar(e.instalar(14,a[0],Vector2i(a[1],a[2])),str(a))
	var d=A.capacidade(e,14)
	verificar(d.chao==1 and d.vertical==6 and d.fisica==7 and d.disponivel==3 and d.inacessiveis==4,"bases e altura")
	verificar(e.instalar(14,19,Vector2i(7,1)),"elétrica")
	s.contratar(e,14,10)
	verificar(A.capacidade(e,14).disponivel==3,"elétrica sem elevação")
	verificar(e.instalar(14,3,Vector2i(5,0)),"empilhadeira")
	verificar(A.capacidade(e,14).disponivel==3,"sem operador")
	s.contratar(e,14,3)
	verificar(A.capacidade(e,14).disponivel==7 and not A.capacidade(e,14,1300).disponivel,"altura e peso")
	var c=s.ofertas.values().filter(func(v):return s.Mercado.diaria(v))[0]
	verificar(s.Ordem.aceitar(s,e,c.id),"operação mista")
	var topo=A.vagas(u).back()
	var subiu:=false
	var pediu:=false
	for j in 95000:
		if not s.ativos:break
		if c.fase=="Documentação":s.Ordem.emitir(s,e,c)
		if c.fase=="Guarda" and not pediu:
			verificar(not s.comercial(e,14,1,Vector2i.ZERO,3),"bloquear conversão ocupada")
			pediu=A.mover_para(e,14,"CH-001",topo.id)
			if not pediu:break
		if c.transporte and c.transporte.acao=="mudar" and c.transporte.k!=3:verificar(false,"elevação sem empilhadeira");break
		if pediu and not c.has("mudanca") and not subiu:
			subiu=topo.ids==c.ids
			verificar(s.comercial(e,14,1,Vector2i.ZERO,3),"converter após esvaziar")
		e.passo()
	verificar(subiu and c.estado=="Concluído","retirada do topo")
	print("Misto • ",d," • ",c.estado)

func relogio():
	var j=Jogo.new()
	root.add_child(j)
	j.set_process(false)
	j.salvar_ao_sair=false
	j.cadastro()
	j.hud.acao("fundar")
	j.hud.acao("alugar4")
	await atualizar(j)
	for a in [[KEY_1,1],[KEY_5,5],[KEY_0,10],[KEY_2,5],[KEY_4,10]]:
		tecla(j,a[0])
		verificar(j.hud.velocidade==a[1],"atalho "+str(a))
		var antes=j.op.tempo
		for n in 60:j._process(1.0/60.0)
		verificar(absf(j.op.tempo-antes-a[1]/60.0)<=j.op.PASSO+0.0001,"tempo "+str(a))
	tecla(j,KEY_SPACE)
	var pausa=j.op.tempo
	for n in 60:j._process(1.0/60.0)
	verificar(j.op.tempo==pausa,"pausa")
	j.hud.acao("loja")
	await atualizar(j)
	botao(j,"posicoes")
	await atualizar(j)
	verificar(j.hud.menu=="Armazenagem","painel")
