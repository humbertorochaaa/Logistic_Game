extends RefCounted
## Composição pura. Os testes e o galpão consomem a mesma lista de sprites.
const P=preload("res://src/patio.gd")
const M=preload("res://src/manobra.gd")
var lista:=[]
var escala:=1.0
var tipo:=0
var modelo:Array
var base:=Vector2.ZERO
var recurso:=0
func sprite(nome:String,p:Vector2,pivo:Vector2,k:=1.0,regiao:=Rect2(),alpha:=1.0):
	lista.append([nome,(p-pivo*k).round(),k,regiao,alpha])
func projetar(x:float,y:float,z:float)->Vector2:
	return Vector2(2*(x-y),x+y-z)
func local(v:Dictionary)->Vector2:
	if tipo==0:return projetar(0,4,10)
	return escala*projetar(-10.5+21*(v.x+0.5)/modelo[8],53*(1-(v.y+0.5)/modelo[9]),2+v.z*9)
func pacote(id:int,p:Vector2):
	var k:=0.42 if not tipo else escala*(0.69 if modelo[8]>=4 else 0.9)
	sprite("volume"+str(id%5),p,Vector2(20,25),k)
func equipe(id:int,p:Vector2,col:int,dir:int):
	sprite("equipe",p,Vector2(24,41),0.91,Rect2(48*col,48*((id%5)*4+dir),48,48))
func acessorio(t:float):
	var f:=clampi(roundi(t*16),0,16)
	sprite("mecanismos5",base,Vector2(80,80),escala,Rect2(f*160,P.V.CATEGORIA[tipo]*160,160,160))
func condutor(p:Vector2,angulo:float):
	var frente:=Vector2(sin(angulo),cos(angulo))
	var banco:=p+projetar(frente.x*13,frente.y*13,2)
	sprite("equipe",banco,Vector2(24,27),0.82,Rect2(12*48,(4*4+int(angulo>0.78))*48,48,29))
func desenhar(e,c)->Array:
	lista=[]
	tipo=P.tipo(e,c)
	modelo=e.frota.MODELOS[tipo]
	escala=1.0 if tipo==0 else M.escala(tipo)
	var pose:=M.patio(tipo,c.fase,c.t,c.baia)
	base=projetar(pose.traseira.x-c.baia,pose.traseira.y-142,12*(escala-1.0))
	if pose.distancia>0.0001:
		var f:=roundi(pose.angulo*160.0/PI)
		var dim:=Vector2(144,92) if not tipo else Vector2(444,262)
		sprite("curva" if tipo else "curva_moto",base,Vector2(222,76) if tipo else Vector2(72,39),escala,Rect2(Vector2(f%9,floori(f/9.0))*dim,dim))
		if tipo==0:condutor(base,pose.angulo)
		return lista
	var descarrega:bool=c.fase=="Descarregando"
	var manejo:bool=descarrega or c.fase=="Carregando"
	var t:float=clampf(c.t/P.segundos(e,c),0,1) if manejo else 0.0
	if descarrega:t=1-t
	var primeira:bool=c.carga.size()<=int(c.get("passou",false)) if not descarrega else c.carga.size()==1 and c.mao_id==-1 and not c.get("passou",false)
	var ultima:bool=(c.carga.size()+(0 if c.get("passou",false) else 1)>=e.cia.Ordem.tamanho(c)) if not descarrega else (c.carga.is_empty() or (c.carga.size()==1 and c.mao_id<0))
	var porta:=0.0
	if manejo:
		if tipo==0:porta=smoothstep(0.32,0.51,t)*(1-smoothstep(0.765,0.92,t))
		elif descarrega:
			porta=(smoothstep(0,0.14,1-t) if c.get("primeira_descarga",true) else 1.0)*(smoothstep(0,0.11,t) if ultima else 1.0)
		else:porta=(smoothstep(0.20,0.42,t) if primeira else 1.0)*(1-smoothstep(0.85,1.0,t) if ultima else 1.0)
	if tipo==0:
		sprite("moto" if manejo else "moto_bau",base,Vector2(72,39))
		if manejo:
			acessorio(porta)
			if c.carga and porta>0.15:pacote(c.carga[0].id,base+local(c.carga[0]))
		elif c.fase in ["Fechando","Recolhendo","Saída autorizada","Aguardando saída","Aproximação","Estacionando de volta","Ir à garagem"]:condutor(base,0)
	else:
		for nome in ["chassi","rodas","assoalho"]:sprite(nome,base,Vector2(222,76),escala)
		if manejo:
			sprite("paredes",base,Vector2(222,76),escala)
			var volumes:Array=c.carga.duplicate()
			volumes.sort_custom(func(a,b):return a.x*7-a.y*13+a.z*60<b.x*7-b.y*13+b.z*60)
			for v in volumes:pacote(v.id,base+local(v))
			sprite("lateral",base,Vector2(222,76),escala,Rect2(),0.115)
			sprite("teto",base,Vector2(222,76),escala,Rect2(),0.055)
			sprite("portas",base,Vector2(222,76),escala)
			acessorio(smoothstep(0.35,0.59,t) if tipo==4 else porta)
		else:sprite("bau_fechado",base,Vector2(222,76),escala)
		sprite("cabine",base,Vector2(222,76),escala)
	if manejo:operador(e,c,t,descarrega)
	return lista

func operador(e,c,t:float,descarrega:bool):
	var caixa:bool=c.mao_id>=0
	var v:=P.lugar(modelo,c,c.mao_id) if caixa else {}
	var alvo:Vector2=local(v) if caixa else Vector2.ZERO
	var chega:=smoothstep(0.09,0.39,t)
	var entra:=smoothstep(0.43,0.76,t)
	var recua:=smoothstep(0.78,1.0,t)
	var u=e.pat.unidades[c.unidade]
	var pos:=projetar(1,-36,0).lerp(projetar(2,-9,0),chega-recua)
	var mao:=pos+Vector2(-7,-12)
	var quadro:=int(18*t)%6
	var dir:=2 if (t>0.78)!=descarrega else 0
	if t<0.1 or (t>0.36 and t<0.55):quadro=12+int(t*15)%2
	match P.V.CATEGORIA[tipo]:
		0:
			pos=projetar(6,-32,1).lerp(projetar(9,-2,0),chega-recua)
			var a:=pos+Vector2(-9,-12)
			var topo:=Vector2(-7,-18)
			mao=a.lerp(topo,smoothstep(0.47,0.64,t)).lerp(alvo,smoothstep(0.64,0.76,t))
			if t>0.34 and t<0.91:quadro=12+int(t*13)%2
		1:
			var flex:=smoothstep(0.38,0.55,t)*(1-recua)
			pos+=Vector2(-4,4)*flex
			mao=(pos+Vector2(-8,-11)).lerp(Vector2(1,-3),smoothstep(0.40,0.55,t)).lerp(alvo,smoothstep(0.55,0.76,t))
		2:
			pos+=projetar(-6,11,-3)*entra*(1-recua)
			mao=(pos+Vector2(-5,-12)).lerp(alvo,entra)
		3:
			pos+=projetar(0,15,0)*(entra-recua)
			mao=(pos+Vector2(-6,-11)).lerp(alvo,entra)
		4:
			var plataforma:=projetar(0,-7,-9+12*smoothstep(0.35,0.59,t))
			mao=mao.lerp(plataforma,smoothstep(0.26,0.35,t)).lerp(alvo,smoothstep(0.59,0.76,t))
		5,6:
			if c.operador>=0 or u.equip[12]:
				var passo:=smoothstep(0.1,0.64,t)-recua
				var garfo:=projetar(0,-33+35*passo,1+(3 if tipo==5 else 8)*smoothstep(0.3,0.57,t))
				if c.operador>=0:
					sprite("lift0",garfo+Vector2(37,-12),Vector2(58,77),0.8)
				else:
					pos=garfo+Vector2(29,-7)
					sprite("carrinho5",garfo+Vector2(4,3),Vector2(80,80),0.84)
				mao=garfo.lerp(alvo,smoothstep(0.57,0.76,t))
				if caixa:sprite("palete0",mao+Vector2(1,4),Vector2(38,28),0.49)
			else:
				pos+=projetar(0,17,0)*(entra-recua)
				mao=(pos+Vector2(-7,-12)).lerp(alvo,entra)
	if c.operador<0 or tipo<5:equipe(maxi(0,c.aux),base+pos,quadro,dir)
	if caixa:pacote(c.mao_id,base+mao)

