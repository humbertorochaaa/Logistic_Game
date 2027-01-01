extends RefCounted
## Obras, deslocamentos e ativos da rede. O relógio é o da simulação.
const PL=preload("res://src/planta.gd")
const OBRAS=["Mezanino + escada","Pavimento completo","Elevador","Completar mezanino"]
const CUSTOS=[4800,12500,8600,7700]
const PRAZOS=[30,85,50,55]

static func migrar(u,i:int):
	# A mesa antiga vira um crédito patrimonial, sem movimentar caixa nem duplicar o PC.
	if u.equip[9]:
		u.mobiliario=u.get("mobiliario",0)+350*u.equip[9]
		u.manut=maxi(0,u.get("manut",0)-4*u.equip[9])
		u.planta=u.planta.filter(func(p):return p.k!=9)
		u.equip[9]=0
	for p in u.planta:p.merge({"andar":0,"unidade":i,"estado":100.0})

static func requisito(e,i:int,k:int)->String:
	var u=e.pat.unidades[i]
	var n:int=u.get("andares",0)
	var area:int=e.mapa.cd[i].area
	if e.cia.P62.ativo(e.cia) and e.cia.nivel<[14,21,25,21][k]:return "Nível %d necessário"%[14,21,25,21][k]
	if u.has("obra"):return "Obra em curso"
	if not u.propria:return "Compre o imóvel para construir"
	if k==0 and n:return "Apenas no primeiro andar"
	if k==1 and (n>=2 or (n and area<500) or area<300 or u.get("mezanino",false)):return "Exige 300 m² no primeiro ou 500 m² e laje completa no segundo"
	if k==2 and (not n or u.get("elevador",false)):return "Exige andar sem elevador"
	if k==3 and (not u.get("mezanino",false) or area<300):return "Exige mezanino e 300 m²"
	if e.saldo<CUSTOS[k]:return "Caixa insuficiente"
	return ""

static func construir(e,i:int,k:int)->bool:
	if k<0 or k>=OBRAS.size() or i not in e.pat.unidades:return false
	var motivo:=requisito(e,i,k)
	if motivo:e.avisar(motivo);return false
	e.caixa.contexto={"unidade":i}
	if not e.despesas(OBRAS[k],CUSTOS[k],false):return false
	e.pat.unidades[i].obra={"k":k,"fim":e.tempo+PRAZOS[k]}
	e.avisar("Obra iniciada • "+OBRAS[k])
	return true

static func reservada(e,i:int)->bool:
	for id in e.cia.ativos:
		var c=e.cia.ofertas[id]
		if c.get("posto",-1)==i and (c.get("fiscal_id",-1)>=0 or c.get("financeiro_id",-1)>=0):return true
	for u in e.pat.unidades.values():
		if u.has("frete") and i in [u.frete.de,u.frete.para]:return true
	return false

static func trajeto(e,i:int,j:int,pesado:=false)->Dictionary:
	if i==j or i not in e.pat.unidades or j not in e.pat.unidades:return {}
	var via=e.mapa.viagem(e,e.mapa.cd[i].no,e.mapa.cd[j].no,11 if pesado else 1)
	if not via:return {}
	var km:float=e.mapa.distancia(via)
	return {"de":i,"para":j,"via":via,"inicio":e.tempo,"fim":e.tempo+5+km/0.25,"km":km}

static func remanejar(e,i:int,j:int,tipo:String,n:int)->bool:
	var u=e.pat.unidades[i]
	if j not in e.pat.unidades or not e.cia.livre(u) or reservada(e,i) or reservada(e,j):return false
	var destino=e.pat.unidades[j]
	if not e.cia.livre(destino):return false
	var v
	if tipo=="frota":
		if n<0 or n>=e.frota.carros.size():return false
		v=e.frota.carros[n]
		if v.unidade!=i or v.roubado or v.estado<20 or not e.cia.Patio.V.acesso(e,j,v.tipo):return false
	elif tipo=="item":
		if n<0 or n>=u.planta.size():return false
		v=u.planta[n]
		if v.k not in [3,5,7,12,13,19,20,21] or v.get("andar",0)!=0:return false
		var requisito:int=e.cia.cfg.itens[v.k][5]
		if requisito>=0 and not destino.equip[requisito]:return false
		if u.equip[v.k]==1:
			for p in u.planta:
				if e.cia.cfg.itens[p.k][5]==v.k:return false
	else:return false
	var r:=trajeto(e,i,j,tipo=="item" or e.cia.Patio.V.CATEGORIA[v.tipo]>=4)
	if not r:return false
	if tipo=="item":
		var piso=destino.duplicate()
		piso.vista=0
		r.c=PL.livre(piso,j,v.k,v.get("r",0))
		if r.c==PL.AUTO or not e.cia.Patio.acesso(piso,v.k,r.c,-1):return false
	var custo:=ceili(45+r.km*3)
	e.caixa.contexto={"unidade":i}
	if not e.despesas("Frete de apoio",custo):return false
	r.tipo=tipo
	r.n=n
	if tipo=="item":
		r.item=v
		u.planta.remove_at(n)
		ajustar(e,u,v.k,-1)
	else:
		v.unidade=-1
		if u.preferencia==n:u.preferencia=-1
	u.frete=r
	e.cia.vitrine(e)
	return true

static func ajustar(e,u,k:int,sinal:int):
	var item=e.cia.cfg.itens[k]
	u.equip[k]+=sinal
	u.linha62=PL.linha(u)
	u.valor+=sinal*int(item[1])
	u.energia+=sinal*roundi(item[3]*e.cia.cfg.economia.energia)
	u.manut+=sinal*int(item[4])

static func passo(e):
	for i in e.pat.unidades:
		var u=e.pat.unidades[i]
		if u.has("obra") and e.tempo>=u.obra.fim:
			var k:int=u.obra.k
			u.valor+=CUSTOS[k]
			if k==2:u.elevador=true
			else:
				u.mezanino=k==0
				if k!=3:u.andares=u.get("andares",0)+1
			u.erase("obra")
			e.avisar(e.mapa.cd[i].id+" • "+OBRAS[k]+" concluído")
		if u.has("frete") and e.tempo>=u.frete.fim:
			var r=u.frete
			var dest=e.pat.unidades[r.para]
			if r.tipo=="item":
				r.item.c=r.c
				r.item.unidade=r.para
				dest.planta.append(r.item)
				ajustar(e,dest,r.item.k,1)
			else:
				e.frota.carros[r.n].unidade=r.para
				e.frota.carros[r.n].km+=r.km
			u.erase("frete")
			e.avisar("Transferência concluída • "+e.mapa.cd[r.para].id)
	for a in e.pat.equipe:
		if a.has("viagem") and e.tempo>=a.viagem.fim:
			a.unidade=a.viagem.para
			a.andar=0
			a.erase("viagem")
		if a.has("subida") and e.tempo>=a.subida.fim:
			a.andar=a.subida.para
			a.erase("subida")
