extends SceneTree
## Gera pontos de restauração com o pacote antigo e os lê com o novo.
func _initialize():
	var save=load("res://src/partida.gd")
	var versao=ProjectSettings.get_setting("application/config/version")
	var fases=["Carregando","Fechando","Em rota","Estacionando de volta","Conciliação"]
	if versao=="0.5.0":
		var e=load("res://src/empresa.gd").new()
		e.cia.iniciar_base(e,{"nome":"Piloto","cidade":"Santos","logo":0,"cor":0,"fantasia":"Piloto"},125000)
		assert(e.cia.adquirir(e,0,false))
		assert(e.instalar(0,11))
		e.cia.contratar(e,0,0)
		e.cia.contratar(e,0,4)
		e.cia.comprar_veiculo(e,0,1)
		e.cia.automatico=true
		assert(e.cia.Ordem.aceitar(e.cia,e,"CT-00011"))
		for etapa in fases:
			for n in 30000:
				e.passo()
				if e.frota.status==etapa and e.frota.relogio>0.55:break
			assert(e.frota.status==etapa)
			assert(save.gravar(e,"user://ensaio-050-"+etapa+".sav"))
	else:
		for etapa in fases:
			var e=save.carregar("user://ensaio-050-"+etapa+".sav")
			assert(e and e.cia.valida(e))
			assert(e.cia.ofertas["CT-00011"].fase=="Regularização")
			for k in [10,16,17,0]:assert(e.instalar(0,k))
			for n in 30000:
				if not e.cia.ativos:break
				e.passo()
			assert(e.cia.concluidos==1 and e.cia.valida(e))
			assert(e.cia.xp==e.cia.ofertas["CT-00011"].xp and e.caixa.liquidado.size()==1)
			print(etapa," • ",e.cia.xp," XP")
	print("Migração ",versao," | falhas 0")
	quit()
