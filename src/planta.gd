extends RefCounted
## Uma peça ocupa um ou mais módulos. A frente fica na linha 5.
const PISO:=Rect2i(0,0,8,6)
const PASSO:=22
const ORIGEM:=Vector2(7,7)
const AUTO:=Vector2i(-1,-1)
const MEDIDAS:=[Vector2i(2,1),Vector2i(2,1),Vector2i(2,1),Vector2i.ONE,Vector2i(2,2),Vector2i.ONE,Vector2i.ONE,Vector2i.ONE,Vector2i.ONE,Vector2i(2,1),Vector2i(2,1),Vector2i(2,1),Vector2i.ONE,Vector2i.ONE,Vector2i(2,1),Vector2i.ONE,Vector2i(2,1),Vector2i(2,1),Vector2i.ONE,Vector2i.ONE,Vector2i.ONE,Vector2i.ONE,Vector2i.ONE]
const VAGAS_MACUCO:=[1,9,17,25,33,28,29,36,37,15,23,31,39,46,47]

static func dim(k:int,r:=0)->Vector2i:
	var d:Vector2i=MEDIDAS[k]
	return Vector2i(d.y,d.x) if r%2 else d

static func frente(r:int)->Vector2i:
	return [Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT][posmod(r,4)]

static func bloco(n:int)->Vector2i:
	return Vector2i(8+2*floori(n/3.0),2*(n%3))

static func piso(u,c:Vector2i,andar:=0)->bool:
	if PISO.has_point(c):return true
	if andar or c.x<8 or c.y<0 or c.y>=6 or not u.has("ativo"):return false
	return 3*floori((c.x-8)/2.0)+floori(c.y/2.0)<int(u.get("anexos",u.equip[8]))

static func centro(k:int,c:Vector2i,r:=0)->Vector2:
	return ORIGEM+(Vector2(c)+Vector2(dim(k,r))*0.5)*PASSO

static func indice(u:Dictionary,c:Vector2i,ignorar:=-1,andar:=0)->int:
	for j in u.planta.size():
		var p:Dictionary=u.planta[j]
		if j!=ignorar and p.get("andar",0)==andar and Rect2i(p.c,dim(p.k,p.get('r',0))).has_point(c):return j
	return -1

static func aberta(i:int,c:Vector2i)->bool:
	return PISO.has_point(c) and (i!=0 or c.x+8*c.y in VAGAS_MACUCO)

static func cabe(u:Dictionary,i:int,k:int,c:Vector2i,movendo:=-1,r:=0)->bool:
	if k<0 or k>=MEDIDAS.size() or (k in [0,15] and c.y!=5):return false
	var andar:int=u.get("vista",0)
	if andar>u.get("andares",0) or (andar>0 and k not in [4,5,7,13]):return false
	if k in [0,15] and (r or c.x+MEDIDAS[k].x>8):return false
	for dx in dim(k,r).x:
		for dy in dim(k,r).y:
			var cel:=c+Vector2i(dx,dy)
			if k in [1,22] and u.has("escala62") and cel.y>=4:return false
			if andar and (cel.x==0 or (andar==1 and u.get("mezanino",false) and cel.y>=3)):return false
			if (not piso(u,cel,andar) if u.has('ativo') else not aberta(i,cel)) or indice(u,cel,movendo,andar)!=-1:return false
	return true

static func livre(u:Dictionary,i:int,k:int,r:=0)->Vector2i:
	for y in PISO.size.y:
		for x in (8+2*ceili(u.get('anexos',0)/3.0)):
			var c:=Vector2i(x,y)
			if cabe(u,i,k,c,-1,r) and (not u.has("ativo") or corredores(u,k,c,-1,r)):return c
	return AUTO

static func linha(u)->int:
	# Uma esteira entrega na próxima peça apenas pela ponta de saída.
	var maior:=0
	for esteira in u.planta:
		if esteira.k!=2:continue
		var p=esteira
		var vistos:=[]
		while p.k==2 and p.c not in vistos:
			vistos.append(p.c)
			var r:int=p.get("r",0)
			var v:=frente(r-1)
			var j:=indice(u,p.c+v*(2 if r<2 else 1))
			if j<0:break
			p=u.planta[j]
			if p.k in [16,17,14]:maior=maxi(maior,vistos.size())
			if p.k==2 and p.get("r",0)!=r:break
	return maior

static func corredores(u,k:int,c:Vector2i,j:int,r:int)->bool:
	var a:int=u.get("vista",0)
	var itens:=[]
	for n in u.planta.size():
		if n!=j and u.planta[n].get("andar",0)==a:itens.append(u.planta[n])
	if k>=0 and k!=8:itens.append({"c":c,"k":k,"r":r})
	var bloqueio:={}
	var portas:=[]
	var manobra:={}
	for obj in itens:
		if obj.k in [0,15]:portas.append(obj)
		if u.has("escala62") and obj.k in [1,22,3,12,19,20,21,18]:
			for dx in dim(obj.k,obj.get("r",0)).x:
				for dy in dim(obj.k,obj.get("r",0)).y:
					manobra[obj.c+Vector2i(dx,dy)]=true
			if obj.k in [3,12,19,20,21,18]:bloqueio[obj.c]=true
		if obj.k in [16,17,18,12,19,20,21,3]:continue
		var d:=dim(obj.k,obj.get("r",0))
		for x in d.x:
			for y in d.y:bloqueio[obj.c+Vector2i(x,y)]=true
	var fila:=[]
	var livres:={}
	if a:fila=[Vector2i(0,1)]
	elif portas:
		for x in MEDIDAS[portas[0].k].x:
			var porta:Vector2i=portas[0].c+Vector2i(x,-1)
			if not bloqueio.has(porta):fila.append(porta);break
	else:fila=[Vector2i(3,4)]
	while fila:
		var q:Vector2i=fila.pop_back()
		if q in livres or q in bloqueio or not piso(u,q,a) or (a==1 and u.get("mezanino",false) and q.y>=3):continue
		livres[q]=true
		for v in [Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP]:fila.append(q+v)
	for obj in itens:
		var ok:=false
		var d:=dim(obj.k,obj.get("r",0))
		for x in d.x:
			for y in d.y:
				var pt:Vector2i=obj.c+Vector2i(x,y)
				if u.has("escala62") and obj.k in [1,22]:
					var acesso:Vector2i=pt+frente(obj.get("r",0))
					if acesso not in livres or acesso in manobra:return false
					ok=true
				elif obj.k in [0,15]:ok=ok or pt+Vector2i.UP in livres
				elif obj.k in [16,17]:ok=ok or pt in livres
				else:
					for v in [Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP]:
						if pt+v in livres:ok=true
		if not ok:return false
	return true

static func migrar(u:Dictionary,i:int):
	if "planta" in u:return
	u.planta=[]
	# As peças já pagas de versões anteriores são posicionadas sem novos débitos.
	for k in [0,4,1,2,3,5,6,7]:
		for j in u.equip[k]:
			var c:=livre(u,i,k)
			if c==AUTO:break
			u.planta.append({"k":k,"c":c})
