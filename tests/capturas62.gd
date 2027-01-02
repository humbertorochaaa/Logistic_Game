extends "res://tests/interface4.gd"
func foto(j,nome):
	await atualizar(j)
	await RenderingServer.frame_post_draw
	var erro=root.get_texture().get_image().save_png("res://build/cena-"+nome+".png")
	if erro:quit(1)
	print("Captura • ",nome)

func seguir():
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1536,864)
	var j=Jogo.new()
	root.add_child(j)
	j.set_process(false)
	j.salvar_ao_sair=false
	j.cadastro()
	var h=j.hud
	h.acao("capital0")
	h.acao("fundar")
	await foto(j,"01-imoveis")
	botao(j,"alugar4")
	var e=j.op
	var s=e.cia
	if e.unidade!=14:quit(1);return
	for a in [[0,3,5],[22,0,0],[12,6,2],[16,1,2],[17,5,3]]:
		if not e.instalar(14,a[0],Vector2i(a[1],a[2])):quit(1);return
	h.acao("sec3")
	h.acao("admitir4_0")
	h.acao("sec5")
	var c=s.ofertas.values().filter(func(v):return v.modo==1 and v.nivel==1)[0]
	h.alvo4=c.id
	await foto(j,"02-guarda")
	botao(j,"aceitar4")
	for t in 25000:
		e.passo()
		if c.fase=="Descarregando":break
	await foto(j,"03-recebimento")
	for t in 24000:
		e.passo()
		if c.fase=="Documentação":h.acao("agir")
		if c.fase=="Guarda":break
	await foto(j,"10-estoque")
	for n in 12:
		if not s.ativos:break
		h.acao("adiantar62")
		if c.fase=="Documentação":h.acao("agir")
	if s.xp<=0 or not c.get("retirada_ok",false):printerr("Erro de retirada ",c);quit(1);return
	h.acao("sec7")
	await foto(j,"04-progressao")
	botao(j,"apolice62")
	await foto(j,"05-seguro")
	botao(j,"extrato62")
	await foto(j,"06-extrato")
	h.acao("roteiro62")
	await foto(j,"07-guia")
	h.acao("vermapa")
	await foto(j,"08-mapa")
	h.acao("loja")
	h.acao("peca8")
	await foto(j,"09-obra")
	h.acao("fechar")
	for rodada in 20:
		if s.nivel>=6:break
		for proposta in s.ofertas.values():
			if proposta.estado=="Oferta" and proposta.modo==1 and proposta.nivel==1 and s.Ordem.aceitar(s,e,proposta.id):break
		for n in 12:
			h.acao("adiantar62")
			if not s.ativos:break
			if s.atual(e).fase=="Documentação":h.acao("agir")
	if s.nivel<6:quit(1);return
	h.acao("expandir4")
	for t in 370:e.passo()
	if not e.Planta.piso(e.pat.unidades[14],Vector2i(8,0)):quit(1);return
	e.instalar(14,5,Vector2i(8,0),1)
	await foto(j,"11-ampliacao")
	for t in 7250:
		if s.Patio.Turno.hora(e)==20:break
		e.passo()
	await foto(j,"12-noite")
	print("Interface 062 | falhas 0")
	quit()
