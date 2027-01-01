extends "res://tests/interface4.gd"
func seguir():
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1536,864)
	var j=Jogo.new()
	root.add_child(j)
	j.set_process(false)
	j.salvar_ao_sair=false
	j.cadastro()
	var h=j.hud
	h.acao("capital3")
	h.acao("fundar")
	h.acao("catalogo")
	h.acao("im4_0")
	h.acao("comprar4")
	j.op.cia.tutorial=false
	h.acao("vermapa")
	await atualizar(j)
	assert(j.op.mapa.geo.info and h.botoes.has("camada61"))
	for item in [["regional60","relevo"],["camada61","zee"],["camada61","unidades"],["camada61","serra"],["recentrar","cidade"],["rua61","busca"],["balsa61","balsas"]]:
		h.acao(item[0])
		if item[1]=="busca":
			for ch in "ana costa":
				var ev=InputEventKey.new()
				ev.unicode=ch.unicode_at(0)
				h.atlas.tecla61(ev,h)
			assert(h.atlas.achados)
		if item[1]=="serra":
			h.magn=0.38
			h.pan=-(j.op.mapa.xy(-46.46,-23.84)+Vector2(65,185))*minf(h.atlas.size.x/12140.0,h.atlas.size.y/5370.0)*h.magn
		await atualizar(j)
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://build/"+item[1]+".png")==OK)
		print("Atlas • ",item[1])
	print("Atlas gráfico | falhas 0")
	quit()
