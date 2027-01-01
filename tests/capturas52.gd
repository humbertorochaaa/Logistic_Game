extends "res://tests/interface4.gd"
const Demo=preload("res://prototipo/patio52.gd")
var erros:=0
func foto(j,nome):
	await atualizar(j)
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	if img.get_size()!=root.size or img.save_png("res://build/previas/"+nome+".png")!=OK:erros+=1
	print("CAPTURA ",nome," ",img.get_size())
func seguir():
	root.mode=Window.MODE_WINDOWED
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/previas"))
	var j=Jogo.new()
	root.add_child(j)
	j.set_process(false)
	j.salvar_ao_sair=false
	j.cadastro()
	root.size=Vector2i(1366,768)
	var h=j.hud
	h.campos4[0]="Transportadora e Distribuidora do Litoral de São Vicente S.A."
	h.cor4=7
	await foto(j,"empresa")
	h.acao("fundar")
	await foto(j,"inicio")
	h.acao("catalogo")
	h.acao("im4_0")
	await foto(j,"imoveis")
	h.acao("no_mapa52")
	h.inicio52-=420
	await foto(j,"mapa")
	h.acao("retorno52")
	h.acao("alugar4")
	await foto(j,"vazio")
	h.acao("loja")
	await foto(j,"loja")
	h.acao("metas52")
	await foto(j,"marcos")
	j.queue_free()
	await process_frame
	var d=Demo.new()
	root.add_child(d)
	d.set_process(false)
	for dim in [Vector2i(1280,720),Vector2i(1366,768),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)]:
		root.size=dim
		await process_frame
		d.redimensionar()
		d.hud.industrial=false
		await foto(d,"atual-"+str(dim.x))
		d.hud.industrial=true
		await foto(d,"proposta-"+str(dim.x))
	print("Vistas | falhas ",erros)
	quit(int(erros>0))
