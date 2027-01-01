extends SceneTree
const Jogo=preload("res://src/jogo.gd")
func _initialize():
	seguir.call_deferred()
func clicar(j,p:Vector2):
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=p
	e.pressed=true
	j._input(e)
	e.pressed=false
	j._input(e)

func botao(j,key:String):
	var h=j.hud
	assert(h.botoes.has(key))
	var pos:Vector2=h.botoes[key].get_center()*h.escala
	assert(h.detectar(pos)==key)
	clicar(j,pos)

func tecla(j,code):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	j._input(e)

func atualizar(j):
	j.mapa.queue_redraw()
	j.hud.queue_redraw()
	await process_frame
	await process_frame
	var h=j.hud
	for chave in h.botoes:
		var pos=h.botoes[chave].get_center()*h.escala
		if h.detectar(pos)!=chave or not Rect2(Vector2.ZERO,root.size).has_point(pos):
			printerr("Botão fora da área ou encoberto ",h.menu," ",chave," • ",h.detectar(pos)," ",pos," / ",root.size)
			quit(1)
			return
func seguir():
	var j=Jogo.new()
	root.add_child(j)
	j.salvar_ao_sair=false
	j.set_process(false)
	j.cadastro()
	var h=j.hud
	await atualizar(j)
	botao(j,"fundar")
	await atualizar(j)
	botao(j,"catalogo")
	await atualizar(j)
	botao(j,"comprar4")
	await atualizar(j)
	botao(j,"loja")
	await atualizar(j)
	botao(j,"peca11")
	await atualizar(j)
	var m=j.mapa
	var pos=m.position+m.iso(Vector2(62,18))*m.scale
	clicar(j,pos)
	assert(j.op.pat.unidades[0].planta.size()==1)
	for k in [10,16,17,0,9,5,7]:assert(j.op.instalar(0,k))
	tecla(j,KEY_G)
	await atualizar(j)
	botao(j,"sec3")
	await atualizar(j)
	botao(j,"admitir4_0")
	botao(j,"admitir4_4")
	botao(j,"admitir4_8")
	botao(j,"sec4")
	await atualizar(j)
	botao(j,"avista1")
	tecla(j,KEY_C)
	await atualizar(j)
	botao(j,"ver_CT-00011")
	await atualizar(j)
	botao(j,"aceitar4")
	assert(j.op.cia.ativos.size()==1)
	for etapa in ["Documentação","Aguardando saída","Conciliação"]:
		for t in 16000:
			if j.op.cia.atual(j.op).get("fase")==etapa:break
			j.op.passo()
		assert(j.op.cia.atual(j.op).get("fase")==etapa and j.op.cia.xp==0)
		await atualizar(j)
		if etapa!="Conciliação":botao(j,"agir")
	for t in 132:j.op.passo()
	assert(j.op.cia.xp>0)
	tecla(j,KEY_C)
	await atualizar(j)
	botao(j,"recusar4")
	for n in 29000:j.op.passo()
	await atualizar(j)
	for dim in [Vector2i(960,540),Vector2i(1366,768),Vector2i(2560,1440)]:
		root.size=dim
		await atualizar(j)
		for k in h.SECOES.size():
			h.acao("sec"+str(k))
			await atualizar(j)
			if h.menu=="Contratos":
				for n in h.FILTROS.size():
					botao(j,"filtro"+str(n))
					await atualizar(j)
			if h.menu=="Loja":
				for px in [18,172]:
					for py in [18,128]:
						var ponto=m.position+m.iso(Vector2(px,py))*m.scale
						assert(h.detectar(ponto)=="" and Rect2(Vector2.ZERO,Vector2(dim)).has_point(ponto))
		print("Interface ",dim," • 13 seções")
	print("Interface 04 | falhas 0")
	quit()

