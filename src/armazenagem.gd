extends RefCounted
## Cada endereço pertence a uma peça física. Só vagas e IDs são persistidos,
## sem referências cruzadas entre contratos, mercadorias e planta.
const P=preload("res://src/planta.gd")
const Pal=preload("res://src/paletes53.gd")
const T=preload("res://src/turno53.gd")
const CHAO=22
const RACK=1
const ALCANCE={12:0,19:0,21:1,3:2,20:2}

static func instalar(u,obj):
	if obj.k not in [CHAO,RACK] or obj.has("vagas"):return
	obj.vagas=[]
	for nivel in (3 if obj.k==RACK else 1):
		for lado in (2 if obj.k==RACK else 1):
			var nome:String
			if obj.k==CHAO:
				u.seq_ch=u.get("seq_ch",0)+1
				nome="CH-%03d"%u.seq_ch
			else:nome="PP-%s-%d-%d"%[Pal.serie(obj),lado+1,nivel+1]
			obj.vagas.append({"id":nome,"serie":Pal.serie(obj),"lado":lado,"nivel":nivel,
				"limite":Pal.KG[12] if obj.k==CHAO else 1020,"capacidade":1,"reserva":"","palete":"","ids":[]})
	alinhar(obj)

static func alinhar(obj):
	for v in obj.get("vagas",[]):
		v.celula=obj.c+Vector2i(v.lado,0) if obj.get("r",0)%2==0 else obj.c+Vector2i(0,v.lado)
		v.acesso=v.celula+P.frente(obj.get("r",0))

static func protegido(obj)->bool:
	return obj.get("vagas",[]).any(func(v):return v.reserva!="" or v.palete!="")

static func vagas(u)->Array:
	var lista:=[]
	for obj in u.planta:lista.append_array(obj.get("vagas",[]))
	return lista

static func buscar(u,nome:String)->Dictionary:
	for obj in u.planta:
		for v in obj.get("vagas",[]):
			if v.id==nome:return v
	return {}

static func operador(e,i:int,k:int,j:int)->bool:
	if j<0 or j>=e.pat.equipe.size():return false
	var a=e.pat.equipe[j]
	if a.unidade!=i or a.get("andar",0) or a.has("subida"):return false
	return T.apto(a,10 if k in [12,19] else 3) or (k==12 and T.apto(a,0))

static func maquinas(e,i:int)->Array:
	var u=e.pat.unidades[i]
	var lista:=[]
	for m in u.planta:
		if m.k not in ALCANCE or not u.equip[m.k] or m.get("estado",100)<20:continue
		for j in e.pat.equipe.size():
			if operador(e,i,m.k,j):
				lista.append(m)
				break
	lista.sort_custom(func(a,b):return Pal.VELOCIDADE[a.k]>Pal.VELOCIDADE[b.k])
	return lista

static func capacidade(e,i:int,peso:=0.0)->Dictionary:
	var u=e.pat.unidades[i]
	var maquinas_ok:=maquinas(e,i)
	var teto:=-1
	for m in maquinas_ok:
		if peso<=Pal.KG[m.k]:teto=maxi(teto,ALCANCE[m.k])
	var d:={"fisica":0,"chao":0,"vertical":0,"ocupadas":0,"reservadas":0,"inacessiveis":0,"livres":[]}
	for v in vagas(u):
		d.fisica+=1
		if v.id.begins_with("CH"):d.chao+=1
		else:d.vertical+=1
		var apta:bool=v.nivel<=teto and peso<=v.limite
		if not apta:d.inacessiveis+=1
		if v.palete:d.ocupadas+=1
		elif v.reserva:d.reservadas+=1
		elif apta:d.livres.append(v.id)
	d.disponivel=d.livres.size()
	return d

# O limite comercial de 16 caixas por palete vem da tabela de diárias.
# Respeita também dimensões, tara, lotação do veículo e divisão por viagem.
static func lotes(e,c,tipo:int,cap:int,viagens:int)->Array:
	if c.kg<=0 or c.m3<=0 or c.q<=0:return []
	var modelo=e.frota.MODELOS[3]
	var limite:=mini(16,mini(Pal.limite(c,modelo),floori((modelo[2]-20.0)/c.kg)))
	if tipo>=0:limite=mini(limite,Pal.limite(c,e.frota.MODELOS[tipo]))
	if limite<1:return []
	var lista:=[]
	var falta:int=c.q
	for j in maxi(1,viagens):
		var n:=ceili(float(falta)/maxi(1,viagens-j))
		if tipo>=0 and n>cap:return []
		falta-=n
		while n>0:
			var q:=mini(n,limite)
			lista.append({"q":q,"viagem":j})
			n-=q
	return lista

static func reservar(e,c,grupos:Array):
	c.fisico=true
	var i:int=c.unidade
	var livres:Array=capacidade(e,i,c.kg*grupos[0].q+20).livres
	var destino:Array=capacidade(e,c.outra,c.kg*grupos[0].q+20).livres if c.outra>=0 else []
	var inicio:=0
	for g in grupos:
		var v=buscar(e.pat.unidades[i],livres.pop_front())
		v.reserva=c.id
		var p={"id":c.id+"-P%03d"%(c.paletes.size()+1),"contrato":c.id,"destino":c.destino,
			"inicio":inicio,"altura":0.16,"q":g.q,"viagem":g.viagem,"ids":[],"kg":20+c.kg*g.q,"m3":0.16+c.m3*g.q,
			"endereco":v.id,"estado":"Programado","local":"Cliente","filme":true,"vaga":0}
		if destino:
			p.filial=destino.pop_front()
			buscar(e.pat.unidades[c.outra],p.filial).reserva=c.id
		c.paletes.append(p)
		inicio+=g.q
	if not c.coleta:c.remessa.cap=grupos[0].q
	c.prazo+=grupos.size()*125

static func identificar(e,c):
	for p in c.paletes:
		p.ids=c.ids.slice(p.inicio,p.inicio+p.q)
		var v=e.produtos.itens[p.ids[0]]
		p.altura=0.16+v.dim.z*ceili(float(p.q)/(floori(1.0/v.dim.x+0.00001)*floori(1.2/v.dim.y+0.00001)))
		for id in p.ids:e.produtos.itens[id].palete=p.id

static func limpar(e,c,ok:bool):
	for i in [c.unidade,c.outra]:
		if i<0:continue
		for v in vagas(e.pat.unidades[i]):
			if v.reserva==c.id:v.reserva=""
			if v.ids and v.ids[0] in c.ids and not ok:
				v.ids=[]
				v.palete=""
	if not ok or c.outra<0:
		for id in c.ids:e.produtos.itens[id].erase("vaga62")

static func mover_para(e,i:int,de:String,para:String)->bool:
	var u=e.pat.unidades[i]
	var a:=buscar(u,de)
	var b:=buscar(u,para)
	if not a or not b or not a.palete or a.reserva or b.palete or b.reserva:return false
	var c=e.cia.ofertas[e.produtos.itens[a.ids[0]].contrato]
	if c.estado!="Ativo" or c.fase!="Guarda" or c.has("mudanca") or c.transporte:return false
	var p=c.paletes.filter(func(x):return x.id==a.palete)[0]
	if p.kg>b.limite or not maquinas(e,i).any(func(m):return ALCANCE[m.k]>=maxi(a.nivel,b.nivel) and p.kg<=Pal.KG[m.k]):return false
	c.mudanca=para
	c.remanejar=p.id
	b.reserva=c.id
	return true

static func iniciar(e,c,p,acao:String,i:int,a:Vector2i,b:Vector2i,origem:Dictionary,destino:Dictionary)->bool:
	var u=e.pat.unidades[i]
	if origem and origem.palete!=p.id:return false
	if destino and (destino.palete or destino.reserva!=c.id or destino.limite<p.kg):return false
	var altura:=maxi(origem.get("nivel",0),destino.get("nivel",0))
	var rota:=Pal.caminho(u,a,b)
	if not rota:c.bloqueio="Libere o corredor da carga";return false
	for m in maquinas(e,i):
		if ALCANCE[m.k]<altura or p.kg>Pal.KG[m.k]:continue
		if acao in ["embarcar","descarregar"] and m.k in [12,19] and not u.equip[18] and e.cia.Patio.tipo(e,c) not in [1,2,3,4,7]:continue
		var serie:=Pal.serie(m)
		if e.cia.ativos.any(func(id):return e.cia.ofertas[id].get("maquina","")==serie):continue
		var j:int=c.dest_aux if i==c.outra else c.aux
		if not operador(e,i,m.k,j):
			j=T.escolher(e,i,10 if m.k in [12,19] else 3)
			if j<0 and m.k==12:j=T.escolher(e,i,0)
		if j<0:continue
		var ida:=Pal.caminho(u,m.c,a)
		var volta:=Pal.caminho(u,b,m.c)
		if not ida or not volta:continue
		var tempo:float=P.PASSO/(Pal.VELOCIDADE[m.k]*(1+e.pat.equipe[j].nivel*0.04))
		c.maquina=serie
		c.paleteiro=j
		c.transporte={"unidade":i,"filial":i==c.outra,"serie":serie,"k":m.k,"palete":p.id,"passo":0,"tempo":0.0,
			"acao":acao,"de":origem.get("id",""),"para":destino.get("id",""),"rotas":[ida,rota,volta],
			"tempos":[0.6,maxf(0.4,(ida.size()-1)*tempo),0.36,0.48,0.25+altura*0.5,maxf(0.5,(rota.size()-1)*tempo),0.32+altura*0.5,0.4,maxf(0.5,(volta.size()-1)*tempo)],
			"saida":acao=="embarcar","descarga":acao=="descarregar"}
		c.bloqueio=""
		return true
	c.bloqueio="Aguarde equipamento compatível e operador livre"
	return false

static func etapa(e,c,p,acao:String,dt:float)->bool:
	var filial:bool=c.fase=="Descarga na filial"
	var i:int=c.outra if filial else c.unidade
	var u=e.pat.unidades[i]
	var vaga:=buscar(u,p.filial if filial else p.endereco)
	var doca:=Pal.embarque(u,c.dest_baia if filial else c.baia)
	if doca!=P.AUTO:
		var frente:=P.indice(u,doca+Vector2i.UP)
		if frente>=0 and u.planta[frente].k not in [16,17]:doca+=Vector2i.RIGHT
	var tria:=Pal.zona(u,16)
	var exp:=Pal.zona(u,17)
	if not c.transporte:
		match acao:
			"descarregar":
				if not p.ids.all(func(id):return c.carga.any(func(v):return v.id==id)):return false
				iniciar(e,c,p,acao,i,doca,tria,{},{})
			"guardar":iniciar(e,c,p,acao,i,tria,vaga.acesso,{},vaga)
			"separar":iniciar(e,c,p,acao,i,vaga.acesso,exp,vaga,{})
			"embarcar":iniciar(e,c,p,acao,i,exp,doca,{},{})
			"mudar":
				var nova:=buscar(u,c.mudanca)
				iniciar(e,c,p,acao,i,vaga.acesso,nova.acesso,vaga,nova)
		return false
	var tr=c.transporte
	if tr.palete!=p.id or tr.acao!=acao or tr.unidade!=i:return false
	var maquinas_ok:Array=u.planta.filter(func(m):return m.k==tr.k and Pal.serie(m)==tr.serie and m.get("estado",100)>=20)
	if not maquinas_ok or not operador(e,i,tr.k,c.paleteiro) or not u.equip[tr.k] or p.kg>Pal.KG[tr.k]:
		c.bloqueio="Confira a máquina e o operador"
		return false
	tr.tempo+=dt*e.cia.P62.ritmo_manobra(c)
	tr.ultimo_avanco=e.tempo
	if tr.tempo<tr.tempos[tr.passo]:return false
	if tr.passo==4:
		if tr.de:
			var de:=buscar(u,tr.de)
			if de.palete!=p.id or de.ids!=p.ids:return false
			de.palete=""
			de.ids=[]
			de.reserva=c.id
			for id in p.ids:e.produtos.itens[id].erase("vaga62")
		if tr.descarga:
			c.carga=c.carga.filter(func(v):return v.id not in p.ids)
		p.local=tr.serie
		p.estado="Em movimento"
		for id in p.ids:e.produtos.mover(id,"Em movimento • "+tr.serie,e.tempo)
	if tr.passo==6:
		if tr.para:
			var para:=buscar(u,tr.para)
			if para.palete or para.reserva!=c.id or para.limite<p.kg or para.nivel>ALCANCE[tr.k]:return false
			para.palete=p.id
			para.ids=p.ids.duplicate()
			para.reserva=""
			p.local=para.id
			p.estado="Transferido" if filial else "Armazenada"
			if not filial:p.endereco=para.id
			for id in p.ids:
				if id not in u.volume:u.volume.append(id)
				var v=e.produtos.itens[id]
				v.vaga62={"id":para.id,"serie":para.serie,"vaga":para.lado,"nivel":para.nivel,"celula":para.celula}
				v.unidade=i
				e.produtos.mover(id,p.estado,e.tempo)
				if filial:
					c.recibos[id]={"hora":e.tempo,"local":c.posicao,"viagem":c.etapa,"baia":c.dest_baia,"auxiliar":c.dest_aux,"operador":c.paleteiro,"maquina":tr.serie,"palete":p.id}
					c.entregue+=1
					e.despachadas+=1
		elif tr.descarga:
			p.estado="Recebimento"
			p.local="Triagem"
			for id in p.ids:e.produtos.mover(id,"Aguardando conferência",e.tempo)
		elif acao=="separar":
			p.estado="Expedição"
			p.local="Expedição"
			for id in p.ids:
				c.separados[id]=e.tempo
				e.produtos.mover(id,"Aguardando expedição",e.tempo)
		elif acao=="embarcar":
			if not c.externo:
				if not Pal.carregar(e,c,p):c.bloqueio="Confira o manifesto do palete";return false
			else:
				if not p.ids.all(func(id):return id in u.volume and id in c.remessa.ids and id in c.conferidos and id not in c.recibos):return false
				p.estado="A bordo"
				p.local=c.remessa.placa
				p.vaga=0
				for id in p.ids:
					u.volume.erase(id)
					var slot=e.cia.Patio.lugar(e.frota.MODELOS[c.remessa.tipo],c,id)
					slot.palete=p.id
					c.carga.append(slot)
					e.produtos.mover(id,"Retirada externa",e.tempo)
		if tr.de:buscar(u,tr.de).reserva=""
	tr.passo+=1
	tr.tempo=0.0
	if tr.passo<tr.tempos.size():return false
	maquinas_ok[0].estado=maxf(19,maquinas_ok[0].estado-0.15)
	T.conta(e,c.paleteiro)
	Pal.liberar(c)
	return true

static func selecionar(c,estados:Array)->Dictionary:
	for p in c.paletes:
		if c.transporte:
			if c.transporte.palete==p.id:return p
		elif p.estado in estados and (p.ids[0] in c.remessa.ids if c.externo else p.viagem==c.etapa):return p
	return {}

static func receber(e,c,dt:float):
	var filial:bool=c.fase=="Descarga na filial"
	var p:=selecionar(c,["Recebimento","A bordo"] if filial else ["A bordo"])
	if not p:return
	var acao:String=c.transporte.get("acao","guardar" if p.estado=="Recebimento" else "descarregar")
	if not etapa(e,c,p,acao,dt):return
	if filial:
		if acao=="guardar" and not c.carga:e.cia.Ordem.fase(c,"Saída da filial")
		return
	c.pendentes.append_array(p.ids)
	if not c.carga or c.coleta:e.cia.Ordem.fase(c,"Conferência")

static func guardar(e,c,dt:float):
	var p:=selecionar(c,["Recebimento"])
	if not p or not etapa(e,c,p,"guardar",dt):return
	for id in p.ids:c.pendentes.erase(id)
	if not c.pendentes:
		c.remessa.recebidos=c.entrada
		e.cia.Ordem.fase(c,"Ir à garagem")

static func retirar(e,c,dt:float):
	var p:=selecionar(c,["Armazenada","Expedição"])
	if not p:return
	var acao:String=c.transporte.get("acao","separar" if p.estado=="Armazenada" else "embarcar")
	if not etapa(e,c,p,acao,dt) or acao!="embarcar":return
	if c.externo:
		if c.carga.size()==c.remessa.ids.size():e.cia.Ordem.fase(c,"Ir à garagem")
	elif c.carga.size()==e.cia.Ordem.tamanho(c):
		c.carregada=c.etapa
		e.cia.Ordem.fase(c,"Validar manifesto")

static func reorganizar(e,c,dt:float):
	for p in c.paletes:
		if p.id==c.remanejar and etapa(e,c,p,"mudar",dt):
			c.erase("mudanca")
			c.erase("remanejar")
			return

# A transferência é conciliada na entrega. A retirada local no dia seguinte
# conserva o mesmo palete até sua chegada física à expedição da filial.
static func retirar_filial(e,r,dt:float)->bool:
	var i:int=r.unidade
	var u=e.pat.unidades[i]
	if not e.cia.P62.aberto(e,i):return false
	if not r.has("servico"):
		if not e.cia.livre(u):return false
		var origem=e.cia.ofertas[r.ct]
		var paletes:Array=origem.paletes.duplicate(true)
		for p in paletes:p.endereco=p.filial
		r.servico={"id":r.ct,"unidade":i,"outra":-1,"aux":-1,"baia":-1,"fase":"Retirada local",
			"fisico":true,"externo":false,"veiculo":-1,"paletes":paletes,"maquina":"","transporte":{},
			"paleteiro":-1,"separados":{},"bloqueio":""}
		u.reserva=r.ct
	var c=r.servico
	var p=c.paletes.front()
	if not etapa(e,c,p,"separar",dt):return false
	for id in p.ids:
		u.volume.erase(id)
		e.produtos.finalizar(id,e.tempo)
	c.paletes.pop_front()
	if c.paletes:return false
	u.reserva=""
	return true
