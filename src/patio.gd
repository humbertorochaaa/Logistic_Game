extends RefCounted
## A planta é a fonte de verdade. Aberturas na fachada têm uma chave espacial estável.
const Planta=preload("res://src/planta.gd")
const M=preload("res://src/manobra.gd")
const Turno=preload("res://src/turno53.gd")
const V=preload("res://src/veiculos53.gd")
const MOVIMENTO=["Aproximação","Estacionando de volta","Fechando","Recolhendo"]
const FILA=["Fila","Fila de retorno"]
const DURACAO=[3.6,2.55,2.35,2.18,2.45,2.3,2.55,2.39,2.48,2.58,3.0,2.72,2.82]
const METODO=["Baú articulado","Tampa basculante","Portas duplas","Ponte niveladora","Plataforma elevatória","Paleteira","Empilhadeira","Porta lateral","Baú rígido","Eixo duplo","Engate","Semirreboque","Contêiner"]
static func locais(e,i:int)->Array:
	var u=e.pat.unidades[i]
	var a:=[]
	for obj in u.planta:
		if obj.k in [0,15]:
			var x:=roundi(Planta.centro(obj.k,obj.c).x)
			a.append({"x":x,"cel":obj.c,"moto":obj.k==15,"tipo":"M" if obj.k==15 else "D","unidade":i,"orientacao":"+Y","via":e.mapa.cd[i].no})
	a.sort_custom(func(b,c):return b.x<c.x)
	for j in a.size():
		var d=a[j]
		d.id=d.tipo+str(j+1)
		d.uso=u.get("usos",{}).get(d.x,"Misto")
		d.estado=u.get("interditadas",{}).get(d.x,"Disponível")
		d.maximo=0 if d.moto else (3 if d.tipo=="Rua" or e.mapa.cd[i].acesso=="VUC" else 6)
		if d.via<0 or e.mapa.arestas[d.via].is_empty():d.estado="Sem via"
		d.ct=""
		for id in e.cia.ativos:
			var c=e.cia.ofertas[id]
			if c.outra==i and c.get("dest_baia",-1)==d.x:
				d.estado="Transferência"
				d.ct=id
				continue
			if c.unidade!=i or c.get("baia",-1)!=d.x:continue
			if d.estado=="Disponível":d.estado=estado(c)
			d.ct=id
	return a

static func estado(c)->String:
	match c.fase:
		"Aproximação","Estacionando de volta":return "Aproximação" if c.t<M.CHEGADA else "Manobra"
		"Estacionado","Retorno confirmado":return "Estacionado"
		"Carregando","Descarregando":return c.fase
		"Aguardando saída":return "Aguarda liberação"
		"Fechando","Recolhendo":return "Em saída"
	return "Reservada"

static func alternar(e,i:int,x:int):
	for d in locais(e,i):
		if d.x!=x or d.ct or d.estado=="Sem via":continue
		var u=e.pat.unidades[i]
		if not u.has("interditadas"):u.interditadas={}
		u.interditadas[x]={"Disponível":"Manutenção","Manutenção":"Bloqueada","Bloqueada":"Disponível"}[d.estado]

static func servicos(s,i:int)->Array:
	var lista:=[]
	for id in s.ativos:
		if s.ofertas[id].unidade==i:lista.append(s.ofertas[id])
	return lista

static func empregado(e,i:int,k:int,campo:String)->int:
	return Turno.escolher(e,i,k)

static func compativel(d,t:int)->bool:
	return t!=10 and d.moto==(t==0) and V.CATEGORIA[t]<=d.maximo

static func ordenar(a,b):
	var pa:float=-120*a.get("prioridade",0)+a.inicio+a.prazo-(20 if a.fase=="Fila de retorno" else 0)-(12 if a.modo in [4,11] else 0)
	var pb:float=-120*b.get("prioridade",0)+b.inicio+b.prazo-(20 if b.fase=="Fila de retorno" else 0)-(12 if b.modo in [4,11] else 0)
	return pa<pb or (pa==pb and a.id<b.id)

static func despachar(s,e):
	var fila:=[]
	var corredores:={}
	for id in s.ativos:
		var c=s.ofertas[id]
		if c.fase in MOVIMENTO or c.fase=="Reservada":corredores[c.unidade]=true
		if c.fase in FILA or c.fase in ["Saída autorizada","Ir à garagem"]:fila.append(c)
	fila.sort_custom(ordenar)
	for c in fila:
		var i:int=c.unidade
		if i in corredores:c.bloqueio="Aguarde a manobra no corredor";continue
		c.bloqueio=""
		if c.fase in ["Saída autorizada","Ir à garagem"]:
			c.fase="Fechando" if c.fase=="Saída autorizada" else "Recolhendo"
		else:
			var t:int=tipo(e,c)
			var u=e.pat.unidades[i]
			var atendendo=servicos(s,i).filter(func(o):return o.baia>=0)
			var vagas=locais(e,i).filter(func(d):
				if not permite(d,t,uso(c)) or d.estado!="Disponível":return false
				if not c.has("fisico") and c.get("agrupar",false) and not c.externo and not e.cia.Ordem.Pal.caminho(u,e.cia.Ordem.Pal.zona(u,17),d.cel):return false
				for outro in atendendo:
					if t in [9,11,12] or tipo(e,outro) in [9,11,12]:return false
					var folga:=maxi(18,ceili((V.FORMA[t][0]+V.FORMA[tipo(e,outro)][0])*0.5)+10)
					if absi(outro.baia-d.x)<folga:return false
				return true)
			if vagas.is_empty():c.bloqueio="Aguardando baia livre de "+uso(c).to_lower();continue
			var j:=0
			for n in vagas.size():
				if vagas[n].x>u.get("ultima",-1):j=n;break
			var volta:bool=c.fase=="Fila de retorno"
			if not volta or c.coleta or c.entregue<c.q:
				var ajudante:=empregado(e,i,0,"aux")
				if ajudante<0:c.bloqueio="Aguardando auxiliar disponível";continue
				if not volta and not c.externo and not c.coleta and (c.entregue>=c.ids.size() or c.ids[c.entregue] not in u.volume):continue
				c.aux=ajudante
				c.operador=-1
				if not c.has("fisico") and not c.get("agrupar",false) and (t==6 or (t==5 and not u.equip[12]) or c.modo in [7,8,10]) and u.equip[3] and servicos(s,i).filter(func(v):return v.get("operador",-1)>=0).size()<u.equip[3]:
					c.operador=empregado(e,i,3,"operador")
				if c.modo in [7,8,10] and not c.get("agrupar",false) and c.operador<0:c.aux=-1;c.bloqueio="Aguarde empilhadeira e operador";continue
			c.baia=vagas[j].x
			c.uso=uso(c)
			c.estacionado=false
			u.ultima=c.baia
			c.proxima_fase="Estacionando de volta" if volta else "Aproximação"
			c.fase="Reservada"
		c.t=0.0
		corredores[i]=true

static func liberar(c):
	c.estacionado=false
	c.baia=-1
	c.aux=-1
	c.operador=-1

static func segundos(e,c)->float:
	return (1.48 if c.externo else DURACAO[tipo(e,c)])/minf(c.ritmo,1.85)

static func cabe(m,c)->int:
	if not m[2]:return 0
	var d:Vector3=c.get("dim",Vector3(0.32,0.4,0.25))
	if minf(d.x,minf(d.y,d.z))<=0 or c.m3<=0 or c.kg<=0:return 0
	if d.x>m[3] or d.y>m[4] or d.z>m[5]:return 0
	var volume:=maxf(c.m3,d.x*d.y*d.z)
	var n:=mini(floori(m[3]*m[4]*m[5]/volume),floori(float(m[2])/c.kg))
	return mini(n,mini(m[8],floori(m[3]/d.x))*mini(m[9],floori(m[4]/d.y))*mini(m[10],floori(m[5]/d.z)))

static func lugar(m,c,id:int)->Dictionary:
	# Fundo primeiro, alternando os lados para equilibrar as fileiras.
	var d:Vector3=c.get("dim",Vector3(0.32,0.4,0.25))
	var largura:=mini(m[8],floori(m[3]/d.x))
	var altura:=mini(m[10],floori(m[5]/d.z))
	var j:int=c.carga.size()
	var linha:=floori(j/float(largura))
	var col:int=[[0],[0,1],[1,0,2],[1,2,0,3]][largura-1][j%largura]
	return {"id":id,"x":col,"z":linha%altura,"y":floori(linha/float(altura)),"kg":c.kg,"m3":c.m3,"ordem":j}


# A nova abertura ocupa duas células. Rotas em execução já têm os
# trajetos de ida, transporte e retorno gravados até o fim da manobra.
static func impedimento_doca(e,i:int,cel:Vector2i)->String:
	var u=e.pat.unidades[i]
	var limite:=mini(3,e.mapa.cd[i].get("docas",3))
	if u.equip[0]>=limite:return "Limite de docas deste imóvel • %d de %d"%[u.equip[0],limite]
	for origem in e.pat.unidades.values():
		if origem.has("frete") and origem.frete.para==i and origem.frete.tipo=="item":
			return "Aguarde a chegada do equipamento transferido"
	var area:=Rect2i(cel,Planta.MEDIDAS[0])
	var servicos_ativos:=[]
	for id in e.cia.ativos:
		var c=e.cia.ofertas[id]
		if c.unidade==i or c.outra==i:servicos_ativos.append(c)
	for retirada in e.cia.retiradas:
		if retirada.unidade==i and retirada.has("servico"):servicos_ativos.append(retirada.servico)
	for c in servicos_ativos:
		var tr=c.get("transporte",{})
		if tr.get("unidade",-1)!=i:continue
		for rota in tr.rotas:
			for pt in rota:
				if area.has_point(pt):return "Equipamento em passagem • aguarde ou escolha outra posição"
	return ""

static func acesso(u,k:int,cel:Vector2i,j:int)->bool:
	var planta:Array=u.planta.duplicate()
	if j>=0:planta.remove_at(j)
	if k>=0 and k!=8:planta.append({"k":k,"c":cel})
	for p in planta:
		if p.k not in [0,15]:continue
		var livre:=false
		for dx in Planta.MEDIDAS[p.k].x:
			var b:=Planta.indice({"planta":planta},p.c+Vector2i(dx,-1))
			if b==-1 or planta[b].k in [16,17,2,14]:livre=true
		if not livre:return false
	return true


static func tipo(e,c)->int:
	if c.externo:return c.remessa.tipo
	if c.veiculo<0 or c.veiculo>=e.frota.carros.size():return -1
	return e.frota.carros[c.veiculo].tipo

static func uso(c)->String:
	if c.get("fisico",false) and c.get("retirando",false):return "Expedição"
	return "Recebimento" if c.externo or (c.fase=="Fila de retorno" and c.coleta) else "Expedição"

static func permite(d,t:int,finalidade:String)->bool:
	return t>=0 and compativel(d,t) and d.uso in ["Misto",finalidade]

static func configurar(e,i:int,x:int):
	var u=e.pat.unidades[i]
	for d in locais(e,i):
		if d.x!=x or d.ct!="":continue
		if not u.has("usos"):u.usos={}
		u.usos[x]={"Misto":"Recebimento","Recebimento":"Expedição","Expedição":"Misto"}[d.uso]

static func tem(e,i:int,t:int,finalidade:String,livre:=false)->bool:
	for d in locais(e,i):
		if permite(d,t,finalidade) and d.estado not in ["Manutenção","Bloqueada","Sem via"] and (not livre or not d.ct):return true
	return false

static func minimo(e,i:int,guarda:=false)->Array:
	var faltas:=[]
	if i not in e.pat.unidades:return ["Alugue ou compre um galpão"]
	var u=e.pat.unidades[i]
	var eq=u.equip
	if not eq[16]:faltas.append("Triagem para recebimento")
	var novo:bool=e.cia.P62.ativo(e.cia) and not servicos(e.cia,i).any(func(c):return not c.has("fisico"))
	if not eq[10] and not (novo and guarda):faltas.append("Bancada de conferência")
	if novo:
		if not eq[1] and not eq[22]:faltas.append("Área no chão ou porta-paletes")
		if not e.cia.Dep.maquinas(e,i):faltas.append("Paleteira ou empilhadeira com operador")
	elif not eq[1] and not eq[11]:faltas.append("Prateleira ou porta-paletes")
	if (novo or not guarda) and not eq[17]:faltas.append("Área de expedição")
	if not eq[0] and not eq[15]:faltas.append("Doca ou baia de motos")
	if not e.cia.pessoal(e,i,0):faltas.append("Auxiliar")
	if not acesso(u,-1,Vector2i.ZERO,-1):faltas.append("Desobstrua o corredor da doca")
	var no:int=e.mapa.cd[i].no
	if no<0 or e.mapa.arestas[no].is_empty():faltas.append("Sem conexão viária")
	return faltas

static func entrada(e,i:int,c)->Dictionary:
	var no:int=e.mapa.cd[i].no
	var origem:int=c.no
	if origem<0 or no<0:return {}
	if origem==no:origem=e.mapa.arestas[no][0][0]
	var via=e.mapa.viagem(e,origem,no,1,c.get('inflamavel',false) or c.get('explosiva',false))
	if via.is_empty():return {}
	if c.has("min62") and (c.estado=="Oferta" or c.has("fisico")):
		# A remessa do cliente usa VUC com plataforma nivelada, um palete por visita.
		if not tem(e,i,3,"Recebimento") or (c.modo==1 and not tem(e,i,3,"Expedição")):return {}
		via=e.mapa.viagem(e,origem,no,3,c.get("inflamavel",false) or c.get("explosiva",false))
		if not via or c.kg<=0:return {}
		var n:=mini(16,mini(e.cia.Ordem.Pal.limite(c,e.frota.MODELOS[3]),floori((e.frota.MODELOS[3][2]-20.0)/c.kg)))
		if n<1:return {}
		return {"propriedade":"Externo","tipo":3,"cap":n,"via":via,"km":0.0,"ordem":0,"origem":origem,"destino":no,"placa":"","eta":0.0,"recebidos":0}
	for t in ([0,1,2,3] if c.q==1 else [1,2,3,0]):
		if not tem(e,i,t,"Recebimento"):continue
		var cap:=cabe(e.frota.MODELOS[t],c)
		if cap==0 or (cap<c.q and t in [1,2]):continue
		return {"propriedade":"Externo","tipo":t,"cap":cap,"via":via,"km":0.0,"ordem":0,"origem":origem,"destino":no,"placa":"","eta":0.0,"recebidos":0}
	return {}

static func presente(e,c,campo:String,cargo:int)->bool:
	var j:int=c.get(campo,-1)
	if j<0 or j>=e.pat.equipe.size():return false
	var a=e.pat.equipe[j]
	if not a.vivo or a.afastado or a.unidade!=c.unidade or not Turno.apto(a,cargo):return false
	for outro in servicos(e.cia,c.unidade):
		if outro.id!=c.id and outro.get(campo,-1)==j:return false
	return true

static func alinhado(e,c)->bool:
	if not c.estacionado or c.baia<0 or c.get("eixo",-1)!=c.baia:return false
	if c.get("placa_doca","")!=placa(e,c):return false
	var u=e.pat.unidades[c.unidade]
	if u.get("interditadas",{}).get(c.baia,"Disponível")!="Disponível":return false
	for outro in servicos(e.cia,c.unidade):
		if outro.id!=c.id and outro.baia==c.baia:return false
	for d in locais(e,c.unidade):
		if d.x==c.baia and d.ct==c.id and permite(d,tipo(e,c),c.uso):return true
	return false

static func placa(e,c)->String:
	if c.externo:return c.remessa.placa
	return e.frota.carros[c.veiculo].placa if tipo(e,c)>=0 else "—"

