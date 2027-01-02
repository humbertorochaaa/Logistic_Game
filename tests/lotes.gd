extends SceneTree
const Empresa=preload("res://src/empresa.gd")
func _initialize():
	for modo in [1,6,3,0]:
		var e=Empresa.new()
		var s=e.cia
		s.iniciar(e,{"cidade":"Santos"},500000)
		s.nivel=45
		for i in [14,17]:
			assert(s.adquirir(e,i,false))
			for a in [[0,3,5],[16,1,2],[17,5,3],[22,0,0],[22,1,0],[12,6,2],[5,7,0],[10,4,0]]:
				assert(e.instalar(i,a[0],Vector2i(a[1],a[2])))
			for k in [0,0,4,8,13]:s.contratar(e,i,k)
			s.comprar_veiculo(e,i,3)
		e.visitar(14)
		var c=s.ofertas[s.Mercado.gerar(s,e,9,modo)]
		c.q=21
		c.prazo=3000
		print("Modo ",modo," ",s.Mercado.analisar(s,e,c).faltas)
		if not s.Ordem.aceitar(s,e,c.id):quit(1);return
		var fases=[]
		for n in 140000:
			if c.fase not in fases:fases.append(c.fase)
			if c.fase=="Entrega":e.aleatorio.seed=212
			if c.fase=="Documentação":s.Ordem.emitir(s,e,c)
			if c.fase=="Aguardando saída":s.Ordem.autorizar(c,e)
			e.passo()
			if not s.ativos and not s.retiradas:break
		print(c.estado," ",c.fase," ",c.bloqueio," ",c.entregue," ",fases," ",s.retiradas.size())
		if c.estado!="Concluído" or c.entregue!=21 or s.retiradas or s.Dep.capacidade(e,17).disponivel!=2:quit(1);return
	print("Lotes | falhas 0")
	quit()
