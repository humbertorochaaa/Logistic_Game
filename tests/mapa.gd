extends SceneTree
func _initialize():
	var m=preload("res://src/malha.gd").new()
	assert(m.limites.size()==2 and m.cd.size()==7)
	for i in 5:
		assert(m.cd[i].no>=0 and (i==0 or m.caminho(0,m.cd[i].no).size()>0))
		assert(m.gps(m.nos[m.cd[i].no]).distance_to(Vector2(m.cd[i].lon,m.cd[i].lat))<0.00002)
	for k in m.setores: m.setor(k)
	assert(m.cache.size()<=64)
	print("Grafo ",m.nos.size()," nós, ",m.caminhos.size()," trechos. Km ",m.distancia(m.rotas[0])," / ",m.distancia(m.rotas[1]))
	quit()
