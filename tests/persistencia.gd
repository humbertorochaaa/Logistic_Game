extends SceneTree
const Save=preload("res://src/partida.gd")
const Empresa=preload("res://src/empresa.gd")
func _initialize():
	var p:=ProjectSettings.globalize_path("res://build/simulacao-teste.sav")
	var e:=Empresa.new()
	e.proxima=1
	e.adquirir(1,false)
	e.instalar(1,1)
	e.transferir(1)
	for i in 5:
		for j in [491,2350,3050,6700,9000][i]:e.passo()
		assert(Save.gravar(e,p))
		var b:=Save.carregar(p)
		assert(b!=null)
		for j in 120:
			b.passo()
			e.passo()
		for k in Save.dados(e):
			if Save.dados(e)[k]!=Save.dados(b)[k]:
				printerr("Divergência ",k)
				for item in Save.dados(e)[k]:
					if Save.dados(e)[k][item]!=Save.dados(b)[k][item]:printerr(item)
				quit(1)
				return
		print(e.frota.status," | caixa ",e.saldo," | carga ",e.frota.carga.size()," | viagens ",e.lotes," | mês ",e.caixa.mes_id)
	print("Persistência OK")
	quit()
