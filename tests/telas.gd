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

func seguir():
	var j=Jogo.new()
	root.add_child(j)
	j.set_process(false)
	j.salvar_ao_sair=false
	j.restaurar(Jogo.Op.new())
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1366,768)
	var h=j.hud
	for i in 2000:j.op.passo()
	h.acao("aba0")
	await quadro()
	var caixa:=""
	for k in h.botoes:
		if k.begins_with("volume"):
			caixa=k
			break
	assert(caixa!="")
	var alvo=h.detectar(h.botoes[caixa].get_center()*h.escala)
	assert(alvo==caixa)
	h.acao(alvo)
	await quadro()
	assert(h.menu=="Encomendas" and h.foco_volume==int(caixa.substr(6)))
	h.acao("aba1")
	await quadro()
	assert(h.botoes.has("roteiro+"))
	h.acao(h.detectar(h.botoes["roteiro+"].get_center()*h.escala))
	assert(j.op.setores_entrega[0]==1)
	h.acao("roteiro-")
	h.acao("seguir")
	await quadro()
	assert(h.seguir and (h.atlas.proj(j.op.frota.posicao)-h.atlas.size/2).length()<1.5)
	h.acao("recentrar")
	await quadro()
	assert(h.botoes.has("pontocd0"))
	h.acao(h.detectar(h.botoes["pontocd0"].get_center()*h.escala))
	assert(h.menu=="Imóveis" and h.im==0)
	for i in 23000:j.op.passo()
	for i in h.ABAS.size():
		h.acao("aba"+str(i))
		await quadro()
		var r:Rect2=h.botoes["aba"+str(i)]
		assert(h.detectar(r.get_center()*h.escala)=="aba"+str(i))
		if DisplayServer.get_name()!="headless":
			var img=root.get_texture().get_image()
			img.save_png(ProjectSettings.globalize_path("res://build/Tela%d.png"%i))
		print(i," ",h.menu," ",h.botoes.size())
		for aba in 12:
			var chave:="aba"+str(aba)
			assert(h.detectar(h.botoes[chave].get_center()*h.escala)==chave)
	h.acao("aba2")
	h.acao("im+")
	await quadro()
	botao(j,"alugar")
	await quadro()
	assert(j.op.pat.unidades.has(1) and j.op.unidade==1 and h.menu=="")
	assert(not h.botoes.has("interior"))
	var m=j.mapa
	var u:Dictionary=j.op.pat.unidades[1]
	assert(u.planta.is_empty())
	botao(j,"loja")
	await quadro()
	var saldo:int=j.op.saldo
	botao(j,"produto1")
	assert(m.escolha==1 and j.op.saldo==saldo)
	var p1:Vector2=m.position+m.iso(Vector2(62,18))*m.scale
	assert(h.detectar(p1)=="")
	clicar(j,p1)
	assert(u.planta.size()==1 and u.planta[0].c==Vector2i(2,0) and j.op.saldo==saldo-950)
	clicar(j,p1)
	assert(m.mover==0)
	var p2:Vector2=m.position+m.iso(Vector2(84,40))*m.scale
	clicar(j,p2)
	assert(m.mover<0 and u.planta[0].c==Vector2i(3,1) and j.op.saldo==saldo-950)
	botao(j,"produto3")
	tecla(j,KEY_ESCAPE)
	assert(m.escolha<0 and h.menu=="Loja")
	tecla(j,KEY_ESCAPE)
	assert(h.menu=="")
	tecla(j,KEY_TAB)
	assert(j.op.unidade==0)
	await quadro()
	botao(j,"filial+")
	await quadro()
	assert(j.op.unidade==1)
	botao(j,"frete")
	assert(j.op.pat.envios.size()==1)
	tecla(j,KEY_L)
	for dim in [Vector2i(960,540),Vector2i(1536,864),Vector2i(1366,768)]:
		root.size=dim
		await quadro()
		await quadro()
		for k in 9:
			var nome:="produto"+str(k)
			assert(h.detectar(h.botoes[nome].get_center()*h.escala)==nome)
		for a in [18,172]:
			for b in [18,128]:
				var ponto:Vector2=m.position+m.iso(Vector2(a,b))*m.scale
				assert(h.detectar(ponto)=="" and Rect2(Vector2.ZERO,Vector2(dim)).has_point(ponto))
	tecla(j,KEY_L)
	print("Interação OK / loja, realocação, Tab, setas, 3 resoluções")
	h.acao("aba3")
	h.acao("treinar")
	h.acao("aba4")
	h.acao("fin")
	h.acao("aba6")
	h.acao("con+")
	h.acao("contratar")
	assert(j.op.pat.contrato==1)
	h.acao("aba8")
	h.acao("reg1")
	h.acao("aba9")
	h.acao("acelerar")
	assert(j.acelerar>0)
	for i in 400:
		if j.acelerar<=0:break
		j._process(0.1)
	assert(j.acelerar==0 and h.pausado and j.op.caixa.fechados.size()==2)
	print("Telas OK / fechamento ",j.op.caixa.fechados[0].nome)
	quit()

func quadro():
	if DisplayServer.get_name()=="headless":
		await process_frame
		await process_frame
	else:await RenderingServer.frame_post_draw
