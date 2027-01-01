extends SceneTree
const Op=preload("res://src/empresa.gd")
const Save=preload("res://src/partida.gd")
const M=preload("res://src/mercado.gd")
const O=preload("res://src/ordem.gd")
var falhas:=0
var parciais:=0
var recargas:=0
var perfil={"nome":"Ensaio","fantasia":"Maré de teste","cidade":"Santos","logo":0,"cor":0,"dono":"Teste","codigo":"FIC-04"}
func ok(v,t):
	if not v:
		printerr("FALHA ",t)
		falhas+=1
func criar(capital:=125000):
	var e=Op.new()
	e.cia.iniciar_base(e,perfil,capital)
	ok(e.unidade==-1 and e.pat.unidades.is_empty() and e.pat.equipe.is_empty() and e.frota.carros.is_empty() and e.produtos.itens.is_empty() and not e.cia.ativos,"fundação")
	ok(e.cia.adquirir(e,0,true),"compra")
	ok(not e.pat.unidades[0].planta and not e.pat.unidades[0].volume,"estrutura vazia")
	ok(e.instalar(0,11,Vector2i(1,0)),"instalação")
	for k in [10,16,17,0,5,7]:ok(e.instalar(0,k),"estrutura")
	e.cia.contratar(e,0,0)
	e.cia.contratar(e,0,4)
	e.cia.contratar(e,0,8)
	e.cia.contratar(e,0,13)
	e.cia.comprar_veiculo(e,0,1)
	e.cia.automatico=true
	return e
func recarregar(e):
	var path:="user://ensaio-04.sav"
	ok(Save.gravar(e,path),"gravar")
	var v=Save.carregar(path)
	if not v:
		ok(false,"restaurar")
		return e
	ok(var_to_bytes(Save.dados(v))==var_to_bytes(Save.dados(e)),"estado após restauração")
	recargas+=1
	return v
func rodar(e,id,recarga:=false):
	var xp=e.cia.xp
	ok(O.aceitar(e.cia,e,id),id+" não iniciou "+str(M.analisar(e.cia,e,e.cia.ofertas[id]).faltas))
	ok(not O.aceitar(e.cia,e,id),"duplicação")
	var c=e.cia.ofertas[id]
	var trecho:=""
	for j in 180000:
		if c.estado!="Ativo":break
		if c.fase in ["Carregando","Descarregando","Aguardando saída"]:
			ok(e.frota.ver_interior(),"baú")
		if c.entregue>0:
			parciais+=1
			if e.cia.xp!=xp:ok(false,"XP parcial");break
		if recarga and trecho!=c.fase:
			trecho=c.fase
			e=recarregar(e)
			c=e.cia.ofertas[id]
		e.passo()
	ok(c.estado=="Concluído" and e.cia.xp==xp+c.xp and c.xp>0 and c.entregue==c.q and c.delta>=0,c.id+" "+c.get("motivo",""))
	var saldo=e.saldo
	ok(not O.fechar(e.cia,e,c) and e.saldo==saldo and e.cia.xp==xp+c.xp,"fechamento duplo")
	if recarga:e=recarregar(e)
	return e
func _initialize():
	var e=criar()
	var s=e.cia
	var iniciais=[]
	for c in s.ofertas.values():
		if not M.analisar(s,e,c).faltas:iniciais.append(c.id)
	print("Disponíveis ",iniciais)
	ok(iniciais.size()>=2,"opções")
	if not iniciais:quit(1);return
	e=rodar(e,iniciais[1],true)
	for j in 12:
		if e.cia.nivel>=2:break
		var id=""
		for c in e.cia.ofertas.values():
			if c.estado=="Oferta" and not M.analisar(e.cia,e,c).faltas and c.cliente in [9,13]:
				id=c.id
				break
		if id=="":id=M.gerar(e.cia,e,9,4)
		e=rodar(e,id)
	s=e.cia
	print("Nível ",s.nivel," • ",s.xp," XP • ",s.concluidos," contratos • ",parciais," verificações • ",recargas," recargas")
	ok(s.nivel>=2 and parciais>0,"progressão")
	var xp=s.xp
	for motivo in ["Rescisão","Prazo excedido","Extravio","Avaria"]:
		var id=M.gerar(s,e,9,4)
		ok(O.aceitar(s,e,id),"aceite negativo")
		if motivo=="Prazo excedido":
			s.ofertas[id].prazo=0
			e.passo()
		else:O.fechar(s,e,s.ofertas[id],motivo)
		ok(s.xp==xp and id in s.encerrados,"fracasso")
	ok(s.adquirir(e,3,false) and e.unidade==3 and not s.pessoal(e,3,0),"segunda unidade")
	ok(e.instalar(3,11) and e.reposicionar(0,Vector2i(2,2)) and s.comercial(e,3,1,Vector2i(4,2),0) and s.comercial(e,3,-1,Vector2i.ZERO,0),"loja")
	e.proxima_unidade(1)
	ok(e.unidade==0 and e.pat.unidades[0].equip[11]==1,"isolamento")
	e=recarregar(e)
	var novo=criar(500000)
	novo=rodar(novo,M.gerar(novo.cia,novo,13,1))
	ok(novo.cia.xp>0 and novo.caixa.aberto()>0,"pagamento futuro")
	for i in 21700:novo.passo()
	ok(novo.caixa.aberto()==0 and novo.caixa.fechados.size()==1,"liquidação e fechamento")
	print("Carreira | falhas ",falhas)
	quit(int(falhas>0))

