extends RefCounted
## O roteiro lê fatos da simulação. Ele nunca libera cargas, concede XP ou gasta dinheiro.
const Guia = preload("res://src/guia5.gd")
const PORQUE = [
	"O aluguel deixa mais dinheiro para a frota.",
	"Área e acesso limitam os veículos que você pode usar.",
	"A unidade chega sem equipamentos.",
	"A carga precisa de espaço e acesso à rua.",
	"O auxiliar move as caixas e o motorista assume a rota.",
	"Peso e dimensões precisam caber no veículo.",
	"A margem prevista já considera custos e tributos.",
	"A mercadoria ainda pertence ao envio do cliente.",
	"O estoque só muda depois da conferência.",
	"A doca precisa estar livre para a manobra.",
	"Cada volume ganha um registro de entrada.",
	"Os documentos vinculam a carga à viagem.",
	"A saída depende de conferir todo o manifesto.",
	"O pagamento depende dos comprovantes de entrega.",
	"Receita a prazo ainda não é saldo disponível.",
	"O contrato completo rende experiência.",
	"Reserve parte da receita para os impostos.",
	"Cada endereço precisa de sua própria estrutura."
]
const ALVOS = [
	["Primeiro galpão","Comece a montar sua base.","sec1"],
	["Primeira entrega","Complete um serviço de transporte.","sec5"],
	["Primeiro contrato com lucro","Compare o resultado após custos e tributos.","caixa5"],
	["Dois veículos","Amplie a frota para atender mais de um pedido.","sec4"],
	["Segunda unidade","Compare o aluguel com o capital disponível.","sec1"],
	["Dez contratos","Consulte os tipos de serviço já liberados.","sec5"],
	["R$ 100 mil faturados","Acompanhe as vendas acumuladas da empresa.","sec7"],
	["Três unidades","Consolide sua rede na Baixada Santista.","sec1"]
]
const LIMITE = [1,1,1,2,2,10,100000,3]

static func registrar(e,t:String):
	if not e.cia or not e.cia.perfil:return
	var g=e.cia.guia5
	if not g.has("avisos"):g.avisos=[]
	if g.avisos and g.avisos[0][1]==t and e.tempo-g.avisos[0][2]<5:return
	g.avisos.push_front([e.caixa.data().left(5),t,e.tempo])
	if g.avisos.size()>60:g.avisos.pop_back()

static func valores(e)->Array:
	var s=e.cia
	var g=s.guia5
	if g.get("apurado",-1)!=s.concluidos:
		g.apurado=s.concluidos
		for id in s.encerrados:
			var c=s.ofertas[id]
			if c.estado!="Concluído":continue
			if not c.get("arm",true) and not c.get("coleta",true):g.frete=1
			if c.get("resultado",0)>0:g.lucro=1
			if g.get("lucro",0) and g.get("frete",0):break
	var n:int=e.pat.unidades.size()
	return [n,g.get("frete",0),g.get("lucro",0),e.frota.carros.size(),n,s.concluidos,s.faturamento,n]

static func atualizar(e)->int:
	var g=e.cia.guia5
	if not g.has("marcos"):g.marcos=[]
	var a:=valores(e)
	var proximo:=-1
	for j in ALVOS.size():
		if a[j]>=LIMITE[j] and j not in g.marcos:
			g.marcos.append(j)
			registrar(e,"Marco alcançado • "+ALVOS[j][0])
		if j not in g.marcos and proximo<0:proximo=j
	return proximo

static func abrir(h,etapa:int,alvo:int)->Array:
	var meta:=Guia.meta(h)
	var e=h.op
	if h.pausado:return meta
	var c=e.cia.atual(e) if e.unidade>=0 else {}
	if c and c.fase in ["Documentação","Aguardando saída"] and not c.get("bloqueio","") and not e.caixa.dividas.any(func(d):return d.fiscal):
		if h.botoes.has("agir") and meta[1]=="agir":meta[3]="indicar52";meta[2]="Mostrar onde"
	if e.unidade<0 and meta[1]=="alugar4" and h.botoes.has("alugar4"):
		meta[3]="indicar52"
		meta[2]="Mostrar onde"
	if c or e.unidade<0:return meta
	if etapa>=18 and alvo>=0 and not e.cia.ativos and e.pat.unidades[e.unidade].equip[16] and not e.caixa.dividas.any(func(d):return d.fiscal):
		meta=[ALVOS[alvo][1],ALVOS[alvo][2],"Mostrar onde",ALVOS[alvo][2]]
	if h.menu=="Loja" and h.mapa.escolha>=0 and meta[3]=="guia5":
		meta[3]="piso52"
		meta[2]="Mostrar onde"
	elif meta[1] in ["admitir4_0","admitir4_4","admitir4_8","avista1","aceitar4","alugar4"] and h.botoes.has(meta[1]):
		meta[3]="indicar52"
		meta[2]="Mostrar onde"
	return meta

