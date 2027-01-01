extends SceneTree
func _initialize():
	var e=preload("res://src/empresa.gd").new()
	var s=e.cia
	s.iniciar(e,{"cidade":"Santos","fantasia":"Legado","logo":0,"cor":0},500000)
	s.adquirir(e,0,true)
	for a in [[0,3,5],[11,0,0],[10,0,1],[16,1,2],[5,7,0]]:e.instalar(0,a[0],Vector2i(a[1],a[2]))
	s.contratar(e,0,0)
	s.automatico=false
	var c=s.ofertas.values().filter(func(v):return v.modo==1 and v.nivel==1)[0]
	if not s.Ordem.aceitar(s,e,c.id):quit(1);return
	for j in 16000:
		e.passo()
		if c.fase=="Documentação":s.Ordem.emitir(s,e,c)
		if c.fase=="Guarda":break
	print("Origem 061 ",c.id," ",e.saldo," ",c.fase," ",c.ids)
	quit(int(not preload("res://src/partida.gd").gravar(e,"user://legado-real.sav")))
