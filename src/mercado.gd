extends RefCounted
const Pal=preload("res://src/paletes53.gd")
const V=preload("res://src/veiculos53.gd")
const Patio=preload("res://src/patio.gd")
## Constrói propostas. As exigências são reavaliadas na unidade selecionada.
const P62=preload("res://src/progresso62.gd")
static func rodada(s,e):
	var dia:int=e.caixa.dia
	var data=e.caixa.calendario
	s.evento="Mercado regular"
	s.demanda=1.0
	match int(data.month):
		1:s.evento="Verão na Baixada";s.demanda=1.13
		2,3:s.evento="Carnaval";s.demanda=1.22
		5,10:s.evento="Varejo • datas comemorativas";s.demanda=1.15
		11:s.evento="Black Friday";s.demanda=1.44
		12:s.evento="Natal";s.demanda=1.36
	if dia%13==4:s.evento="Pico portuário";s.demanda=1.3
	if dia%17==10:s.evento="Turno industrial extra";s.demanda=1.25
	if dia%23==9:s.evento="Retração regional";s.demanda=0.76
	for id in s.ofertas.keys():
		var c=s.ofertas[id]
		if c.estado=="Oferta" and dia>=c.expira:
			c.estado="Vencido"
			if c.no>=0:
				var r=s.rivais[c.rival]
				r.ganhos+=1
				r.caixa+=roundi(c.lance*0.16)
				if c.cliente not in r.clientes:r.clientes.append(c.cliente)
				if r.caixa>=15000*r.bases:r.caixa-=12000;r.bases+=1
				elif r.caixa>8000 and r.veiculos<r.bases*3:r.caixa-=6200;r.veiculos+=1
		if c.estado in ["Vencido","Recusado"] and dia>c.expira+20:s.ofertas.erase(id)
	for i in s.clientes.size():
		var cl=s.cfg.clientes[i]
		var a=s.clientes[i]
		if dia%int(cl.periodo)!=0:continue
		if dia>0 and cl.nivel>1 and e.aleatorio.randf()>0.62+e.pat.reputacao*0.006:continue
		if P62.ativo(s) and dia>0 and cl.nivel>1:
			var regiao:int=maxi(0,e.CIDADES.find(cl.cidade))
			if e.aleatorio.randf()>clampf(0.82+0.002*a.pontos-0.23*(s.perfil.gestao62.regioes[regiao]-1.0)-0.15*int(e.pat.reputacao<45),0.36,1.0):continue
		var modo:int=cl.modos[a.rodada%cl.modos.size()]
		a.rodada+=1
		gerar(s,e,i,modo)
		if dia==0 and cl.nivel==1 and i<15:gerar(s,e,i,1)
		if s.demanda>=1.2 or (e.pat.reputacao>=70 and dia%2==0):
			gerar(s,e,i,cl.modos[a.rodada%cl.modos.size()])

	if P62.ativo(s) and not s.ofertas.values().any(func(c):return c.estado=="Oferta" and c.modo==1 and c.nivel==1):
		gerar(s,e,9,1,"Armazenagem local")
	guarda_local(s,e)
	# Serviço local unitário, disponível em ambas as cidades, inclusive para o baú da moto.
	for rede in [0,9]:
		var pequeno=s.ofertas[gerar(s,e,rede,4,"Malote local")]
		pequeno.q=1
		pequeno.kg=2
		pequeno.m3=0.012
		pequeno.dim=Vector3(0.24,0.25,0.20)
		pequeno.valor=235
		pequeno.prazo=640 if P62.ativo(s) else 175
		pequeno.base62=235

static func diaria(c)->bool:
	return c.estado=="Oferta" and c.modo==1 and c.get("dias62",0)==1 and c.get("min62",1)==1 and c.nivel==1

static func guarda_local(s,e):
	if not P62.ativo(s) or e.unidade<0 or s.nivel>=6:return
	var cidade=e.CIDADES[e.mapa.cd[e.unidade].cidade]
	var indice:=-1
	for j in s.cfg.clientes.size():
		var cl=s.cfg.clientes[j]
		if cl.cidade==cidade and cl.nivel==1 and s.clientes[j].no>=0:
			indice=j
			break
	if indice<0:return
	for c in s.ofertas.values():
		if c.cliente==indice and diaria(c) and c.expira>e.caixa.dia:return
	gerar(s,e,indice,1,"Armazenagem local • "+cidade)

static func gerar(s,e,i:int,modo:int,origem:="")->String:
	var cl=s.cfg.clientes[i]
	var a=s.clientes[i]
	s.seq+=1
	var id:="CT-%05d"%s.seq
	var n:int=maxi(int(cl.nivel),int(s.cfg.minimo[modo]))
	var cat:int=[0,0,1,0,0,1,4,5,6,2,7,1][modo]
	if n>=3 and cat<2:cat=3 if modo==1 else 4
	var q:=maxi(2,roundi(cl.vol*s.demanda*e.aleatorio.randf_range(0.8,1.12)*(1+a.pontos*0.004)))
	if modo in [7,8,10]:q*=2
	if modo==9:q*=3
	var kg:=38 if modo==7 else (19 if n>=3 else 4)
	var conf:int=60 if modo==10 else (20 if modo in [9,8] else 0)
	var valor:=mini(cl.credito,roundi((260+q*s.cfg.economia.preco*(1+cat*0.10))*s.demanda*(1+a.pontos*0.001)))
	var prazo:=roundi((115+q*5+74*n)*(0.79 if modo in [4,11] else 1)/sqrt(s.demanda))
	if cl.via!=null and cl.via>=21:
		prazo+=1350
		valor+=420
	var rival:int=e.aleatorio.randi_range(0,s.rivais.size()-1)
	var lance:=roundi(valor*e.aleatorio.randf_range(0.92,1.06)*(1.01-0.002*mini(16,s.rivais[rival].veiculos)))
	var origem_real:String=origem if origem!="" else a.indicacao
	a.indicacao=""
	s.ofertas[id]={"id":id,"cliente":i,"modo":modo,"no":a.no,"titulo":s.cfg.tipos[modo],"cat":cat,"q":q,"kg":kg,"m3":0.032,"nivel":n,"conf":conf,"valor":valor,"prazo":prazo,"antecipado":cl.get("antecipado",false) and modo!=1,"pg":int(cl.pg),"expira":e.caixa.dia+4,"estado":"Oferta","rival":rival,"lance":lance,"origem":origem_real,"negociado":false,"renovou":false,"xp":0}
	if P62.ativo(s):P62.preparar(e,s.ofertas[id])
	return id

static func negociar(s,e,c):
	if c.estado!="Oferta" or c.negociado:return
	c.negociado=true
	var limite:float=(e.pat.reputacao+s.clientes[c.cliente].pontos)*0.0008
	var proposta:=roundi(c.valor*(1.0+limite))
	if proposta>c.lance*(1.06+limite):
		e.avisar("Contraproposta recusada • valor mantido")
		return
	c.valor=proposta
	e.avisar("Valor renegociado • "+c.id)

static func analisar(s,e,c)->Dictionary:
	var cl=s.cfg.clientes[c.cliente]
	var a=s.clientes[c.cliente]
	var i:int=e.unidade
	var arm:bool=c.modo==1
	var transf:bool=c.modo==6
	var coleta:bool=c.modo in [3,5]
	var faltas:=[]
	var g=e.mapa.cd[i] if i>=0 else {}
	var outro:=-1
	var destino:String=cl.nome
	var no:int=c.no
	var minimo:int=3 if c.modo in [7,8,10] else (2 if c.nivel>=3 else 0)
	var veiculo:=-1
	var via:=[]
	var volta:=[]
	var limite:=0
	var modelo=e.frota.MODELOS[maxi(minimo,1)]
	var inter:bool=i>=0 and not arm and e.CIDADES[g.cidade]!=cl.cidade
	var origem:String=g.id if i>=0 else "Seu galpão"
	if transf:
		for j in e.pat.unidades:
			var uj=e.pat.unidades[j]
			if j!=i and Patio.minimo(e,j,true).is_empty() and s.livre(uj) and (s.Dep.capacidade(e,j).disponivel>=ceili(c.q/16.0) if c.has("min62") else s.capacidade(uj)>=uj.volume.size()+c.q) and s.pessoal(e,j,0)>0:
				outro=j
				no=e.mapa.cd[j].no
				destino=e.mapa.cd[j].id
				inter=g.cidade!=e.mapa.cd[j].cidade
				break
		if outro<0:faltas.append("2ª unidade livre com espaço e auxiliar")
	if c.no<0:faltas.append("Sem acesso validado")
	if i<0:faltas.append("Adquira uma unidade")
	var nivel:=maxi(c.nivel,2 if inter else 1)
	if P62.ativo(s):nivel=maxi(nivel,int(c.get("min62",1)))
	if s.nivel<nivel:faltas.append("Nível %d"%nivel)
	if a.pontos<c.conf:faltas.append("Confiança %d"%c.conf)
	if c.nivel>1 and e.pat.reputacao<20+4*c.nivel:faltas.append("Reputação %d"%(20+4*c.nivel))
	if e.caixa.dividas.any(func(d):return d.fiscal):faltas.append("Tributos em atraso")
	if i>=0:
		var u=e.pat.unidades[i]
		if P62.ativo(s):P62.faltas(e,c,u,faltas)
		faltas.append_array(Patio.minimo(e,i,arm))
		var erro:=Patio.Turno.fiscal(e,i,arm and c.has("min62"))
		if erro:faltas.append(erro)
		if not coleta:
			var entrada:=Patio.entrada(e,i,c)
			if not entrada:
				if u.equip[0] or u.equip[15]:faltas.append("Baia de recebimento compatível")
			elif c.has("guarda62") and not e.mapa.viagem(e,entrada.destino,entrada.origem,entrada.tipo):faltas.append("Sem trajeto de retirada")
		var fazendo:=Patio.servicos(s,i)
		if u.reserva!="":faltas.append("Recebimento de transferência reservado")
		var reservado:=0
		for ativo in fazendo:
			if not ativo.coleta:reservado+=ativo.q-ativo.entrada
		# No fluxo paletizado o aceite reserva posições. O pátio designa o auxiliar na vez do veículo.
		if arm and not c.has("min62") and fazendo and fazendo.size()>=s.pessoal(e,i,0):faltas.append("Auxiliar em serviço")
		if not c.has("min62") and s.capacidade(u)-u.volume.size()-reservado<c.q:faltas.append("Estante com %d vagas"%c.q)
		if coleta and not u.equip[17]:faltas.append("Expedição de coleta")
		if not c.has("min62") and c.nivel>=3 and not u.equip[1]:faltas.append("Porta-paletes")
		if c.nivel>=3 and not Pal.MAQUINAS.any(func(k):return u.equip[k]>0):faltas.append("Paleteira ou empilhadeira com operador")
		if c.modo in [7,8,10]:
			if not u.equip[6] or not u.equip[0]:faltas.append("Segurança e doca")
			if not (u.equip[3] or u.equip[20] or u.equip[21]) or not e.pat.equipe.any(func(a):return a.unidade==i and Patio.Turno.apto(a,3)):faltas.append("Empilhadeira e operador")
		if not arm:
			if Patio.empregado(e,i,4,"motorista")<0 and Patio.empregado(e,i,11,"motorista")<0:faltas.append("Motorista livre na unidade")
			var vagas:=Patio.locais(e,i)
			for j in e.frota.carros.size():
				var v=e.frota.carros[j]
				if not V.contratado(v):continue
				if u.get("preferencia",-1) not in [-1,j] or fazendo.any(func(a):return a.veiculo==j):continue
				if not Patio.tem(e,i,v.tipo,"Expedição") or (coleta and not Patio.tem(e,i,v.tipo,"Recebimento")):continue
				if v.unidade!=i or v.roubado or V.CATEGORIA[v.tipo]<minimo or v.estado<20:continue
				if outro>=0 and not Patio.tem(e,outro,v.tipo,"Recebimento"):continue
				if outro>=0 and e.mapa.cd[outro].acesso=="VUC" and V.CATEGORIA[v.tipo]>3:continue
				if Patio.empregado(e,i,V.condutor(v.tipo),"motorista")<0:continue
				if V.CATEGORIA[v.tipo]==6 and (not s.pesado(e,i) or (outro>=0 and not s.pesado(e,outro))):continue
				if V.CATEGORIA[v.tipo]>=5 and no>=0 and no!=g.no and (e.mapa.caminho(g.no,no,true).is_empty() or e.mapa.caminho(no,g.no,true).is_empty()):continue
				var m=e.frota.MODELOS[v.tipo]
				var cap:=Patio.cabe(m,c)
				if c.has("min62"):
					if not V.PALETES[v.tipo]:continue
					if outro>=0 and v.tipo not in [1,2,3,4,7] and not e.pat.unidades[outro].equip[18] and not s.Dep.maquinas(e,outro).any(func(eq):return eq.k in [3,20,21]):continue
					if v.tipo not in [1,2,3,4,7] and not u.equip[18] and not s.Dep.maquinas(e,i).any(func(eq):return eq.k in [3,20,21]):continue
					cap=mini(cap,mini(Pal.capacidade(c,m,v.tipo),V.PALETES[v.tipo]*mini(16,Pal.limite(c,m))))
				elif V.paletizar(v.tipo,c):cap=mini(cap,Pal.capacidade(c,m,v.tipo))
				if c.kg>24 and not V.paletizar(v.tipo,c) and not u.equip[3]:continue
				if cap>limite:limite=cap;veiculo=j;modelo=m
			if veiculo<0:faltas.append("Verifique veículo, peso, dimensões e baia livre • mínimo "+e.frota.MODELOS[minimo][0])
			if no>=0:
				if no==g.no:no=e.mapa.arestas[no][0][0]
				var perfil_tipo:int=e.frota.carros[veiculo].tipo if veiculo>=0 else 0
				via=e.mapa.viagem(e,g.no,no,perfil_tipo,c.get("inflamavel",false) or c.get("explosiva",false))
				volta=e.mapa.viagem(e,no,g.no,perfil_tipo,c.get("inflamavel",false) or c.get("explosiva",false))
				if via.is_empty() or volta.is_empty():faltas.append("Sem trajeto compatível")
	var tipo:int=e.frota.carros[veiculo].tipo if veiculo>=0 else 0
	var regiao:int=maxi(0,e.CIDADES.find(cl.cidade))
	var paradas:Array=[]
	if i>=0 and c.has("min62") and c.modo==2:
		if limite<c.q:faltas.append("Reserve capacidade para todas as encomendas")
		var anterior:int=g.no
		via=[]
		var locais=[]
		for j in range(14+3*regiao,17+3*regiao):
			if e.mapa.cd[j].no!=g.no:locais.append(e.mapa.cd[j])
		while locais and paradas.size()<c.q:
			var ref=e.mapa.nos[anterior]
			locais.sort_custom(func(a,b):return ref.distance_to(e.mapa.nos[a.no])<ref.distance_to(e.mapa.nos[b.no]))
			var ponto=locais.pop_front()
			var trecho=e.mapa.viagem(e,anterior,ponto.no,tipo)
			if not trecho:continue
			via.append_array(trecho)
			paradas.append({"no":ponto.no,"endereco":ponto.endereco+" • ponto "+str(paradas.size()+1),"cidade":cl.cidade,"km":e.mapa.distancia(via)})
			anterior=ponto.no
		volta=e.mapa.viagem(e,anterior,g.no,tipo)
		if paradas.size()!=c.q or not volta:faltas.append("Rota de distribuição incompleta")
		destino=cl.cidade+" • %d pontos de retirada"%paradas.size()
	elif c.has("min62") and not arm and not transf and not coleta:
		destino=cl.segmento+" • "+cl.cidade
	var agrupar:bool=veiculo>=0 and V.paletizar(tipo,c)
	if agrupar and not c.has("min62"):
		var falta:=Pal.disponivel(e,i,tipo)
		if falta:faltas.append(falta)
		if outro>=0:
			var destino_erro:=Pal.disponivel(e,outro,tipo,true)
			if destino_erro:faltas.append("Filial • "+destino_erro)
	var viagens:=0 if arm or veiculo<0 else ceili(c.q/float(maxi(1,limite)))
	if c.modo==9 and veiculo>=0:viagens=maxi(mini(3,c.q),viagens)
	var grupos:=[]
	if i>=0 and c.has("min62"):
		agrupar=not arm and not coleta
		grupos=s.Dep.lotes(e,c,tipo if veiculo>=0 else -1,limite,viagens)
		if not grupos:faltas.append("Carga incompatível com o palete")
		else:
			for unidade in [i,outro]:
				if unidade<0:continue
				var d=s.Dep.capacidade(e,unidade,20+grupos[0].q*c.kg)
				if d.disponivel<grupos.size() and not (d.fisica>=grupos.size() and not s.Dep.maquinas(e,unidade)):faltas.append(("Filial • " if unidade!=i else "")+"%d posições necessárias • %d livres"%[grupos.size(),d.disponivel])
			if Patio.servicos(s,i).any(func(v):return not v.has("fisico")):faltas.append("Aguarde o contrato anterior")
			if e.pat.unidades[i].volume.any(func(id):return id not in e.produtos.itens or not e.produtos.itens[id].has("palete")):faltas.append("Aguarde a saída do estoque anterior")
	var km:float=viagens*(e.mapa.distancia(via)+e.mapa.distancia(volta))
	if veiculo>=0 and km>V.autonomia(modelo,tipo):faltas.append("Autonomia insuficiente para o circuito")
	var combustivel:=ceili(km*s.cfg.economia.diesel/modelo[6])
	var manuseio:float=Patio.DURACAO[e.frota.carros[veiculo].tipo] if veiculo>=0 else 1.65
	var tempo:=roundi(19+c.q*(manuseio+0.66)+viagens*14+km*3.8)
	if tempo>c.prazo and veiculo>=0:faltas.append("Prazo curto • aumente a capacidade")
	var mao:int=18+c.q*3+viagens*12
	var est:int=c.q*(8 if arm else 2)
	var travessia:bool=via.any(func(t):return t[4]==8)
	var tarifa:int=viagens*(32 if travessia else (24 if via.any(func(t):return t[3].begins_with("Cônego")) else 0))
	if via and via[0].size()>5:
		var dia_atlas=e.mapa.Geo.data(e)
		var balsas:float=e.mapa.Geo.tarifa(via,tipo,dia_atlas)+e.mapa.Geo.tarifa(volta,tipo,dia_atlas)
		tarifa=viagens*ceili(balsas+(24 if via.any(func(t):return "Rangoni" in t[3]) else 0))
	var oper:int=25+viagens*14+tarifa
	var custo:int=combustivel+mao+est+oper
	if e.saldo<custo:faltas.append("Capital de giro insuficiente")
	var base=e.caixa.mes.duplicate(true)
	var antes:int=e.fiscal_br.total(e.fiscal_br.calcular(base))
	var taxa:=0.0
	var preco:int=c.valor
	if c.has("min62") and veiculo>=0 and not arm and not coleta and not transf:
		taxa=P62.Risco.prob(e,c,regiao,km,veiculo,P62.Risco.noite(e))
		preco+=roundi(c.valor*minf(0.48,3.6*taxa+0.06*int(P62.Risco.noite(e)))+km*0.95)
	base.vendas+=preco
	base["inter" if inter else "municipal"]+=preco
	if inter:base.icms+=preco
	var trib:=maxi(0,e.fiscal_br.total(e.fiscal_br.calcular(base))-antes)
	var faixa=s.cfg.faixas[c.cat]
	var xp:=roundi(lerpf(faixa[0],faixa[1],clampf(0.26+c.q*0.003+km*0.002+0.035*nivel+0.025*viagens,0.25,0.89)))
	var fiscal:="CT-e + MDF-e" if inter else "NFS-e"
	if arm:destino=origem
	if arm or coleta:
		var tmp:=origem
		origem=cl.nome
		destino=tmp
	return {"grupos":grupos,"valor":preco,"taxa62":taxa,"regiao62":regiao,"paradas62":paradas,"tarifa":tarifa,"agrupar":agrupar,"origem_txt":origem,"destino":destino,"outra":outro,"unidade":i,"exige":nivel,"coleta":coleta,"arm":arm,"inter":inter,"veiculo":veiculo if not arm else -1,"modelo":"Do cliente" if arm else ("A definir" if veiculo<0 else modelo[0]),"via":via,"volta":volta,"dist":km,"viagens":viagens,"cap":limite,"faltas":faltas,"comb":combustivel,"mao":mao,"est":est,"oper":oper,"custo":custo,"trib":trib,"lucro":preco-custo-trib,"prev":xp,"fiscal":fiscal,"tempo":tempo}

