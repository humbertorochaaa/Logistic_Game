extends SceneTree
## Ensaio da cena publicada sem o argumento de demonstração.
## Executar em modo headless. Este ensaio não grava partidas.
var erros:=0
func conferir(valor,motivo):
	if not valor:
		erros+=1
		printerr("FALHA ",motivo)

func _initialize():
	if DisplayServer.get_name()!="headless":quit(1);return
	testar.call_deferred()

func abrir_menu():
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await process_frame
	await process_frame
	var inicio=current_scene
	conferir(inicio.scene_file_path=="res://inicio.tscn","Cena de entrada")
	conferir(inicio.versao=="0.6.2" and inicio.cartao.get_node("Versao").text=="CARREIRA 0.6.2","Versão visível")
	conferir(not inicio.has_node("Terminal") and not ("op" in inicio),"Terminal antecipado")
	conferir(not inicio.botoes.Classico.visible and inicio.botoes.Nova.visible,"Modos")
	return inicio

func clicar(b):
	var p:Vector2=b.get_global_rect().get_center()
	for valor in [true,false]:
		var e=InputEventMouseButton.new()
		e.position=p
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=valor
		root.push_input(e,true)

func testar():
	var menu=await abrir_menu()
	for dim in [Vector2i(960,540),Vector2i(1366,768),Vector2i(2560,1440)]:
		root.size=dim
		await process_frame
		await process_frame
		var tela=Rect2(Vector2.ZERO,root.size)
		for btn in menu.botoes.values():
			conferir(tela.encloses(btn.get_global_rect()),"Fora da tela "+btn.name)
		conferir(tela.encloses(menu.cartao.get_node("Versao").get_global_rect()),"Versão cortada")
	var com_auto:bool=not menu.botoes.Continuar.disabled
	print("CARREIRA 0.6.2 • espera de escolha • salvo=",com_auto)
	clicar(menu.botoes.Nova)
	await scene_changed
	await process_frame
	var j=current_scene
	conferir(j.hud.menu=="Fundação" and not j.mapa.visible and j.op.tempo==0,"Cadastro isolado")
	j.hud.acao("inicio")
	await scene_changed
	await process_frame
	menu=current_scene
	clicar(menu.botoes.Nova)
	await scene_changed
	await process_frame
	j=current_scene
	if com_auto:
		# Reproduz a confirmação do modo com janela sem habilitar gravações.
		j.hud.existe_auto=true
		j.hud.acao("fundar")
		conferir(j.hud.menu=="Fundação" and j.hud.confirmar=="substituir","Confirmar antes de substituir")
	j.hud.acao("fundar")
	await process_frame
	conferir(j.hud.menu=="Imóveis" and j.op.unidade==-1 and j.op.pat.unidades.is_empty() and j.op.frota.carros.is_empty() and j.op.pat.equipe.is_empty(),"Empresa do zero")
	print("Fundação → Imóveis • imóveis=",j.op.pat.unidades.size()," veículos=",j.op.frota.carros.size()," funcionários=",j.op.pat.equipe.size())
	if com_auto:
		menu=await abrir_menu()
		clicar(menu.botoes.Continuar)
		await scene_changed
		await process_frame
		conferir(not current_scene.op.cia.perfil.is_empty() and current_scene.mapa.visible,"Continuar")
		print("Carreira recuperada por clique • ",current_scene.op.cia.perfil.fantasia)
	menu=await abrir_menu()
	clicar(menu.botoes.Outros)
	await process_frame
	conferir(menu.botoes.Classico.visible,"Acesso ao modo antigo")
	clicar(menu.botoes.Classico)
	await scene_changed
	await process_frame
	conferir(current_scene.op.cia.perfil.is_empty() and current_scene.mapa.visible,"Clássico explícito")
	print("Abertura | falhas ",erros)
	quit(int(erros>0))

