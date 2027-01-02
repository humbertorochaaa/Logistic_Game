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
				verificar(l and l.cia.P62.minutos_dia(l.cia)==75,"recarga conserva o dia padrão")
				if not l:break
				e=l
				s=e.cia
				u=e.pat.unidades[14]
				c=s.ofertas[ct]
				salvo=true
		if c.fase=="Documentação":s.Ordem.emitir(s,e,c)
		if c.fase=="Guarda" and not mudou:
			verificar(A.buscar(u,"CH-001").ids==c.ids,"volume certo")
			var outra=s.ofertas.values().filter(func(v):return s.Mercado.diaria(v))[0]
			verificar(s.Mercado.analisar(s,e,outra).faltas.is_empty(),"outro contrato durante a guarda")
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
	segunda_doca()
	await simultaneos()
	vertical()
	await relogio()
	print("Armazenagem | falhas ",erros)
	quit(int(erros>0))

func segunda_doca():
	var e=empresa()
	var s=e.cia
	var u=e.pat.unidades[14]
	verificar(e.instalar(14,12,Vector2i(6,2)),"paleteira na doca")
	var c=s.ofertas.values().filter(func(v):return s.Mercado.diaria(v))[0]
	verificar(s.Ordem.aceitar(s,e,c.id),"aceite antes da segunda doca")
	for k in 25000:
		if c.transporte and c.transporte.passo==5:break
		e.passo()
	if not c.transporte:verificar(false,"descarga para testar a obra");return
	var antes=c.duplicate(true)
	var saldo=e.saldo
	var inicial=s.Patio.locais(e,14)[0]
	verificar(inicial.ct==c.id and inicial.x==c.baia,"vínculo original")
	verificar(not e.instalar(14,0,Vector2i(4,5)) and not e.instalar(14,0,Vector2i(0,4)),"sobreposição ou fora da fachada")
	verificar(not s.comercial(e,14,-1,Vector2i.ZERO,0) and not e.reposicionar(0,Vector2i(0,5)),"proteger doca em uso")
	verificar(e.saldo==saldo and u.equip[0]==1,"recusas sem débito")
	verificar(not e.instalar(14,0,Vector2i(0,5)) and "passagem" in e.ultimo_resultado,"preservar passagem da paleteira")
	var nova:=Vector2i(6,5)
	verificar(e.instalar(14,0,nova),"segunda doca durante a descarga • "+e.ultimo_resultado)
	var docas=s.Patio.locais(e,14)
	verificar(docas.size()==2 and docas[1].ct=="" and docas[0].ct==c.id and docas[0].x==inicial.x,"baia em uso preservada")
	verificar(c==antes and A.capacidade(e,14).reservadas==1,"contrato, equipamento e reserva inalterados")
	verificar(not e.instalar(14,0,Vector2i(0,5)) and "Limite de docas" in e.ultimo_resultado,"limite da fachada")
	verificar(e.saldo==saldo-s.cfg.itens[0][1],"cobrança única da segunda doca")
	verificar(Save.gravar(e,"user://segunda_doca.sav"),"salvar obra")
	e=Save.carregar("user://segunda_doca.sav")
	if not e:verificar(false,"recuperar partida com duas docas");return
	s=e.cia
	c=s.ofertas[antes.id]
	verificar(s.Patio.locais(e,14).size()==2 and c.transporte==antes.transporte,"recuperar docas e transporte")
	var usou_nova:=false
	for n in 110000:
		if not s.ativos:break
		if c.fase=="Documentação":s.Ordem.emitir(s,e,c)
		if c.get("retirando",false) and c.baia==docas[1].x:usou_nova=true
		e.passo()
	verificar(usou_nova and c.estado=="Concluído" and c.recibos.size()==c.q and s.valida(e),"retirada na nova doca")
	print("Segunda doca • ",c.estado," • retirada na nova doca ",usou_nova)

func simultaneos():
	var e=empresa()
	var s=e.cia
	verificar(e.instalar(14,12,Vector2i(6,2)) and e.instalar(14,22,Vector2i(1,0)),"duas posições, uma paleteira")
	var j=Jogo.new()
	root.add_child(j)
	j.set_process(false)
	j.salvar_ao_sair=false
	j.restaurar(e)
	var h=j.hud
	tecla(j,KEY_1)
	h.acao("buscar62")
	await atualizar(j)
	var primeiro=s.ofertas[h.alvo4]
	botao(j,"aceitar4")
	for k in 25000:
		if primeiro.transporte:break
		e.passo()
	verificar(primeiro.transporte and primeiro.aux==0,"auxiliar em serviço no segundo aceite")
	h.acao("buscar62")
	await atualizar(j)
	verificar(h.menu=="Contratos" and h.filtro==0 and h.ids4.size()>=2,"outras propostas acessíveis")
	if h.ids4.size()<2:return
	var segundo=s.ofertas[h.alvo4]
	var terceiro=s.ofertas[h.ids4[1]]
	var grande=segundo.duplicate(true)
	grande.q=17
	verificar(s.Mercado.analisar(s,e,grande).faltas.size()>0,"reserva anterior impede lote maior")
	botao(j,"aceitar4")
	var d=A.capacidade(e,14)
	verificar(s.ativos.size()==2 and d.reservadas==2 and d.disponivel==0,"sem duplicar reservas")
	tecla(j,KEY_C)
	await atualizar(j)
	verificar(h.ids4.is_empty() and h.botoes.has("bloqueados"),"lotação visível no painel")
	botao(j,"bloqueados")
	await atualizar(j)
	verificar(terceiro.id in h.ids4,"oferta bloqueada por lotação")
	var saldo=e.saldo
	verificar(not s.Ordem.aceitar(s,e,terceiro.id) and e.saldo==saldo,"lotação sem cobrança")
	verificar(Save.gravar(e,"user://fila_chao.sav"),"salvar equipe compartilhada")
	e=Save.carregar("user://fila_chao.sav")
	j.restaurar(e)
	s=e.cia
	tecla(j,KEY_1)
	primeiro=s.ofertas[primeiro.id]
	segundo=s.ofertas[segundo.id]
	verificar(s.ativos.size()==2 and primeiro.paletes[0].endereco!=segundo.paletes[0].endereco,"recuperar endereços distintos")
	var juntos:=false
	var fila:=false
	var liberou:=false
	for k in 120000:
		if not s.ativos:break
		if primeiro.transporte and segundo.transporte or primeiro.aux>=0 and segundo.aux>=0:
			verificar(false,"uso duplo de máquina ou auxiliar")
			break
		if segundo.fase=="Fila" and primeiro.baia>=0:fila=true
		if not juntos and primeiro.fase=="Guarda" and segundo.fase=="Guarda":
			juntos=true
			verificar(A.capacidade(e,14).ocupadas==2 and not s.Ordem.aceitar(s,e,terceiro.id),"ocupação simultânea")
		if not liberou and juntos and A.capacidade(e,14).disponivel==1:
			liberou=true
			verificar(s.Mercado.analisar(s,e,s.ofertas[terceiro.id]).faltas.is_empty(),"vaga liberada volta ao mercado")
		if h.decisao_pendente62():h.acao("agir")
		e.passo()
	verificar(juntos and fila and liberou,"fila, guarda simultânea e nova oferta")
	verificar(s.concluidos==2 and s.falhas==0 and s.valida(e) and A.capacidade(e,14).disponivel==2,"dois encerramentos independentes")
	print("Armazenagem simultânea • ",primeiro.estado," / ",segundo.estado," • fila ",fila," • guarda conjunta ",juntos)
	j.queue_free()
	await process_frame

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
		for n in 180:j._process(1.0/60.0)
		verificar(absf(j.op.tempo-antes-a[1]/12.5)<=j.op.PASSO+0.0001,"tempo "+str(a))
	tecla(j,KEY_SPACE)
	var pausa=j.op.tempo
	for n in 60:j._process(1.0/60.0)
	verificar(j.op.tempo==pausa,"pausa")
	j.hud.acao("loja")
	await atualizar(j)
	botao(j,"posicoes")
	await atualizar(j)
	verificar(j.hud.menu=="Armazenagem","painel")
	var e=empresa()
	e.instalar(14,12,Vector2i(6,2))
	var c=e.cia.ofertas.values().filter(func(v):return e.cia.Mercado.diaria(v))[0]
	verificar(e.cia.Ordem.aceitar(e.cia,e,c.id),"contrato para verificar animação")
	j.restaurar(e)
	tecla(j,KEY_1)
	for n in 20000:
		if c.fase=="Aproximação":break
		e.passo()
	var antes_m:float=c.t
	e.passo()
	verificar(c.fase=="Aproximação" and is_equal_approx(c.t-antes_m,e.PASSO*1.125),"manobra acelerada")
	for n in 20000:
		if c.transporte and c.transporte.passo==1 and c.transporte.tempo>0:break
		e.passo()
	if not c.transporte:verificar(false,"sem transporte para animar");return
	var tr=c.transporte
	var antes_t:float=tr.tempo
	var pos:float=j.mapa.progresso_palete(c)
	j._process(0.125)
	var parcial:float=j.mapa.progresso_palete(c)
	verificar(parcial>pos and tr.tempo==antes_t,"interpolar sem alterar a carga")
	tecla(j,KEY_SPACE)
	j._process(0.25)
	verificar(j.mapa.progresso_palete(c)==parcial,"pausar animação entre passos")
	tecla(j,KEY_5)
	j._process(0.14)
	verificar(is_equal_approx(tr.tempo-antes_t,e.PASSO*1.125) and j.mapa.progresso_palete(c)>parcial,"retomar no novo ritmo")
	verificar(not e.pat.unidades[14].volume,"animação não antecipa entrega")
