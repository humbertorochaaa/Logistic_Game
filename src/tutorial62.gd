extends RefCounted
## Orientação derivada do estado da unidade. Reabrir o guia não reinicia a carreira.
const M=preload("res://src/mercado.gd")
const P=preload("res://src/planta.gd")
const ITENS=[0,16,22,17,12]
const NOMES=["Doca","Recebimento","Área no chão","Expedição","Paleteira manual","Auxiliar"]
const POSICOES=[Vector2i(3,5),Vector2i(1,2),Vector2i(0,0),Vector2i(5,3),Vector2i(6,2)]

static func requisitos(e)->Array:
	var i:int=e.unidade
	if i<0:return []
	var u=e.pat.unidades[i]
	var eq=u.equip
	return [eq[0]>0,eq[16]>0,eq[22]+eq[1]>0,eq[17]>0,eq[12]>0 or not e.cia.Dep.maquinas(e,i).is_empty(),e.cia.pessoal(e,i,0)>0]

static func sugerir(h):
	var m=h.mapa
	var e=h.op
	var i:int=e.unidade
	var k:int=m.escolha
	if i<0 or k not in ITENS or m.mover>=0 or e.cia.substituindo>=0:return
	var u=e.pat.unidades[i]
	m.sugestao52=P.AUTO
	if u.get("vista",0):return
	var preferida:Vector2i=POSICOES[ITENS.find(k)]
	for n in range(-1,48+12*ceili(u.get("anexos",0)/3.0)):
		var pt:=preferida if n<0 else Vector2i(n%8,n/8) if n<48 else Vector2i(8+(n-48)/6,(n-48)%6)
		if not P.cabe(u,i,k,pt,-1,m.giro) or not P.corredores(u,k,pt,-1,m.giro):continue
		if not M.Patio.acesso(u,k,pt,-1):continue
		if k==0 and M.Patio.impedimento_doca(e,i,pt):continue
		m.sugestao52=pt
		m.queue_redraw()
		return

static func diaria(e)->Dictionary:
	var i:int=e.unidade
	if i<0:return {}
	var s=e.cia
	var melhor:={}
	var pontos:=-1
	for c in s.ofertas.values():
		if not M.diaria(c) or c.expira<=e.caixa.dia:continue
		var local:bool=s.cfg.clientes[c.cliente].cidade==e.CIDADES[e.mapa.cd[i].cidade]
		var valor:=int(local)+2*int(M.analisar(s,e,c).faltas.is_empty())
		if valor>pontos:
			pontos=valor
			melhor=c
		if pontos==3:break
	return melhor

static func passo(h)->Array:
	var e=h.op
	var s=e.cia
	var i:int=e.unidade
	if i<0 and h.menu=="Imóveis":return [1,"Escolha um depósito compacto e clique em Alugar","",""]
	if i<0:return [1,"Alugue um depósito compacto","Ver imóveis","catalogo"]
	var u=e.pat.unidades[i]
	var c=s.atual(e)
	if c:
		if h.pausado:return [9,"Simulação em pausa","Continuar","pausa"]
		if c.fase=="Documentação" and not c.get("solicitado",false):
			if not s.P62.aberto(e,i):return [10,"Fora do turno • aguarde a abertura","Avançar","adiantar62"]
			return [10,"Carga conferida • autorize a emissão","Solicitar documentos","agir"]
		if c.fase=="Guarda":
			return [11,"Armazenagem • faltam %.1f h para retirar"%(maxf(0,c.get("guarda62",35)-c.t)/5),"Avançar","adiantar62"]
		if not c.arm:return [9,c.fase,"Ver operação","sec0"]
		if c.bloqueio:return [9,c.bloqueio,"Avançar","adiantar62"]
		if c.get("retirando",false) or c.fase=="Conciliação":return [12,c.fase+" • "+c.id,"Avançar","adiantar62"]
		return [9,c.fase+" • "+c.id,"Avançar","adiantar62"]
	if s.concluidos>0 and s.tutorial_fim==1:return [13,"Contrato concluído • confira o caixa","Ver financeiro","caixa5"]
	if s.concluidos>0 and s.tutorial_fim==2:return [14,"Veja o XP e os próximos desbloqueios","Ver evolução","sec7"]
	var req:=requisitos(e)
	for n in ITENS.size():
		if req[n]:continue
		var k:int=ITENS[n]
		var valor=h.moedas(s.cfg.itens[k][1])
		if h.menu=="Loja" and h.mapa.escolha==k and h.mapa.mover<0 and s.substituindo<0:
			if h.mapa.sugestao52!=P.AUTO:
				return [n+2,NOMES[n]+" • piso dourado ou posição livre","Instalar por "+valor,"instalar62"]
			return [n+2,"Selecione uma posição livre no térreo","Sugerir posição","sugerir62"]
		return [n+2,"Instale "+NOMES[n].to_lower()+" • "+valor,"Loja • "+NOMES[n],"montar"+str(k)]
	if not req[5] and h.menu=="Equipe":return [7,"Clique em Contratar na linha Auxiliar","",""]
	if not req[5]:return [7,"Contrate um auxiliar de logística","Abrir equipe","sec3"]
	if e.caixa.dividas.any(func(v):return v.fiscal):return [8,"Regularize os tributos pendentes","Ver financeiro","caixa5"]
	if not M.Patio.tem(e,i,3,"Recebimento") or not M.Patio.tem(e,i,3,"Expedição") or not M.Patio.acesso(u,-1,Vector2i.ZERO,-1):return [8,"Confira uso e acesso à doca","Ver docas","docas5"]
	if M.Patio.Turno.fiscal(e,i,true):return [8,"Confira o computador e o modo manual","Ver automação","painel60"]
	if h.menu=="Contratos" and h.filtro==0 and h.alvo4 in s.ofertas and M.diaria(s.ofertas[h.alvo4]) and h.alvo4 in h.ids4:
		return [8,"Confira a margem e clique em Aceitar","",""]
	return [8,"O cliente entrega e retira a carga","Só armazenagem","buscar62"]

static func seguir(h):
	var e=h.op
	var s=e.cia
	var alvo:String=passo(h)[3]
	if alvo.begins_with("montar"):
		e.pat.unidades[e.unidade].vista=0
		h.janela4("Loja")
		h.acao("peca"+alvo.trim_prefix("montar"))
	elif alvo=="sugerir62":sugerir(h)
	elif alvo=="instalar62":
		var m=h.mapa
		if m.sugestao52!=P.AUTO and e.instalar(e.unidade,m.escolha,m.sugestao52,m.giro):m.limpar()
	elif alvo=="buscar62":buscar(h)
	elif not alvo:return
	elif alvo=="docas5":h.janela4("Docas")
	else:h.acao(alvo)

static func buscar(h):
	var e=h.op
	var s=e.cia
	if e.unidade<0:h.janela4("Imóveis");return
	var c:=diaria(e)
	h.janela4("Contratos")
	h.so_armazenagem=true
	if c:
		h.alvo4=c.id
		h.filtro=0 if M.analisar(s,e,c).faltas.is_empty() else 3
	else:e.avisar("Sem armazenagem diária • avance até a próxima rodada")
