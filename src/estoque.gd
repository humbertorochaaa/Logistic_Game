extends RefCounted
## Todo volume em cena possui um registro. Cada palete guarda os IDs de suas caixas.
const Pat=preload("res://src/patrimonio.gd")
var itens:Dictionary={}
var prateleira:=[[],[],[]]
var base:=[]
var garfo:=[]
var reserva:=[]
var mao:=-1
var doca:=-1
var seq:=0
var recebendo:=[[],[],[]]
var arquivo:=[]
var posicoes:Array

func novo(local:String,t:float,serv:int)->int:
	var i:=seq
	seq+=1
	var peso:=2+i*7%13
	var dim:=Vector3(0.34+i%3*0.055,0.44+i%4*0.06,0.29+i%5*0.06)
	if serv==1:
		dim=Vector3(0.23,0.32,0.04)
		peso=1
	elif serv==5: peso+=11
	itens[i]={"id":i,"origem":"ST-01","destino":"Triagem","remetente":Pat.CLIENTES[serv],"cliente":"Cliente %04d"%(700+i%311),"kg":peso,"dim":dim,"m3":dim.x*dim.y*dim.z,"seguro":65+i*37%830,"frete":Pat.VALOR[serv],"expresso":i%11==0,"prazo":t+185.0,"nf":"NF-jogo %06d"%(i+1),"doc":"","local":local,"serv":serv,"slot":-1,"historico":[[int(t),local]]}
	return i

func mover(i:int,local:String,t:float):
	if itens[i].local==local:return
	itens[i].local=local
	itens[i].historico.append([snappedf(t,0.1),local])

func _init():
	for i in 7: novo("Esteira",0,0)
	for i in 5: base.append(novo("Base de separação",0,0))
	for k in 3:
		for i in 6: prateleira[k].append(novo("A2 • nível "+str(k+1),0,0))
	posicoes=JSON.parse_string(FileAccess.get_file_as_string("res://data/reservas.json"))
	for p in posicoes:
		var v:=novo("Reserva • ST-01",0,7)
		reserva.append(v)
		itens[v].endereco=p.slice(0,3)

func receber(k:int,t:float,serv:int):
	garfo=prateleira[k]
	prateleira[k]=[]
	for i in garfo:mover(i,"Empilhadeira",t)
	for j in 6:recebendo[k].append(novo("Recebimento",t,serv))

func conferir(k:int,restante:float,t:float):
	var nome:="Recebimento"
	if restante<29:nome="Conferência"
	if restante<23:nome="Identificação"
	if restante<16:nome="Registro"
	if restante<9:nome="Triagem"
	if restante<=0:nome="A2 • nível "+str(k+1)
	for i in recebendo[k]:mover(i,nome,t)
	if restante<=0:
		prateleira[k]=recebendo[k]
		recebendo[k]=[]

func finalizar(i:int,t:float):
	mover(i,"Entregue",t)
	arquivo.push_back(i)
	if arquivo.size()>180:
		var antigo=arquivo.pop_front()
		if not itens.get(antigo,{}).has("contrato"):itens.erase(antigo)

