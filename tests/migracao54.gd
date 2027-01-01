extends "res://tests/turno53.gd"
func _initialize():
	if ProjectSettings.get_setting("application/config/version")=="0.5.3":
		var e=base(5)
		var s=e.cia
		for k in [8,10]:s.contratar(e,0,k)
		assert(e.instalar(0,12,Vector2i(1,4)) and e.instalar(0,18,Vector2i(6,4)))
		var c=s.ofertas["CT-00011"]
		c.q=25
		assert(s.Ordem.aceitar(s,e,c.id))
		for n in 32000:
			e.passo()
			if c.fase=="Carregando" and c.transporte and c.transporte.passo==5:
				assert(Save.gravar(e,Save.AUTO5))
				print("0.5.3 gravada ao carregar o palete")
				quit(0)
				return
	else:
		var referencia=FileAccess.get_sha256("user://carreira053.sav")
		var e=Save.carregar(Save.AUTO5)
		assert(e and e.cia.atual(e).transporte.passo==5 and Save.gravar(e,Save.AUTO5))
		for n in 32000:
			e.passo()
			if not e.cia.ativos:break
		var c=e.cia.ofertas["CT-00011"]
		assert(c.estado=="Concluído" and c.recibos.size()==25 and e.caixa.liquidado.size()==1)
		assert(FileAccess.get_sha256("user://carreira053.sav")==referencia)
		print("0.5.3 → 0.5.4 • 25 volumes • 1 liquidação • original intacto")
		quit(0)
		return
	quit(1)
