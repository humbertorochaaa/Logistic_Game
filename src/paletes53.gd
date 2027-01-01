extends RefCounted
const T=preload("res://src/turno53.gd")
const P=preload("res://src/planta.gd")
const V=preload("res://src/veiculos53.gd")
const MAQUINAS=[12,19,21,3,20]
const VELOCIDADE={12:24,19:37,21:32,3:43,20:50}
const KG={12:1200,19:1800,21:1400,3:2400,20:4400}
const ETAPAS=["Buscar equipamento","Aproximar","Encaixar garfos","Bombear","Elevar","Transportar","Baixar","Recuar","Devolver"]
static func limite(c,m)->int:
	var d:Vector3=c.get("dim",Vector3(0.32,0.40,0.25))
	if minf(d.x,minf(d.y,d.z))<=0 or c.kg<=0:return 0
	var altura:=minf(1.50,m[5]-0.16)
	var camadas:=mini(1 if c.get("fragil",false) else 4,floori(altura/d.z))
	var base:=floori(1.0/d.x)*floori(1.2/d.y)
	return mini(24,mini(floori(1000.0/c.kg),mini(floori(1.2*altura/maxf(c.m3,0.001)),base*camadas)))
static func capacidade(c,m,t:int)->int:
	var n:=limite(c,m)
	var vagas:int=V.PALETES[t]
	if not n or vagas<1:return 0
	var total:=mini(n*vagas,floori(float(m[2])/c.kg))
	while total>0 and (total*c.kg+20*ceili(float(total)/n)>m[2] or total*c.m3+0.16*ceili(float(total)/n)>m[3]*m[4]*m[5]):total-=1
	return total
static func caminho(u,inicio:Vector2i,fim:Vector2i)->Array:
	if not P.PISO.has_point(inicio) or not P.PISO.has_point(fim):return []
	var fila:=[inicio]
	var anterior:={inicio:inicio}
	while fila:
		var cel:Vector2i=fila.pop_front()
		if cel==fim:
			var rota:=[cel]
			while cel!=inicio:
				cel=anterior[cel]
				rota.push_front(cel)
			return rota
		for passo in [Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP]:
			var viz:Vector2i=cel+passo
			if viz in anterior or not P.PISO.has_point(viz):continue
			var j:=P.indice(u,viz)
			if j>=0 and viz!=fim and u.planta[j].k not in [16,17]:continue
			fila.append(viz)
			anterior[viz]=cel
	return []
static func zona(u,k:int)->Vector2i:
	for p in u.planta:
		if p.k==k:return p.c
	return P.AUTO
static func serie(m)->String:return m.get("serie","EQ-%d-%d"%[m.c.x,m.c.y])
static func embarque(u,x:int)->Vector2i:
	for p in u.planta:
		if p.k==0 and roundi(P.centro(0,p.c).x)==x:return p.c
	return P.AUTO
static func disponivel(e,i:int,t:int)->String:
	var u=e.pat.unidades[i]
	var tr:=zona(u,16)
	var ex:=zona(u,17)
	if not caminho(u,tr,ex):return "Libere um corredor da triagem à expedição"
	var r:="Compre uma paleteira na Loja"
	for m in u.planta:
		if m.k not in MAQUINAS:continue
		if m.get("estado",100.0)<20:r="Revisão do equipamento pendente";continue
		if m.k in [12,19] and not u.equip[18] and t!=4:r="Instale uma niveladora ou use empilhadeira";continue
		if not e.pat.equipe.any(func(a):return a.unidade==i and T.apto(a,10 if m.k in [12,19] else 3)):r="Falta operador habilitado para o equipamento";continue
		if not caminho(u,m.c,tr) or not caminho(u,m.c,ex):r="Libere o acesso da máquina à triagem e expedição";continue
		for p in u.planta:
			if p.k==0 and caminho(u,ex,p.c):return ""
		r="Libere o corredor até a doca"
	return r

static func montar(e,c,id:int):
	var t:int=e.frota.carros[c.veiculo].tipo
	var m=e.frota.MODELOS[t]
	var v=e.produtos.itens[id]
	var d:Vector3=v.dim
	var grupo:int=c.separados.size()-1
	var viagem:=0
	var restantes:int=c.q
	for j in c.viagens:
		var n:=mini(c.cap,ceili(float(restantes)/(c.viagens-j)))
		if grupo<n:break
		grupo-=n
		restantes-=n
		viagem+=1
	var parada:=int(c.modo==2 and grupo>=floori(mini(c.cap,ceili(float(restantes)/(c.viagens-viagem)))/2.0))
	var chave:=[viagem,parada,v.contrato,v.destino,v.mercadoria,v.get("fragil",false),v.dim]
	var p:Dictionary=c.paletes.back() if c.paletes else {}
	if not p or p.chave!=chave or p.ids.size()>=limite(c,m):
		p={"id":c.id+"-P%03d"%(1+c.paletes.size()),"chave":chave,"viagem":viagem,"contrato":c.id,"destino":v.destino,"ids":[],"kg":20,"m3":0.16,"altura":0.16,"estado":"Montagem","local":"Triagem","filme":false}
		c.paletes.append(p)
	p.ids.append(id)
	p.kg+=v.kg
	p.m3+=v.m3
	p.altura=0.16+d.z*ceili(float(p.ids.size())/(floori(1.0/d.x)*floori(1.2/d.y)))
	v.palete=p.id
	e.produtos.mover(id,"Palete "+p.id,e.tempo)

static func liberar(c):
	c.maquina=""
	c.paleteiro=-1
	c.transporte={}

static func reservar(e,c,p,saida:bool)->bool:
	var u=e.pat.unidades[c.unidade]
	var inicio:=zona(u,17 if saida else 16)
	var fim:=embarque(u,c.baia) if saida else zona(u,17)
	var t:int=e.frota.carros[c.veiculo].tipo
	var rota:=caminho(u,inicio,fim)
	if not rota:c.bloqueio="Corredor de paletes obstruído";return false
	for tipo in [20,3,19,21,12]:
		for m in u.planta:
			if m.k!=tipo or m.get("estado",100.0)<20 or p.kg>KG[m.k]:continue
			if m.k in [12,19] and saida and t!=4 and not u.equip[18]:continue
			var chave:=serie(m)
			if e.cia.ativos.any(func(id):
				var outro=e.cia.ofertas[id]
				return outro.unidade==c.unidade and outro.get("maquina","")==chave):continue
			var j:=T.escolher(e,c.unidade,10 if m.k in [12,19] else 3)
			if j<0:continue
			var ida:=caminho(u,m.c,inicio)
			var volta:=caminho(u,fim,m.c)
			if not ida or not volta:continue
			c.maquina=chave
			c.paleteiro=j
			var vel:float=VELOCIDADE[m.k]*(1+e.pat.equipe[j].nivel*0.04)
			c.transporte={"serie":chave,"k":m.k,"palete":p.id,"passo":0,"tempo":0.0,"rotas":[ida,rota,volta],"tempos":[0.6,maxf(0.4,(ida.size()-1)*22/vel),0.36,0.48,0.25,maxf(0.5,(rota.size()-1)*22/vel)+(1.0 if saida else 0.0),0.32,0.4,maxf(0.5,(volta.size()-1)*22/vel)],"saida":saida}
			c.bloqueio=""
			return true
	c.bloqueio="Aguardando equipamento e operador livres"
	return false

static func mover(e,c,dt:float,saida:bool):
	var u=e.pat.unidades[c.unidade]
	var pendentes:Array=c.paletes.filter(func(p):return (p.viagem==c.etapa and p.estado=="Expedição") if saida else p.estado=="Conferido")
	if not c.transporte:
		if not pendentes:
			c.t=0.0
			if saida:
				c.carregada=c.etapa
				c.fase="Validar manifesto"
			else:c.fase="Documentação"
			return
		if not reservar(e,c,pendentes[0],saida):return
	var tr=c.transporte
	var p:Dictionary=c.paletes.filter(func(a):return a.id==tr.palete)[0]
	var maquinas:Array=u.planta.filter(func(m):return m.k==tr.k and serie(m)==tr.serie)
	if not maquinas or maquinas[0].get("estado",100.0)<20 or not u.equip[tr.k] or p.kg>KG[tr.k]:
		c.bloqueio="Equipamento indisponível ou sobrecarga";return
	if saida and tr.k in [12,19] and e.frota.carros[c.veiculo].tipo!=4 and not u.equip[18]:
		c.bloqueio="Desnível sem plataforma";return
	var a=e.pat.equipe[c.paleteiro]
	if not T.apto(a,10 if tr.k in [12,19] else 3) or a.unidade!=c.unidade:
		c.bloqueio="Operador indisponível";return
	tr.tempo+=dt
	if tr.tempo<tr.tempos[tr.passo]:return
	if tr.passo==4:p.local=tr.serie
	if tr.passo==6:
		if saida:
			if not carregar(e,c,p):c.bloqueio="Divergência no palete • confira o manifesto";return
		else:
			p.estado="Expedição"
			p.local="Expedição"
			for id in p.ids:e.produtos.mover(id,"Aguardando expedição",e.tempo)
	tr.tempo=0.0
	tr.passo+=1
	if tr.passo>=tr.tempos.size():
		maquinas[0].estado=maxf(19,maquinas[0].get("estado",100.0)-0.15)
		T.conta(e,c.paleteiro)
		liberar(c)

static func carregar(e,c,p)->bool:
	var u=e.pat.unidades[c.unidade]
	var t:int=e.frota.carros[c.veiculo].tipo
	var m=e.frota.MODELOS[t]
	if c.fase!="Carregando" or not e.cia.Ordem.posto(e,c) or p.viagem!=c.etapa or p.estado!="Expedição" or p.contrato!=c.id or not p.filme:return false
	var peso:=20
	var volume:=0.16
	var vistos:={}
	for id in p.ids:
		if id in vistos or id not in u.volume or id not in c.conferidos or id not in c.separados or id in c.embarcados:return false
		var v=e.produtos.itens[id]
		if v.palete!=p.id or v.contrato!=c.id or v.destino!=p.destino or v.local!="Aguardando expedição":return false
		vistos[id]=true
		peso+=v.kg
		volume+=v.m3
	if peso!=p.kg or not is_equal_approx(volume,p.m3) or p.altura>m[5]:return false
	var outros:Array=c.paletes.filter(func(a):return a.viagem==c.etapa and a.estado=="A bordo")
	if outros.size()>=V.PALETES[t] or c.carga.size()+p.ids.size()>e.cia.Ordem.tamanho(c):return false
	for a in outros:peso+=a.kg;volume+=a.m3
	if peso>m[2] or volume>m[3]*m[4]*m[5]:return false
	p.vaga=outros.size()
	for id in p.ids:
		u.volume.erase(id)
		var slot=e.cia.Patio.lugar(m,c,id)
		slot.palete=p.id
		c.carga.append(slot)
		c.embarcados[id]=c.etapa
		e.produtos.mover(id,"Embarcado",e.tempo)
	p.estado="A bordo"
	p.local=c.placa
	return true

