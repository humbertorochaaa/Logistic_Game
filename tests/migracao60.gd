extends "res://tests/turno53.gd"
# Executar em perfil isolado nos dois projetos.
func _initialize():
	if ProjectSettings.get_setting("application/config/version")=="0.5.4":
		var e=base(1)
		e.cia.contratar(e,0,8)
		var c=e.cia.ofertas["CT-00011"]
		c.q=4
		assert(e.cia.Ordem.aceitar(e.cia,e,c.id))
		for n in 20000:
			e.passo()
			if c.fase=="Carregando" and c.carga.size()==2:
				assert(Save.gravar(e,Save.AUTO5))
				print("Origem 054 • 2 volumes e mesa paga")
				quit(0)
				return
	else:
		var anterior="user://carreira054.sav"
		var hash_antes=FileAccess.get_sha256(anterior)
		var e=Save.carregar(Save.AUTO5)
		assert(e and e.cia.atual(e).carga.size()==2 and e.pat.unidades[0].mobiliario==350)
		e.cia.contratar(e,0,13)
		assert(Save.gravar(e,Save.AUTO5))
		e=Save.carregar(Save.AUTO5)
		for n in 20000:
			e.passo()
			if not e.cia.ativos:break
		assert(e.cia.concluidos==1 and e.caixa.liquidado.size()==1 and FileAccess.get_sha256(anterior)==hash_antes)
		print("Migração 054 → 060 | falhas 0")
		quit(0)
		return
	quit(1)
