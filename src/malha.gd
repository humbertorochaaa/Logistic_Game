extends RefCounted
## Corredores vetoriais locais. O grafo usa metros, nunca pixels do monitor.
const Geo=preload("res://src/geografia61.gd")
var geo
const LOCAL = "res://data/baixada.json"
const SEMENTE = 3548500
var ramais:={}
var regiao:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/regiao.json"))
var trajetos:={}
var territorios:=[]
var dados:Dictionary
var nos := PackedVector2Array()
var arestas := []
var setores := {}
var cache := {}
var limites := []
var indice := {}
var cd := []
var caminhos := []
var rotas := {}
var roteiros
var extras:={}
var memoria:={}
func formas(k:Vector2i)->Array:
	var chave:="%d_%d"%[k.x,k.y]
	if not extras.has(chave):return []
	if not memoria.has(chave):
		if memoria.size()>=32:memoria.erase(memoria.keys()[0])
		memoria[chave]=JSON.parse_string(FileAccess.get_file_as_string("res://data/osm/"+chave+".json"))
	return memoria[chave]

var cruzamentos := {}

func xy(lon:float, lat:float) -> Vector2:
	return Vector2((lon+46.36)*101780.0,(-lat-23.96)*110760.0)

func gps(p:Vector2) -> Vector2:
	return Vector2(p.x/101780.0-46.36,-p.y/110760.0-23.96)

func ponto(c:Array) -> Vector2:
	return xy(c[0],c[1]).round()

func no_em(p:Vector2) -> int:
	if not indice.has(p):
		indice[p]=nos.size()
		nos.append(p)
		arestas.append([])
	return indice[p]

func _init():
	dados=JSON.parse_string(FileAccess.get_file_as_string(LOCAL))
	if FileAccess.file_exists("res://data/osm/indice.json"):
		for k in JSON.parse_string(FileAccess.get_file_as_string("res://data/osm/indice.json")):extras[k]=true
	for cidade in JSON.parse_string(FileAccess.get_file_as_string("res://data/limites.json")):
		for anel in cidade.poligonos:
			var pontos:=PackedVector2Array()
			for v in anel:pontos.append(xy(v[0],v[1]))
			if pontos[0]==pontos[-1]:pontos.resize(pontos.size()-1)
			var caixa:=Rect2(pontos[0],Vector2.ZERO)
			for v in pontos:caixa=caixa.expand(v)
			territorios.append({"pontos":pontos,"area":caixa,"nome":cidade.nome,"cor":int(cidade.codigo)%5})
	for pol in dados.limites:
		var v := PackedVector2Array()
		for c in pol: v.append(ponto(c))
		limites.append(v)
	dados.vias.append_array(regiao.vias)
	for base in regiao.bases:
		var p=dados.vias[int(base[3])][1][-1]
		dados.imoveis.append([base[0],regiao.municipios[int(base[2])][0]+" • "+base[1],base[1],base[2],p[0],p[1],base[4],base[4]+180,2,"Disponível",0])
	for via in dados.vias:
		var a := -1
		for c in via[1]:
			var b := no_em(ponto(c))
			if a>=0:
				var km := nos[a].distance_to(nos[b])/1000.0
				var v := 40 if via[0].begins_with("Av.") else 30
				var faixa := 1 if via[0].begins_with("Av. Manoel da Nóbrega") or via[0].begins_with("Balsa") or via[0].contains("Presidente Wilson") else 0
				if via[0].begins_with("Balsa"):v=8
				for par in [[a,b],[b,a]]:
					arestas[par[0]].append([par[1],km,via[0],v,faixa])
				var trecho := [a,b,via[0],v,faixa]
				var id := caminhos.size()
				caminhos.append(trecho)
				var bounds := Rect2(nos[a],Vector2.ZERO).expand(nos[b])
				for i in range(floori(bounds.position.x/800),floori(bounds.end.x/800)+1):
					for j in range(floori(bounds.position.y/800),floori(bounds.end.y/800)+1):
						var k := Vector2i(i,j)
						if not setores.has(k): setores[k]=[]
						setores[k].append(id)
			a=b
	geo=Geo.new(nos)
	for i in nos.size():
		if arestas[i].size()>=3: cruzamentos[i]=i%7
	for i in dados.imoveis.size():
		var f:Array=dados.imoveis[i]
		var area := int(f[6])
		var largura:float=11.5 if i==3 else round(sqrt(area*0.62))
		cd.append({"id":f[0],"endereco":f[1],"bairro":f[2],"cidade":int(f[3]),"lon":f[4],"lat":f[5],"area":area,"terreno":int(f[7]),"docas":int(f[8]),"status":f[9],"bloqueado":bool(f[10]),"largura":largura,"comprimento":23.5 if i==3 else snappedf(area/maxf(1,largura),0.1),"compra":area*285,"aluguel":area*5,"custo":area*2,"capacidade":area*2,"acesso":"VUC" if i in [1,3,4] else "Médio","confianca":"Insuficiente" if bool(f[10]) else ("Base fictícia • ponto aproximado" if i>=7 else "Endereço • ponto aproximado"),"expansao":maxi(0,int(f[7])-area),"no":indice.get(xy(f[4],f[5]).round(),-1) if f[4]!=null else -1})
	for fim in [4,8]:
		var destino:int = indice[ponto(dados.vias[fim][1][-1])]
		if fim==4: destino=indice[ponto(dados.vias[3][1][-1])]
		rotas[rotas.size()]=caminho(0,destino)
	roteiros=preload("res://src/roteiros.gd").new(self)

func trajeto(resumo:Dictionary)->Array:
	if not resumo.has("circuito"):return rotas[resumo.rota]
	return roteiros.todas[resumo.rota][resumo.circuito].via

func setor(k:Vector2i) -> Array:
	if not cache.has(k):
		if cache.size()>=64: cache.erase(cache.keys()[0])
		cache[k]=setores.get(k,[])
	return cache[k]

func caminho(origem:int,destino:int,pesado:=false) -> Array:
	var chave:=Vector3i(origem,destino,int(pesado))
	if trajetos.has(chave):return trajetos[chave].duplicate(true)
	var custo:={origem:0.0}
	var pai:={}
	var fila:=[origem]
	while not fila.is_empty():
		var a:int=fila[0]
		for i in fila:
			if custo[i]<custo[a]: a=i
		fila.erase(a)
		if a==destino: break
		for e in arestas[a]:
			if pesado and e[4]==1: continue
			var b:int=e[0]
			var valor:float=custo[a]+e[1]
			if valor<custo.get(b,INF):
				custo[b]=valor
				pai[b]=[a,b,e[1],e[2],e[3]]
				fila.append(b)
	var resultado:=[]
	while destino!=origem:
		if not pai.has(destino): return []
		resultado.push_front(pai[destino])
		destino=pai[destino][0]
	if trajetos.size()>=256:trajetos.erase(trajetos.keys()[0])
	trajetos[chave]=resultado.duplicate(true)
	return resultado

func viagem(e,a:int,b:int,tipo:int,perigosa:=false)->Array:
	if a in ramais or b in ramais:
		var na:int=ramais.get(a,a)
		var nb:int=ramais.get(b,b)
		var caminho62:Array=viagem(e,na,nb,tipo,perigosa) if na!=nb else []
		if na!=nb and not caminho62:return []
		caminho62=caminho62.duplicate()
		if a!=na:caminho62.push_front(conector62(a,na))
		if b!=nb:caminho62.append(conector62(nb,b))
		return caminho62
	var perfil:=Geo.perfil(tipo,preload("res://src/turno53.gd").hora(e),Geo.data(e),perigosa)
	if geo.info:
		if perfil=="leve" and e.cia.guia5.get("balsa61",false):
			var opcional:Array=geo.rota(a,b,"balsa")
			if opcional:return opcional
		return geo.rota(a,b,perfil)
	return caminho(a,b,perfil=="terra")

func conector62(a:int,b:int)->Array:
	return [a,b,nos[a].distance_to(nos[b])/1000.0,"Acesso simulado",20,PackedVector2Array([nos[a],nos[b]]),0,4,0.0]

func distancia(via:Array) -> float:
	var km:=0.0
	for e in via: km+=e[2]
	return km

func posicao(via:Array,km:float) -> Vector2:
	for e in via:
		if km<=e[2]+0.00000001 and e.size()>5:return Geo.local(e,km)
		if km<=e[2]: return nos[e[0]].lerp(nos[e[1]],maxf(km/e[2],0))
		km-=e[2]
	return nos[via.back()[1]] if via.size()>0 else nos[0]

