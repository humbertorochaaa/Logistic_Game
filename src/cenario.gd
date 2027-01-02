extends Node2D
## Traduz o estado de Operacao em sprites e efeitos visuais. Não avança o relógio.
const Planta = preload("res://src/planta.gd")
const Op = preload("res://src/empresa.gd")
const CENTRO := Vector2(458,118)
const SOMBRA := Color(0.05,0.12,0.19,0.32)
const PALHA := Color("#fff6ce")
const CARVAO := Color("#172d42")
const VERDE := Color("#60ffd0")
const Patio=preload("res://src/patio.gd")
const Canal=preload("res://src/canal53.gd")
const Pal=preload("res://src/paletes53.gd")
var carro53=preload("res://src/carroceria53.gd").new()
var pontos53:=[]
var embarque=preload("res://src/embarque.gd").new()
var op: Op
var atlas := {}
var foco := Vector2(480,270)
var zoom := 1.0
var base := 1.0
var tamanho := Vector2.ZERO
# Fração do próximo passo, apenas para desenhar entre atualizações de física.
var fracao:=0.0

func tempo_manobra(c)->float:
	if not c.get("fisico",false) or c.get("bloqueio",""):return c.t
	if c.fase in Patio.MOVIMENTO or c.fase=="Estacionado":
		return c.t+fracao*op.cia.P62.ritmo_manobra(c)
	return c.t

func progresso_palete(c)->float:
	var tr=c.transporte
	var extra:=0.0
	if tr.get("ultimo_avanco",-1.0)==op.tempo and not c.get("bloqueio",""):
		extra=fracao*op.cia.P62.ritmo_manobra(c)
	return clampf((tr.tempo+extra)/tr.tempos[tr.passo],0.0,1.0)

var loja:=false
var escolha:=-1
var mover:=-1
var cursor:=Vector2i(-1,-1)
var painel:=0.0

func _ready() -> void:
	for i in [1,2,3]:
		for prefixo in ["bairro","vazio"]:
			var id:String=prefixo+str(i)
			atlas[id]=load("res://art/"+id+".png")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for nome in ["carrinho5","mecanismos5","curva","curva_moto","porto","longarinas","moto","moto_bau","piso_ativo","frente","racks_ativos","cabine","rodas","chassi","paredes","teto","lateral","assoalho","portas","bau_fechado","esteiras","leitor","caminhao","rebocador","equipe"]:
		atlas[nome] = load("res://art/"+nome+".png")
	for conjunto in {"caixa":7,"palete":7,"lift":16,"volume":5,"item":9}:
		for i in {"caixa":7,"palete":7,"lift":16,"volume":5,"item":9}[conjunto]:
			var nome: String = conjunto+str(i)
			atlas[nome] = load("res://art/"+nome+".png")
	for k in [9,10,11,12,13,14]:atlas["item"+str(k)]=atlas["item"+str([4,4,1,3,7,2][k-9])]
	ajustar()

func ajustar() -> void:
	tamanho = get_viewport_rect().size
	base = maxf(minf(tamanho.x/912.0,tamanho.y/534.0),maxf(tamanho.x/1500.0,tamanho.y/905.0))
	var escala := base*zoom
	scale = Vector2.ONE*escala
	var meio := tamanho*0.5/escala
	foco = foco.clamp(Vector2(-320,-210)+meio,Vector2(1280,750)-meio)
	var vista:=foco
	if loja:
		vista.x+=painel*0.5/escala
	elif op and op.unidade>=0 and not op.cia.perfil.is_empty():
		var c=op.cia.atual(op)
		if not op.pat.unidades[op.unidade].get("vista",0) and not op.cia.guia5.get("reduzir",false) and not c.is_empty() and c.fase in Patio.MOVIMENTO and c.baia>=0:
			var tipo:int=Patio.tipo(op,c)
			var pose:=Patio.M.patio(tipo,c.fase,tempo_manobra(c),c.baia)
			var alvo:=iso(pose.traseira+pose.frente*(12.0 if tipo==0 else 36*Patio.M.escala(tipo)))
			var seguir5:=smoothstep(0,80,pose.distancia)*(1-smoothstep(235,415,pose.distancia))
			if foco.distance_to(Vector2(480,270))<5 or foco.distance_to(iso(Vector2(c.baia,151)))<5:
				vista=vista.lerp(alvo,seguir5)
	elif op and op.unidade>=0 and op.frota.status in ["Fechando","Estacionando de volta"]:
		var d:float=op.frota.manobra().distancia
		var volta:=op.frota.status=="Estacionando de volta"
		var seguir:float=smoothstep(0,117,d)*(1-smoothstep(234,460,d))
		var avanco:=maxf(d-154,0) if not volta else -minf(145,maxf(d-154,0))*0.45
		if foco.distance_to(Vector2(480,270))<5 or foco.distance_to(Vector2(256,333))<8:
			vista=vista.lerp(Vector2(277+avanco*1.1,481+avanco*0.68),seguir)
	vista=vista.clamp(Vector2(-320,-210)+meio,Vector2(1280,750)-meio)
	position = (tamanho/2.0-vista*escala).round()

func ampliar(fator: float, ponto: Vector2) -> void:
	var antes := (ponto-position)/scale
	zoom = clampf(zoom*fator,1.0,4.0)
	ajustar()
	foco += antes-(ponto-position)/scale
	ajustar()

func reiniciar_camera() -> void:
	foco = Vector2(480,270)
	zoom = 1.0
	ajustar()

func arrastar(d: Vector2) -> void:
	foco -= d/scale
	ajustar()

func iso(v:Vector2, altura:float=0) -> Vector2:
	return (CENTRO + Vector2(2*(v.x-v.y),v.x+v.y-altura)).round()

func imagem(nome:String,p:Vector2) -> void:
	draw_texture(atlas[nome],p.round())

func risca(a:Vector2,b:Vector2,cor:Color,w:float=1) -> void:
	draw_line(a.round(),b.round(),cor,w)

func sombra(p:Vector2,l:float,h:float) -> void:
	draw_set_transform(p.round(),0,Vector2(1,h/l))
	draw_circle(Vector2.ZERO,l,SOMBRA)
	draw_set_transform(Vector2.ZERO)

var sugestao52:=Vector2i(-1,-1)
func mar() -> void:
	var t:float = 0.0 if op.cia.guia5.get("reduzir",false) else op.tempo
	Canal.desenhar(self,t)
	for i in 65:
		var pos := Vector2((i*197)%487-65,(i*137)%233-11)
		if pos.x*0.5+pos.y<228 and sin(i*35.3+t*1.86)>0.2:
			draw_rect(Rect2(pos+Vector2(round(sin(i*4+t)*4),0),Vector2(i%6+2,1)),Color(0.8,1,0.95,0.44))
	Canal.cobrir(self,atlas.porto)
	for i in 3:
		var ave := Vector2(fmod(t*9+i*30+20,562)-36,89.0-i*11-t*1.3+sin(i*2.1+t*1.1)*4)
		ave.y = fposmod(ave.y+24,169.0)-24
		for dir in [-1,1]:
			var ponta := ave+Vector2(dir*6,round(2.3*sin(i*2.3+t*4)))
			var meio := ave+Vector2(dir*3,-2)
			risca(ave+Vector2.DOWN,meio+Vector2.DOWN,CARVAO)
			risca(ave,meio,PALHA,2)
			risca(meio,ponta,PALHA)

func funcionario(id:int) -> void:
	if not op.cia.perfil.is_empty():return
	var dir := 0
	var andando := false
	var acao := 0
	var t:float = 0.0 if op.cia.guia5.get("reduzir",false) else op.tempo
	match id:
		0:
			t = op.separador
			dir = 0 if t<=0.5 else (3 if t<=1.94 else 2)
			andando = (t>0.5 and t<1.63) or (t>1.95 and t<3.18)
			if op.em_maos: acao=6
			elif t>0.12 and t<0.50: acao=12
		1:
			t = op.carregador
			dir = 3 if t<=0.32 else (2 if t<1.94 else 1)
			andando = (t>0.32 and t<1.62) or (t>1.94 and t<3.12)
			if op.na_doca: acao=6
			elif t>0.08 and t<0.32: acao=12
		2:
			t = op.inventario
			andando = (t>1.7 and t<5.6) or (t>7.7 and t<11.6)
			dir = (3 if t<6 else 0) if andando else 1
			if not andando: acao=13 if sin(t*4)>-0.35 else 12
		3:
			t = op.fiscal
			andando = (t>1.2 and t<3.5) or (t>5.2 and t<7.5)
			dir = (1 if t<4 else 2) if andando else 2
			if not andando: acao=13 if sin(t*4)>-0.1 else 0
		4:
			dir = 0
			acao = 13 if op.digitacao<2.7 and sin(t*8)>0.0 else 0
	if andando:
		acao += int(t*9.0)%6
	var p := iso(op.pessoa(id))
	if id==1 and op.frota.status=="Carregando" and t>0.32:
		var alvo_carga:Dictionary=op.selecao
		if t>=1.82 and not op.frota.carga.is_empty():alvo_carga=op.frota.carga.back()
		if not alvo_carga.is_empty():
			var avanco:=smoothstep(0.32,1.82,t)-smoothstep(1.90,3.15,t)
			if not visivel_no_bau(avanco):return
			p=percurso_lia(alvo_carga,avanco)
			if t>=1.82:acao=int(t*9.0)%6
			elif op.na_doca:acao=6+int(t*9.0)%6
	sombra(p+Vector2(2,0),12,4)
	draw_texture_rect_region(atlas.equipe,Rect2(p-Vector2(24,41),Vector2(48,48)),Rect2(acao*48,(id*4+dir)*48,48,48))

func elevador() -> void:
	var centro := iso(op.lugar)
	var f := int(round(op.angulo*8/PI))%16
	var sentido := Vector2(sin(op.angulo),cos(op.angulo))
	var lado := sentido.orthogonal()
	var p := op.centro_palete()
	sombra(centro+Vector2(4,0),32,13)
	if op.carregada:
		sombra(iso(p),23,10)
	var frontal := sentido.x+sentido.y>=0
	if frontal:
		imagem("lift"+str(f),centro-Vector2(58,77))
	# Carro porta-garfos, correntes telescópicas e dois garfos
	var z := op.altura
	for i in [-1,1]:
		var inicio:Vector2 = op.lugar+sentido*10+lado*4*i
		var fim:Vector2 = op.lugar+sentido*28+lado*4*i
		risca(iso(inicio,8),iso(inicio,z+8),CARVAO,3)
		risca(iso(inicio,9),iso(inicio,z+7),Color("#a2b9ba"))
		risca(iso(inicio,z+1),iso(fim,z+1),CARVAO,3)
		risca(iso(inicio,z+2),iso(fim,z+2),Color("#8a9fa9"))
	if op.carregada:
		imagem("palete6",iso(p,z)-Vector2(38,28))
	if not frontal:
		imagem("lift"+str(f),centro-Vector2(58,77))
	var luz := iso(op.lugar-sentido*6-lado*4,33)
	if fmod(op.tempo,1.0)<0.38:
		draw_circle(luz,4,Color(1,0.66,0.1,0.22))
		draw_circle(luz,2,Color("#ffc634"))
		draw_rect(Rect2(luz-Vector2.ONE,Vector2(2,2)),PALHA)

func esteira() -> void:
	imagem("esteiras",CENTRO-Vector2(220,-113))
	for i in 49:
		var d := i*4.0+fmod(op.motor*8.45,4)-4
		if d>181: break
		var p := op.posicao_caixa(d)
		var u := Vector2(5.5,0) if d>55 and d<98 else Vector2(0,5.5)
		if (d>=55 and d<61) or (d>92 and d<=98): continue
		risca(iso(p-u,11),iso(p+u,11),Color("#4c6879"),2)
		risca(iso(p-u,12),iso(p+u,12),Color("#73939b"))
	for d in [7.0,43.0,75.0,107.0,142.0,171.0]:
		var p := op.posicao_caixa(d)
		var dir := Vector2.RIGHT if d<55 else (Vector2.DOWN if d<98 else Vector2.LEFT)
		for k in [1,-1]:
			risca(iso(p+dir*2,12),iso(p+dir.orthogonal()*3*k,12),Color("#9debd9"),2)
	var leitura := false
	for caixa in op.linha:
		var d:float = caixa.d
		var p := iso(op.posicao_caixa(d),12)
		sombra(p,14,5)
		imagem("caixa"+str(int(caixa.id*3+2)%7),p-Vector2(21,22))
		if absf(d-28)<4:
			leitura = true
	imagem("leitor",iso(Vector2(125,74))-Vector2(39,49))
	if leitura:
		risca(iso(Vector2(125,68),22),iso(Vector2(125,80),22),VERDE,2)
		draw_circle(iso(Vector2(125,83),24),5,Color(0.2,1,0.65,0.4))

func _draw() -> void:
	if op==null:return
	pontos53.clear()
	if not op.cia.perfil.is_empty():
		var i:=op.unidade
		var porto:=i<=0
		imagem("porto" if porto else "bairro"+str(1+(i-1)%3),Vector2(-320,-210))
		if porto:mar()
		imagem("vazio1" if porto else "vazio"+str(1+(i-1)%3),Vector2(-320,-210))
		if porto:
			draw_set_transform_matrix(Transform2D(Vector2(1,-0.5),Vector2.DOWN,iso(Vector2(5,96),62)))
			draw_rect(Rect2(0,0,107,21),Color("#16475b"))
			draw_string(ThemeDB.fallback_font,Vector2(7,17),"M A C U C O",0,96,16,PALHA)
			draw_set_transform(Vector2.ZERO)
		imagem("frente",Vector2(-320,-210))
		if i<0:return
		var predio=op.pat.unidades[i]
		if predio.get("vista",0):
			andar_superior(predio)
			instalacoes()
			pessoas4()
			luzes62(true)
			return
		anexos62(predio)
		if predio.get("andares",0):acesso_vertical(predio)
		var locais:=Patio.locais(op,i)
		var servicos:=Patio.servicos(op.cia,i)
		var reserva=op.pat.unidades[i].reserva
		if reserva in op.cia.ativos:
			var vinculo=op.cia.ofertas[reserva]
			if vinculo.dest_baia>=0:
				var copia=vinculo.duplicate()
				copia.baia=vinculo.dest_baia
				copia.unidade=i
				copia.aux=vinculo.dest_aux
				if vinculo.fase=="Entrega":
					copia.t=(op.tempo-vinculo.dest_inicio)*op.cia.P62.ritmo_manobra(vinculo)
					copia.fase="Aproximação"
				else:copia.fase="Descarregando" if vinculo.fase=="Descarga na filial" else "Recolhendo"
				servicos.append(copia)
		if op.pat.unidades[i].equip[0] or op.pat.unidades[i].equip[15] or servicos:patio5(locais)
		var firma=op.cia.perfil
		var letreiro:=iso(Vector2(43,6),64)
		draw_set_transform_matrix(Transform2D(Vector2(1,0.5),Vector2.DOWN,letreiro))
		draw_rect(Rect2(0,0,130,19),CARVAO)
		draw_rect(Rect2(0,0,5,19),Color(carro53.TINTAS[firma.get("cor",0)]))
		draw_rect(Rect2(5,0,3,19),Color(carro53.TINTAS[firma.get("secundaria",1)]))
		draw_string(ThemeDB.fallback_font,Vector2(13,14),firma.fantasia.to_upper(),0,113,12,PALHA)
		draw_set_transform(Vector2.ZERO)
		instalacoes()
		pessoas4()
		servicos.sort_custom(func(a,b):return a.baia<b.baia)
		for c in servicos:
			if c.baia>=0 and c.fase!="Reservada":
				veiculo5(c)
				if c.externo:
					var pose:=Patio.M.patio(Patio.tipo(op,c),c.fase,tempo_manobra(c),c.baia)
					var faixa:=iso(pose.traseira,68)-Vector2(40,12)
					var cor:=Color(op.cia.cfg.clientes[c.cliente].cor)
					draw_rect(Rect2(faixa,Vector2(105,19)),CARVAO)
					draw_rect(Rect2(faixa,Vector2(5,19)),cor)
					draw_string(ThemeDB.fallback_font,faixa+Vector2(9,14),c.remessa.placa,0,95,12,PALHA)
		for c in servicos:movimento53(c)
		for r in op.cia.retiradas:
			if r.unidade==i and r.has("servico"):movimento53(r.servico)
		luzes62(false)
		return
	if op.unidade!=0:
		imagem("bairro"+str(op.unidade),Vector2(-320,-210))
		imagem("vazio"+str(op.unidade),Vector2(-320,-210))
		imagem("frente",Vector2(-320,-210))
		instalacoes()
		return
	imagem("porto",Vector2(-320,-210))
	mar()
	imagem("piso_ativo",Vector2(-320,-210))
	imagem("racks_ativos",Vector2(-320,-210))
	reservas()
	imagem("longarinas",Vector2(-320,-210))
	imagem("frente",Vector2(-320,-210))
	for i in 3:
		if op.estoque[i]:
			imagem("palete6",iso(Vector2(70,14),2+i*21)-Vector2(38,28))
	funcionario(4)
	elevador()
	funcionario(2)
	if op.na_base>0:
		imagem("palete"+str(op.na_base),iso(Op.CARGA)-Vector2(38,28))
	funcionario(0)
	esteira()
	funcionario(3)
	instalacoes()
	veiculo()
	if not op.frota.status in ["Abrindo","Carregando","Descarregando"]:return
	if fmod(op.tempo,1.3)<0.48:
		for i in [-10,10]:
			var lamp := iso(Vector2(53+i,220),3)
			draw_circle(lamp,5,Color(1,0.62,0.05,0.14))
			draw_rect(Rect2(lamp-Vector2(2,1),Vector2(4,2)),Color("#ffdb65"))




func reservas():
	for i in op.produtos.reserva.size():
		if op.produtos.reserva[i]<0:continue
		var p:Array=op.produtos.posicoes[i]
		var lugar:=iso(Vector2(p[0]+p[3]*0.5,p[1]+p[4]*0.5),p[2])
		var largura:float= (float(p[3])+p[4])/14
		var alto:float=(p[3]+p[4]+p[5])/22.0
		draw_texture_rect(atlas["caixa"+str(int(p[6]))],Rect2((lugar-Vector2(21*largura,22*alto)).round(),Vector2(round(42*largura),round(35*alto))),false)

func pos_carga(p:Dictionary)->Vector2:
	var m:=op.frota.modelo()
	return iso(Vector2(53-10.5+21*(p.x+0.5)/m[8],142+53*(1-(p.y+0.5)/m[9])),2+p.z*9)

# Lia caminha sobre o piso até a face livre da coluna, mesmo para o nível superior.
func percurso_lia(caixa:Dictionary,t:float)->Vector2:
	var m:=op.frota.modelo()
	var tipo:int=op.frota.carro().tipo
	var escala:float=[0.0,0.66,0.80][tipo] if tipo<3 else 1.0
	var porta:=iso(Vector2(53,142))
	var inicio:=iso(Vector2(62,117))
	var ponto:=iso(Vector2(42.5+21*(caixa.x+0.5)/m[8],maxf(142.0,142+53*(1-(caixa.y+0.5)/m[9])-maxf(10.0,53.0/m[9]))),2)
	if tipo==0:return inicio.lerp(porta+Vector2(5,-2),t).round()
	var alvo:=porta.lerp(ponto,escala)
	var razao:=clampf(inicio.distance_to(porta)/maxf(1.0,inicio.distance_to(porta)+porta.distance_to(alvo)),0.23,0.82)
	if t<=razao:return inicio.lerp(porta,t/razao).round()
	return porta.lerp(alvo,(t-razao)/(1-razao)).round()

func visivel_no_bau(t:float)->bool:
	return op.frota.ver_interior() or op.frota.carro().tipo==0 or t<0.53

func descarrega(tempo:float):
	var progresso:=clampf(tempo/Op.TEMPO_RETORNO_CAIXA,0,1)
	var t:=smoothstep(0.0,0.45,progresso)-smoothstep(0.5,1.0,progresso)
	if not visivel_no_bau(t):return
	var q:=percurso_lia(op.frota.carga.back(),t)
	var pegou:=progresso>=0.48
	var pose:=(6 if pegou else 0)+int(tempo*9.0)%6
	sombra(q+Vector2(2,0),12,4)
	draw_texture_rect_region(atlas.equipe,Rect2(q-Vector2(24,41),Vector2(48,48)),Rect2(pose*48,(5 if pegou else 6)*48,48,48))

func veiculo():
	var f:=op.frota
	var a:=f.status
	var r:=f.relogio
	if a in ["Em rota","Entrega","Retorno","Indisponível"]:
		funcionario(1)
		return
	var pose:=f.manobra()
	var offset:=iso(pose.traseira)-iso(f.Manobra.DOCA)
	if pose.distancia>0.001:
		var moto:bool=f.carro().tipo==0
		var quadro:=roundi(pose.angulo*160.0/PI)
		var dim:=Vector2(144,92) if moto else Vector2(444,262)
		var ancora:=Vector2(72,39) if moto else Vector2(222,76)
		var proporcao:float=1.0 if moto else f.Manobra.escala(f.carro().tipo)
		var destino:=Rect2((iso(pose.traseira)-ancora*proporcao).round(),dim*proporcao)
		var regiao:=Rect2(Vector2(quadro%9,floori(quadro/9.0))*dim,dim)
		draw_texture_rect_region(atlas.curva_moto if moto else atlas.curva,destino,regiao)
		funcionario(1)
		return
	var origem:=iso(Vector2(53,142))-Vector2(222,76)+offset
	if f.carro().tipo==0:
		var local:=iso(Vector2(53,142))+offset
		imagem("moto" if f.ver_interior() else "moto_bau",local-Vector2(72,39))
		if f.ver_interior() and not f.carga.is_empty() and not (a=="Descarregando" and r>=Op.TEMPO_RETORNO_CAIXA*0.48):imagem("volume0",local-Vector2(28,25))
		if a=="Descarregando" and not f.carga.is_empty() and op.cia.perfil.is_empty():descarrega(r)
		else:funcionario(1)
		return
	if f.carro().tipo<3:
		var centro:=iso(Vector2(53,142))+offset
		var tamanho:float=[0.41,0.66,0.80][f.carro().tipo]
		draw_set_transform(centro,0,Vector2.ONE*tamanho)
		origem=Vector2(-222,-76)
	for nome in ["chassi","rodas","assoalho"]:imagem(nome,origem)
	var abrir:=f.ver_interior()
	if abrir:
		imagem("paredes",origem)
		# A ordem segue a profundidade e o nível, com posições idênticas ao manifesto.
		var volumes:=f.carga.duplicate()
		volumes.sort_custom(func(b,c):return (b.x*7-b.y*13+b.z*40)<(c.x*7-c.y*13+c.z*40))
		for p in volumes:
			if a=="Descarregando" and p.id==f.carga.back().id and r>=Op.TEMPO_RETORNO_CAIXA*0.48:continue
			var q:=pos_carga(p)+offset
			if f.carro().tipo<3:q=pos_carga(p)-iso(Vector2(53,142))
			var sprite:Texture2D=atlas["volume"+str(int(p.id)%5)]
			var k:=0.75 if f.modelo()[8]>=4 else 1.0
			draw_texture_rect(sprite,Rect2((q-Vector2(20,25)*k).round(),Vector2(40,40)*k),false)
		draw_texture(atlas.lateral,origem,Color(1,1,1,0.105))
		draw_texture(atlas.teto,origem,Color(1,1,1,0.045))
		imagem("portas",origem)
	else:imagem("bau_fechado",origem)
	imagem("cabine",origem)
	draw_set_transform(Vector2.ZERO)
	var porta:=iso(Vector2(53,142))+offset
	var giro:=0.0
	if a=="Abrindo":giro=smoothstep(0,0.9,r)
	elif a=="Fechando":giro=1-smoothstep(0,0.9,r)
	elif a in ["Carregando","Descarregando"]:giro=1
	if giro>0.05 and giro<0.99 and f.carro().tipo>=3:
		for lado in [-1,1]:
			var p:Vector2=porta+Vector2(lado*23,lado*11)
			var q:Vector2=p+Vector2(-lado*22*cos(giro*PI/2)+21*sin(giro*PI/2),-lado*11*cos(giro*PI/2)-10*sin(giro*PI/2))
			draw_colored_polygon(PackedVector2Array([p,q,q-Vector2(0,36),p-Vector2(0,36)]),Color("#b3c8c9"))
			risca(p,q,CARVAO,2)
	if a=="Descarregando" and not f.carga.is_empty() and op.cia.perfil.is_empty():
		descarrega(r)
	else:funcionario(1)

func editar(ativo:bool,largura:float):
	if ativo!=loja:
		loja=ativo
		limpar()
		if loja:reiniciar_camera()
	painel=largura
	ajustar()

var giro:=0
var previa62:=false
var eixo62:=Vector2.ZERO
var ang62:=0
func girar(n:int):
	if loja and escolha>=0 and escolha not in [0,8,15]:
		giro=posmod(giro+n,4)
		sugestao52=Planta.AUTO
		queue_redraw()

func limpar():
	giro=0
	previa62=false
	sugestao52=Vector2i(-1,-1)
	op.cia.substituindo=-1
	escolha=-1
	mover=-1
	cursor=Planta.AUTO
	queue_redraw()

func apontar(p:Vector2):
	var v:Vector2=(p-position)/scale-CENTRO
	var mundo:=Vector2(v.y*0.5+v.x*0.25,v.y*0.5-v.x*0.25)
	var nova:=Vector2i(((mundo-Planta.ORIGEM)/Planta.PASSO).floor())
	if nova!=cursor:
		cursor=nova
		queue_redraw()

func clique_piso(p:Vector2):
	apontar(p)
	if not Planta.piso(op.pat.unidades[op.unidade],cursor,op.pat.unidades[op.unidade].get('vista',0)):return
	var u:Dictionary=op.pat.unidades[op.unidade]
	if escolha==-1:
		op.cia.substituindo=-1
		mover=Planta.indice(u,cursor,-1,u.get("vista",0))
		# O topo de um objeto alto também é selecionável fora da base.
		if mover<0:
			var ponto:Vector2=(p-position)/scale
			for j in range(u.planta.size()-1,-1,-1):
				var obj:Dictionary=u.planta[j]
				if obj.k>=15 or obj.get("andar",0)!=u.get("vista",0):continue
				if not atlas.has("item"+str(obj.k)):continue
				var tex:Texture2D=atlas["item"+str(obj.k)]
				var px:=Vector2i(ponto-iso(Planta.centro(obj.k,obj.c,obj.get("r",0)))+Vector2(82,112))
				if Rect2i(Vector2i.ZERO,Vector2i(tex.get_size())).has_point(px) and tex.is_pixel_opaque(px.x,px.y):
					mover=j
					break
		if mover>=0:escolha=u.planta[mover].k;giro=u.planta[mover].get('r',0)
	elif mover>=0:
		if op.reposicionar(mover,cursor,giro):limpar()
	elif op.instalar(op.unidade,escolha,cursor,giro):
		if escolha!=22:limpar()
		else:sugestao52=Planta.AUTO
	queue_redraw()

func losango(c:Vector2i,dim:Vector2i,cor:Color,borda:Color):
	var a:Vector2=Planta.ORIGEM+Vector2(c)*Planta.PASSO
	var b:=Vector2(dim)*Planta.PASSO
	var pts:=PackedVector2Array([iso(a),iso(a+Vector2(b.x,0)),iso(a+b),iso(a+Vector2(0,b.y))])
	draw_colored_polygon(pts,cor)
	pts.append(pts[0])
	draw_polyline(pts,borda,1.0)

func instalacoes():
	var id:=op.unidade
	var u:Dictionary=op.pat.unidades[id]
	if loja:
		for j in 6:
			for i in (8+2*ceili(u.get('anexos',0)/3.0)):
				var c:=Vector2i(i,j)
				if not Planta.piso(u,c,u.get('vista',0)):continue
				if op.cia.perfil.is_empty() and not Planta.aberta(id,c):continue
				var usada:=Planta.indice(u,c,mover,u.get("vista",0))!=-1
				var tom:=Color("#eaa958") if usada else Color("#34cdba")
				if escolha>=0 and not usada and not Planta.cabe(u,id,escolha,c,maxi(mover,op.cia.substituindo),giro):tom=Color("#405364")
				losango(c,Vector2i.ONE,Color(tom,0.19),Color(tom.darkened(0.34),0.67))
	var ordem:Array=u.planta.filter(func(p):return p.get("andar",0)==u.get("vista",0))
	ordem.sort_custom(func(a,b):return Planta.centro(a.k,a.c,a.get("r",0)).dot(Vector2.ONE)<Planta.centro(b.k,b.c,b.get("r",0)).dot(Vector2.ONE))
	var caixas:int=u.volume.size()
	var guardados:={}
	if op.cia.P62.ativo(op.cia):
		for id_volume in u.volume:
			var v=op.produtos.itens[id_volume]
			if v.local=="Armazenada" and v.has("vaga62") and not v.has("palete"):
				var key=v.vaga62.serie
				if not guardados.has(key):guardados[key]=[]
				guardados[key].append(v.vaga62.vaga)
				caixas-=1
	# Um volume agrupado já é exibido na triagem ou na expedição.
	if not op.cia.perfil.is_empty():
		for id_volume in u.volume:
			var v=op.produtos.itens[id_volume]
			if v.has("palete") and (v.local!="Transferido" or v.has("vaga62")):caixas-=1
	var em_triagem:=false
	var lift:=false
	if not op.cia.perfil.is_empty():
		for c in Patio.servicos(op.cia,id):
			if c.operador>=0 and c.fase in ["Carregando","Descarregando"]:lift=true
			if not c.has("fisico") and c.fase=="Triagem" and c.ids and (u.equip[2] or u.equip[14]):em_triagem=true
		if em_triagem:caixas=maxi(0,caixas-1)
	for obj in ordem:
		var p:=Planta.centro(obj.k,obj.c,obj.get("r",0))
		var base_item:=iso(p)-Vector2(82,112)
		var movendo:bool=loja and mover>=0 and u.planta[mover]==obj
		if obj.k in Pal.MAQUINAS and not op.cia.perfil.is_empty():
			if op.cia.retiradas.any(func(r):return r.unidade==id and r.has("servico") and r.servico.maquina==Pal.serie(obj)):continue
			if op.cia.ativos.any(func(chave):
				var ct=op.cia.ofertas[chave]
				return ct.get("transporte",{}).get("unidade",ct.unidade)==id and ct.get("maquina","")==Pal.serie(obj)):continue
			pontos53.append([iso(p,10),"maquina",u.planta.find(obj)])
		if obj.k==3 and lift:continue
		if obj.has("vagas"):estrutura63(obj)
		elif obj.get("r",0) or obj.k in [2,11]:orientado(obj.k,p,obj.get("r",0))
		elif obj.k==5 and op.cia.perfil:estacao(p)
		elif obj.k>=9:modulo(obj.k,p)
		else:draw_texture(atlas["item"+str(obj.k)],base_item,Color(1,1,1,0.35 if movendo else 1.0))
		if obj.get("serie","") in guardados:
			for vaga in guardados[obj.serie]:
				var x:int=vaga%4
				var y:int=floori(vaga/4.0)%2
				var andar:int=floori(vaga/8.0)
				var giro:float=obj.get("r",0)*PI/2
				var pos:Vector2=p+Vector2(8*x-12,y*7-3).rotated(giro)
				var z:int=6+andar*12 if obj.k==11 else 5+andar*5
				caixa_iso(pos-Vector2(3,3),Vector2(6,6),z,7 if obj.k==11 else 4,Color("#db984a") if vaga%3 else Color("#f6ba70"))
		if obj.k==11 and caixas>0:
			for n in mini(3,caixas):imagem("caixa"+str(n),iso(p+Vector2(n*10-10,0),14)-Vector2(14,15))
			caixas-=mini(3,caixas)
		if obj.k in [2,14] and em_triagem:
			for c in Patio.servicos(op.cia,id):
				if c.fase=="Triagem" and c.pendentes:
					var t:=clampf(c.t*c.ritmo/1.4,0.0,1.0)
					imagem("volume"+str(c.pendentes[0]%5),iso(p+Vector2(t*32-16,0).rotated(obj.get("r",0)*PI/2),11)-Vector2(20,25))
					break
			em_triagem=false
		if obj.k==1 and caixas>0 and not op.cia.perfil.is_empty():
			for nivel4 in mini(3,ceili(caixas/6.0)):
				imagem("palete"+str(mini(6,caixas)),iso(p,4+nivel4*18)-Vector2(38,28))
				caixas-=mini(6,caixas)
		elif obj.k==1 and caixas>0:
			imagem("palete"+str(mini(6,caixas)),iso(p,4)-Vector2(38,28))
			caixas-=6
		if obj.k in [2,6] and (obj.k==6 or not u.volume.is_empty() or id==0):
			var led:=iso(p+Vector2(-10,7),22) if obj.k==2 else iso(p+Vector2(0,7),36)
			draw_circle(led,1.5,VERDE if fmod(op.tempo,1.6)<0.9 else CARVAO)
	if loja and escolha>=0 and sugestao52.x>=0 and Planta.cabe(u,id,escolha,sugestao52,-1,giro):
		losango(sugestao52,Planta.dim(escolha,giro),Color(1,0.7,0.1,0.62),PALHA)
	if not loja or not Planta.piso(u,cursor,u.get("vista",0)):return
	if escolha>=0:
		var ok:=Planta.cabe(u,id,escolha,cursor,maxi(mover,op.cia.substituindo),giro)
		if ok and op.cia.perfil:ok=Planta.corredores(u,escolha,cursor,maxi(mover,op.cia.substituindo),giro)
		if not op.cia.perfil.is_empty() and not u.get("vista",0) and ok:ok=Patio.acesso(u,escolha,cursor,maxi(mover,op.cia.substituindo))
		if ok and escolha==0 and op.cia.P62.ativo(op.cia) and maxi(mover,op.cia.substituindo)<0:
			ok=Patio.impedimento_doca(op,id,cursor).is_empty()
		var tom:=VERDE if ok else Color("#ef5949")
		losango(cursor,Planta.dim(escolha,giro),Color(tom,0.53),tom)
		if escolha in [1,22] and op.cia.P62.ativo(op.cia):
			estrutura63({"k":escolha,"c":cursor,"r":giro,"vagas":[]})
			for dx in Planta.dim(escolha,giro).x:
				for dy in Planta.dim(escolha,giro).y:
					var frente=cursor+Vector2i(dx,dy)+Planta.frente(giro)
					losango(frente,Vector2i.ONE,Color(tom,0.18),tom)
		elif giro or escolha in [2,11]:orientado(escolha,Planta.centro(escolha,cursor,giro),giro,true)
		elif escolha==5 and op.cia.perfil:estacao(Planta.centro(escolha,cursor))
		elif escolha>=9:modulo(escolha,Planta.centro(escolha,cursor))
		else:draw_texture(atlas["item"+str(escolha)],iso(Planta.centro(escolha,cursor))-Vector2(82,112),Color(1,1,1,0.82) if ok else Color(1,0.42,0.38,0.65))
	else:
		var alvo:=Planta.indice(u,cursor,-1,u.get("vista",0))
		if alvo>=0:losango(u.planta[alvo].c,Planta.dim(u.planta[alvo].k,u.planta[alvo].get("r",0)),Color(1,0.85,0.21,0.3),PALHA)


func caixa_iso(p:Vector2,d:Vector2,z:float,h:float,cor:Color):
	if ang62:
		var h2:=eixo62+(p+d-eixo62).rotated(ang62*PI/2)
		var h1:=eixo62+(p-eixo62).rotated(ang62*PI/2)
		p=h1.min(h2)
		d=(h1-h2).abs()
	var a=iso(p,z+h)
	var b=iso(p+Vector2(d.x,0),z+h)
	var c=iso(p+d,z+h)
	var f=iso(p+Vector2(0,d.y),z+h)
	var v=Vector2(0,h)
	for face in [[[f,c,c+v,f+v],cor.darkened(0.22)],[[b,c,c+v,b+v],cor.darkened(0.43)],[[a,b,c,f],cor]]:
		var pts=PackedVector2Array(face[0])
		draw_colored_polygon(pts,face[1])
		pts.append(pts[0])
		draw_polyline(pts,CARVAO,1)

func modulo(k:int,p:Vector2):
	var ferro=Color("#567988")
	var mel=Color("#f3a740")
	var pinho=Color("#efc082")
	sombra(iso(p),33,8)
	match k:
		15,16,17:
			var cor:Color=[Color("#fdb448"),Color("#42ccb0"),Color("#66a4e1")][k-15]
			var a:=9 if k==15 else 19
			caixa_iso(p-Vector2(a,8),Vector2(2*a,16),0,1,cor)
			caixa_iso(p-Vector2(a-1,7),Vector2(2*a-2,14),1,1,ferro)
			for t in range(-a+3,a-1,5):risca(iso(p+Vector2(t,-6).rotated(ang62*PI/2),3),iso(p+Vector2(t+2,-4).rotated(ang62*PI/2),3),cor,2)
			draw_string(ThemeDB.fallback_font,iso(p,6)-Vector2(7,-6),["M","TR","EX"][k-15],0,32,11,PALHA)
		9,10:
			for a in [-16,14]:
				for b in [-6,4]:caixa_iso(p+Vector2(a,b),Vector2(2,2),0,14,ferro)
			caixa_iso(p-Vector2(18,7),Vector2(36,14),14,3,pinho if k==9 else ferro.lightened(0.35))
			if k==9:
				caixa_iso(p+Vector2(-5,8),Vector2(10,9),0,9,ferro)
				caixa_iso(p+Vector2(-5,16),Vector2(10,2),9,11,Color("#1a918c"))
			else:caixa_iso(p-Vector2(11,4),Vector2(12,9),17,3,mel)
		11:
			for a in [-18,16]:
				for b in [-7,5]:caixa_iso(p+Vector2(a,b),Vector2(2,2),0,35,ferro)
			for n in [2,12,23,34]:caixa_iso(p-Vector2(18,7),Vector2(36,14),n,2,pinho)
		18:
			caixa_iso(p-Vector2(10,8),Vector2(20,16),0,2,ferro)
			for n in 5:caixa_iso(p-Vector2(10-n*4,8),Vector2(2,16),2,1,mel)
		20,21:
			imagem("lift0",iso(p)-Vector2(58,77))
		12,19:
			if k==19:caixa_iso(p-Vector2(8,12),Vector2(15,9),0,10,VERDE)
			for a in [-6,4]:caixa_iso(p+Vector2(a,-10),Vector2(3,20),1,2,mel)
			caixa_iso(p-Vector2(7,11),Vector2(14,4),2,5,mel)
			risca(iso(p-Vector2(0,10),6),iso(p-Vector2(0,14),23),CARVAO,3)
			risca(iso(p-Vector2(4,14),23),iso(p+Vector2(4,-14),23),CARVAO,3)
		13:
			for n in 4:
				caixa_iso(p-Vector2(7,6),Vector2(14,12),n*8,8,ferro.lightened(0.35))
				risca(iso(p+Vector2(-2,6),n*8+5),iso(p+Vector2(2,6),n*8+5),PALHA,2)
		14:
			imagem("item2",iso(p)-Vector2(82,112))
			for b in [-9,9]:caixa_iso(p+Vector2(-2,b),Vector2(4,3),6,23,ferro)
			caixa_iso(p-Vector2(3,10),Vector2(7,23),29,5,Color("#3bc4b4"))
			risca(iso(p-Vector2(0,8),28),iso(p+Vector2(0,9),28),VERDE,2)

func pessoas4():
	var i:=op.unidade
	var u=op.pat.unidades[i]
	var usados:=[]
	var atividades:={}
	for r in op.cia.retiradas:
		if r.unidade==i and r.has("servico"):usados.append(r.servico.paleteiro)
	if u.reserva in op.cia.ativos:
		var filial=op.cia.ofertas[u.reserva]
		if filial.fase=="Descarga na filial":
			usados.append(filial.dest_aux)
			usados.append(filial.get("paleteiro",-1))
	for c in Patio.servicos(op.cia,i):
		if c.get("paleteiro",-1)>=0:usados.append(c.paleteiro)
		if c.fase in ["Separação","Conferência","Triagem","Conferir paletes"]:
			var j:int=c.get("estoquista",-1) if c.fase=="Triagem" else c.get("conferente",-1)
			atividades[j if j>=0 else c.aux]=c
		if c.fase in ["Carregando","Descarregando"]:usados.append_array([c.aux,c.operador])
		if not c.externo and c.veiculo>=0 and c.fase not in ["Recebimento","Conferência","Triagem","Documentação","Fila"]:usados.append(c.motorista)
	for chave in op.cia.ativos:
		var ordem=op.cia.ofertas[chave]
		if ordem.get("posto",ordem.unidade)==i:
			for campo in ["fiscal_id","financeiro_id"]:
				if ordem.get(campo,-1)>=0:atividades[ordem[campo]]=ordem
	var n:=0
	for id in op.pat.equipe.size():
		var a=op.pat.equipe[id]
		if a.has("viagem") or a.get("andar",0)!=u.get("vista",0) or a.unidade!=i or not a.vivo or a.afastado or id in usados:continue
		var pos:=Vector2(38+26*(n%5),105-22*floori(n/5.0))
		var acao:=0
		if u.get("vista",0):pos=Vector2(44+24*(n%5),60-20*floori(n/5.0))
		if a.has("subida"):
			var prog:=smoothstep(a.subida.inicio,a.subida.fim,op.tempo)
			pos=Vector2(13,46-30*prog)
			acao=int(op.tempo*8)%6
		elif a.cargo in [8,13] and administrativo62(u,id,atividades.get(id,{}),pos):
			n+=1
			continue
		elif id in atividades:
			var tarefa=atividades[id]
			var k:int={"Conferência":10,"Triagem":16,"Separação":17,"Conferir paletes":16}.get(tarefa.fase,5)
			var repouso:=pos
			for item in u.planta:
				if item.k==k:
					pos=Planta.centro(item.k,item.c,item.get("r",0))+Vector2((id%3-1)*7,10)
					break
			acao=12+int(op.tempo*4)%2
			if k==5:
				pos=repouso.lerp(Patio.Turno.alvo(u,5,tarefa.pc)+Vector2(2,8),smoothstep(0,1.25,tarefa.trabalho))
				if tarefa.trabalho<1.25:acao=int(tarefa.trabalho*8)%6
				else:
					var monitor:=iso(pos-Vector2(2,8),21)
					draw_rect(Rect2(monitor-Vector2(9,5),Vector2(18,10)),CARVAO)
					draw_rect(Rect2(monitor-Vector2(8,4),Vector2(16*tarefa.trabalho/tarefa.duracao,7)),VERDE)
			if not tarefa.has("min62") and tarefa.fase=="Separação" and tarefa.get("agrupar",false) and tarefa.separados.size()<tarefa.q:
				var r:=clampf(tarefa.t*tarefa.ritmo/0.9,0,1)
				var origem:=Patio.Turno.alvo(u,11 if u.equip[11] else 1)+Vector2(0,10)
				var fim:=Planta.centro(12,Pal.zona(u,16))
				pos=origem.lerp(fim,smoothstep(0.11,0.86,r))
				acao=int(r*8)%6 if r<0.83 else 12
				if r>0.1:imagem("volume"+str(tarefa.ids[tarefa.separados.size()]%5),iso(pos,13)-Vector2(20,25))
			if not tarefa.has("min62") and tarefa.fase=="Conferência" and tarefa.pendentes:
				imagem("volume"+str(tarefa.pendentes[0]%5),iso(pos-Vector2(5,8),10)-Vector2(20,25))
		elif a.cargo in [1,5,6,7,8]:acao=12+int(op.tempo*2)%2
		var p:=iso(pos)
		pontos53.append([p-Vector2(0,13),"pessoa",id])
		sombra(p,11,4)
		draw_texture_rect_region(atlas.equipe,Rect2(p-Vector2(24,41),Vector2(48,48)),Rect2(acao*48,((id%5)*4+1)*48,48,48))
		n+=1

func veiculo5(c):
	var origem:=iso(Vector2(c.baia,142))
	var t:=Patio.tipo(op,c)
	var pose:=Patio.M.patio(t,c.fase,tempo_manobra(c),c.baia)
	var base:=iso(pose.traseira)
	var meio:=iso(pose.traseira+pose.frente*Patio.V.FORMA[t][1]*0.5,10)
	pontos53.append([meio,"veiculo",c.id])
	if t>=0:
		var vista=c.duplicate()
		vista.t=tempo_manobra(c)
		var hora:=Patio.Turno.hora(op)
		vista.noite=hora>=18 or hora<6
		var neutro:bool=c.externo or not Patio.V.identificado(op.frota.carros[c.veiculo])
		carro53.pintar(self,base,t,pose.angulo,pose.distancia,op.cia.perfil,Patio.placa(op,c),neutro,vista)
		if c.has("fisico"):return
		if t!=0 and (c.fase not in ["Descarregando","Carregando"] or (c.get("agrupar",false) and not c.externo)):return
	var lista:=embarque.desenhar(op,c)
	for inst in lista:
		if inst[0] in ["moto","moto_bau","curva_moto"]:continue
		if t!=0 and inst[0] not in ["equipe","carrinho5","lift0","palete0"] and not inst[0].begins_with("volume"):continue
		if t!=0 and inst[0].begins_with("volume") and (c.mao_id<0 or inst!=lista.back()):continue
		var tex:Texture2D=atlas[inst[0]]
		var area:Rect2=inst[3] if inst[3].has_area() else Rect2(Vector2.ZERO,tex.get_size())
		draw_texture_rect_region(tex,Rect2(origem+inst[1],area.size*inst[2]),area,Color(1,1,1,inst[4]))



func patio5(locais:Array):
	for x in range(0,225,18):
		for y in range(139,220,17):
			var cor:=Color("#93a1a6").lightened(0.02*posmod(x*5+y*3,4))
			var z:=minf(222,y+17)
			draw_colored_polygon(PackedVector2Array([iso(Vector2(x,y),-12),iso(Vector2(x+18,y),-12),iso(Vector2(x+18,z),-12),iso(Vector2(x,z),-12)]),cor)
			risca(iso(Vector2(x,y),-12),iso(Vector2(x,z),-12),Color("#88989c"))
	for d in locais:
		pontos53.append([iso(Vector2(d.x,135),8),"doca",d.x])
		if not d.has("cel") and not d.ct:continue
		var largura:=9 if d.moto else 16
		var cor:=VERDE if d.estado=="Disponível" else Color("#fabc49") if d.ct else Color("#ff6964")
		for sinal in [-1,1]:
			var x:int=d.x+largura*sinal
			risca(iso(Vector2(x,143),-11),iso(Vector2(x,172 if d.moto else 212),-11),PALHA,1)
			for k in 3:risca(iso(Vector2(x,146+6*k),-10),iso(Vector2(x,149+6*k),-10),cor,2)
		var ponto:=iso(Vector2(d.x,135),8)
		draw_rect(Rect2(ponto-Vector2(13,11),Vector2(26,14)),CARVAO)
		draw_string(ThemeDB.fallback_font,ponto-Vector2(10,0),d.id,0,24,10,cor)
func interp53(rota:Array,r:float)->Vector2:
	var v:=clampf(r,0,1)*(rota.size()-1)
	var i:=floori(v)
	return Planta.centro(12,rota[i]).lerp(Planta.centro(12,rota[mini(i+1,rota.size()-1)]),v-i)

func movimento53(c):
	if not c.get("agrupar",false) and not c.has("fisico"):return
	var filial:bool=c.outra==op.unidade
	if filial and not c.transporte and not c.has("fisico"):return
	if not filial and c.transporte.get("filial",false):return
	var u=op.pat.unidades[op.unidade]
	var tr=c.transporte
	for n in c.paletes.size():
		var p=c.paletes[n]
		if c.has("fisico"):
			if p.estado not in ["Recebimento","Expedição"]:continue
			if tr and tr.palete==p.id and tr.passo==4:continue
		elif filial or p.estado in ["A bordo","Entregue","Transferido"]:continue
		var centro:=Planta.centro(12,Pal.zona(u,17 if p.estado=="Expedição" else 16))
		var a:=iso(centro) if c.has("fisico") else iso(centro+Vector2(n%2*13,0),floori(n/2.0)*3)
		if tr and p.id==tr.palete and tr.passo in [4,5,6]:continue
		pontos53.append([a-Vector2(0,7),"palete",[c.id,n]])
		draw_texture_rect(atlas["palete"+str(mini(6,p.ids.size()))],Rect2(a-Vector2(23,21),Vector2(46,34)),false)
		if p.filme:draw_rect(Rect2(a-Vector2(13,11),Vector2(26,2)),Color(1,1,1,0.6))
	if not tr:return
	var fase:int=tr.passo
	var r:=progresso_palete(c)
	var via:Array=tr.rotas[0 if fase<=1 else (1 if fase<=7 else 2)]
	var pos:=interp53(via,r if fase in [1,5,8] else (1.0 if fase in [6,7] else 0.0))
	var grupo=c.paletes.filter(func(a):return a.id==tr.palete)[0]
	var tipo:=Patio.tipo(op,c)
	var local:=Vector2(c.baia,142)
	if tr.saida:
		var ordem:int=grupo.get("vaga",c.paletes.filter(func(p):return p.estado=="A bordo").size())
		var baia:=local+Patio.V.vaga(tipo,ordem)
		if fase==5:pos=interp53(via,minf(1,r/0.65)).lerp(baia,smoothstep(0.65,1,r))
		elif fase==6:pos=baia
		elif fase==7:pos=baia.lerp(Planta.centro(12,via.back()),r)
	elif tr.get("descarga",filial):
		var baia:=local+Patio.V.vaga(tipo,grupo.vaga)
		if fase==1:pos=interp53(via,minf(1,r/0.7)).lerp(baia,smoothstep(0.7,1,r))
		elif fase in [2,3,4]:pos=baia
		elif fase==5:pos=baia.lerp(interp53(via,maxf(0,(r-0.3)/0.7)),smoothstep(0,0.3,r))
	var elev:=smoothstep(0,1,r) if fase==4 else (1.0 if fase==5 else (1-r if fase==6 else 0.0))
	var z:=0.0
	if tr.get("de","") and fase in [4,5]:
		var de=op.cia.Dep.buscar(u,tr.de)
		var f:=1.0 if fase==4 else 1-smoothstep(0,0.28,r)
		pos=pos.lerp(Planta.centro(12,de.celula),f)
		z=de.nivel*21*f
	if tr.get("para","") and fase in [5,6]:
		var para=op.cia.Dep.buscar(u,tr.para)
		var f:=1.0 if fase==6 else smoothstep(0.72,1,r)
		pos=pos.lerp(Planta.centro(12,para.celula),f)
		z=para.nivel*21*f
	var ponto:=iso(pos)
	var pe:=ponto+Vector2(16,-7)
	if fase==0:pe+=Vector2(15,-9)*(1-r)
	if fase==2:ponto+=Vector2(10,-5)*(1-r)
	if fase==3:
		var bombeo:=sin(r*TAU*2)
		pe.y+=3*bombeo
		draw_line(ponto+Vector2(7,-3),pe+Vector2(0,-12+5*bombeo),CARVAO,2)
	var emp:bool=tr.k in [3,20,21]
	draw_texture_rect(atlas["lift0" if emp else "carrinho5"],Rect2(ponto-(Vector2(27,42) if emp else Vector2(40,40)),Vector2(68,57) if emp else Vector2(80,80)),false)
	for j in u.planta.size():
		if Pal.serie(u.planta[j])==tr.serie:pontos53.append([ponto,"maquina",j])
	var quadro:=12+int(r*6)%2 if fase in [2,3,4,6] else int(r*tr.tempos[fase]*8)%6
	draw_texture_rect_region(atlas.equipe,Rect2(pe-Vector2(24,41),Vector2(48,48)),Rect2(48*quadro,48*((c.paleteiro%5)*4+int(fase==8)*2),48,48))
	pontos53.append([pe-Vector2(0,12),"pessoa",c.paleteiro])
	if fase in [4,5,6] and not (fase==4 and tr.get("de","")):
		var p=grupo
		var a:=ponto-Vector2(23,21+z+elev*(3 if tr.k in [12,19] else 10))
		draw_texture_rect(atlas["palete"+str(mini(6,p.ids.size()))],Rect2(a,Vector2(46,34)),false)

func estacao(p:Vector2):
	var metal:=Color("#396076")
	sombra(iso(p),22,7)
	for a in [-8,6]:
		caixa_iso(p+Vector2(a,-7),Vector2(2,11),0,10,metal)
	caixa_iso(p-Vector2(10,8),Vector2(20,13),10,2,Color("#e9b276"))
	caixa_iso(p+Vector2(5,-6),Vector2(4,6),12,7,metal)
	caixa_iso(p-Vector2(3,7),Vector2(3,3),12,4,metal)
	caixa_iso(p-Vector2(8,7),Vector2(12,2),15,9,CARVAO)
	caixa_iso(p-Vector2(7,5),Vector2(10,0.5),16,7,Color("#39cbb6"))
	caixa_iso(p-Vector2(7,0),Vector2(9,3),12,1,PALHA)
	draw_circle(iso(p+Vector2(5,2),13),2,PALHA)
	caixa_iso(p+Vector2(-1,7),Vector2(3,3),0,5,metal)
	caixa_iso(p+Vector2(-5,5),Vector2(10,7),5,2,Color("#38848d"))
	caixa_iso(p+Vector2(-5,11),Vector2(10,2),6,9,Color("#38848d"))

func acesso_vertical(u):
	if u.get("elevador",false):
		caixa_iso(Vector2(-13,10),Vector2(18,19),0,39,Color("#48667a"))
		for j in 2:caixa_iso(Vector2(-12+j*8,29),Vector2(8,1),1,31,Color("#93acb6"))
		draw_circle(iso(Vector2(-4,30),35),2,VERDE)
	else:
		for j in 9:caixa_iso(Vector2(-14,45-4*j),Vector2(18,4),0,3+j*3,Color("#b0c7c1"))
		draw_line(iso(Vector2(-14,48),12),iso(Vector2(-14,12),39),Color("#ffb53d"),2)

func andar_superior(u):
	var linhas:=3 if u.vista==1 and u.get("mezanino",false) else 6
	draw_rect(Rect2(-320,-210,1600,960),Color(0.025,0.09,0.16,0.52))
	caixa_iso(Planta.ORIGEM,Vector2(176,22*linhas),-9,9,Color("#6f8a94"))
	for j in linhas:
		for k in 8:
			losango(Vector2i(k,j),Vector2i.ONE,Color("#b9c7bd") if (k+j)%2 else Color("#bfcec5"),Color("#a1b5b1"))
	for k in 8:
		var p:=Vector2(7+22*k,5)
		caixa_iso(p,Vector2(22,2),0,38,Color("#d9d8be"))
		caixa_iso(p+Vector2(2,2),Vector2(18,1),13,21,Color("#43748d"))
		caixa_iso(p+Vector2(2,3),Vector2(18,1),30,3,Color("#84caca"))
		caixa_iso(p+Vector2(0,2),Vector2(22,1),4,3,Color("#259f94"))
	acesso_vertical(u)

func anexos62(u):
	var feita:=int(u.get("anexos",u.equip[8]))
	var ver:bool=u.has("ampliando") or (loja and previa62 and op.mapa.cd[op.unidade].expansao>=(feita+1)*20)
	for n in feita+int(ver):
		var b:=Planta.bloco(n)
		var o:=Planta.ORIGEM+Vector2(b)*22
		if n==feita:
			losango(b,Vector2i(2,2),Color(0.96,0.71,0.19,0.52),PALHA)
			draw_string(ThemeDB.fallback_font,iso(o+Vector2(20,22),3)-Vector2(28,0),"+20 m²",0,80,14,CARVAO)
			continue
		for x in 2:
			for y in 2:losango(b+Vector2i(x,y),Vector2i.ONE,Color("#99b5bb"),Color("#809ca5"))
		if b.y==0:
			caixa_iso(o-Vector2(0,3),Vector2(44,3),0,34,Color("#85a8ae"))
			caixa_iso(o-Vector2(0,3),Vector2(44,3),34,3,Color("#ebaf4b"))
			for i in 3:caixa_iso(o+Vector2(3+13*i,0),Vector2(10,1),15,12,Color("#98e6db"))
		if n+3>=feita:
			caixa_iso(o+Vector2(43,0),Vector2(2,44),0,4,Color("#285166"))
			for j in [0,40]:caixa_iso(o+Vector2(43,j),Vector2(2,3),4,5,PALHA)
		if n%3==2 or n==feita-1:caixa_iso(o+Vector2(0,43),Vector2(44,1),0,2,Color("#eeb849"))

func orientado(k:int,p:Vector2,r:int,previa:=false):
	ang62=r
	eixo62=p
	if k==5:estacao(p)
	elif k in [1,11]:
		# As quatro orientações compartilham níveis e estrutura. Pintar do fundo para a frente.
		var grande:=k==1
		var lado:=Vector2(20,8) if grande else Vector2(18,7)
		var alt:=52 if grande else 35
		var metal:=Color("#557d8e")
		var tabua:=Color("#f8aa47") if grande else Color("#efc082")
		var tras:=p-Vector2(lado.y,lado.x) if r%2 else p-lado
		var oposto:=p*2-tras-Vector2(2,2)
		ang62=0
		sombra(iso(p),33,8)
		for v in [tras,Vector2(oposto.x,tras.y),Vector2(tras.x,oposto.y)]:
			caixa_iso(v,Vector2(2,2),0,alt,metal)
		for z in ([2,18,34,50] if grande else [2,12,23,34]):
			caixa_iso(tras,oposto-tras+Vector2(2,2),z,2,tabua)
		caixa_iso(oposto,Vector2(2,2),0,alt,metal)
	elif k==2:
		caixa_iso(p-Vector2(21,8),Vector2(42,16),3,6,Color("#415869"))
		for n in 10:caixa_iso(p+Vector2(-20+n*4, -7),Vector2(3,14),9,1,Color("#a6baba"))
	elif k>=9:modulo(k,p)
	else:
		var d:=Vector2(Planta.MEDIDAS[k])*20
		if k in [3,6]:
			draw_texture(atlas["item"+str(k)],iso(p)-Vector2(82,112))
		else:
			caixa_iso(p-d/2,d,0,14,Color("#49788b"))
			caixa_iso(p-d/2,d,14,2,PALHA)
			caixa_iso(p+Vector2(-6,-7),Vector2(12,3),16,9,Color("#43bfac"))
	ang62=0
	if not previa and k!=2:return
	var f:=Vector2(Planta.frente(r-1 if k==2 else r))
	var altura_seta:=55 if k==1 else (39 if k==11 else 12)
	var a:=iso(p,altura_seta)
	var b:=iso(p+f*9,altura_seta)
	risca(a,b,PALHA,2)
	for v in [-1,1]:risca(b,b-(b-a).normalized().rotated(v*0.6)*5,PALHA,2)

func luzes62(superior:bool):
	var h:=fposmod(op.tempo*0.2+8,24)
	var noite:=1.0-smoothstep(5.0,7.5,h)+smoothstep(17.0,19.5,h)
	if noite<=0:return
	draw_rect(Rect2(-320,-210,1600,960),Color(0.025,0.045,0.18,0.46*noite))
	for p in [Vector2(25,15),Vector2(138,18),Vector2(82,90),Vector2(24,164),Vector2(187,155)]:
		if superior and p.y>120:continue
		var a:=iso(p)
		if p.y>120:risca(a,a-Vector2(0,56),CARVAO,4)
		for n in 6:draw_circle(a,22+n*11,Color(1,0.82,0.43,noite*0.045))
		draw_rect(Rect2(a-Vector2(11,58),Vector2(23,4)),Color(1,0.93,0.66,noite))

func administrativo62(u,id:int,ct:Dictionary,origem:Vector2)->bool:
	var pessoa=op.pat.equipe[id]
	var a:Dictionary=pessoa.get("assento62",{})
	if not a or a.unidade!=op.unidade:return false
	var pcs:Array=u.planta.filter(func(p):return p.k==5)
	if a.pc>=pcs.size():return false
	var pc=pcs[a.pc]
	if pc.get("andar",0)!=u.get("vista",0):return false
	var idade:float=op.tempo-a.ultimo
	var ocupado:=false
	for outro in op.cia.ativos:
		var c=op.cia.ofertas[outro]
		if c.get("posto",-1)==op.unidade and c.get("pc",-1)==a.pc and c.get("trabalho",0)>0 and id not in [c.get("fiscal_id",-1),c.get("financeiro_id",-1)]:ocupado=true
	var saindo:bool=ocupado or (pessoa.has("turno") and posmod(Patio.Turno.hora(op)-pessoa.turno,24)>=pessoa.jornada)
	if saindo and idade>0.8:return false
	for j in op.pat.equipe.size():
		if j!=id and op.pat.equipe[j].get("assento62",{}).get("ultimo",-1)>a.ultimo:
			var t=op.pat.equipe[j].assento62
			if t.unidade==a.unidade and t.pc==a.pc and idade>0.8:return false
	var r:int=pc.get("r",0)
	var meio:=Planta.centro(5,pc.c)
	var f:=Vector2(Planta.frente(r))
	var decorrido:float=op.tempo-a.desde
	var progresso:=smoothstep(0,0.82,decorrido)
	var sentar:=smoothstep(0.82,1.22,decorrido)
	if saindo:sentar=1-smoothstep(0.0,0.4,idade);progresso=1-smoothstep(0.4,0.8,idade)
	var pe:=iso(origem.lerp(meio+f*8,progresso))
	pontos53.append([pe-Vector2(0,14),"pessoa",id])
	var andando:=progresso<1.0
	var ativo:bool=not ct.is_empty() and ct.get("trabalho",0)>=1.22 and idade<0.05 and not saindo
	var frame:=int(op.tempo*7)%6 if andando else 0
	var dir:int=[3,0,1,2][r]
	draw_texture_rect_region(atlas.equipe,Rect2(pe-Vector2(24,41-7*sentar),Vector2(48,48-10*sentar)),Rect2(frame*48,((id%5)*4+dir)*48,48,48))
	if sentar>0.85:
		for lado in [-1,1]:
			var lat:Vector2=f.orthogonal()*lado
			var mao:=iso(meio+f*2+lat*3,14+(1.6*sin(decorrido*26*lado) if ativo else 0.0))
			risca(pe-Vector2(0,19)+lat*5,mao,Color("#294962"),4)
			draw_rect(Rect2(mao-Vector2(2,2),Vector2(4,4)),Color("#f8bd86"))
		if ativo:draw_rect(Rect2(pe-Vector2(14,40),Vector2(28*ct.trabalho/ct.duracao,3)),VERDE)
	return true

# A projeção usa o mesmo módulo de piso e o mesmo endereço que o operador.
func estrutura63(obj):
	var amarelo:=Color("#ffcf42")
	var centro:=Planta.centro(obj.k,obj.c,obj.r)
	if obj.k==22:
		losango(obj.c,Vector2i.ONE,Color(amarelo,0.12),amarelo)
		for v in obj.vagas:
			if v.palete:estrado63(v,0)
			var a:=iso(centro)+Vector2(-20,5)
			draw_rect(Rect2(a,Vector2(40,13)),CARVAO)
			draw_string(ThemeDB.fallback_font,a+Vector2(0,10),v.id,HORIZONTAL_ALIGNMENT_CENTER,40,10,amarelo if not v.reserva else VERDE)
		return
	var metal:=Color("#56616a")
	var eixo:=Vector2.DOWN if obj.r%2 else Vector2.RIGHT
	var prof:=Vector2.RIGHT if obj.r%2 else Vector2.DOWN
	for x in [-21,0,21]:
		var base:Vector2=centro+eixo*x-prof*9
		caixa_iso(base-Vector2.ONE,Vector2(2,2),0,66,metal)
		for j in 3:
			risca(iso(base,j*21+2),iso(base+prof*18,j*21+20),CARVAO,2)
			risca(iso(base,j*21+20),iso(base+prof*18,j*21+2),metal,1)
	for nivel in 3:
		var z:=nivel*21
		for lado in [-9,9]:
			var base:Vector2=centro-eixo*21+prof*lado
			caixa_iso(base,eixo*42+prof*1.5,z,2,metal.lightened(0.18))
		for v in obj.vagas:
			if v.nivel==nivel and v.palete:estrado63(v,z+2)
	for x in [-21,0,21]:
		var base:Vector2=centro+eixo*x+prof*9
		caixa_iso(base-Vector2.ONE,Vector2(2,2),0,66,metal)
		caixa_iso(base-Vector2(1.5,1.5),Vector2(3,3),0,5,amarelo)

func estrado63(v,z:int):
	var p:=Planta.centro(12,v.celula)
	for dy in [-7,0,7]:caixa_iso(p+Vector2(-8,dy-1),Vector2(16,2),z,2,Color("#ac8149"))
	caixa_iso(p-Vector2(8,8),Vector2(16,16),z+2,1,Color("#e8be78"))
	for j in mini(8,v.ids.size()):
		var a:=p-Vector2(7,7)+Vector2((j%2)*7,floori(j/2.0)%2*7)
		var h:=z+3+floori(j/4.0)*6
		caixa_iso(a,Vector2(7,7),h,6,Color("#f3d49b") if j%3 else Color("#ddb374"))
		risca(iso(a+Vector2(3,0),h+6),iso(a+Vector2(3,7),h+6),Color("#fff3cd"))
