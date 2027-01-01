extends SceneTree
const Op=preload("res://src/empresa.gd")
const M=preload("res://src/mercado.gd")
const O=preload("res://src/ordem.gd")
const Save=preload("res://src/partida.gd")
var falhas:=0
func ok(cond,msg):
	if not cond:
		falhas+=1
		printerr("FALHA ",msg)

func _initialize():
	var e=Op.new()
	var s=e.cia
	s.iniciar_base(e,{"cidade":"Santos"},500000)
	s.automatico=true
	for i in [0,2]:
		ok(s.adquirir(e,i,true),"imóvel")
		for item in [[0,2,5],[1,0,0],[1,2,0],[1,4,0],[1,6,0],[6,7,2],[5,7,3],[7,7,4],[3,0,3],[12,1,3],[10,4,3],[2,4,2],[14,5,4],[16,0,1],[17,3,4]]:
			ok(e.instalar(i,item[0],Vector2i(item[1],item[2])),"instalar "+str(item[0]))
		for n in [0,4,3,8,13]:s.contratar(e,i,n)
		s.comprar_veiculo(e,i,3)
		s.comprar_veiculo(e,i,5)
	# Testa cenários avançados por meio de patamares de laboratório.
	for j in 5:s.cfg.niveis[j][0]=j
	e.visitar(0)
	var a=M.gerar(s,e,9,0)
	ok(O.aceitar(s,e,a),"primeira unidade")
	e.visitar(2)
	var b=M.gerar(s,e,0,0)
	ok(O.aceitar(s,e,b),"segunda unidade")
	ok(s.ativos.size()==2,"concorrência")
	for i in 20000:
		if not s.ativos:break
		e.passo()
	ok(s.concluidos==2 and s.nivel==5,"dois fechamentos")
	var plano=M.analisar(s,e,s.ofertas[M.gerar(s,e,6,7)])
	ok(plano.faltas.is_empty() and plano.inter and plano.via and plano.volta,"Acesso industrial de Cubatão")
	for modo in 12:
		var cliente:int=[9,13,1,9,9,13,3,12,5,0,14,10][modo]
		e.visitar(2 if modo in [7,9] else 0)
		s.clientes[cliente].pontos=90
		var id=M.gerar(s,e,cliente,modo)
		var c=s.ofertas[id]
		var p=M.analisar(s,e,c)
		if not p.faltas.is_empty():
			ok(false,c.titulo+" • "+str(p.faltas))
			continue
		if modo==10:c.lance=c.valor
		if not O.aceitar(s,e,id):
			ok(false,"aceitar "+str(modo))
			continue
		for r in [c.via,c.volta]:
			if not r:continue
			if e.mapa.geo.info:
				validar_atlas(e,r,e.frota.carros[c.veiculo].tipo)
			else:
				for aresta in r:ok(e.mapa.arestas[aresta[0]].any(func(v):return v[0]==aresta[1]),"fora da malha")
		var anterior=s.xp
		for j in 220000:
			if not s.ativos:break
			if s.xp!=anterior:ok(false,"XP indevido");break
			e.passo()
		print(c.titulo," • ",c.estado," • ",c.entregue,"/",c.q," • ",c.xp," XP • ",c.motivo)
		ok(c.estado=="Concluído" and c.xp>0 and c.entregue==c.q,"conclusão "+str(modo))
		if modo==6:
			ok(e.pat.unidades[c.outra].volume.size()==c.q,"transferência")
			ok(c.paletes.size()>=2 and c.paletes.all(func(p):return p.estado=="Transferido"),"paletes na filial")
			for r in c.recibos.values():
				ok(r.has("operador") and e.pat.equipe[r.operador].unidade==c.outra and r.maquina.begins_with(str(c.outra)+"-"),"máquina e operador de destino")
			for r in c.recibos.values():ok(r.get("baia",-1)>=0 and e.pat.equipe[r.auxiliar].unidade==c.outra,"recepção filial")
		if modo==9:
			var antes=s.seq
			for k in 2:O.renovar(s,e,c)
			ok(s.seq==antes+1 and s.xp==anterior+c.xp,"renovação única")
	ok(s.valida(e),"consistência")
	print("Modalidades | falhas ",falhas)
	quit(1 if falhas else 0)


# Compare a trajetória usada no pedido com a geometria dirigida compilada para o perfil.
func validar_atlas(e,r:Array,tipo:int):
	var g=e.mapa.geo
	var modo=g.perfil(tipo,preload("res://src/turno53.gd").hora(e),g.data(e))
	var a:int=r[0][0]
	var b:int=r[-1][1]
	var base:Array=g.dados(modo+str(g.indices[a]))[g.indices[b]]
	ok(r.size()==base.size(),"quantidade de trechos")
	var prev:Vector2=e.mapa.nos[a]
	for j in mini(r.size(),base.size()):
		var t:Array=r[j]
		var ref:Array=base[j]
		ok(t[3]==ref[0] and t[4]==int(ref[1]) and t[6]==int(ref[3]),"via, sentido e velocidade")
		var pontos:PackedVector2Array=t[5]
		ok(prev==pontos[0] and pontos.size()==ref[4].size(),"trecho desconectado")
		var km:=0.0
		for k in mini(pontos.size(),ref[4].size()):
			var coord=ref[4][k]
			var tol:=2.0 if (j==0 and k==0) or (j==r.size()-1 and k==pontos.size()-1) else 0.0
			ok(pontos[k].distance_squared_to(Vector2(coord[0],coord[1]))<=tol,"fora da malha do atlas")
			if k>0:km+=pontos[k-1].distance_to(pontos[k])*0.001
		ok(absf(km-t[2])<0.000001,"distância da polilinha")
		prev=pontos[-1]
	ok(prev==e.mapa.nos[b],"destino incorreto")
