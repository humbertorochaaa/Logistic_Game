extends "res://tests/interface4.gd"
var erros:=0
var vistos:=[]
func foto(j,nome):
	j.mapa.ajustar()
	await atualizar(j)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var img:=root.get_texture().get_image()
		if img.save_png("res://build/previas53/"+nome+".png")!=OK:erros+=1
	vistos.append(nome)
	print("FOTO ",nome)

func seguir():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/previas53"))
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1366,768)
	var j=Jogo.new()
	root.add_child(j)
	j.set_process(false)
	j.salvar_ao_sair=false
	j.cadastro()
	var h=j.hud
	h.acao("capital3")
	h.acao("tom2")
	h.acao("faixa53_1")
	await foto(j,"identidade")
	h.acao("fundar")
	h.acao("catalogo")
	h.acao("im4_0")
	h.acao("comprar4")
	var e=j.op
	var s=e.cia
	for item in [[0,3,5],[11,0,0],[9,5,0],[5,7,0],[7,7,1],[16,1,2],[10,0,1],[17,3,4],[12,1,4],[18,6,4],[6,7,3]]:
		assert(e.instalar(0,item[0],Vector2i(item[1],item[2])))
	for k in [0,4,8,10,1,12]:s.contratar(e,0,k)
	s.comprar_veiculo(e,0,5)
	h.acao("loja")
	h.acao("peca12")
	await foto(j,"loja")
	h.acao("sec4")
	h.acao("modelo53_3")
	await foto(j,"garagem")
	h.acao("pag53")
	h.acao("modelo53_12")
	await foto(j,"carreta")
	h.acao("garagem53")
	await foto(j,"veiculo")
	h.acao("sec3")
	await foto(j,"equipe")
	h.acao("tarefas51")
	h.acao("pessoa53_2")
	await foto(j,"funcionario")
	h.acao("galpao4")
	h.inspecionar53(j.mapa.position+j.mapa.iso(Vector2(40,106),10)*j.mapa.scale)
	h.abrir53("maquina",8)
	await foto(j,"paleteira")
	h.acao("galpao4")
	j.mapa.zoom=1.6
	j.mapa.foco=Vector2(347,339)
	s.automatico=true
	var c=s.ofertas["CT-00011"]
	c.q=12
	assert(s.Ordem.aceitar(s,e,c.id))
	for n in 26000:
		if c.estado!="Ativo":break
		e.passo()
		if n%4:continue
		if c.fase=="Descarregando" and c.mao_id>=0 and not "cliente" in vistos:await foto(j,"cliente")
		if c.fase=="Separação" and c.separados.size()==4 and not "montagem" in vistos:await foto(j,"montagem")
		if c.fase=="Documentação" and c.get("trabalho",0)>1.8 and not "fiscal" in vistos:
			h.acao("sec0")
			await atualizar(j)
			assert(h.botoes.has("lotes54"))
			h.acao("lotes54")
			await atualizar(j)
			assert(h.categoria53=="palete" and h.botoes.has("volumes54"))
			h.acao("volumes54")
			await atualizar(j)
			assert(h.pagina_palete==1)
			h.acao("galpao4")
			await foto(j,"fiscal")
		if c.fase=="Carregando" and c.transporte and c.transporte.passo==5 and c.transporte.tempo>0.65 and not "carga" in vistos:await foto(j,"carga")
		if c.fase=="Validar manifesto" and not "interno" in vistos:await foto(j,"interno")
		if c.fase=="Aguardando saída" and not "expedicao" in vistos:await foto(j,"expedicao")
	if c.estado!="Concluído":erros+=1
	j.mapa.zoom=2.0
	j.mapa.foco=Vector2(-161,281)
	for n in 3:
		e.tempo=[23.0,33.0,42.8][n]
		await foto(j,"ponte"+str(n))
	print("Vistas 053 | ",vistos.size()," | falhas ",erros)
	quit(int(erros>0 or vistos.size()!=17))

