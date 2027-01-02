extends Control
## HUD em resolução de tela, independente do zoom do galpão.
const Op = preload("res://src/empresa.gd")
const Cena = preload("res://src/cenario.gd")
const LUZ53:=Color("#fff1ac")
const AZUL := Color("#102939")
const FUNDO := Color("#0c2131")
const BORDA := Color("#466373")
const MEIO := Color("#244454")
const OURO := Color("#ffbe40")
const CLARO := Color("#fff9e8")
const NEVE := Color("#b0c9cf")
const MENTA := Color("#60e8bb")
const LOGO = preload("res://art/icone.png")
var op:Op
var mapa:Cena
var velocidade := 1
var pausado := false
var menu := ""
var botoes := {}
var sobre := ""
var zonas:Array[Rect2] = []
var normal := SystemFont.new()
var forte := SystemFont.new()
var escala := 1.0
var largura := 0.0
var altura := 0.0
var creditos:AcceptDialog

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for fonte in [normal,forte]:
		fonte.font_names = PackedStringArray(["Segoe UI","Arial"])
		fonte.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		# A resolução do texto aumenta com o tamanho da interface.
	forte.font_weight = 700
	normal.font_weight = 500
	creditos = AcceptDialog.new()
	creditos.title = "Licenças • Godot Engine"
	var conteudo := TextEdit.new()
	conteudo.custom_minimum_size = Vector2(620,370)
	conteudo.editable = false
	conteudo.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	conteudo.text = Engine.get_license_text()+"\n\n"+JSON.stringify(Engine.get_copyright_info(),"  ")+"\n\n"+JSON.stringify(Engine.get_license_info(),"  ")
	creditos.add_child(conteudo)
	add_child(creditos)

func ajustar() -> void:
	var v := get_viewport_rect().size
	escala = clampf(minf(v.x/1376.0,v.y/795.0),0.57,2.75)
	largura = round(v.x/escala)
	altura = round(v.y/escala)
	scale = Vector2.ONE*escala

func bloco(r:Rect2,c:Color,b:Color=Color.TRANSPARENT,raio:int=8) -> void:
	var caixa := StyleBoxFlat.new()
	caixa.bg_color = c
	caixa.set_corner_radius_all(mini(raio,2))
	caixa.anti_aliasing = false
	if b.a>0.0:
		caixa.set_border_width_all(1)
		caixa.border_color = b
	draw_style_box(caixa,r)

func moldura(x:float,y:float,w:float,h:float) -> void:
	var r := Rect2(x,y,w,h)
	zonas.append(r)
	bloco(Rect2(x,y+4,w,h),Color(0.02,0.08,0.13,0.42),Color.TRANSPARENT,12)
	bloco(r,FUNDO,Color("#081c2b"),12)
	bloco(r.grow(-2),AZUL,BORDA,10)
	for n in 4:draw_rect(Rect2(x+8+n*8,y+2,5,3),OURO)
	draw_rect(Rect2(x+w-18,y+2,10,3),MENTA)

func txt(t:String,x:float,y:float,pt:int=16,c:Color=CLARO,negrito:bool=true,w:float=-1,al:HorizontalAlignment=HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var fonte := forte if negrito else normal
	draw_string(fonte,Vector2(x,y).round(),t,al,w,pt,c)

func central(t:String,r:Rect2,c:Color,pt:int=16) -> void:
	txt(t,r.position.x,r.get_center().y+pt*0.34,pt,c,true,r.size.x,HORIZONTAL_ALIGNMENT_CENTER)

func risco(x:float,y:float,u:float,v:float,c:Color,w:float=2.0) -> void:
	draw_line(Vector2(x,y),Vector2(u,v),c,w,true)

func botao(chave:String,r:Rect2,t:String,ativo:bool=false,pt:int=16,travado:bool=false) -> Color:
	var c := AZUL if ativo else CLARO
	if not travado:
		botoes[chave] = r
	else:
		c = NEVE
	var tom := (Color("#ffda75") if sobre==chave else OURO) if ativo else (BORDA if sobre==chave else MEIO)
	bloco(r,tom.darkened(0.28) if travado else tom,Color.TRANSPARENT,2)
	draw_rect(Rect2(r.position+Vector2(1,r.size.y-3),Vector2(r.size.x-2,3)),Color("#081b27",0.5))
	if not travado and (ativo or sobre==chave):
		draw_rect(Rect2(r.position,Vector2(3,r.size.y-2)),LUZ53 if ativo else MENTA)
	if not t.is_empty(): central(t,r,c,pt)
	return c

func moedas(valor:int) -> String:
	var n := str(absi(valor))
	var resultado := ""
	while n.length()>3:
		resultado = "."+n.right(3)+resultado
		n = n.left(-3)
	return ("-R$ " if valor<0 else "R$ ")+n+resultado

func cabecalho() -> void:
	moldura(22,20,272,68)
	draw_texture_rect(LOGO,Rect2(35,27,54,54),false)
	txt("LOGISTICS EMPIRE",98,51,20)
	txt("BAIXADA SANTISTA",99,71,13,MENTA)
	var x := largura-573
	moldura(x,20,172,68)
	draw_circle(Vector2(x+32,55),15,Color("#b76626"))
	draw_circle(Vector2(x+32,52),15,OURO)
	draw_circle(Vector2(x+32,52),11,Color("#f4a528"))
	txt("$",x+27,58,17,AZUL)
	txt("CAIXA  ›",x+58,45,12,NEVE)
	txt(moedas(op.saldo),x+58,70,21,CLARO)
	x += 182
	moldura(x,20,369,68)
	var minutos := int(op.tempo*12)+480
	var relogio := Vector2(x+32,54)
	draw_arc(relogio,12,0,TAU,32,MENTA,2.2,true)
	risco(x+32,54,x+32,46,MENTA)
	risco(x+32,54,x+38,57,MENTA)
	txt(op.caixa.data().left(5)+(" • N" if posmod(int(minutos/60.0),24) in [19,20,21,22,23,0,1,2,3,4,5] else " • D"),x+54,45,12,NEVE)
	txt("%02d:%02d"%[int(minutos/60.0)%24,minutos%60],x+57,70,21)
	risco(x+136,34,x+136,74,BORDA,1)
	var c := botao("pausa",Rect2(x+150,34,43,40),"",pausado)
	if pausado:
		draw_colored_polygon(PackedVector2Array([Vector2(x+166,45),Vector2(x+166,63),Vector2(x+180,54)]),c)
	else:
		for k in [166,174]: draw_rect(Rect2(x+k,46,4,16),c)
	for i in 3:
		var n:int=[1,5,10][i] if op.cia.P62.ativo(op.cia) else 1<<i
		botao(str(n),Rect2(x+199+52*i,34,46,40),str(n)+"×",velocidade==n and not pausado,17)

func rodape() -> void:
	var y := altura-130
	moldura(22,y,324,108)
	if op.unidade==0:painel_doca(y)
	else:
		var u:Dictionary=op.pat.unidades[op.unidade]
		txt("ESTOQUE   /   "+op.mapa.cd[op.unidade].id,42,y+28,14,MENTA)
		txt("%d volumes"%u.volume.size(),42,y+58,20)
		txt("%d instalações   •   %s faturados"%[u.planta.size(),moedas(u.receita)],42,y+86,14,NEVE)
	controles_rodape()

func painel_doca(y:float):
	draw_circle(Vector2(44,y+24),5,MENTA if not pausado else OURO)
	txt("DOCA 01",57,y+29,14,MENTA if not pausado else OURO)
	txt("•  "+Op.CIDADES[op.rota],128,y+29,13,NEVE)
	var restante := maxi(0,ceili(op.prazo))
	txt("Prazo %d:%02d"%[int(restante/60.0),restante%60],218,y+29,14,OURO if restante>12 else Color("#ff8764"),true,109,HORIZONTAL_ALIGNMENT_RIGHT)
	txt("Saindo pela avenida" if op.frota.status=="Fechando" and op.frota.relogio>=op.frota.Manobra.PORTA else op.frota.status,41,y+63,15,CLARO,true,159)
	txt("Carga %d / %d"%[op.frota.carga.size(),op.frota.capacidade()],200,y+63,15,CLARO,true,126,HORIZONTAL_ALIGNMENT_RIGHT)
	bloco(Rect2(41,y+78,286,11),FUNDO,BORDA,4)
	if op.frota.carga.size()>0:
		bloco(Rect2(42,y+79,284.0*op.frota.carga.size()/op.frota.capacidade(),9),MENTA,Color.TRANSPARENT,3)

func controles_rodape():
	var y:=altura-86
	var x := largura-470
	moldura(x,y,245,64)
	botao("-",Rect2(x+10,y+11,42,42),"−",false,25)
	botao("centro",Rect2(x+58,y+11,77,42),"%d%%"%roundi(mapa.zoom*100))
	botao("+",Rect2(x+141,y+11,42,42),"+",false,24)
	botao("ajuda",Rect2(x+190,y+11,44,42),"?",menu=="ajuda",20)
	x += 255
	moldura(x,y,193,64)
	botao("gestao",Rect2(x+10,y+10,173,44),"",true)
	for i in 3:
		risco(x+27,y+24+8*i,x+47,y+24+8*i,AZUL,2.5)
		draw_circle(Vector2(x+32+9*(i%2),y+24+8*i),3,AZUL)
	txt("Gestão",x+60,y+39,20,AZUL)
	bloco(Rect2(x+146,y+19,26,26),Color("#e69c28"),Color.TRANSPARENT,4)
	txt("G",x+153,y+38,15,AZUL)
	if menu in ["gestao","ajuda"] and (pausado or op.tempo<op.aviso_ate):
		var t := "PAUSADO" if pausado else op.ultimo_resultado
		var w := maxf(138,forte.get_string_size(t,0,-1,16).x+40)
		moldura(round((largura-w)/2),altura-75,w,45)
		central(t,Rect2(round((largura-w)/2),altura-75,w,45),OURO)

func gaveta() -> void:
	var x := largura-419
	var y := altura-611
	moldura(x,y,397,511)
	txt("Gestão do terminal" if menu=="gestao" else "Como jogar",x+22,y+42,23)
	botao("fechar",Rect2(x+344,y+15,34,34),"×",false,20)
	risco(x+21,y+63,x+376,y+63,BORDA,1)
	if menu=="gestao":
		txt("DESTINO DO PRÓXIMO LOTE",x+22,y+92,13,MENTA)
		for i in 2:
			var a := x+22+i*181
			botao("rota"+str(i),Rect2(a,y+107,172,38),Op.CIDADES[i],op.proxima==i)
			var base:int = op.pat.VALOR[op.pat.contrato]+i*12
			txt("R$ %d por volume"%base,a+3,y+169,15)
			txt("Meta de %d s"%int(Op.PRAZO[i]),a+3,y+190,14,NEVE,false)
		txt("A rota muda quando o veículo volta à doca.",x+22,y+221,14,NEVE,false)
		risco(x+21,y+238,x+376,y+238,BORDA,1)
		txt("RITMO DA OPERAÇÃO",x+22,y+264,13,MENTA)
		txt("Reforço de equipe",x+22,y+298,17)
		txt("+25%  •  R$ 2 por segundo",x+22,y+318,14,NEVE,false)
		botao("reforco",Rect2(x+257,y+282,118,38),"Desligar" if op.turbo else "Ativar",op.turbo,15,op.saldo<1)
		txt("Motor industrial",x+22,y+353,17)
		txt("+25% permanente",x+22,y+373,14,NEVE,false)
		botao("motor",Rect2(x+257,y+337,118,38),"Instalado" if op.investimento else "R$ 850",false,15,op.investimento or op.saldo<850)
		risco(x+21,y+397,x+376,y+397,BORDA,1)
		txt("A2  •  NÍVEL %d"%(op.nivel+1),x+22,y+425,13,OURO)
		var status:String = "Aguardando área livre" if op.fase==4 and op.na_base>0 else Op.FASES[op.fase]
		txt(status,x+151,y+425,15,CLARO,true,224,HORIZONTAL_ALIGNMENT_RIGHT)
		txt("Esteiras    %02d caixas      •      Base    %02d caixas"%[op.linha.size(),op.na_base],x+22,y+457,15,NEVE)
		txt("%d viagens     /     %d caixas carregadas"%[op.lotes,op.despachadas],x+22,y+483,15)
	else:
		txt("Use G para administrar o terminal",x+22,y+98,17,OURO)
		txt("M abre o mapa. L abre a loja da unidade.",x+22,y+126,16,CLARO,false)
		txt("F5 salva e F9 recupera o último save manual.",x+22,y+148,16,CLARO,false)
		var itens := [["Roda do mouse","Zoom no cursor"],["Arrastar ou WASD","Mover a câmera"],["Home ou 100%","Centralizar"],["Espaço","Pausar ou retomar"],["1  /  2  /  4","Velocidade"],["Tab / Shift + Tab","Trocar unidade"],["F11","Tela cheia"],["Esc","Fechar painel"]]
		for i in itens.size():
			txt(itens[i][0],x+22,y+190+i*32,15,MENTA)
			txt(itens[i][1],x+177,y+190+i*32,15,CLARO,false)
		txt("Salvamento automático   •   v0.6.2",x+22,y+476,14,NEVE)
		botao("licenca",Rect2(x+267,y+451,107,38),"Licenças",false,14)

func _draw() -> void:
	botoes.clear()
	zonas.clear()
	cabecalho()
	if menu!="Loja":rodape()
	if menu in ["gestao","ajuda"]: gaveta()

func detectar(p:Vector2) -> String:
	var ponto := p/escala
	for chave in botoes:
		if botoes[chave].has_point(ponto):
			return chave
	for zona in zonas:
		if zona.has_point(ponto): return "painel"
	return ""

func acao(chave:String) -> void:
	match chave:
		"pausa": pausado = not pausado
		"1","2","4","5","10":
			velocidade = int(chave)
			pausado = false
		"-","+": mapa.ampliar(1.25 if chave=="+" else 0.8,mapa.tamanho/2)
		"centro": mapa.reiniciar_camera()
		"ajuda","gestao": menu = chave if menu!=chave else ""
		"fechar": menu = ""
		"reforco": op.turbo = not op.turbo and op.saldo>0
		"motor": op.melhorar()
		"rota0","rota1": op.proxima = int(chave.right(1))
		"licenca": creditos.popup_centered()
	queue_redraw()


