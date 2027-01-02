extends RefCounted
## Desenho em coordenadas locais. O pivô é a traseira, no nível do piso da doca.
const V=preload("res://src/veiculos53.gd")
const TINTAS=["#58e4c1","#ffb549","#8bbcff","#fe9083","#d4a7ff","#f8eb93","#000000","#808080","#FFFFFF"]
const BORDA=Color("#142637")
const ACO=Color("#597481")
const LUZ=Color("#f9f4db")
var tela:CanvasItem
var origem:Vector2
var lado:Vector2
var eixo:Vector2
var esc:float
var sinal:float
var marca:Texture2D
var dados:PackedByteArray
var cor:Color
var fita:Color
func ponto(x:float,y:float,z:float)->Vector2:
	return (origem+esc*(lado*x+eixo*y-Vector2(0,z))).round()
func face(vertices:Array,c:Color,linha:=true):
	var pts:=PackedVector2Array(vertices)
	if absf((pts[1]-pts[0]).cross(pts[2]-pts[0]))<0.1:return
	tela.draw_colored_polygon(pts,c)
	if linha:
		pts.append(pts[0])
		tela.draw_polyline(pts,Color(BORDA,c.a),maxf(1,esc))
func faixa(x:float,y:float,z:float,l:float,h:float,c:Color,b:=false):
	face([ponto(x,y,z),ponto(x,y+l,z),ponto(x,y+l,z+h),ponto(x,y,z+h)],c,b)
func frente(x:float,y:float,z:float,w:float,h:float,c:Color,b:=false):
	face([ponto(x,y,z),ponto(x+w,y,z),ponto(x+w,y,z+h),ponto(x,y,z+h)],c,b)
func caixa(x:float,y:float,z:float,w:float,l:float,h:float,c:Color):
	var x1:=x+w if sinal>0 else x
	faixa(x1,y,z,l,h,c.darkened(0.13),true)
	frente(x,y+l if eixo.y>=0 else y,z,w,h,c.darkened(0.29),true)
	face([ponto(x,y,z+h),ponto(x+w,y,z+h),ponto(x+w,y+l,z+h),ponto(x,y+l,z+h)],c.lightened(0.16))
func roda(x:float,y:float,r:float,km:float):
	var p:=ponto(x,y,r-11)
	var largo:=maxf(0.3,absf(eixo.x)/2.0)
	tela.draw_set_transform(p,0,Vector2(largo,1)*esc)
	tela.draw_circle(Vector2.ZERO,r+0.8,BORDA)
	tela.draw_circle(Vector2.ZERO,r-1,Color("#26303b"))
	tela.draw_circle(Vector2.ZERO,r*0.59,Color("#9eb1b2"))
	tela.draw_circle(Vector2.ZERO,r*0.34,BORDA)
	tela.draw_circle(Vector2.RIGHT.rotated(km*0.28)*r*0.43,1.0,LUZ)
	tela.draw_set_transform(Vector2.ZERO)
func adesivo(perfil:Dictionary,p:Vector2,l:float,h:float,placa:String):
	var claro:=LUZ if cor.get_luminance()<0.38 else BORDA
	var nome:String=perfil.get("fantasia","Costa")
	var img:PackedByteArray=perfil.get("png",PackedByteArray())
	if dados!=img:
		dados=img
		marca=null
		var imagem=Image.new()
		if img and imagem.load_png_from_buffer(img)==OK:marca=ImageTexture.create_from_image(imagem)
	var k:=clampf(minf(l/80,h/24),0.15,2.0)
	var incl:=eixo.y/eixo.x if absf(eixo.x)>0.4 else 0.0
	tela.draw_set_transform_matrix(Transform2D(Vector2(k,k*incl),Vector2(0,k),p))
	var w:=l/k
	var altura:=h/k
	var dim:=minf(altura-2,22)
	if marca:
		var tam:=marca.get_size()*(dim/maxf(marca.get_width(),marca.get_height()))
		tela.draw_texture_rect(marca,Rect2(Vector2(dim,altura)*0.5-tam*0.5,tam),false)
	else:
		var emblema:int=perfil.get("logo",0)
		for n in 3:
			var py:float=altura/2-7+5*n
			var px:float=3+(2-n)*2 if emblema==1 else 2
			tela.draw_rect(Rect2(px,py,10+3*(n if emblema==2 else 1),3),claro)
	var font=ThemeDB.fallback_font
	var trecho:=nome.to_upper()
	while trecho.length()>2 and font.get_string_size(trecho,0,-1,13).x>w-dim-2:trecho=trecho.left(-1)
	tela.draw_string(font,Vector2(dim+2,altura*0.5+1),trecho,0,w-dim,13,claro)
	tela.draw_string(font,Vector2(dim+2,altura*0.5+11),placa,0,w-dim,9,claro)
	tela.draw_set_transform(Vector2.ZERO)

func pintar(no:CanvasItem,base:Vector2,t:int,ang:float,dist:float,perfil:Dictionary,placa:String,externo:bool,c:Dictionary={},zoom:=1.0):
	tela=no
	origem=base
	esc=zoom
	cor=Color("#e0e5e1") if externo else Color(TINTAS[perfil.get("cor",0)])
	fita=Color("#82989f") if externo else Color(TINTAS[perfil.get("secundaria",1)])
	lado=Vector2(2*(cos(ang)+sin(ang)),cos(ang)-sin(ang))
	eixo=Vector2(2*(sin(ang)-cos(ang)),sin(ang)+cos(ang))
	sinal=1.0 if eixo.x<=0 else -1.0
	var forma=V.FORMA[t]
	var r:float=forma[0]*0.5
	var l:float=forma[1]
	var h:float=forma[2]
	var cab:float=forma[3]
	var alt:float=forma[4]
	var z:float=-5 if t in [1,7,2] else 0
	var q:=r*sinal
	var fim:=l+cab
	var aberto:bool=c.get("fase","") in ["Carregando","Descarregando","Validar manifesto","Estacionado"]
	var abertura:float=smoothstep(0,0.42,c.get("t",0)) if c.get("fase","")=="Estacionado" else float(aberto)
	face([ponto(-r,-2,-11),ponto(r,-2,-11),ponto(r,fim,-11),ponto(-r,fim,-11)],Color(0.035,0.10,0.16,0.36),false)
	if t==0:
		roda(0,2,4,dist)
		roda(0,13,4,dist)
		caixa(-2,1,-6,4,11,4,cor)
		caixa(-3,-2,-1,6,7,7,cor)
		caixa(-2,7,-1,4,4,9,ACO)
		caixa(-2,7,8,4,4,4,fita)
		faixa(q,-2,0,7,2,fita)
		iluminar(t,c,ang)
		return
	caixa(-r+1,0,z-5,2*r-2,fim,4,ACO)
	for n in forma[5]:
		roda(q,n,4.3 if t in [1,7] else 5.2,dist)
		if absf(eixo.x)<1.6:roda(-q,n,4.8,dist)
	caixa(-r,0,z-1,r*2,l,1.6,Color("#9eafae"))
	if t==10:
		caixa(-7,4,0,14,10,2,BORDA)
		caixa(-3,7,2,6,8,1,ACO)
	else:
		var pintura:=Color("#e9ebe1") if externo else cor
		if aberto:
			faixa(-q,0,z,l,h,Color("#b6c3c4"),true)
			for a in range(1,int(l),5):frente(-r,a,z+0.6,r*2,0.5,ACO)
			var paletes:Array=c.get("paletes",[]).filter(func(p):return p.estado=="A bordo")
			var tr:Dictionary=c.get("transporte",{})
			var fundo:=minf(8,l/maxi(1,ceili(V.PALETES[t]/2.0))-0.6)
			if c.get("agrupar",false) and not c.get("externo",false):
				for n in V.PALETES[t]:
					var pos:=V.vaga(t,n)
					caixa(pos.x-4,pos.y-fundo/2,z+0.6,8,fundo,0.3,Color("#64858a"))
			for p in paletes:
				if tr.get("descarga",tr.get("filial",false)) and tr.palete==p.id and tr.passo in [4,5,6]:continue
				var pos:=V.vaga(t,p.vaga)
				var tx:=pos.x-4
				var ty:=pos.y-fundo/2
				caixa(tx,ty,z+1,8,fundo,2,Color("#b17646"))
				for j in mini(4,ceili(p.ids.size()/4.0)):caixa(tx,ty,z+3+4*j,8,fundo,4,Color("#edb973"))
			for v in c.get("carga",[]):
				if v.has("palete"):continue
				var a:=2*r/float([1,2,3,3,3,4,4,2,4,4,1,4,4][t])
				var b:=l/float([1,2,3,4,4,5,6,3,6,7,1,12,11][t])
				caixa(-r+a*v.x,l-b*(1+v.y),z+1+6*v.z,a-0.7,b-0.5,6,Color("#edb678") if v.id%3 else Color("#d69352"))
			faixa(q,0,z,l,h,Color(pintura,0.10),true)
			for n in [-1,1]:
				var a:float=n*r
				var b:float=a*(1-cos(abertura*1.57))
				var prof:float=-r*sin(abertura*1.57)
				if t in [1,7]:
					face([ponto(-r,0,z+h),ponto(r,0,z+h),ponto(r,prof,z+h*abertura),ponto(-r,prof,z+h*abertura)],Color(pintura,0.58))
					break
				face([ponto(a,0,z),ponto(b,prof,z),ponto(b,prof,z+h),ponto(a,0,z+h)],Color(pintura,0.65))
			if t==4:caixa(-r,-8,z-7*(1-abertura),r*2,8,1,ACO)
		else:
			caixa(-r,0,z,2*r,l,h,pintura)
			faixa(q,0,z+2,l,maxf(2,h/6),fita)
			faixa(q,0,z+h-2,l,1,Color("#fcf4e8"))
			if t==8:
				# Toco com baú frigorífico e unidade de refrigeração.
				caixa(-r+3,l-8,z+h,2*r-6,8,4,LUZ)
				for n in 3:faixa(q,3,z+h-4-n*1.5,9,0.8,ACO)
			if t==9:
				for n in range(2,int(l),10):
					faixa(q,n,z,1.1,h,ACO)
					faixa(q,n+1,z+2,2,3,BORDA)
			if t==12:
				for j in range(2,int(l),4):faixa(q,j,z+2,1.5,h-4,cor.darkened(0.32))
			elif t in [5,6,8,9,11]:
				for j in range(1,int(l),9):faixa(q,j,z+1,0.55,h-2,Color(1,1,1,0.22))
				for j in range(1,int(l),5):faixa(q,j,z+1,2,1,LUZ)
			if t==2:
				# Furgão integral de teto alto, para-brisa recuado e calha lateral.
				caixa(-r+1,l-3,z+alt-4,r*2-2,cab-3,h-alt+2,cor)
				faixa(q,2,z+h-4,l-3,1,ACO)
			if t==7:
				caixa(-r+1,1,z+h,1.5,l-2,1.5,BORDA)
				caixa(r-2.5,1,z+h,1.5,l-2,1.5,BORDA)
			if t in [2,7]:
				faixa(q,3,z+1,l*0.55,h-3,cor.lightened(0.04) if not externo else pintura,true)
				faixa(q,5,z+7,3,1,BORDA)
			if not externo and absf(eixo.x)>0.72:
				var inicio:=l-2.0 if sinal>0 else 2.0
				adesivo(perfil,ponto(q,inicio,z+h*0.79),absf(eixo.x)*(l-4)*esc,h*0.52*esc,placa)
			if t in [3,6,9,11,12]:caixa(-r+1,1,h+z,r*2-2,1.5,1.2,ACO)
	# Capô destacado nos leves e no toco. Os cavalos têm cabine alta e defletor.
	var cap:float=5 if t in [1,2,7,8] else (3 if t in [4,9] else 1)
	var cabine:=Color("#aabac2") if externo else cor
	caixa(-r,l+0.6,z-4,2*r,cab-0.6,alt*0.52,cabine)
	caixa(-r,l+1,z+alt*0.52-4,2*r,cab-1-cap,alt*0.48,cabine)
	frente(-r+1,fim-cap,z+alt*0.48-3,r*2-2,alt*0.41,Color("#16394c"),true)
	frente(-r+1,fim-cap,z+alt*0.72-3,r*2-2,alt*0.12,Color("#428aa1"))
	faixa(q,l+2,z+alt*0.48-3,cab-cap-3,alt*0.4,Color("#225570"),true)
	faixa(q,l+1,z-1,cab-2,2.5,fita)
	if t==6:
		# Tanque e escape vertical da cabine pesada.
		caixa(q-1,l-12,z-6,3,11,5,ACO)
		caixa(q-1,l,z+1,2,2,alt+5,ACO)
	if t in [6,9,10,11,12]:
		caixa(-r+1,l+1,alt-4,2*r-2,cab-4,4,fita)
		caixa(-r+2,l+2,alt,2*r-4,cab-8,2,cor)
	if t==3:
		caixa(-r+1,l+1,alt-3,2*r-2,cab-3,6,cabine)
		caixa(-r+2,l+1,alt+3,2*r-4,5,3,cabine)
	if t in [5,8]:caixa(-r+2,l+2,alt-4,2*r-4,6,3,LUZ)
	frente(-r+1,fim,z-4,2*r-2,2,ACO)
	frente(-r*0.5,fim,z-1,r,4,BORDA)
	for n in [0,2]:frente(-r*0.45,fim,z+n,r*0.9,0.65,ACO)
	for n in [-1,1]:
		caixa(n*(r+1)-0.7,fim-cap-2,z+alt*0.5,1.4,1.4,3,BORDA)
	iluminar(t,c,ang)
	if not externo and absf(eixo.x)>0.75 and (aberto or t in [1,7,10]):
		adesivo(perfil,ponto(q,l+(cab-1 if sinal>0 else 1),z+alt*0.44-3),absf(eixo.x)*(cab-2)*esc,alt*0.28*esc,placa)


# Recuos transversais, cotas absolutas do chassi e largura da lente por modelo.
const LENTES=[
	[1.2,0.7,-3.5,0.5,1.1],[1.8,1.6,-5.2,-7.6,1.8],[2.0,2.3,-4.2,-7.5,2.2],
	[1.9,2.2,0.2,-2.6,2.3],[2.1,2.0,0.7,-2.8,2.4],[2.4,2.2,0.6,-2.8,2.6],
	[2.6,2.4,1.1,-2.9,2.8],[1.9,1.9,-4.6,-7.7,2.0],[2.3,2.2,0.5,-2.7,2.6],
	[2.5,2.3,0.7,-3.0,2.7],[2.3,2.6,1.1,-2.4,2.6],[2.7,2.5,1.2,-2.9,2.9],[2.6,2.4,1.4,-3.1,2.8]]
static func ancoras(t:int)->Array:
	var m=V.FORMA[t]
	var a=LENTES[t]
	var r:float=m[0]*0.5
	var pares:=[]
	for n in [-1,1]:
		pares.append([Vector3(n*(r-a[0]) if t else n*0.8,m[1]+m[3] if t else 12,a[2]),Vector3(n*(r-a[1]),0 if t else -2,a[3])])
	return pares

static func sinais(c:Dictionary,ang:float)->Dictionary:
	var f:String=c.get("fase","")
	var t:float=c.get("t",0)
	var entrada:=f in ["Aproximação","Estacionando de volta"]
	var saida:=f in ["Fechando","Recolhendo"]
	var marcha:=entrada and t>=2.25 and t<4.95
	var freio:=entrada and ((t>1.28 and t<=2.25) or t>4.35) or (saida and t<0.9)
	return {"re":marcha,"freio":freio,"seta":(-1 if entrada else 1) if (entrada or (saida and ang<1.56)) and fmod(t,0.70)<0.36 else 0}

func iluminar(t:int,c:Dictionary,ang:float):
	var luz:=sinais(c,ang)
	var pares:=ancoras(t)
	var w:float=LENTES[t][4]
	var r:float=V.FORMA[t][0]*0.5
	var noturno:bool=c.get("noite",false)
	var frente_visivel:=eixo.y>0.01
	for n in [-1,1]:
		var par=pares[0 if n<0 else 1]
		var farol:Vector3=par[0]
		var lanterna:Vector3=par[1]
		var traseira:=Color("#ff2717") if luz.freio else Color("#b32f29")
		var pisca:=Color("#ffba26") if luz.seta==n else Color("#a9692c")
		if frente_visivel:
			if noturno:tela.draw_circle(ponto(farol.x,farol.y,farol.z+0.8),w*1.9*esc,Color(1,0.96,0.67,0.23))
			frente(farol.x-w/2,farol.y,farol.z,w,1.8,Color.WHITE if noturno else LUZ)
			frente(farol.x-w/2,farol.y,farol.z+1.8,w,0.8,pisca)
		elif eixo.y<0:
			frente(lanterna.x-w/2,lanterna.y,lanterna.z,w,1.6,traseira)
			frente(lanterna.x-w/2,lanterna.y,lanterna.z-0.9,w,0.9,pisca)
			if luz.re:frente(lanterna.x-w/2-n*w,lanterna.y,lanterna.z,w,1.3,LUZ)
		# A lente lateral está embutida no extremo do para-choque visível.
		if n*lado.y>0.01:
			var x:float=n*(r-1 if t else r)
			faixa(x,lanterna.y,lanterna.z,w,1.4,traseira)
			faixa(x,lanterna.y+w,lanterna.z,1.1,1.4,pisca)
			if luz.re:faixa(x,lanterna.y+w+1.1,lanterna.z,1.5,1.4,LUZ)
			faixa(n*r if t else n*2,farol.y-1.6,farol.z,1.6,1.6,LUZ if luz.seta!=n else pisca)
