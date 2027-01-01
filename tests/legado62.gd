extends SceneTree
const Save=preload("res://src/partida.gd")
func _initialize():
	var e=Save.carregar("user://legado-real.sav")
	if not e or not e.cia.P62.ativo(e.cia):quit(1);return
	var s=e.cia
	var c=s.ofertas[s.ativos[0]]
	print("Destino 062 ",c.id," ",e.saldo," ",c.fase," ",c.ids)
	for j in 16000:
		if not s.ativos:break
		e.passo()
	print("Conciliação ",c.estado," ",s.xp," XP")
	if not s.xp or not s.valida(e) or not Save.gravar(e,"user://migrado.sav") or not Save.carregar("user://migrado.sav"):quit(1);return
	print("Migração 062 | falhas 0")
	quit()
