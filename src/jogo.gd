extends Node2D
const Op = preload("res://src/empresa.gd")
const Mapa = preload("res://src/cenario.gd")
const HUD = preload("res://src/diretoria.gd")
var entrada:="Nova"
var partida_inicial:Op
var op := Op.new()
var mapa := Mapa.new()
var hud := HUD.new()
var saldo_tempo := 0.0
var arrastando := false
var teste := false
const Save = preload("res://src/partida.gd")
var arquivo_auto:=0.0
var salvar_ao_sair:=false
var acelerar:=0

func restaurar(novo:Op):
	if not novo:
		op.avisar("Nenhuma partida disponível")
		return
	op=novo
	mapa.visible=true
	mapa.op=op
	hud.op=op
	hud.menu=""
	hud.pausado=false
	hud.zerar()
	hud.sincronizar()
	mapa.reiniciar_camera()
	acelerar=0
	arquivo_auto=op.tempo
	saldo_tempo=0
	mapa.fracao=0.0
	mapa.queue_redraw()

func automatico()->String:
	return Save.AUTO if op.cia.perfil.is_empty() else Save.AUTO5

func cadastro():
	restaurar(Op.new())
	op.cia.cfg.capital=[10500,13500,16000,18500]
	mapa.visible=false
	hud.menu="Fundação"
	hud.copia=Save.disponivel(Save.MANUAL5)
	hud.existe_auto=salvar_ao_sair and Save.disponivel(Save.AUTO5)
	hud.mensagem4=""
	hud.queue_redraw()

func comando(c:String):
	match c:
		"salvar": op.avisar("Partida salva" if Save.gravar(op,Save.MANUAL if op.cia.perfil.is_empty() else Save.MANUAL5) else "Falha ao salvar")
		"carregar": restaurar(Save.carregar(Save.MANUAL if op.cia.perfil.is_empty() else Save.MANUAL5))
		"nova4":cadastro()
		"inicio":
			if hud.menu!="Fundação" and salvar_ao_sair and not Save.gravar(op,automatico()):
				op.avisar("Não foi possível salvar. Partida mantida aberta.")
				return
			get_tree().change_scene_to_file("res://inicio.tscn")
		"manual4":
			var manual=Save.carregar(Save.MANUAL5)
			if manual and not manual.cia.perfil.is_empty():restaurar(manual)
			else:hud.mensagem4="Não foi possível ler o arquivo manual."
		"fundada":
			mapa.visible=true
			if salvar_ao_sair and not Save.gravar(op,Save.AUTO5):op.avisar("Falha ao salvar a nova carreira")
		"nova":
			restaurar(Op.new())
			Save.gravar(op,automatico())
		"acelerar":
			acelerar=op.caixa.fechados.size()+1 if acelerar==0 else 0
			hud.pausado=false
		"focar":
			op.visitar(0)
			mapa.zoom=2.7
			mapa.foco=Vector2(256,333)
			mapa.ajustar()
			hud.menu=""
	hud.rapido=acelerar>0

func _notification(what:int):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and salvar_ao_sair and hud.menu!="Fundação":Save.gravar(op,automatico())

func _ready() -> void:
	get_window().min_size = Vector2i(960,540)
	teste="--verificar" in OS.get_cmdline_user_args()
	salvar_ao_sair=not teste and DisplayServer.get_name()!="headless"
	if partida_inicial!=null:
		op=partida_inicial
		partida_inicial=null
		arquivo_auto=op.tempo
	get_window().title="Logistics Empire  •  "+("Turno clássico" if entrada=="Classico" else "Carreira")+"  "+str(ProjectSettings.get_setting("application/config/version"))
	hud.acao_sistema.connect(comando)
	mapa.op = op
	add_child(mapa)
	hud.op = op
	hud.mapa = mapa
	var camada := CanvasLayer.new()
	add_child(camada)
	camada.add_child(hud)
	if not teste:
		if entrada=="Nova":cadastro()
		elif not op.cia.perfil.is_empty() and op.unidade<0:hud.menu="Mapa"
	get_viewport().size_changed.connect(redimensionar)
	redimensionar()
	if "--verificar" in OS.get_cmdline_user_args():
		teste = true
		get_window().mode = Window.MODE_WINDOWED
		get_window().size = Vector2i(1536,864)
		verificar()

func redimensionar() -> void:
	mapa.ajustar()
	hud.ajustar()
	hud.sincronizar()
	hud.queue_redraw()

func _process(delta:float) -> void:
	if teste or hud.menu=="Fundação": return
	if hud.pausado and hud.carreira():hud.queue_redraw()
	if not hud.pausado:
		var carreira:bool=op.cia.P62.ativo(op.cia)
		var razao:float=op.cia.P62.ritmo(op.cia,hud.velocidade) if carreira else float(hud.velocidade)
		saldo_tempo += minf(delta,0.25)*(120 if acelerar>0 else razao)
		while saldo_tempo>=Op.PASSO:
			op.passo()
			saldo_tempo -= Op.PASSO
			if acelerar>0 and op.caixa.fechados.size()>=acelerar:
				acelerar=0
				saldo_tempo=0
				hud.rapido=false
				hud.menu="Fechamento"
				hud.pausado=true
		mapa.fracao=saldo_tempo if carreira else 0.0
		if salvar_ao_sair and op.tempo-arquivo_auto>=(250 if acelerar>0 else 25):
			arquivo_auto=op.tempo
			if not Save.gravar(op,automatico()):op.avisar("Não foi possível salvar")
		mapa.queue_redraw()
		hud.queue_redraw()
	if mapa.loja!=(hud.menu=="Loja"):hud.sincronizar()
	if mapa.loja:mapa.apontar(get_viewport().get_mouse_position())
	mapa.ajustar()
	var direcao := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A): direcao.x += 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D): direcao.x -= 1
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W): direcao.y += 1
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S): direcao.y -= 1
	if direcao!=Vector2.ZERO:
		mapa.arrastar(direcao.normalized()*delta*540*hud.escala)

func _input(e: InputEvent) -> void:
	if hud.seletor_png.visible or hud.consulta52.visible or hud.creditos.visible:return
	if hud.menu=="Loja" and e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_Q,KEY_E,KEY_R]:
		mapa.girar(-1 if e.keycode==KEY_Q else 1)
		hud.queue_redraw()
		return
	if hud.menu=="Mapa" and hud.atlas.busca and e is InputEventKey and e.pressed:
		hud.atlas.tecla61(e,hud)
		return
	if hud.menu=="Fundação" and e is InputEventKey and e.pressed:
		if e.keycode==KEY_ESCAPE and hud.campo<0:
			comando("inicio")
			return
		if e.keycode==KEY_F9:hud.acao("manual4")
		elif e.keycode==KEY_F11:get_window().mode=Window.MODE_MAXIMIZED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		else:hud.escrever(e)
		return
	if e is InputEventMouseMotion:
		if hud.menu=="Mapa":hud.atlas.queue_redraw()
		if arrastando and hud.menu=="Mapa":
			if hud.local52>=0:hud.inicio52=-1
			if hud.seguir:
				hud.pan=hud.atlas.centro-hud.atlas.size/2-Vector2(65,185)*hud.atlas.fator
				hud.seguir=false
			hud.pan+=e.relative/hud.escala
			hud.queue_redraw()
		elif arrastando:
			mapa.arrastar(e.relative)
		var alvo := hud.detectar(e.position)
		if alvo!=hud.sobre:
			hud.sobre = alvo
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if alvo!="" and alvo!="painel" else Input.CURSOR_ARROW)
			hud.queue_redraw()
	if e is InputEventMouseButton:
		if e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_MIDDLE,MOUSE_BUTTON_RIGHT]:
			arrastando = false
			if e.pressed:
				var alvo := hud.detectar(e.position)
				if alvo=="" and hud.menu=="Loja" and e.button_index==MOUSE_BUTTON_LEFT:
					mapa.clique_piso(e.position)
					hud.queue_redraw()
				elif alvo=="" and hud.menu=="" and e.button_index==MOUSE_BUTTON_LEFT and op.cia.perfil and hud.inspecionar53(e.position):return
				elif alvo in ["","mapa_drag"] and hud.menu!="Fundação":
					arrastando = true
				elif e.button_index==MOUSE_BUTTON_LEFT:
					hud.acao(alvo)
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			if hud.menu=="Mapa":hud.acao("mapamais" if e.button_index==MOUSE_BUTTON_WHEEL_UP else "mapamenos")
			elif hud.menu in ["","Loja"]:mapa.ampliar(1.25 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 0.8,e.position)
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE: hud.acao("pausa")
			KEY_1,KEY_KP_1: hud.acao("1")
			KEY_2,KEY_KP_2: hud.acao("5" if op.cia.P62.ativo(op.cia) else "2")
			KEY_4,KEY_KP_4: hud.acao("10" if op.cia.P62.ativo(op.cia) else "4")
			KEY_5,KEY_KP_5:
				if op.cia.P62.ativo(op.cia):hud.acao("5")
			KEY_0,KEY_KP_0:
				if op.cia.P62.ativo(op.cia):hud.acao("10")
			KEY_C:
				if hud.carreira():hud.acao("sec5")
			KEY_G: hud.acao("gestao")
			KEY_M: hud.acao("vermapa")
			KEY_L: hud.acao("loja")
			KEY_TAB:
				if hud.menu in ["","Loja"]:hud.acao("filial-" if e.shift_pressed else "filial+")
			KEY_F6: hud.acao("adiantar62")
			KEY_F5: comando("salvar")
			KEY_F9: comando("carregar")
			KEY_F1: hud.acao("ajuda")
			KEY_HOME: hud.acao("centro")
			KEY_EQUAL,KEY_PLUS,KEY_KP_ADD: hud.acao("+")
			KEY_MINUS,KEY_KP_SUBTRACT: hud.acao("-")
			KEY_ESCAPE:
				if hud.menu=="Loja" and (mapa.escolha>=0 or op.cia.substituindo>=0):hud.acao("cancelaritem")
				elif hud.menu!="": hud.acao("fechar")
				elif get_window().mode==Window.MODE_FULLSCREEN: get_window().mode = Window.MODE_MAXIMIZED
			KEY_F11: get_window().mode = Window.MODE_MAXIMIZED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN

# O modo de inspeção é acionado exclusivamente pela linha de comando.
func verificar() -> void:
	if op.mapa.geo.info:
		var atlas61=op.mapa.geo
		if not atlas61.buscar("Ana Costa") or not atlas61.rota(op.mapa.cd[9].no,op.mapa.cd[10].no,"balsa"):
			get_tree().quit(1)
			return
		print("Atlas offline OK")
	var pasta := OS.get_executable_path().get_base_dir() if not OS.has_feature("editor") else ProjectSettings.globalize_path("res://build/0.6.2")
	await get_tree().process_frame
	for cena in ["Terminal","Detalhes","Gestao","Mapa","Retorno","Mensal","Curva","Avenida","Vazia","Loja","Filial","Nautica","Centro","Fundacao","Rede","Primeiro","Equipar","Contratos","Carga","Percurso","Resultado","Progressao"]:
		match cena:
			"Terminal":
				op.proxima=1
				for i in 1260: op.passo()
			"Detalhes":
				for i in 875: op.passo()
				comando("focar")
			"Gestao":
				for i in 300: op.passo()
				mapa.reiniciar_camera()
				hud.acao("gestao")
			"Mapa":
				hud.menu="Mapa"
				for i in 7905: op.passo()
			"Retorno":
				hud.menu="Viagens"
				for i in 4800: op.passo()
			"Mensal":
				hud.menu="Fechamento"
				for i in 7500: op.passo()
			"Curva":
				hud.menu=""
				mapa.reiniciar_camera()
				for n in 26000:
					op.passo()
					if op.frota.status=="Fechando" and op.frota.relogio>=2.89:break
			"Avenida":
				for n in 68:op.passo()
			"Vazia":
				hud.im=1
				hud.acao("alugar")
			"Loja":
				hud.acao("loja")
				for compra in [[1,2,0],[1,4,0],[2,4,3],[4,0,1],[3,3,2],[0,2,5],[6,7,4]]:
					op.instalar(1,compra[0],Vector2i(compra[1],compra[2]))
				op.transferir(1)
				for n in 1000:op.passo()
				hud.acao("produto5")
				mapa.cursor=Vector2i(6,2)
			"Filial":
				hud.acao("fechar")
			"Nautica":
				hud.im=3
				hud.acao("alugar")
			"Centro":
				op.caixa.movimentar("Capital de teste",250000)
				op.saldo=op.caixa.saldo
				hud.im=2
				hud.acao("comprar")
			"Fundacao":cadastro()
			"Rede":hud.acao("fundar")
			"Primeiro":hud.acao("catalogo");hud.acao("im4_14");hud.acao("alugar4")
			"Equipar":
				hud.acao("loja")
				for a in [[0,3,5],[22,0,0],[12,6,2],[16,1,2],[17,5,3]]:op.instalar(14,a[0],Vector2i(a[1],a[2]))
			"Contratos":
				hud.acao("sec3")
				hud.acao("admitir4_0")
				hud.acao("sec5")
				hud.alvo4=op.cia.ofertas.values().filter(func(v):return v.modo==1 and v.nivel==1)[0].id
			"Carga":hud.acao("aceitar4")
			"Percurso":
				for j in 26000:
					op.passo()
					if not op.cia.ativos:break
					var c=op.cia.ofertas[op.cia.ativos[0]]
					if c.fase=="Documentação":hud.acao("agir")
					if c.fase=="Retirada em trânsito":break
				hud.acao("vermapa")
			"Resultado":
				for j in 44000:
					op.passo()
					if not op.cia.ativos:break
				hud.acao("sec5")
				hud.acao("filtro2")
			"Progressao":hud.acao("sec7")
		mapa.ajustar()
		mapa.queue_redraw()
		hud.queue_redraw()
		if DisplayServer.get_name()=="headless":
			await get_tree().process_frame
			await get_tree().process_frame
			print("CENA ",cena," • ",hud.botoes.size()," ações • ",op.cia.xp," XP")
			continue
		await RenderingServer.frame_post_draw
		var imagem := get_viewport().get_texture().get_image()
		var erro := imagem.save_png(pasta.path_join(cena+".png"))
		print("CAPTURA ",cena," ",imagem.get_size()," resultado=",erro," despachadas=",op.despachadas," lotes=",op.lotes)
		if erro!=OK:
			get_tree().quit(1)
			return
	get_tree().quit(0 if op.cia.concluidos>0 else 1)


