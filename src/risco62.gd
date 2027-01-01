extends RefCounted
## Parâmetros de jogo. Não representam índices de criminalidade.
const PLANOS=[
	["Básica",6,680,2000,18000,["Extravio"]],
	["Intermediária",14,990,1400,42000,["Extravio","Avaria"]],
	["Ampliada",29,1650,850,100000,["Extravio","Avaria","Acidente"]],
	["Empresarial",44,2550,450,300000,["Extravio","Avaria","Acidente","Interrupção"]]]
const MEDIDAS={"curso":1250,"rastreador":3100,"vistoria":5800}

static func prevencao(e,i)->float:
	var d=e.cia.perfil.gestao62
	var u=e.pat.unidades.get(i,{})
	return 1.0-0.09*int(d.curso)-0.12*int(d.rastreador)-0.09*int(d.vistoria)-0.12*int(not not u and u.equip[6]>0)
static func comprar(e,k):
	var d=e.cia.perfil.gestao62
	if not MEDIDAS.has(k) or d[k] or not e.cia.P62.exigir(e,{"curso":6,"rastreador":10,"vistoria":26}[k],"prevenção"):return
	if k=="vistoria" and (e.unidade<0 or not e.pat.unidades[e.unidade].get("linha62",0)):
		e.avisar("Conecte a esteira à triagem ou expedição")
		return
	if e.despesas("Prevenção • "+k,MEDIDAS[k]):d[k]=true

static func atualizar(e):
	var d=e.cia.perfil.gestao62
	var hoje:int=e.caixa.dia
	for i in 9:
		var antes:float=d.regioes[i]
		var variacao:=sin(hoje*0.49+i*2.1)*0.107+cos(hoje*0.23+i)*0.08
		d.regioes[i]=clampf(lerpf(antes,1.0,0.1)+variacao,0.57,1.98)
		if antes<1.45 and d.regioes[i]>=1.45:e.avisar("Risco simulado em alta • "+e.CIDADES[i])
	d.exposicao=d.exposicao.filter(func(v):return hoje-v.dia<d.get("janela",90))
	if d.apolice and d.apolice.fim-hoje in [0,3]:e.avisar("Seguro vencido • nova cotação disponível" if hoje==d.apolice.fim else "Seguro de cargas • faltam 3 dias")
	for v in e.frota.carros:
		if v.has("locacao") and hoje>=v.proximo:
			e.despesas("Locação de veículo",v.locacao,true,true)
			v.proximo+=30

static func historico(e)->float:
	var d=e.cia.perfil.gestao62
	var total:=30.0
	var perdas:=0.0
	for r in d.exposicao:
		var peso:=clampf(1.0-(e.caixa.dia-r.dia)/float(d.get("janela",90)),0.0,1.0)
		total+=peso
		if r.tipo!="Entregue":
			perdas+=peso*((1.5 if r.tipo=="Extravio" else 0.35)+minf(2.0,r.perda/15000.0)+0.25*int(r.pago>0))
	return minf(1.85,perdas*6.0/total)

static func cotar(e,k:int,meses:int)->Dictionary:
	if k<0 or k>=PLANOS.size() or meses not in [1,3,12]:return {}
	var d=e.cia.perfil.gestao62
	var p=PLANOS[k]
	var risco:=0.0
	var fator:=0.0
	for i in e.pat.unidades:
		risco+=d.regioes[e.mapa.cd[i].cidade]
		fator+=prevencao(e,i)
	var n:int=e.pat.unidades.size()
	if n==0:risco=1;fator=1;n=1
	var indice:=clampf((0.16+0.84*risco/n+historico(e))*fator/n*(1.0+(50-e.pat.reputacao)*0.003),0.52,3.8)
	var mensal:=roundi(p[2]*indice*(1.0+0.025*minf(10,e.frota.carros.size()))*{1:1.0,3:0.95,12:0.87}[meses])
	var limite:int=p[4]*(1+floori(e.cia.nivel/20.0))
	return {"nome":p[0],"nivel":p[1],"total":mensal*meses,"mensal":mensal,"franquia":p[3],"limite":limite,"restante":limite,"cobre":p[5],"inicio":e.caixa.dia,"fim":e.caixa.dia+30*meses,"numero":d.protocolo+1}

static func vigente(e)->int:
	var a=e.cia.perfil.gestao62.apolice
	return a.numero if a and e.caixa.dia>=a.inicio and e.caixa.dia<a.fim else 0

static func assinar(e,k:int,meses:int)->bool:
	var d=e.cia.perfil.gestao62
	var a=cotar(e,k,meses)
	if not a or vigente(e) or not e.cia.P62.exigir(e,a.nivel,"seguro de cargas"):return false
	if not e.despesas("Seguro de cargas • "+a.nome,a.total):return false
	d.apolice=a
	d.protocolo=a.numero
	e.avisar("Cargas cobertas em novos contratos • "+a.nome)
	return true

static func noite(e)->bool:
	var h:int=e.cia.Patio.Turno.hora(e)
	return h<6 or h>=19
static func prob(e,c,cidade:int,km:float,v:int,escuro:bool)->float:
	var d=e.cia.perfil.gestao62
	var peso:=1.0+minf(0.55,km/240.0)+minf(0.50,c.declarado/15000.0)+0.25*int(c.get("fragil",false))
	if v>=0:peso+=clampf((100-e.frota.carros[v].estado)/130.0,0,0.6)
	return clampf(0.02*d.regioes[cidade]*peso*(1.0+0.22*historico(e))*prevencao(e,c.get("unidade",e.unidade))*(1.5 if escuro else 1.0),0.003,0.15)

static func registrar(e,c,id:int,tipo:String)->bool:
	if c.estado!="Ativo" or id not in c.ids or id in c.get("avaliados",{}):return false
	if not c.has("avaliados"):c.avaliados={}
	c.avaliados[id]=tipo
	var d=e.cia.perfil.gestao62
	var perda:int=roundi(c.declarado*{"Extravio":1.0,"Avaria":0.4,"Acidente":0.6,"Interrupção":0.2}.get(tipo,0.0))
	var r={"dia":e.caixa.dia,"ct":c.id,"id":id,"tipo":tipo,"declarado":c.declarado,"perda":perda,"pago":0,"franquia":0,"seguro":c.get("police62",0),"cidade":c.regiao62}
	d.exposicao.append(r)
	if tipo=="Entregue":return true
	d.eventos.append(r)
	d.regioes[c.regiao62]=minf(1.98,d.regioes[c.regiao62]+(0.22 if perda else 0.045))
	var a=d.apolice
	var antigo=e.caixa.contexto
	e.caixa.contexto={"unidade":c.unidade,"ct":c.id,"veiculo":c.veiculo}
	if perda:
		if r.seguro and vigente(e)==r.seguro and tipo in a.cobre:
			r.franquia=mini(perda,a.franquia)
			r.pago=mini(a.restante,perda-r.franquia)
			a.restante-=r.pago
			if r.pago:
				e.caixa.movimentar("Indenização recebida • "+c.id,r.pago)
				e.caixa.mes.despesas-=r.pago
		e.despesas("Indenização paga • "+tipo,perda,true,true)
	else:
		r.perda=maxi(20,roundi(0.025*c.valor))
		e.despesas("Multa • "+tipo,r.perda,true,true)
		e.pat.reputacao=maxi(0,e.pat.reputacao-1)
		var acli=e.cia.clientes[c.cliente]
		acli.pontos=maxi(0,acli.pontos-3)
	e.caixa.contexto=antigo
	c.perda62=c.get("perda62",0)+r.perda-r.pago
	e.avisar("%s • volume %d • %s"%[c.id,id,tipo])
	return true

static func entrega(e,c,id:int)->String:
	if id in c.get("avaliados",{}):return "Entregue"
	var escuro:=noite(e)
	if escuro:c.noturna=true
	var tipo:="Entregue"
	if e.aleatorio.randf()<prob(e,c,c.regiao62,c.dist,c.veiculo,escuro):
		var lista=["Atraso","Interrupção","Acidente","Avaria","Extravio","Falha mecânica"]
		if c.modo==2:lista.append_array(["Destinatário ausente","Endereço indisponível","Tentativa frustrada"])
		tipo=lista[e.aleatorio.randi_range(0,lista.size()-1)]
	registrar(e,c,id,tipo)
	return tipo
