extends RefCounted
## A carteira é serializada junto com os módulos de Empresa. Nenhum nó gráfico.
const Mercado=preload("res://src/mercado.gd")
const Ordem=preload("res://src/ordem.gd")
const Patio=preload("res://src/patio.gd")
const Estrutura=preload("res://src/estrutura.gd")
var guia5:={}
var boletins:=[]
var cfg:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/carreira.json"))
var perfil:={}
var xp:=0
var nivel:=1
var seq:=0
var clientes:=[]
var rivais:=[]
var ofertas:={}
var ativos:=[]
var encerrados:={}
var historico:=[]
var evento:="Verão"
var demanda:=1.1
var tutorial:=true
var regional:=true
var automatico:=true
var faturamento:=0
var concluidos:=0
var falhas:=0
var tutorial_fim:=0
var retiradas:=[]
var substituindo:=-1

func iniciar(e,p:Dictionary,capital:int,guia:=true):
	if not perfil.is_empty() or capital<=0:return
	perfil=p.duplicate(true)
	perfil.capital=capital
	perfil.merge({"nome":p.get("fantasia","Transportadora"),"codigo":"FIC-001","fantasia":"Transportadora","secundaria":1})
	tutorial=guia
	e.pat.unidades.clear()
	e.pat.equipe.clear()
	e.pat.reputacao=50
	e.frota.carros.clear()
	e.frota.status="Indisponível"
	e.frota.motorista=-1
	e.frota.ativo=-1
	e.unidade=-1
	e.caixa.saldo=capital
	e.saldo=capital
	e.caixa.iniciar()
	e.na_base=0
	e.estoque=[false,false,false]
	e.linha.clear()
	e.produtos.itens.clear()
	e.produtos.prateleira=[[],[],[]]
	e.produtos.base.clear()
	e.produtos.reserva.clear()
	e.produtos.seq=0
	for cl in cfg.clientes:
		var no:int=-1 if cl.via==null else e.mapa.indice[e.mapa.ponto(e.mapa.dados.vias[int(cl.via)][1][-1])]
		clientes.append({"no":no,"pontos":0,"hist":[],"indicacao":"","rodada":0,"ganhos":0})
	for nome in cfg.concorrentes:rivais.append({"nome":nome,"caixa":3500,"veiculos":1,"bases":1,"clientes":[],"ganhos":0})
	historico.append("Fundação em "+perfil.cidade+" • "+e.caixa.data())
	Mercado.rodada(self,e)

func adquirir(e,i:int,compra:bool)->bool:
	if i<0 or i>=e.mapa.cd.size():return false
	var g=e.mapa.cd[i]
	e.caixa.contexto={"unidade":i}
	if g.bloqueado or g.no<0 or g.status=="Ocupado":return false
	if i in e.pat.unidades:
		if e.pat.unidades[i].propria or not compra:return false
		if not e.despesas("Compra "+g.id,g.compra,false):return false
		e.pat.unidades[i].propria=true
	else:
		if not e.despesas(("Compra " if compra else "Caução ")+g.id,g.compra if compra else g.aluguel,false):return false
		var u=e.pat.nova(compra,e.caixa.dia)
		u.equip.resize(cfg.itens.size())
		u.equip.fill(0)
		u.ativo=""
		u.preferencia=-1
		u.reserva=""
		u.energia=0
		u.manut=0
		e.pat.unidades[i]=u
	e.unidade=i
	historico.append(g.id+(" • Compra" if compra else " • Locação")+" • "+e.caixa.data())
	e.avisar("Unidade selecionada • "+g.bairro)
	vitrine(e)
	return true

func capacidade(u)->int:
	return int(u.equip[1]*cfg.itens[1][2]+u.equip[11]*cfg.itens[11][2])
func livre(u)->bool:return u.ativo=="" and u.reserva==""
func comercial(e,i:int,k:int,c:Vector2i,j:=-1)->bool:
	var u=e.pat.unidades[i]
	e.caixa.contexto={"unidade":i}
	if not livre(u) and (j>=0 or k<0 or u.reserva!="" or Patio.servicos(self,i).any(func(ct):return ct.fase!="Regularização")):
		e.avisar("Unidade reservada para contrato")
		return false
	if j>=u.planta.size() or (k<0 and j<0):return false
	if k==9 or k>=u.equip.size() or (j>=0 and u.planta[j].get("andar",0)!=u.get("vista",0)):return false
	if Estrutura.reservada(e,i):e.avisar("Aguarde a transferência ou o atendimento da central");return false
	var eq:Array=u.equip.duplicate()
	var ganho:=0
	if j>=0:
		var antigo:int=u.planta[j].k
		eq[antigo]-=1
		ganho=roundi(cfg.itens[antigo][1]*cfg.economia.revenda)
	var custo:=0
	if k>=0:
		var item=cfg.itens[k]
		if k==8 and (not u.propria or (eq[8]+1)*20>e.mapa.cd[i].expansao):
			e.avisar("Ampliação exige imóvel próprio com terreno livre")
			return false
		if k==0 and eq[0]>=3:
			e.avisar("Limite de três docas por fachada")
			return false
		if k in [0,15] and (c.y!=5 or e.mapa.cd[i].no<0 or e.mapa.arestas[e.mapa.cd[i].no].is_empty()):
			e.avisar("Use a última fileira, com saída para a rua")
			return false
		if not u.get("vista",0) and not Patio.acesso(u,k,c,j):
			e.avisar("Deixe um corredor livre entre o estoque e a baia")
			return false
		if k!=8 and not e.Planta.cabe(u,i,k,c,j):
			e.avisar("Posição indisponível • doca na borda da rua")
			return false
		custo=int(item[1])
		eq[k]+=1
	for n in eq.size():
		var r=int(cfg.itens[n][5])
		if eq[n] and r>=0 and eq[r]==0:
			e.avisar(cfg.itens[n][0]+" exige "+cfg.itens[r][0])
			return false
	if capacidade({"equip":eq})<u.volume.size():
		e.avisar("O estoque ainda ocupa esse espaço")
		return false
	if e.saldo+ganho<custo:
		e.avisar("Caixa insuficiente")
		return false
	if j>=0:
		u.valor-=int(cfg.itens[u.planta[j].k][1])
		u.planta.remove_at(j)
		e.caixa.movimentar("Revenda de equipamento",ganho)
	if k>=0:
		e.despesas(cfg.itens[k][0],custo,false)
		u.valor+=custo
		if k!=8:
			u.serial=u.get("serial",0)+1
			u.planta.append({"andar":u.get("vista",0),"unidade":i,"k":k,"c":c,"serie":"%d-%03d"%[i,u.serial],"estado":100.0})
	u.equip=eq
	if u.has("interditadas"):
		for chave in u.interditadas.keys():
			if not Patio.locais(e,i).any(func(d):return d.x==chave):u.interditadas.erase(chave)
	u.energia=0
	u.manut=0
	for n in eq.size():
		u.energia+=roundi(cfg.itens[n][3]*cfg.economia.energia*eq[n])
		u.manut+=int(cfg.itens[n][4]*eq[n])
	substituindo=-1
	e.saldo=e.caixa.saldo
	e.avisar("Instalação atualizada" if k>=0 else "Venda concluída")
	return true

func pessoal(e,i:int,cargo:int)->int:
	return e.pat.equipe.filter(func(a):return a.unidade==i and a.cargo==cargo and not a.has("viagem") and a.vivo and not a.afastado and a.get("habilitado",true)).size()

func contratar(e,i:int,k:int):
	e.caixa.contexto={"unidade":i}
	if not i in e.pat.unidades or not e.despesas("Admissão",int(e.pat.SALARIOS[k]*0.1)):return
	e.pat.contratar(k)
	e.pat.equipe.back().unidade=i
	e.avisar("Contratação • "+e.pat.CARGOS[k])

func pesado(e,i:int)->bool:
	var u=e.pat.unidades[i]
	return e.mapa.cd[i].acesso=="Médio" and u.equip[0]>0 and u.equip[6]>0 and (u.equip[8]>0 or e.mapa.cd[i].area>=600)

func comprar_veiculo(e,i:int,k:int,fin:=false):
	if not i in e.pat.unidades:return
	var m=e.frota.MODELOS[k]
	if not Patio.V.acesso(e,i,k):
		e.avisar("Acesso incompatível com o veículo")
		return
	var entrada:int=roundi(m[1]*0.3) if fin else m[1]
	e.caixa.contexto={"unidade":i,"veiculo":e.frota.carros.size()}
	if not e.despesas(m[0],entrada,false):return
	e.caixa.contexto={"unidade":i}
	e.frota.comprar(k,e.caixa.dia,roundi((m[1]-entrada)*1.12))
	e.frota.carros.back().unidade=i
	e.avisar("Veículo vinculado • "+m[0])
	vitrine(e)

func relacao(n:int)->String:
	var t:=""
	for faixa in cfg.confianca:
		if n>=faixa[0]:t=faixa[1]
	return t

func patrimonio(e)->int:
	var v:int=e.saldo+e.caixa.aberto()-e.caixa.debitos()
	for i in e.pat.unidades:
		var u=e.pat.unidades[i]
		if u.has("frete") and u.frete.tipo=="item":v+=int(cfg.itens[u.frete.item.k][1])
		v+=e.pat.valor(e.mapa.cd[i],i,e.caixa.dia)
		if not e.pat.unidades[i].propria:v+=e.mapa.cd[i].aluguel
	for carro in e.frota.carros:
		if carro.get("propriedade","Próprio")=="Próprio":v+=e.frota.valor(carro,e.caixa.dia)-carro.divida
	return v

func atual(e)->Dictionary:
	if e.unidade<0:return {}
	var u=e.pat.unidades[e.unidade]
	return ofertas.get(u.ativo,{})

func vitrine(e):
	var c=atual(e)
	var f=e.frota
	f.ativo=-1
	f.status="Indisponível"
	f.carga=[]
	for j in f.carros.size():
		if f.carros[j].unidade==e.unidade:
			f.ativo=j
			f.status="Parado"
			break
	if e.unidade>=0:
		var pref:int=e.pat.unidades[e.unidade].get("preferencia",-1)
		if pref>=0:f.ativo=pref
	if c.is_empty():return
	if c.externo:
		f.status=c.fase
		f.ativo=-1
		f.carga=c.carga
		f.posicao=c.posicao
		f.km=c.remessa.get("km",0.0)
		f.relogio=c.t
		return
	if c.veiculo<0:return
	f.ativo=c.veiculo
	f.carga=c.carga
	f.status=c.fase
	f.relogio=c.t
	f.posicao=c.posicao
	f.km=c.km

func passo(e):
	e.tempo+=e.PASSO
	e.caixa.relogio=e.tempo
	e.caixa.contexto={"unidade":e.unidade}
	if int(e.tempo/e.caixa.DIA)>e.caixa.dia:
		e.caixa.avancar(e.fiscal_br,e.pat,e.frota,e.mapa)
		e.pat.atualizar(e.caixa.dia)
		Mercado.rodada(self,e)
	if not retiradas.is_empty():
		for registro in retiradas.duplicate():
			if e.tempo<registro.ate:continue
			var u=e.pat.unidades[registro.unidade]
			for id in registro.ids:
				u.volume.erase(id)
				e.produtos.finalizar(id,e.tempo)
			retiradas.erase(registro)
	Estrutura.passo(e)
	Patio.despachar(self,e)
	var fila:=ativos.duplicate()
	if fila.size()>1:fila.sort_custom(func(a,b):return Patio.ordenar(ofertas[a],ofertas[b]))
	for id in fila:Ordem.passo(self,e,ofertas[id],e.PASSO)
	e.saldo=e.caixa.saldo
	vitrine(e)

func valida(e)->bool:
	if perfil.is_empty():return true
	var total:=0
	var n:=0
	var vistos:={}
	for id in encerrados:
		if not ofertas.has(id):return false
		var c=ofertas[id]
		if c.estado=="Concluído":
			if c.entregue!=c.q or c.xp<=0 or c.docs.is_empty():return false
			total+=c.xp
			n+=1
		elif c.xp!=0:return false
	for id in ativos:
		if vistos.has(id) or encerrados.has(id) or not ofertas.has(id):return false
		var c=ofertas[id]
		if c.estado!="Ativo" or e.pat.unidades[c.unidade].ativo not in ativos:return false
		vistos[id]=true
		for chave in ["baia","veiculo","motorista","aux","operador","conferente"]:
			var valor:int=c.get(chave,-1)
			if valor<0:continue
			var chave5:="%s/%d/%d"%[chave,c.unidade,valor]
			if vistos.has(chave5):return false
			vistos[chave5]=true
		for p in c.carga:
			if p.id in vistos or p.id in e.pat.unidades[c.unidade].volume:return false
			vistos[p.id]=true
		var mao:int=c.get("mao_id",-1)
		if mao>=0:
			if mao in vistos or mao in e.pat.unidades[c.unidade].volume:return false
			vistos[mao]=true
	return n==concluidos and total==xp and nivel==cfg.niveis.filter(func(v):return total>=v[0]).size()


func regionalizar(e):
	for n in cfg.clientes.size():
		var cl=cfg.clientes[n]
		if cl.via==null:continue
		var no:int=e.mapa.indice[e.mapa.ponto(e.mapa.dados.vias[int(cl.via)][1][-1])]
		if n>=clientes.size():clientes.append({"no":no,"pontos":0,"hist":[],"indicacao":"","rodada":0,"ganhos":0})
		elif clientes[n].no<0:clientes[n].no=no
	for c in ofertas.values():
		if c.estado=="Oferta" and c.no<0:c.no=clientes[c.cliente].no
