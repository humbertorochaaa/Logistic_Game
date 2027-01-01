extends RefCounted
## Dados locais em metros, nunca em coordenadas da tela.
const DIR="res://data/atlas61/"
const MAX_BYTES=48000000
const PALETA=[Color("#4bb7a3"),Color("#80bc67"),Color("#c7bc65"),Color("#da9457"),Color("#bd7392"),Color("#758de0")]
var info:Dictionary={}
var indices:={}
var pontos:=PackedVector2Array()
var cache:={}
var tabelas:={}
var rotas:={}
var cotas:=PackedByteArray()
var mascaras:={}
var imagens:={}
var ruas:=[]
var chaves:=PackedStringArray()
var setores:={}

func _init(nos:PackedVector2Array):
	if not FileAccess.file_exists(DIR+"indice.json"):return
	info=JSON.parse_string(FileAccess.get_file_as_string(DIR+"indice.json"))
	pontos=nos.duplicate()
	for i in info.origens.size():
		var p=info.origens[i]
		var ref:=Vector2(p[0],p[1])
		var id:=nos.find(ref)
		# A projeção no Godot usa floats de 32 bits. Aceite apenas o mesmo índice a até um metro por eixo.
		if id<0 and i<nos.size() and nos[i].distance_squared_to(ref)<=2.0:id=i
		indices[id]=i
	indices.erase(-1)
	for k in info.setores:setores[k]=true

func bytes(k:String)->PackedByteArray:
	return FileAccess.get_file_as_bytes(DIR+k+".bin").decompress_dynamic(MAX_BYTES,FileAccess.COMPRESSION_GZIP)

func dados(k:String)->Array:
	if not cache.has(k):
		if cache.size()>=16:cache.erase(cache.keys()[0])
		cache[k]=JSON.parse_string(bytes(k).get_string_from_utf8())
	return cache[k]

func pos(p:Vector2)->int:
	if not info:return -1
	var a:=floori((p.x-info.x)/info.passo)
	var b:=floori((p.y-info.y)/info.passo)
	if a<0 or b<0 or a>=info.w or b>=info.h:return -1
	return int(b*info.w+a)

func cota(p:Vector2)->int:
	var i:=pos(p)
	if i<0:return -1
	if cotas.is_empty():cotas=bytes("cotas")
	return cotas.decode_s16(i*2)

func mascara(k:String)->PackedByteArray:
	if not mascaras.has(k):mascaras[k]=bytes(k)
	return mascaras[k]

func zona(k:String,p:Vector2)->String:
	var i:=pos(p)
	if i<0 or not info.zonas.has(k):return ""
	var n:=int(mascara(k)[i])
	return info.zonas[k][n-1] if n else ""

func imagem(k:String)->Texture2D:
	if not imagens.has(k):
		var img:=Image.new()
		if k=="serra":
			img.load_png_from_buffer(FileAccess.get_file_as_bytes(DIR+"serra.bin"))
		else:
			var mask:=mascara(k)
			var pal:=[0]
			for j in info.zonas[k].size():pal.append(PALETA[j%PALETA.size()].to_abgr32())
			var raw:=PackedByteArray()
			raw.resize(mask.size()*4)
			for j in mask.size():raw.encode_u32(j*4,pal[mask[j]])
			img=Image.create_from_data(int(info.w),int(info.h),false,Image.FORMAT_RGBA8,raw)
		imagens[k]=ImageTexture.create_from_image(img)
	return imagens[k]

static func normal(s:String)->String:
	var r:=s.to_lower()
	for par in [["áàãâ","a"],["éê","e"],["í","i"],["ôõó","o"],["ú","u"],["ç","c"]]:
		for c in par[0]:r=r.replace(c,par[1])
	return r

func buscar(t:String)->Array:
	if not info or t.strip_edges().length()<2:return []
	if not ruas:
		ruas=dados("ruas")
		for r in ruas:chaves.append(normal(r[0]))
	var term:=normal(t.strip_edges())
	var res:=[]
	for i in chaves.size():
		if term in chaves[i]:
			res.append(ruas[i])
			if res.size()>=100:break
	return res

static func util(d:Dictionary)->bool:
	if d.weekday in [0,6]:return false
	var md:int=d.month*100+d.day
	if md in [101,421,501,709,907,1012,1102,1115,1120,1225]:return false
	return true

static func data(e)->Dictionary:
	return Time.get_date_dict_from_unix_time(e.caixa.EPOCA+86400*floori((e.tempo+40.0)/120.0))

static func classe(tipo:int)->int:
	if tipo in [10,11,12]:return 4
	if tipo in [6,9]:return 3
	if tipo in [4,5,8]:return 2
	return 1

static func permite(codigo:int,tipo:int,hora:int,dia:Dictionary,perigosa:=false)->bool:
	if not codigo:return true
	if perigosa or classe(tipo)>3:return false
	if classe(tipo)==1:return true
	return absi(codigo)==1 and util(dia) and hora>=0 and hora<8

static func perfil(tipo:int,hora:int,dia:Dictionary,perigosa:=false)->String:
	if permite(2,tipo,hora,dia,perigosa):return "leve"
	if permite(1,tipo,hora,dia,perigosa):return "janela"
	return "terra"

static func tarifa(via:Array,tipo:int,dia:Dictionary)->float:
	var valor:=0.0
	for t in via:
		if t.size()<7:continue
		if t[6]==-1:valor+=6.20 if tipo==0 else (12.30 if classe(tipo)==1 else (43.30 if classe(tipo)==2 else 98.60))
		if absi(t[6])==2:valor+=(3.10 if util(dia) else 4.65) if tipo==0 else (6.15 if util(dia) else 9.20)
	return valor

func rota(a:int,b:int,modo:String)->Array:
	if a not in indices or b not in indices or a==b:return []
	var key:=modo+"_"+str(a)+"_"+str(b)
	if rotas.has(key):return rotas[key]
	if modo=="balsa":
		var par:=[int(info.alternativa[0]),int(info.alternativa[1])]
		if indices[a] not in par or indices[b] not in par:return []
	var arquivo:=modo+str(indices[a])
	if modo=="balsa":arquivo+="_"+str(indices[b])
	if not tabelas.has(arquivo):
		if tabelas.size()>=4:tabelas.erase(tabelas.keys()[0])
		tabelas[arquivo]=dados(arquivo)
		cache.erase(arquivo)
	var lista:Array=tabelas[arquivo] if modo=="balsa" else tabelas[arquivo][indices[b]]
	var via:=[]
	for parte in lista:
		var forma:=PackedVector2Array()
		for pt in parte[4]:forma.append(Vector2(pt[0],pt[1]))
		if parte==lista.front():forma[0]=pontos[a]
		if parte==lista.back():forma[-1]=pontos[b]
		var km:=0.0
		for n in range(1,forma.size()):km+=forma[n].distance_to(forma[n-1])*0.001
		if km<0.0001:continue
		var rampa:=clampf((cota(forma[-1])-cota(forma[0]))/maxf(200.0,km*1000),-0.12,0.12)
		via.append([a,b,km,parte[0],int(parte[1]),forma,int(parte[3]),int(parte[2]),rampa])
	if rotas.size()>=96:rotas.erase(rotas.keys()[0])
	rotas[key]=via
	return via

static func local(t:Array,km:float)->Vector2:
	var pts:PackedVector2Array=t[5]
	var metros:=maxf(0,km*1000)
	for i in range(1,pts.size()):
		var d:=pts[i].distance_to(pts[i-1])
		if metros<d:return pts[i-1].lerp(pts[i],metros/d)
		metros-=d
	return pts[-1]

static func ritmo(t:Array,hora:int,dia:Dictionary,tipo:int,chuva:bool)->float:
	if t.size()<7:return 0.16 if t[4]==8 else (0.85 if hora in [7,8,17,18] else 1.0)
	if t[6]:return 0.16
	var f:=clampf(float(t[4])/42.0,0.62,1.26)
	if util(dia):
		var portuario:bool="Rangoni" in t[3] or "Anchieta" in t[3] or "Portuária" in t[3]
		if hora in [7,8,17,18]:f*=0.65 if t[7] in [1,2] else 0.82
		elif hora in [6,9,16,19]:f*=0.90
		if portuario and hora in [6,7,13,14,21,22]:f*=0.8
	else:
		if t[7]==0 and hora in [9,10,11,16,17,18]:f*=0.76
	if chuva:f*=0.82
	return f*(1.0-absf(t[8])*(2.4 if classe(tipo)>1 else 1.2))
