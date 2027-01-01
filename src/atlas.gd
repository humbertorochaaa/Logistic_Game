extends Control
## Mapa vetorial em metros. A câmera só consulta setores que interceptam a janela.
var op
var realce52:=-1
var centro:=Vector2.ZERO
var fator:=1.0
var area:Rect2
var fonte:Font
var cidade:=[]
var cor:=Color("#fdbb42")
var mar:=Color("#1f6377")
var noite:=Color("#112e40")
var verde:=Color("#70e6c5")

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	clip_contents=true
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for i in 4:cidade.append(load("res://art/urbano%d.png"%i))

func proj(p:Vector2)->Vector2:return (centro+p*fator).round()

func nome(s:String,p:Vector2,cor_texto:Color,t:=13):
	var q:=p.round()
	if q.x<1 or q.x+fonte.get_string_size(s,0,-1,t).x>size.x-1 or q.y<t or q.y>size.y-2:return
	draw_string_outline(fonte,q,s,0,-1,t,4,noite)
	draw_string(fonte,q,s,0,-1,t,cor_texto)

func desenhar(empresa,letra,zoom:float,pan:Vector2,tamanho:Vector2,seguir:bool):
	op=empresa
	fonte=letra
	size=tamanho
	fator=minf(size.x/12140,size.y/5370)*zoom
	centro=size/2+Vector2(65,185)*fator+pan
	if seguir:centro=size/2-op.frota.posicao*fator
	area=Rect2(-centro/fator,size/fator)
	queue_redraw()

func _draw():
	if op==null:return
	var m=op.mapa
	var detalhado:bool=not m.geo.info.is_empty() and not op.cia.perfil.is_empty()
	var f=op.frota
	draw_rect(Rect2(Vector2.ZERO,size),mar)
	for i in 124:
		var x:=fmod(i*199.8,size.x)
		var y:=fmod(i*221.2,size.y)
		draw_rect(Rect2(x,y,i%28+7,2),Color("#2b7385"))
	draw_set_transform(centro,0,Vector2.ONE*fator)
	for pol in m.territorios:
		if not area.intersects(pol.area) or pol.area.size.length()*fator<2:continue
		draw_colored_polygon(pol.pontos,Color(["#3a6867","#375762","#456966","#475f60","#305962"][pol.cor]))
		draw_polyline(pol.pontos,Color("#79a38c"),1.3/fator,true)
	draw_set_transform(Vector2.ZERO)
	if detalhado:fundo61(m.geo)
	if not detalhado and fator>0.05:
		for p in [[-46.353,-23.945,980],[-46.358,-23.956,620],[-46.366,-23.954,650],[-46.332,-23.94,310]]:
			for j in 4:
				draw_circle(proj(m.xy(p[0],p[1])),p[2]*fator*(1-j*0.22),Color("#416e5d").lightened(j*0.038))
		pass
		nome("BAÍA DE SANTOS",proj(m.xy(-46.353,-23.977)),Color("#95dadd"),15)
		nome("SÃO VICENTE",proj(m.xy(-46.39,-23.949)),Color("#cbe9d8"),20)
		nome("SANTOS",proj(m.xy(-46.345,-23.944)),Color("#cbe9d8"),21)
	var ids:={}
	# Pictogramas de uso do solo são ilustrações. Não são endereços nem imóveis selecionáveis.
	var semente:=RandomNumberGenerator.new()
	semente.seed=m.SEMENTE
	for b in m.dados.bairros:
		var pt:=proj(m.xy(b[1],b[2]))
		if detalhado or fator<0.045:break
		for n in 4:
			var desloc:=Vector2(semente.randf_range(-510,510),semente.randf_range(-570,-245))*fator
			var a:=pt+desloc
			var tam:=clampf(fator*152,14,36)
			var modelo:=semente.randi_range(0,1)
			if not Rect2(-30,-30,size.x+60,size.y+60).has_point(a):continue
			draw_texture_rect(cidade[modelo],Rect2(a,Vector2(tam,tam)),false,Color(0.95,1,0.98,0.68))
	if detalhado:pass
	elif fator<0.045:
		for n in m.caminhos.size():ids[n]=true
	else:
		for i in range(floori(area.position.x/800),floori(area.end.x/800)+1):
			for j in range(floori(area.position.y/800),floori(area.end.y/800)+1):
				for n in m.setor(Vector2i(i,j)):ids[n]=true
	for n in ids:
		var e:Array=m.caminhos[n]
		var a:=proj(m.nos[e[0]])
		var b:=proj(m.nos[e[1]])
		if n in [8,9,10,11,12,13,14,15,16,17]:draw_line(a+Vector2(0,3),b+Vector2(0,3),Color("#dfc38a"),9,true)
		if e[2] in ["Av. Bernardino de Campos","Av. Sen. Pinheiro Machado","Av. Siqueira Campos"]:
			draw_line(a-Vector2(5,0),b-Vector2(5,0),Color("#5199ae"),4,true)
		if fator>0.108 and n%2==0:
			draw_texture_rect(cidade[n%3%2],Rect2(a-Vector2(20,40),Vector2(29,34)),false)
	if not m.extras.is_empty() and fator>0.09:
		for i in range(floori(area.position.x/800)-1,floori(area.end.x/800)+2):
			for j in range(floori(area.position.y/800)-1,floori(area.end.y/800)+2):
				for o in m.formas(Vector2i(i,j)):
					if o[0]=="edificio" and fator<0.40:continue
					var pts:=PackedVector2Array()
					for pt in o[2]:pts.append(proj(Vector2(pt[0],pt[1])))
					var tom:=Color("#437f95") if o[0]=="agua" else Color("#748f89")
					if o[0] in ["forest","grass"]:tom=Color("#539668")
					if o[0]=="edificio":tom=Color("#b3a585")
					if o[0]=="tunel":tom=Color("#274852")
					draw_polyline(pts,tom,1.0,true)
					if fator>0.65 and o[1]!="" and pts[0].distance_to(pts[-1])>165:nome(o[1],pts[0],Color.WHITE,10)
	for camada in 2:
		for n in ids:
			var e:Array=m.caminhos[n]
			draw_line(proj(m.nos[e[0]]),proj(m.nos[e[1]]),Color("#193345") if camada==0 else Color("#90a8a2"),8 if camada==0 else 4,true)
	var plano:Dictionary=op.plano()
	var rota:Array=plano.via
	if not f.resumo.is_empty():rota=m.trajeto(f.resumo)
	if not op.cia.perfil.is_empty():
		var c=op.cia.atual(op)
		rota=[] if c.is_empty() else (c.remessa.get("via",[]) if c.externo else (c.volta if c.fase=="Retorno" else c.via))
	var km:=0.0
	for e in rota:
		if e.size()>5:
			var linha:=PackedVector2Array()
			for pt in e[5]:linha.append(proj(pt))
			draw_polyline(linha,verde if e[6] else (Color("#eb9470") if e[7]==4 else cor),4,true)
			continue
		var p0:=proj(m.nos[e[0]])
		var p1:=proj(m.nos[e[1]])
		draw_line(p0,p1,cor,5,true)
		if f.status in ["Em rota","Entrega","Retorno"]:
			var t:=clampf((f.km-km)/float(e[2]),0,1)
			if t>0:draw_line(p0,p0.lerp(p1,t),verde,5,true)
		km+=e[2]
	for n in ids:
		var e:Array=m.caminhos[n]
		var a:=proj(m.nos[e[0]])
		var b:=proj(m.nos[e[1]])
		if fator<0.045:break
		var pct:=fmod(n*0.241+(0.0 if op.cia.guia5.get("reduzir",false) else op.trafego.trafego*0.071),1)
		draw_rect(Rect2(a.lerp(b,pct)-Vector2(3,2),Vector2(7,4)),Color("#f8eed9"))
		if fator>0.14 and a.distance_to(b)>100:
			nome(e[2],(a+b)/2+Vector2(-36,-8),Color.WHITE,11)
	for n in m.cruzamentos:
		if detalhado or fator<0.045:break
		var pt:=proj(m.nos[n])
		if fator>0.23:draw_texture_rect(cidade[2],Rect2(pt+Vector2(1,-30),Vector2(30,36)),false)
		draw_circle(pt,4,noite)
		draw_circle(pt,2.6,Color("#fb7758") if fmod(op.tempo+n,5)<1.4 else verde)
	if not detalhado and fator>=0.045:nome("Monte Serrat • 157 m",proj(m.xy(-46.332,-23.94))-Vector2(72,0),Color("#e5dbac"),12)
	for p in m.dados.bairros:
		if fator<0.045:break
		nome(p[0],proj(m.xy(p[1],p[2]))-Vector2(23,0),Color("#e8f5e9"))
	for i in m.cd.size():
		var g:Dictionary=m.cd[i]
		if g.no==-1 or (i>=14 and fator<0.055 and i!=realce52 and i not in op.pat.unidades):continue
		var q:=proj(m.nos[g.no])
		draw_circle(q,8,noite)
		draw_rect(Rect2(q-Vector2(4,4),Vector2(8,8)),verde if i in op.pat.unidades else Color("#d5a570"))
		if (i==0 and fator>=0.045) or fator>0.13:nome(g.id,q+Vector2(10,6),verde)
	for u in op.pat.unidades.values():
		if u.has("frete"):
			var r=u.frete
			var kg:float=r.km*clampf((op.tempo-r.inicio)/(r.fim-r.inicio),0,1)
			draw_circle(proj(m.posicao(r.via,kg)),7,verde)
	for a in op.pat.envios:
		var prog:float=clampf((op.tempo-a.inicio)/(a.ate-a.inicio),0,1)
		draw_circle(proj(m.posicao(a.via,m.distancia(a.via)*(prog if a.origem==0 else 1-prog))),6,verde)
	if not op.cia.perfil.is_empty():
		for idx in op.cia.clientes.size():
			if fator<0.045:break
			var cli=op.cia.clientes[idx]
			if cli.no<0:continue
			var v=proj(m.nos[cli.no])
			var cl=op.cia.cfg.clientes[idx]
			var lateral:=Vector2(-12,-18)
			draw_texture_rect(cidade[3 if cl.vol>=25 else idx%2],Rect2(v+lateral-Vector2(10,10),Vector2(22,22)),false)
			draw_circle(v,4,Color(cl.cor))
			if fator>0.24:nome(cl.nome,v+Vector2(5,-10),Color(cl.cor),12)
		for id in op.cia.ativos:
			var pedido=op.cia.ofertas[id]
			if pedido.veiculo<0 and not pedido.externo:continue
			if pedido.fase in ["Preparação do cliente","Regularização"]:continue
			var ponto4=proj(pedido.posicao)
			draw_circle(ponto4,12,noite)
			if fator<0.045:
				draw_circle(ponto4,7,cor)
				continue
			var identificado:bool=not pedido.externo and op.cia.Patio.V.identificado(op.frota.carros[pedido.veiculo])
			var tinta:=Color("#c6d0d4") if not identificado else Color(preload("res://src/carroceria53.gd").TINTAS[op.cia.perfil.cor])
			draw_circle(ponto4,9,tinta)
			draw_circle(ponto4,10,Color.WHITE,false,1)
			if identificado:
				nome(op.cia.perfil.fantasia.left(16),ponto4+Vector2(13,15),Color.WHITE,12)
				var faixa:=Color(preload("res://src/carroceria53.gd").TINTAS[op.cia.perfil.get("secundaria",1)])
				draw_arc(ponto4,9,0,PI,14,faixa,3)
				var hud=get_parent()
				if "marca52" in hud and hud.marca52:
					var tam:Vector2=hud.marca52.get_size()
					tam*=13.0/maxf(tam.x,tam.y)
					draw_texture_rect(hud.marca52,Rect2(ponto4-tam/2,tam),false)
				else:
					nome(op.cia.perfil.fantasia.left(2).to_upper(),ponto4+Vector2(-7,3),Color.WHITE if tinta.get_luminance()<0.4 else noite,10)
			else:draw_rect(Rect2(ponto4-Vector2(6,3),Vector2(11,6)),noite)
			nome(op.cia.Patio.placa(op,pedido),ponto4+Vector2(-25,-15),verde if pedido.externo else cor)
		for i in [0,3,7,8,9,10,11,12,13]:
			var g=m.cd[i]
			var rotulo:String=op.CIDADES[g.cidade]
			var offset:Vector2=[Vector2(-7,36),Vector2(-122,-10),Vector2(-36,-20),Vector2(-107,6),Vector2(36,4),Vector2(8,7),Vector2(-30,-16),Vector2(-46,25),Vector2(8,5)][g.cidade]
			if fator<0.045 or i>=7:nome(rotulo,proj(m.nos[g.no])+offset,verde,14)
		if not detalhado and fator<0.045:nome("ESQUEMA REGIONAL   •   traçados aproximados",Vector2(15,26),Color.WHITE,13)
		if realce52>=0:
			var im=m.cd[realce52]
			var p:=proj(m.nos[im.no])
			draw_circle(p,19,noite)
			draw_rect(Rect2(p-Vector2(12,12),Vector2(24,24)),cor,false,3)
			draw_rect(Rect2(p-Vector2(4,4),Vector2(8,8)),verde)
			nome(im.id+"  •  "+im.bairro,p+Vector2(24,-17),cor,17)
		if detalhado:painel61(m.geo)
		else:nome("IBGE  /  Luiz Pedone   •   vias aproximadas",Vector2(14,size.y-15),Color("#cee0df"),12)
		return
	for i in 2:
		if i==0 and (f.resumo.get("total",0)==1 or (f.resumo.is_empty() and f.capacidade()==1)):continue
		var alvo:=proj(m.nos[plano.nos[i]])
		var pin:=alvo+Vector2(0,24) if i==0 else alvo-Vector2(0,24)
		draw_line(alvo,pin,noite,3)
		draw_circle(alvo,4,noite)
		draw_circle(pin,13,noite)
		draw_circle(pin,10,verde if f.resumo.get("parada",-1)>i or f.status=="Retorno" else cor)
		draw_string(fonte,pin+Vector2(-4,5),str(i+1),0,-1,13,noite)
	var ponto:=proj(f.posicao)
	draw_circle(ponto,16,noite)
	draw_circle(ponto,13,cor)
	draw_rect(Rect2(ponto-Vector2(9,5),Vector2(11,9)),noite)
	draw_rect(Rect2(ponto+Vector2(3,-3),Vector2(6,7)),noite)
	for j in [-5,6]:draw_circle(ponto+Vector2(j,5),2,noite)
	nome(f.carro().placa,ponto+Vector2(-25,-41 if f.status=="Entrega" else -22),cor,15)
	var metros:=500 if fator<0.25 else 100
	draw_line(Vector2(26,size.y-20),Vector2(26+fator*metros,size.y-20),Color.WHITE,3)
	nome("%d m"%metros,Vector2(26,size.y-30),Color.WHITE,13)
	nome(("IBGE • malha simplificada   /   vias aproximadas" if m.extras.is_empty() else "IBGE • © OpenStreetMap contributors • ODbL"),Vector2(size.x-313,size.y-19),Color("#cee0df"),12)


var camada:=0
var busca:=false
var texto61:=""
var achados:=[]
var opcao:=0
var travessias:=false
var rua_proxima:=""
var desenhos:={}
const CAMADAS=["Relevo","ZEEC","Conservação"]
func tecla61(tecla:InputEventKey,h):
	if tecla.keycode==KEY_ESCAPE:busca=false
	elif tecla.keycode in [KEY_DOWN,KEY_UP,KEY_TAB] and achados:
		opcao=posmod(opcao+(-1 if tecla.keycode==KEY_UP else 1),achados.size())
	elif tecla.keycode in [KEY_ENTER,KEY_KP_ENTER] and achados:
		var r=achados[opcao]
		h.seguir=false
		h.inicio52=-1
		h.magn=5.8
		h.pan=-(Vector2(r[1],r[2])+Vector2(65,185))*minf(size.x/12140.0,size.y/5370.0)*h.magn
		busca=false
	else:
		if tecla.keycode==KEY_BACKSPACE:texto61=texto61.left(maxi(0,texto61.length()-1))
		elif tecla.unicode>=32 and texto61.length()<36:texto61+=String.chr(tecla.unicode)
		else:return
		achados=op.mapa.geo.buscar(texto61)
		opcao=0
	h.queue_redraw()

func fundo61(g):
	var d=g.info
	var box:=Rect2(proj(Vector2(d.x,d.y)),Vector2(d.w,d.h)*float(d.passo)*fator)
	draw_texture_rect(g.imagem("serra"),box,false)
	if camada>0:draw_texture_rect(g.imagem("zee" if camada==1 else "uc"),box,false,Color(1,1,1,0.64))
	var setores:=[]
	if fator<0.05:setores=["troncos"]
	else:
		for i in range(floori(area.position.x/2000),floori(area.end.x/2000)+1):
			for j in range(floori(area.position.y/2000),floori(area.end.y/2000)+1):
				var k:="%d_%d"%[i,j]
				if k in g.setores:setores.append("t"+k)
	var vistos:={}
	var mouse:Vector2=get_local_mouse_position()
	var perto:=13.0
	rua_proxima=""
	var nomes:={}
	var esp:float=clampf(fator*6.0,1.1,5)
	var textos:=[]
	for k in setores:
		if k not in desenhos:
			var lote:=[]
			for r in g.dados(k):
				var pts:=PackedVector2Array()
				for p in r[6]:pts.append(Vector2(p[0],p[1]))
				lote.append([r,pts])
			if desenhos.size()>=64:desenhos.erase(desenhos.keys()[0])
			desenhos[k]=lote
		for item in desenhos[k]:
			var o:Array=item[0]
			if fator<0.075 and o[1]>=3:continue
			var pts:PackedVector2Array=item[1]
			var id:=Vector3i(int(o[7])%2147483647,int(pts[0].x),int(pts[0].y))
			if id in vistos:continue
			vistos[id]=true
			var tela:=PackedVector2Array()
			var melhor:=0.0
			var legenda:=Vector2.ZERO
			for p in pts:
				var q:=proj(p)
				if tela and q==tela[-1]:continue
				if tela and fator>0.05:
					var a:Vector2=tela[-1]
					var dist:=mouse.distance_to(Geometry2D.get_closest_point_to_segment(mouse,a,q))
					if dist<perto:
						perto=dist
						rua_proxima=("%s  •  %s%s%s"%[o[0] if o[0] else "Via sem nome",("%d km/h"%o[4]) if o[4] else "vel. estimada","  •  mão única" if o[2] else "","  •  sem pesados" if o[3] else ""]).left(91)
					if q.distance_to(a)>melhor:melhor=q.distance_to(a);legenda=(q+a)/2
				tela.append(q)
			if tela.size()<2:continue
			var tinta:Color=[Color("#e5c284"),Color("#bdc8b5"),Color("#91b6af"),Color("#72969a")][int(o[1])]
			if o[5]==2:tinta=Color("#404d61")
			elif o[5]==1:tinta=Color("#ffe0a6")
			draw_polyline(tela,tinta,esp+(1.4 if o[1]<2 else 0.0),true)
			if fator>0.14 and o[0] and melhor>37 and o[0] not in nomes:
				var bloco:=(legenda/Vector2(160,34)).floor()
				if bloco not in nomes:
					nomes[bloco]=true
					nomes[o[0]]=true
					textos.append([o[0],legenda])
	for r in textos:nome(r[0],r[1],Color.WHITE,11)
	if fator<0.06:nome("SERRA DO MAR",proj(op.mapa.xy(-46.58,-23.84)),Color("#f2ebc6"),14)
	for j in 2:
		var r=d.rampas
		var a:=proj(Vector2(r[2*j][0],r[2*j][1]))
		var b:=proj(Vector2(r[2*j+1][0],r[2*j+1][1]))
		draw_dashed_line(a,b,verde,3,6)
		draw_circle((a+b)*0.5,4,verde)
		if fator>0.028:nome("Balsa • "+("Santos" if not j else "Bertioga"),(a+b)*0.5+Vector2(7,-8),verde,12)
	var ped:=proj(op.mapa.xy(-46.32485,-23.93230))
	var vic:=proj(op.mapa.xy(-46.30779,-23.93967))
	draw_dashed_line(ped,vic,Color("#8ddafb"),2,5)
	if fator>0.05:nome("Vicente de Carvalho • passageiros",(ped+vic)*0.5,Color("#a8e1fa"),12)

func painel61(g):
	var p:Vector2=(get_local_mouse_position()-centro)/fator
	if not Rect2(Vector2.ZERO,size).has_point(get_local_mouse_position()):p=(size/2-centro)/fator
	var a:=int(g.cota(p))
	var z:=str(g.zona("zee",p))
	var u:=str(g.zona("uc",p))
	var s:=("≈ %d m"%a if a>=0 else "Fora do recorte")+"    •    ZEEC "+(z if z else "sem dado")
	if u:s+="    •    "+u
	draw_rect(Rect2(0,size.y-30,size.x,30),Color("#102938ee"))
	nome(s.left(80),Vector2(12,size.y-10),verde,13)
	nome("© OpenStreetMap contributors  •  ODbL   /   Mapzen   /   SEMIL + MMA",Vector2(size.x-441,size.y-10),Color("#dde6d8"),12)
	if rua_proxima:
		draw_rect(Rect2(0,size.y-56,size.x,26),Color("#153145de"))
		nome(rua_proxima,Vector2(12,size.y-38),Color.WHITE,13)
	if busca:
		draw_rect(Rect2(12,10,548,109),Color("#102938fa"))
		nome("Buscar rua    /    "+texto61+"_",Vector2(25,38),verde,17)
		var msg:="Digite pelo menos duas letras" if texto61.length()<2 else "Nenhuma via encontrada"
		if achados:
			var r=achados[opcao]
			var pt:=Vector2(r[1],r[2])
			var mun:=""
			for t in op.mapa.territorios:
				if t.area.has_point(pt) and Geometry2D.is_point_in_polygon(pt,t.pontos):mun=t.nome;break
			msg="%d/%d    %s    •    %s"%[opcao+1,achados.size(),str(r[0]).left(35),mun]
		nome(msg,Vector2(25,70),Color.WHITE,15)
		nome("↑ ↓   escolher        Enter   centralizar        Esc   fechar",Vector2(25,99),Color("#b7cacf"),13)
	elif travessias:
		draw_rect(Rect2(12,10,610,134),Color("#102938f4"))
		var h:=int(preload("res://src/turno53.gd").hora(op))
		var livre:bool=g.permite(1,5,h,g.data(op))
		nome("BALSAS     /     %02dh     •     Pesados em Santos   %s"%[h,"liberados" if livre else "bloqueados"],Vector2(26,35),verde,15)
		nome("Santos – Guarujá     •     pesados de 2 ou 3 eixos em dias úteis, 00h–08h",Vector2(26,63),Color.WHITE,14)
		nome("Guarujá – Bertioga     •     leves e motocicletas",Vector2(26,86),Color.WHITE,14)
		nome("Vicente de Carvalho     •     passageiros e bicicletas",Vector2(26,109),Color.WHITE,14)
		nome("Acquavias    /    Regras de referência de 01/2027   •   simulação",Vector2(26,131),Color("#b7cacf"),12)
	elif camada==0 and fator<0.045:
		draw_rect(Rect2(10,10,256,31),Color("#112e40e6"))
		for i in 5:draw_rect(Rect2(22+i*28,20,28,9),Color(["#397065","#387d5a","#5b8752","#999661","#e0cfaf"][i]))
		nome("0 – 1.200 m",Vector2(172,30),Color.WHITE,12)
