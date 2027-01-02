extends Control
## O menu é uma cena autônoma. Só uma escolha explícita instancia Terminal.
const FUNDO=preload("res://art/porto.png")
const BARCO=preload("res://art/rebocador.png")
const ICONE=preload("res://art/icone.png")
const TINTA=Color("#0c2233")
const PAINEL=Color("#102c3d")
const OURO=Color("#ffbd45")
const MENTA=Color("#62e3bf")
const TEXTO=Color("#fff8e6")
const GELO=Color("#b9d4dc")
const SAVE=preload("res://src/partida.gd")
var versao:String=ProjectSettings.get_setting("application/config/version","")
var cartao=Control.new()
var botoes:={}
var aviso:Label
var mudando:=false
var extra:=false
var tempo:=0.0

func _ready():
	get_window().min_size=Vector2i(960,540)
	get_window().title="Logistics Empire  •  Carreira "+versao+"  |  Baixada Santista"
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(cartao)
	cartao.name="Menu"
	cartao.size=Vector2(526,612)
	cartao.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var fundo=Panel.new()
	fundo.size=cartao.size
	fundo.add_theme_stylebox_override("panel",estilo(PAINEL,16,Color("#416277")))
	cartao.add_child(fundo)
	var icone=TextureRect.new()
	icone.texture=ICONE
	icone.position=Vector2(35,36)
	icone.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	cartao.add_child(icone)
	legenda("LOGISTICS EMPIRE",111,35,401,47,34,TEXTO)
	legenda("BAIXADA SANTISTA  /  9 MUNICÍPIOS",113,80,374,27,17,MENTA)
	var tag=legenda("CARREIRA "+versao,38,137,201,38,19,TINTA)
	tag.name="Versao"
	tag.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_stylebox_override("normal",estilo(OURO,6))
	legenda("TESTE 5",258,137,207,38,17,MENTA)
	legenda("Seu primeiro contrato",38,197,455,44,27,TEXTO)
	legenda("Comece com “Só armazenagem”. O cliente entrega e retira a carga. Use F1 para ver o tutorial.",38,247,461,57,17,GELO)
	botao("Nova","Nova carreira",322,450,38,true)
	botao("Continuar","Continuar carreira",385,450,38,false,not existe(SAVE.AUTO5))
	botao("Manual","Carregar manual   F9",448,245,38,false,not existe(SAVE.MANUAL5))
	botao("Outros","Outros modos",448,194,294)
	botao("Classico","Turno clássico",509,200,38)
	botao("Piloto","Prévia da HUD   F2",509,238,250)
	botoes.Piloto.hide()
	botoes.Classico.hide()
	aviso=legenda("",38,506,450,79,15,GELO)
	informar()
	ajustar()
	resized.connect(ajustar)
	print("INÍCIO | CARREIRA ",versao," | Aguardando escolha | ",scene_file_path)
	if "--verificar" in OS.get_cmdline_user_args():
		await get_tree().process_frame
		await get_tree().process_frame
		if not botoes.Nova.visible or botoes.Classico.visible or not cartao.get_node("Versao").visible:
			get_tree().quit(1)
			return
		abrir("Ensaio")

func existe(arquivo:String)->bool:
	return SAVE.disponivel(arquivo)

func informar():
	if existe(SAVE.AUTO5):
		aviso.text="Continuar abre o último salvamento automático."
	else:
		aviso.text="Comece com seu capital inicial e sem galpão, frota ou funcionários."

func ajustar():
	var k:=minf(size.x/1170.0,size.y/705.0)
	cartao.scale=Vector2.ONE*k
	cartao.position=Vector2(minf(size.x*0.085,155*k),(size.y-cartao.size.y*k)*0.5).round()
	queue_redraw()

func estilo(c:Color,raio:int,borda:=Color.TRANSPARENT)->StyleBoxFlat:
	var estilo4=StyleBoxFlat.new()
	estilo4.bg_color=c
	estilo4.set_corner_radius_all(mini(2,raio))
	if borda.a>0:
		estilo4.border_color=borda
		estilo4.set_border_width_all(2)
	return estilo4

func legenda(t:String,x:int,y:int,l:int,h:int,tam:int,c:Color)->Label:
	var a=Label.new()
	a.text=t
	a.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	a.position=Vector2(x,y)
	a.size=Vector2(l,h)
	a.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	a.add_theme_color_override("font_color",c)
	a.add_theme_font_size_override("font_size",tam)
	if tam>=19:
		var f=FontVariation.new()
		f.base_font=ThemeDB.fallback_font
		f.variation_embolden=0.6
		a.add_theme_font_override("font",f)
	cartao.add_child(a)
	return a

func botao(chave:String,t:String,y:int,l:int,x:int,principal:=false,travar:=false):
	var b=Button.new()
	b.name=chave
	b.text=t
	b.position=Vector2(x,y)
	b.size=Vector2(l,53)
	b.disabled=travar
	b.mouse_default_cursor_shape=CURSOR_POINTING_HAND if not travar else CURSOR_ARROW
	b.add_theme_font_size_override("font_size",20 if principal else 17)
	for k in ["normal","hover","pressed","disabled"]:
		var tom:=OURO if principal else Color("#23485e")
		if k=="hover":tom=tom.lightened(0.14)
		if k=="pressed":tom=tom.darkened(0.15)
		if k=="disabled":tom=Color("#183548")
		b.add_theme_stylebox_override(k,estilo(tom,8))
	for k in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(k,TINTA if principal else TEXTO)
	b.add_theme_color_override("font_disabled_color",Color("#7a99a7"))
	b.add_theme_stylebox_override("focus",estilo(Color.TRANSPARENT,8,MENTA))
	b.pressed.connect(abrir.bind(chave))
	cartao.add_child(b)
	botoes[chave]=b

func _process(dt):
	tempo+=dt
	queue_redraw()

func _draw():
	var k:=maxf(size.x/1600.0,size.y/960.0)
	var canto:=(size-Vector2(1600,960)*k)*0.5
	draw_texture_rect(FUNDO,Rect2(canto,Vector2(1600,960)*k),false)
	var p:=Vector2(980+sin(tempo*0.13)*92,138+sin(tempo*1.5)*2)
	draw_texture_rect(BARCO,Rect2((canto+p*k).round(),Vector2(124,84)*k),false)
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.015,0.065,0.12,0.23))

func _unhandled_key_input(e:InputEvent):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F2:abrir("Piloto");return
		if e.keycode==KEY_F9 and not botoes.Manual.disabled:abrir("Manual")
		if e.keycode==KEY_F11:get_window().mode=Window.MODE_MAXIMIZED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		if e.keycode==KEY_ESCAPE and extra:abrir("Outros")

func abrir(acao:String):
	if mudando:return
	if acao=="Piloto":
		get_tree().change_scene_to_file("res://prototipo/Patio.tscn")
		return
	if acao=="Outros":
		extra=not extra
		botoes.Outros.text="Voltar" if extra else "Outros modos"
		botoes.Classico.visible=extra
		botoes.Piloto.visible=extra
		aviso.visible=not extra
		informar()
		return
	if acao=="Classico" and not extra:return
	var salvo=null
	if acao in ["Continuar","Manual","Classico"]:
		var caminho:String={"Continuar":SAVE.AUTO5,"Manual":SAVE.MANUAL5,"Classico":SAVE.AUTO}[acao]
		if existe(caminho):salvo=SAVE.carregar(caminho)
		if (salvo==null and (acao!="Classico" or existe(caminho))) or (salvo!=null and (salvo.cia.perfil.is_empty()!=(acao=="Classico"))):
			aviso.show()
			botoes.Classico.hide()
			aviso.text="Não foi possível abrir este salvamento. O arquivo foi preservado."
			return
	mudando=true
	var jogo=load("res://galpao.tscn").instantiate()
	jogo.entrada=acao
	jogo.partida_inicial=salvo
	if get_tree().change_scene_to_node(jogo)!=OK:
		jogo.queue_free()
		mudando=false
		aviso.show()
		aviso.text="Falha ao abrir o jogo. Volte ao menu e tente de novo."

