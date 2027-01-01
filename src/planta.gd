extends RefCounted
## Uma peça ocupa um ou mais módulos. A frente fica na linha 5.
const PISO:=Rect2i(0,0,8,6)
const PASSO:=22
const ORIGEM:=Vector2(7,7)
const AUTO:=Vector2i(-1,-1)
const MEDIDAS:=[Vector2i(2,1),Vector2i(2,1),Vector2i(2,1),Vector2i.ONE,Vector2i(2,2),Vector2i.ONE,Vector2i.ONE,Vector2i.ONE,Vector2i.ONE,Vector2i(2,1),Vector2i(2,1),Vector2i(2,1),Vector2i.ONE,Vector2i.ONE,Vector2i(2,1),Vector2i.ONE,Vector2i(2,1),Vector2i(2,1),Vector2i.ONE,Vector2i.ONE,Vector2i.ONE,Vector2i.ONE]
const VAGAS_MACUCO:=[1,9,17,25,33,28,29,36,37,15,23,31,39,46,47]

static func centro(k:int,c:Vector2i)->Vector2:
	return ORIGEM+(Vector2(c)+Vector2(MEDIDAS[k])*0.5)*PASSO

static func indice(u:Dictionary,c:Vector2i,ignorar:=-1,andar:=0)->int:
	for j in u.planta.size():
		var p:Dictionary=u.planta[j]
		if j!=ignorar and p.get("andar",0)==andar and Rect2i(p.c,MEDIDAS[p.k]).has_point(c):return j
	return -1

static func aberta(i:int,c:Vector2i)->bool:
	return PISO.has_point(c) and (i!=0 or c.x+8*c.y in VAGAS_MACUCO)

static func cabe(u:Dictionary,i:int,k:int,c:Vector2i,movendo:=-1)->bool:
	if k<0 or k>=MEDIDAS.size() or (k in [0,15] and c.y!=5):return false
	var andar:int=u.get("vista",0)
	if andar>u.get("andares",0) or (andar>0 and k not in [4,5,7,13]):return false
	for dx in MEDIDAS[k].x:
		for dy in MEDIDAS[k].y:
			var cel:=c+Vector2i(dx,dy)
			if andar and (cel.x==0 or (andar==1 and u.get("mezanino",false) and cel.y>=3)):return false
			if (not PISO.has_point(cel) if u.has('ativo') else not aberta(i,cel)) or indice(u,cel,movendo,andar)!=-1:return false
	return true

static func livre(u:Dictionary,i:int,k:int)->Vector2i:
	for y in PISO.size.y:
		for x in PISO.size.x:
			var c:=Vector2i(x,y)
			if cabe(u,i,k,c):return c
	return AUTO

static func migrar(u:Dictionary,i:int):
	if "planta" in u:return
	u.planta=[]
	# As peças já pagas de versões anteriores são posicionadas sem novos débitos.
	for k in [0,4,1,2,3,5,6,7]:
		for j in u.equip[k]:
			var c:=livre(u,i,k)
			if c==AUTO:break
			u.planta.append({"k":k,"c":c})
