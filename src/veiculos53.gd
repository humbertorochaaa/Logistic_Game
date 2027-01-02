extends RefCounted
## Índices 0 a 6 são estáveis desde a primeira carreira.
# PBR 1,00 × 1,20 m. Orientação longitudinal nos baús estreitos.
const PALETES=[0,1,2,2,4,6,12,1,8,14,0,24,18]
const PROPRIEDADES=["Próprio","Alugado","Externo","Terceirizado","Urbano"]
static func identificado(v:Dictionary)->bool:
	var dono:String=v.get("propriedade","Próprio")
	return dono=="Próprio" or (dono=="Alugado" and v.get("personalizavel",false))
static func contratado(v:Dictionary)->bool:
	return v.get("propriedade","Próprio") in ["Próprio","Alugado","Terceirizado"]
static func vaga(t:int,n:int)->Vector2:
	var colunas:=1 if t in [2,3] else 2
	var linhas:=ceili(float(PALETES[t])/colunas)
	var x:float=((n%colunas+0.5)/colunas-0.5)*FORMA[t][0]
	return Vector2(x,FORMA[t][1]*(1.0-(floori(float(n)/colunas)+0.5)/maxi(linhas,1)))

const RAIO=[42,53,62,68,80,75,78,58,76,79,72,81,80]
const VELOCIDADE=[0.36,0.32,0.30,0.285,0.28,0.27,0.25,0.31,0.265,0.24,0.29,0.23,0.225]
const TANQUE=[10,44,66,75,92,140,250,55,155,280,330,450,480]
const MANUT=[0.05,0.11,0.14,0.18,0.23,0.31,0.47,0.12,0.35,0.52,0.55,0.65,0.71]
const CATEGORIA=[0,1,2,3,4,5,6,1,5,6,6,6,6]
# Largura, comprimento útil, altura, comprimento e altura da cabine, eixos, porte da curva
const FORMA=[
	[6,7,9,9,10,[2,12],0.31],
	[14,19,14,15,16,[6,28],0.52],
	[18,30,23,13,21,[8,36],0.69],
	[19,34,26,12,20,[8,41],0.75],
	[20,39,29,14,21,[9,47],1.0],
	[22,46,31,15,24,[10,54],0.96],
	[24,54,35,18,28,[9,17,62],1.0],
	[16,24,18,14,17,[7,32],0.6],
	[23,51,33,16,23,[12,60],0.97],
	[24,60,34,17,26,[9,17,70],1.0],
	[23,18,0,20,32,[5,12,30],0.74],
	[25,70,37,18,32,[6,13,20,61,68,85],1.0],
	[24,69,36,20,33,[6,13,20,59,66,83],1.0]]
static func acesso(e,i:int,t:int)->bool:
	if e.mapa.cd[i].acesso=="VUC" and CATEGORIA[t]>3:return false
	return CATEGORIA[t]<6 or e.cia.pesado(e,i)
static func paletizar(t:int,c)->bool:
	return t not in [1,7] and PALETES[t]>0 and c.modo not in [1,3,5] and (c.q>=6 or c.kg>24 or c.nivel>=3)
static func condutor(t:int)->int:return 11 if t==0 else 4
static func autonomia(m,t:int)->float:return TANQUE[t]*m[6]
static func acoplar(e,j:int,t:int):
	var v=e.frota.carros[j]
	if v.tipo!=10 or v.unidade!=e.unidade or t not in [11,12] or not acesso(e,e.unidade,t):return
	var custo:int=e.frota.MODELOS[t][1]-e.frota.MODELOS[10][1]
	if e.despesas("Implemento • "+v.placa,custo,false):
		v.tipo=t
		v.cavalo=true
		e.avisar("Conjunto pronto • "+v.placa)

