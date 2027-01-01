extends SceneTree
const Op=preload("res://src/empresa.gd")
const S=preload("res://src/partida.gd")
const O=preload("res://src/ordem.gd")
const M=preload("res://src/mercado.gd")
const P=preload("res://src/patio.gd")
const A=preload("res://src/embarque.gd")
const F=preload("res://src/financeiro5.gd")
var falhas:=0
var saves:=0
var quadros:=0
var visto:={}
var amostra=A.new()
func ok(cond,nome):
	if not cond and not nome in visto:
		visto[nome]=true
		printerr("FALHA ",nome)
		falhas+=1

func novo():
	var e=Op.new()
	e.cia.iniciar_base(e,{"cidade":"Santos","logo":0,"cor":0,"fantasia":"Ensaios 05"},500000)
	e.cia.automatico=true
	return e
func unidade(e,i,t:int,n:=1,docas:=1):
	var s=e.cia
	ok(s.adquirir(e,i,i!=3),"imóvel "+str(i))
	ok(not e.pat.unidades[i].planta and not e.pat.unidades[i].volume,"vazio")
	ok(e.instalar(i,1),"porta paletes")
	s.contratar(e,i,8)
	s.contratar(e,i,13)
	for k in [10,16,17,5,7]:ok(e.instalar(i,k),"estrutura "+str(k))
	if not t:ok(e.instalar(i,15),"baia moto")
	if t>=5:
		for k in [6,3,12]:ok(e.instalar(i,k),"suporte")
		s.contratar(e,i,3)
	for j in docas:ok(e.instalar(i,0,Vector2i(2*j,5)),"doca %d"%j)
	if t==6 and not s.pesado(e,i):ok(e.instalar(i,8),"ampliação")
	if n>1:
		ok(e.instalar(i,18,Vector2i(7,2)),"niveladora")
		for l in n:
			ok(e.instalar(i,12,Vector2i(l+2,3)),"paleteira")
			s.contratar(e,i,10)
			s.contratar(e,i,8)
			s.contratar(e,i,13)
	for j in n:
		s.contratar(e,i,4)
		s.contratar(e,i,0)
		s.comprar_veiculo(e,i,t)
	ok(e.frota.carros.filter(func(v):return v.unidade==i).size()==n,"veículo "+str(t))
func pedido(e,q:int,modo:=0,pg:=0):
	var s=e.cia
	var id=M.gerar(s,e,9 if e.unidade==0 else 0,modo)
	var c=s.ofertas[id]
	c.q=q
	c.pg=pg
	var p=M.analisar(s,e,c)
	ok(O.aceitar(s,e,id),id+" "+str(p.faltas))
	return id
func recarga(e,motivo):
	var path="user://validacao-build5.sav"
	ok(S.gravar(e,path),"salvar "+motivo)
	var r=S.carregar(path)
	ok(r!=null,"restaurar "+motivo)
	if r:
		ok(var_to_bytes(S.dados(e))==var_to_bytes(S.dados(r)),"estado "+motivo)
		saves+=1
		return r
	return e
func integridade(e,c):
	var u=e.pat.unidades[c.unidade]
	var m=e.frota.MODELOS[P.tipo(e,c)]
	ok(c.carga.size()<=P.cabe(m,c),"capacidade")
	for id in c.ids:
		var n:int=int(id in u.volume)+int(c.mao_id==id)+c.carga.filter(func(p):return p.id==id).size()+int(e.produtos.itens[id].local in ["Entregue","Aguardando envio","Aguardando coleta","Aguardando conferência"])
		ok(n==1,"custódia "+str(n))
	if c.fase=="Em rota" and not c.coleta and c.modo!=2:ok(c.carga.size()==O.tamanho(c),"embarque incompleto")
	if c.baia>=0 and c.fase!="Reservada":
		var layers=amostra.desenhar(e,c)
		ok(layers.size()>0,"desenho")
		if c.fase in ["Carregando","Descarregando"]:
			var t=P.tipo(e,c)
			ok(layers.any(func(a):return a[0]=="mecanismos5" and a[3].position.y==160*t),"mecanismo")
			var caixas=layers.filter(func(a):return a[0].begins_with("volume")).size()
			if t>0:
				ok(caixas==c.carga.size()+int(c.mao_id>=0),"visual "+str(t))
				ok(layers.any(func(a):return a[0]=="lateral" and a[4]<0.2),"transparência")
			else:ok(caixas<=1,"baú")
		if c.fase=="Aguardando saída":ok(layers.any(func(a):return a[0] in ["moto_bau","bau_fechado"]),"fechado")
		quadros+=1
func veiculo(t:int,coleta:bool):
	var e=novo()
	unidade(e,0,t,1,int(t>0))
	if not e.frota.carros:return
	var q:=1 if not t else 5
	var id=pedido(e,q,3 if coleta else 0,2)
	var fases:=[]
	var c=e.cia.ofertas[id]
	if c.estado!="Ativo":return
	var mao:=false
	var saldo:int=e.saldo
	for iter in 25000:
		if c.estado!="Ativo":break
		if str(c.externo)+c.fase not in fases:
			fases.append(str(c.externo)+c.fase)
			fases.append(c.fase)
			e=recarga(e,c.fase);c=e.cia.ofertas[id]
		if not mao and c.mao_id>=0:
			mao=true
			e=recarga(e,c.fase)
			c=e.cia.ofertas[id]
		if iter%5==0:integridade(e,c)
		ok(e.cia.xp==0,"XP antecipado")
		e.passo()
	ok(mao and "Aproximação" in fases and "Em rota" in fases and c.estado=="Concluído" and c.entregue==q,"ciclo "+str(t)+str(fases))
	ok(e.cia.boletins.size()==1 and e.caixa.aberto()==c.receita and e.saldo==saldo and e.cia.xp==c.xp and c.xp>0,"faturamento")
	e=recarga(e,"encerrado")
	ok(not O.fechar(e.cia,e,e.cia.ofertas[id]) and e.cia.xp==c.xp,"idempotência")
	print(c.modelo," / ",c.titulo," / ",c.entregue," / XP ",c.xp)
	if t!=2 or coleta:return
	var f=F.new()
	ok(f.linhas(e).any(func(d):return d.ct==id and d.placa!="" and d.doc!="—"),"vínculos extrato")
	for k in 6:
		f.filtros[k]=1
		ok(f.linhas(e).all(func(d):return d.valor>0) or k!=5,"filtro")
		f.filtros[k]=0
	for n in 21603:e.passo()
	e=recarga(e,"virada")
	var cx=e.caixa
	ok(cx.aberto()==0 and cx.fechados.size()==1 and cx.fechados[0].vendas==c.receita,"fechamento")
	ok(cx.historico.filter(func(a):return a[2]=="Liquidação "+id).size()==1,"recebido uma vez")
	ok(cx.historico.filter(func(a):return a[2].begins_with("Tributos ")).size()==int(cx.fechados[0].tributos>0),"débito único")
	var soma:int=e.cia.perfil.capital
	for a in cx.historico:soma+=a[3]
	ok(soma==cx.saldo and f.valores(e).Recebido==c.receita,"saldo consolidado")
	ok(f.resumo(e).grupos.size()==1,"resultado por unidade")
	print("Liquidação D+2 e fechamento • caixa ",cx.saldo," • tributos ",cx.fechados[0].tributos)
func concorrencia():
	var e=novo()
	unidade(e,0,2,4,3)
	var u=e.pat.unidades[0]
	ok(not e.instalar(0,0,Vector2i(6,5)),"quarta doca")
	ok(not e.instalar(0,1,Vector2i(0,4)),"corredor")
	var d=P.locais(e,0)[0]
	for estado in ["Manutenção","Bloqueada","Disponível"]:
		P.alternar(e,0,d.x)
		ok(P.locais(e,0)[0].estado==estado,"estado "+estado)
	unidade(e,3,1,1,1)
	var filial=pedido(e,8)
	e.visitar(0)
	e.cia.automatico=false
	var ids:=[]
	for j in 4:ids.append(pedido(e,16,4 if j==3 else 0))
	var pico:=0
	var espera:=false
	var juntos:=false
	var prioridade:=""
	var usados:={}
	var pico_carga:=0
	for iter in 26000:
		if not e.cia.ativos:break
		if iter%10==0:
			# Consolidar o turno de recebimento antes de liberar o lote de expedições.
			var cf=e.cia.ofertas[filial]
			if cf.fase=="Documentação":O.emitir(e.cia,e,cf)
			if cf.fase=="Aguardando saída":O.autorizar(cf,e)
			if ids.all(func(ch):return e.cia.ofertas[ch].fase=="Documentação"):e.cia.automatico=true
			var a=P.servicos(e.cia,0)
			var loc=P.locais(e,0)
			var n:=0
			var carregando:=0
			var manobra:=0
			for c in a:
				if c.baia>=0 and c.fase!="Reservada":
					usados[c.baia]=true
					if not prioridade:prioridade=c.id
					n+=1
				if c.fase=="Carregando":carregando+=1
				if c.fase in P.MOVIMENTO:manobra+=1
				if c.fase in P.FILA:espera=true
			pico_carga=maxi(pico_carga,carregando)
			ok(e.cia.valida(e) and manobra<=1,"conflito de recursos")
			if n>pico:
				pico=n
				if n==3:
					juntos=filial in e.cia.ativos
					e=recarga(e,"3 docas e filial")
					e.visitar(3)
					ok(e.cia.atual(e).id==filial,"seleção da filial")
			if iter%150==0:e.proxima_unidade(1)
		e.passo()
	ok(pico==3 and pico_carga>=3 and espera and usados.size()==3 and juntos,"docas simultâneas")
	ok(prioridade==ids[3],"prioridade "+prioridade)
	ok(e.cia.concluidos==5 and e.cia.valida(e) and e.cia.boletins.size()==5,"cinco concluídos")
	for i in [0,3]:
		ok(P.locais(e,i).all(func(a):return a.estado=="Disponível"),"liberação")
		ok(e.pat.unidades[i].volume.is_empty(),"estoque final")
	print("Concorrência • docas ",pico," • cargas simultâneas ",pico_carga," • fila ",espera," • filiais ",juntos," • concluídos ",e.cia.concluidos)
func _initialize():
	var e=novo()
	var m=e.frota.MODELOS[0]
	for c in [{"kg":25,"m3":0.01},{"kg":2,"m3":0.25},{"kg":2,"m3":0.05,"dim":Vector3(1,0.1,0.1)}]:ok(P.cabe(m,c)==0,"moto incompatível")
	for j in 7:
		veiculo(j,false)
		veiculo(j,true)
	concorrencia()
	print("Quadros ",quadros," | recargas ",saves," | falhas ",falhas)
	quit(int(falhas>0))

