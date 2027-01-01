extends "res://tests/interface4.gd"
const Rota = preload("res://src/rota52.gd")
const Guia = preload("res://src/guia5.gd")
const Save = preload("res://src/partida.gd")
const Piloto = preload("res://prototipo/patio52.gd")
var erros:=0
var verificacoes:=0
func verificar(condicao:bool,motivo:String):
	verificacoes+=1
	if not condicao:
		erros+=1
		printerr("FALHA ",motivo)

func seguir():
	var inicio:=Time.get_ticks_msec()
	var j=Jogo.new()
	root.add_child(j)
	j.salvar_ao_sair=false
	j.set_process(false)
	j.cadastro()
	var h=j.hud
	await atualizar(j)
	botao(j,"campo0")
	var longo:="São Vicente Comércio, Expedição & Distribuição S.A. – Filial nº 3 / ".repeat(14)
	for ch in longo:
		var evento:=InputEventKey.new()
		evento.unicode=ch.unicode_at(0)
		evento.pressed=true
		j._input(evento)
	verificar(h.campos4[0]==longo and h.caber52(longo,260).ends_with("…"),"razão social")
	h.campos4[0]="    "
	await atualizar(j)
	verificar(not h.botoes.has("fundar"),"espaços")
	h.acao("fundar")
	verificar(h.menu=="Fundação","bloqueio")
	h.campos4[0]=longo
	await atualizar(j)
	for n in 9:
		botao(j,"tom"+str(n))
		var t=Color(h.CORES[n])
		var v:float=t.srgb_to_linear().get_luminance()
		var contraste:float=(v+0.05)/0.05 if h.tinta52(t)==Color.BLACK else 1.05/(v+0.05)
		verificar(contraste>=4.5,"contraste "+str(n))
	var png:="user://marca52.png"
	var img=Image.create(32,32,false,Image.FORMAT_RGB8)
	img.fill(Color.SKY_BLUE)
	img.save_png(png)
	verificar(h.importar52(png) and h.marca52.get_width()==32,"png opaco")
	var anterior=h.imagem52
	img=Image.create(800,400,false,Image.FORMAT_RGBA8)
	img.fill(Color(1,0.7,0.2,0.45))
	img.save_png(png)
	verificar(h.importar52(png) and h.imagem52!=anterior,"troca")
	verificar(h.marca52.get_size()==Vector2(384,192),"proporção")
	var teste=Image.new()
	verificar(teste.load_png_from_buffer(h.imagem52)==OK and abs(teste.get_pixel(0,0).a-0.45)<0.01,"canal alfa")
	h.acao("remover52")
	verificar(not h.marca52 and not h.imagem52,"remoção")
	verificar(h.importar52(png),"nova marca")
	var esperado=h.imagem52
	var arq=FileAccess.open(png,FileAccess.WRITE)
	arq.store_string("Arquivo de teste inválido")
	arq.close()
	verificar(not h.importar52(png) and h.imagem52==esperado and not h.importar52("user://a.jpg"),"arquivo inválido mantém prévia")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(png))
	verificar(not h.importar52(png),"inexistente")
	botao(j,"fundar")
	await atualizar(j)
	verificar(h.menu=="Mapa" and j.op.cia.guia5.boas_vindas,"apresentação")
	botao(j,"catalogo")
	await atualizar(j)
	var vistos:=0
	for n in j.op.mapa.cd.size():
		var g=j.op.mapa.cd[n]
		if g.no<0:continue
		h.acao("im4_"+str(n))
		h.magn=1.6
		h.pan=Vector2(35,13)
		await atualizar(j)
		botao(j,"no_mapa52")
		h.inicio52-=400
		await atualizar(j)
		var real=h.atlas.proj(j.op.mapa.nos[g.no])
		verificar(real.distance_to(h.atlas.size/2)<1.0 and h.atlas.realce52==n,"centro real "+g.id)
		botao(j,"retorno52")
		verificar(h.menu=="Imóveis" and h.im==n and h.pan==Vector2(35,13) and h.magn==1.6,"contexto")
		vistos+=1
	h.acao("im4_0")
	await atualizar(j)
	botao(j,"meta5")
	verificar(h.destacar52=="alugar4" and j.op.unidade<0,"indicação sem cobrar aluguel")
	h.acao("alugar4")
	await atualizar(j)
	var s=j.op.cia
	s.contratar(j.op,0,4)
	s.contratar(j.op,0,8)
	s.contratar(j.op,0,0)
	s.comprar_veiculo(j.op,0,1)
	verificar(Guia.nivel(j.op)==2,"ordem livre")
	h.acao("loja")
	await atualizar(j)
	h.acao("peca11")
	await atualizar(j)
	botao(j,"meta5")
	verificar(j.mapa.sugestao52.x>=0,"piso sugerido")
	h.acao("guia5")
	h.acao("guia")
	h.acao("sec12")
	h.acao("foco52");h.acao("mov52")
	h.acao("fechar")
	await atualizar(j)
	verificar(not s.tutorial and not h.botoes.has("meta5") and not h.botoes.has("loja"),"modo foco e tutorial suspenso")
	verificar(Save.gravar(j.op,"user://teste52.sav"),"gravar")
	j.restaurar(Save.carregar("user://teste52.sav"))
	await atualizar(j)
	s=j.op.cia
	verificar(s.perfil.nome==longo and s.perfil.cor==8 and h.imagem52==esperado and h.marca52!=null,"restauração sem arquivo")
	verificar(not s.tutorial and s.guia5.reduzir and s.guia5.foco and Guia.nivel(j.op)==3,"preferências")
	h.acao("guia5");h.acao("aulaauto");h.acao("fechar")
	h.acao("recolher52")
	await atualizar(j)
	verificar(not h.botoes.has("meta5"),"painel recolhido")
	h.acao("recolher52")
	for k in [11,10,16,17,0,9,5,7]:verificar(j.op.instalar(0,k),"instalar peça")
	verificar(Guia.nivel(j.op)==6,"ações antecipadas reconhecidas")
	verificar(Save.gravar(j.op,"user://retomar52.sav"),"salvar durante etapa")
	j.restaurar(Save.carregar("user://retomar52.sav"))
	await atualizar(j)
	verificar(Guia.nivel(j.op)==6 and j.op.cia.tutorial,"retomar guia")
	for dim in [Vector2i(1280,720),Vector2i(1366,768),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)]:
		root.size=dim
		for k in ["sec7","sec1","no_mapa52","retorno52","metas52","avisos52","sec12","guia5","fechar"]:
			h.acao(k)
			await atualizar(j)
		print("Menus e áreas clicáveis ",dim)
	j.cadastro()
	h.guia=false
	h.acao("fundar")
	await atualizar(j)
	verificar(not h.marca52 and not h.botoes.has("meta5") and not j.op.cia.tutorial,"nova carreira sem guia, sem marca herdada")
	j.queue_free()
	await process_frame
	var p=Piloto.new()
	root.add_child(p)
	p.set_process(false)
	await atualizar(p)
	verificar(p.op.frota.status=="Carregando" and not p.salvar_ao_sair,"protótipo isolado")
	botao(p,"trocar52");await atualizar(p)
	verificar(not p.hud.industrial,"comparar")
	botao(p,"trocar52");await atualizar(p)
	botao(p,"gestao");await atualizar(p)
	verificar(p.hud.menu=="Operação","interação do protótipo")
	print("Mapa ",vistos," imóveis | ",verificacoes," verificações | ",Time.get_ticks_msec()-inicio," ms | pico estático ",OS.get_static_memory_peak_usage()," bytes")
	print("Experiência 052 | falhas ",erros)
	quit(int(erros!=0))
