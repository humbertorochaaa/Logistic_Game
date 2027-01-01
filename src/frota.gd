extends RefCounted
# Nome, capital, kg, largura, comprimento, altura, km/l, seguro mensal, lugares por eixo
const MODELOS=[
	["Moto",5500,24,0.50,0.70,0.60,32,64,1,1,1],
	["Utilitário",9600,200,1.1,1.48,1.28,13,145,2,2,2],
	["Van",15800,500,1.7,2.2,1.35,10,210,3,3,2],
	["VUC",20500,750,1.85,2.9,1.55,8.5,265,3,4,2],
	["Caminhão leve",27900,1300,2.1,3.5,1.8,7.5,350,3,4,2],
	["Caminhão médio",38900,3600,2.3,4.7,2.15,5.6,530,4,5,3],
	["Caminhão pesado",67000,8500,2.45,6.2,2.4,3.5,790,4,6,3],
	["Furgão pequeno",12400,335,1.38,1.82,1.24,11.6,180,2,3,2],
	["Caminhão toco",46200,4900,2.34,5.35,2.28,4.9,610,4,6,3],
	["Caminhão truck",72800,11800,2.48,7.25,2.52,3.3,890,4,7,3],
	["Cavalo mecânico",88000,0,0,0,0,4.1,980,0,0,0],
	["Carreta baú",129000,21600,2.48,12.4,2.68,2.7,1320,4,12,3],
	["Porta-contêiner",148000,25700,2.36,11.9,2.56,2.4,1480,4,11,3]]
const Perfil=preload("res://src/veiculos53.gd")
var carros:=[]
var ativo:=0
var carga:Array=[]
var motorista:=4
var automatico:=true
var seguro:=true
const Manobra=preload("res://src/manobra.gd")
var status:="Estacionando"
var relogio:=0.0
var km:=0.0
var trecho:=0
var sentido:=1
var proxima_parada:=0.0
var espera:=0.0
var partida:=0.0
var ultima:Dictionary={}
var resumo:Dictionary={}
var numero:=0
var posicao:=Vector2.ZERO
var problema:=""
var risco:=3
var cuidadoso:=true
var ultima_luz:=-1
var flag:=false

func _init():
	comprar(4,0,0)

func comprar(k:int,dia:int,parcelas:int):
	var serial:int=100+dia+carros.size()
	var placa:="LE-%03d"%serial
	while carros.any(func(v):return v.placa==placa):
		serial+=1
		placa="LE-%03d"%serial
	carros.append({"propriedade":"Próprio","tipo":k,"km":0.0,"estado":100.0,"compra":dia,"divida":parcelas,"meses":10 if parcelas>0 else 0,"apolice":1.0,"placa":placa,"roubado":false})

func carro()->Dictionary:return carros[ativo]
func modelo()->Array:return MODELOS[carro().tipo]
func capacidade()->int:
	var m:=modelo()
	return m[8]*m[9]*m[10]

func peso()->int:
	var n:=0
	for a in carga:n+=a.kg
	return n

func volume()->float:
	var n:=0.0
	for a in carga:n+=a.m3
	return n

func livre()->bool:
	return status=="Carregando" and carga.is_empty()

func reservar(item:Dictionary)->Dictionary:
	var m:=modelo()
	if not m[2]:return {}
	var d:Vector3=item.dim
	var nx:int=m[8]
	var ny:int=m[9]
	var nz:int=m[10]
	var cel:=Vector3(m[3]/nx,m[4]/ny,m[5]/nz)
	if d.x>cel.x or d.y>cel.y or d.z>cel.z or peso()+item.kg>m[2] or volume()+item.m3>m[3]*m[4]*m[5] or carga.size()>=capacidade(): return {}
	# Baia mais profunda primeiro. A sequência lateral minimiza o momento de carga.
	var escolha:={}
	var melhor:=INF
	var massa:=0.0
	var ocupadas:={}
	for p in carga:
		ocupadas[p.slot]=p
		massa+=p.kg*(p.x-(nx-1)*0.5)
	for y in ny:
		for z in nz:
			for x in nx:
				var n:=y*nx*nz+z*nx+x
				if ocupadas.has(n) or (z>0 and not ocupadas.has(n-nx)): continue
				var score:=absf(massa+item.kg*(x-(nx-1)*0.5))
				if score>=melhor:continue
				melhor=score
				var h:float=ocupadas[n-nx].topo if z>0 else 0.0
				escolha={"id":item.id,"slot":n,"x":x,"y":y,"z":z,"kg":item.kg,"m3":item.m3,"topo":h+d.z,"metros":Vector3((x+0.5)*cel.x,(ny-y-0.5)*cel.y,h),"dim":d}
			if not escolha.is_empty():return escolha
	return escolha

func retirar()->Dictionary:
	return carga.pop_back()

func abrir_rota(t:float,rota:int,circuito:int,plano:Dictionary):
	numero+=1
	status="Fechando"
	relogio=0
	km=0
	sentido=1
	trecho=0
	espera=0
	ultima_luz=-1
	partida=t
	proxima_parada=plano.km if carga.size()==1 else plano.km1
	resumo={"rota":rota,"circuito":circuito,"bairro":plano.nome,"viagem":numero,"total":carga.size(),"ok":0,"falha":0,"km":0.0,"litros":0.0,"receita":0,"custo":0,"tributos":0,"evento":"Sem ocorrência","parada":1 if carga.size()==1 else 0,"pendentes":[]}

func trocar(s:String):
	status=s
	relogio=0

func ver_interior()->bool:
	return status in ["Abrindo","Carregando","Descarregando","Aguardando saída"] or (status=="Fechando" and relogio<Manobra.PORTA)

func manobra()->Dictionary:
	return Manobra.calcular(carro().tipo,status,relogio)

func valor(c:Dictionary,dia:int)->int:
	return 0 if c.roubado else roundi(MODELOS[c.tipo][1]*maxf(0.18,1-0.0007*(dia-c.compra))*c.estado/100.0)

