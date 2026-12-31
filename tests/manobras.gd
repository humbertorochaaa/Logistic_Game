extends SceneTree
## Captura de demonstração com o relógio da simulação a 30 quadros por segundo.
const Jogo=preload("res://src/jogo.gd")

func _initialize():
	demonstrar.call_deferred()

func demonstrar():
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1536,864)
	var j:=Jogo.new()
	root.add_child(j)
	j.set_process(false)
	j.salvar_ao_sair=false
	j.restaurar(Jogo.Op.new())
	j.redimensionar()
	print("Área gravada ",root.size," / ",j.mapa.tamanho)
	var e:=j.op
	for estado in ["Fechando","Estacionando de volta"]:
		for t in 12000:
			if e.frota.status==estado:break
			e.passo()
		assert(e.frota.status==estado)
		for frame in (185 if estado=="Fechando" else 205):
			for passo in 2:e.passo()
			j.mapa.ajustar()
			j.mapa.queue_redraw()
			j.hud.queue_redraw()
			await quadro()
	print("Manobras OK")
	quit()

func quadro():
	if DisplayServer.get_name()=="headless":
		await process_frame
		await process_frame
	else:await RenderingServer.frame_post_draw
