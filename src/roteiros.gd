extends RefCounted
## O par (via, vértice) identifica um ponto em data/baixada.json.
## A rota e as paradas ficam fixas desde a emissão até o retorno.
const DESTINOS=[
	[
		["Gonzaga", [12,2], [3,-1]],
		["Vila Mathias", [9,2], [10,-1]],
		["Embaré", [17,1], [18,0]]
	],
	[
		["Centro", [6,1], [8,-1]],
		["Frei Gaspar", [7,1], [19,1]],
		["Cidade Náutica", [19,2], [19,3]]
	]
]
var todas:=[[],[]]

func _init(m):
	for cidade in DESTINOS.size():
		for d in DESTINOS[cidade]:
			var a:int=m.indice[m.ponto(m.dados.vias[d[1][0]][1][d[1][1]])]
			var b:int=m.indice[m.ponto(m.dados.vias[d[2][0]][1][d[2][1]])]
			var primeira:Array=m.caminho(0,a)
			var ultima:Array=m.caminho(a,b)
			var via:Array=primeira+ultima
			var ruas:=[m.dados.vias[d[1][0]][0],m.dados.vias[d[2][0]][0]]
			var pesado:=true
			for trecho in via:
				for aresta in m.arestas[trecho[0]]:
					if aresta[0]==trecho[1] and aresta[4]:pesado=false
			todas[cidade].append({"nome":d[0],"nos":[a,b],"ruas":ruas,"via":via,"km1":m.distancia(primeira),"km":m.distancia(via),"pesado":pesado})

func enderecar(carga:Array,estoque,plano:Dictionary,cidade:String):
	# As primeiras caixas ficam junto à cabine e saem na segunda parada.
	for i in carga.size():
		var p:Dictionary=carga[i]
		p.parada=1 if i<int(carga.size()/2.0) else 0
		if carga.size()==1:p.parada=1
		var c:Dictionary=estoque.itens[p.id]
		c.destino=plano.ruas[p.parada]+" • "+cidade
		c.ponto=plano.nos[p.parada]
		c.parada=p.parada+1
