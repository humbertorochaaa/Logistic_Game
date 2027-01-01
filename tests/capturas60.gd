extends "res://tests/interface4.gd"
func foto(j,nome):
	j.mapa.ajustar()
	await atualizar(j)
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://build/previas60/"+nome+".png")==OK)
	print("CAPTURA ",nome)

func seguir():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/previas60"))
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
	var e=j.op
	var s=e.cia
	s.tutorial=false
	for item in [[0,3,5],[11,0,0],[10,0,1],[16,1,2],[17,3,4],[6,7,3]]:
		assert(e.instalar(0,item[0],Vector2i(item[1],item[2])))
	for k in [0,4,8,13]:s.contratar(e,0,k)
	s.comprar_veiculo(e,0,3)
	h.acao("painel60")
	await atualizar(j)
	botao(j,"obra60_1")
	for n in 8450:e.passo()
	h.acao("piso60")
	for item in [[5,2,1],[5,4,1],[7,6,1],[13,1,1],[4,5,3],[13,7,1],[13,7,2]]:
		assert(e.instalar(0,item[0],Vector2i(item[1],item[2])))
	var c=s.ofertas["CT-00011"]
	c.q=4
	assert(s.Ordem.aceitar(s,e,c.id))
	var fotos:={}
	for n in 20000:
		if c.estado!="Ativo":break
		e.passo()
		if c.fase=="Documentação" and c.get("trabalho",0)>2 and not fotos.has("escritorio"):
			j.mapa.zoom=1.2
			j.mapa.foco=j.mapa.iso(Vector2(90,69))
			await foto(j,"escritorio")
			fotos.escritorio=true
			h.acao("piso60")
		if c.fase=="Aproximação" and not c.externo and c.t>3.95 and not fotos.has("manobra"):
			j.mapa.zoom=2.15
			var pose=s.Patio.M.patio(3,c.fase,c.t,c.baia)
			j.mapa.foco=j.mapa.iso(pose.traseira+pose.frente*22,6)+Vector2(0,30)
			await foto(j,"manobra")
			fotos.manobra=true
		if c.get("financeiro_id",-1)>=0 and c.trabalho>1.6 and not fotos.has("automacao"):
			h.acao("painel60")
			await foto(j,"automacao")
			h.acao("fechar")
			fotos.automacao=true
		if c.fase=="Em rota":break
	assert(fotos.size()==3 and c.partidas.size()==1)
	h.acao("vermapa")
	await atualizar(j)
	botao(j,"regional60")
	await foto(j,"regiao")
	h.acao("catalogo")
	h.acao("im4_7")
	await foto(j,"cubatao")
	print("Imagens 060 | falhas 0")
	quit()
