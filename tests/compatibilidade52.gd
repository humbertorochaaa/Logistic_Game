extends SceneTree
func _initialize():
	var save=load("res://src/partida.gd")
	var versao=ProjectSettings.get_setting("application/config/version")
	var path="user://carreira051.sav"
	var contexto={"dono":"Adriana","cor":3,"logo":1,"codigo":"TESTE","nome":"Distribuição na Baixada Ltda.","cidade":"Santos","fantasia":"Do Cais"}
	if versao=="0.5.1":
		var e=load("res://src/empresa.gd").new()
		e.cia.iniciar_base(e,contexto,125000)
		assert(e.cia.adquirir(e,0,false))
		for k in [0,10,11,16,17]:assert(e.instalar(0,k))
		e.cia.contratar(e,0,0)
		e.cia.contratar(e,0,4)
		e.cia.comprar_veiculo(e,0,1)
		e.cia.guia5.loja=true
		e.cia.automatico=true
		assert(e.cia.Ordem.aceitar(e.cia,e,"CT-00011"))
		for j in 20000:
			e.passo()
			if e.frota.status=="Carregando" and e.frota.carga.size()==2:break
		assert(e.frota.carga.size()==2)
		assert(save.gravar(e,path))
		print("Gravado em carga na ",versao)
	else:
		var assinatura=FileAccess.get_sha256(path)
		var e=save.carregar(save.AUTO5)
		assert(e and e.cia.perfil.nome==contexto.nome and e.cia.guia5.loja)
		assert(e.frota.carga.size()==2 and e.frota.status=="Carregando")
		assert(save.gravar(e,save.AUTO5) and save.AUTO5!=path)
		for j in 20000:
			e.passo()
			if not e.cia.ativos:break
		assert(e.cia.concluidos==1 and e.caixa.liquidado.size()==1 and e.cia.xp==45)
		assert(FileAccess.get_sha256(path)==assinatura)
		print("Carreira legada com duas caixas → 45 XP, uma liquidação e original intacto | falhas 0")
	quit()
