extends RefCounted
var clima:="Sol"
var evento:="Livre"
var fator:=1.0
var pico:=false
var via:="Doca 01"
var limite:=0
var velocidade:=0.0
var luz:=false
var trafego:=0.0
var multa:=0

func atualizar(t:float,hora:int,viagem:int):
	var s:=int(t/42.0)+viagem
	pico=hora in [7,8,9,17,18,19]
	clima=["Sol","Sol","Chuva","Nublado","Sol"][int(t/61.0)%5]
	evento="Obras" if s%12==3 else ("Acidente" if s%13==6 else ("Interdição" if s%15==11 and fmod(t,42)<4 else "Livre"))
	fator=(0.68 if pico else 1.0)*(0.82 if clima=="Chuva" else 1.0)
	if evento!="Livre": fator*=0.0 if evento=="Interdição" else 0.55

func rodar(f,malha,t:float,dt:float)->String:
	var rota:Array=malha.trajeto(f.resumo)
	var total:float=malha.distancia(rota)
	var pos:float=f.km
	var n:=0
	while n<rota.size()-1 and pos>=rota[n][2]:
		pos-=rota[n][2]
		n+=1
	var e:Array=rota[n]
	via=e[3]
	limite=e[4]
	velocidade=limite*fator*(0.94 if f.cuidadoso else 1.24)
	var alvo:int=e[1] if f.sentido>0 else e[0]
	luz=malha.cruzamentos.has(alvo) and fmod(t+alvo,5)<1.4
	if f.espera>0:
		f.espera-=dt
		velocidade=0
		return ""
	if f.ultima_luz!=alvo and (e[2]-pos if f.sentido>0 else pos)<0.08:
		f.ultima_luz=alvo
		if luz and f.cuidadoso:
			f.espera=1.4-fmod(t+alvo,5)
			return ""
		if (luz and not f.cuidadoso) or (velocidade>limite and alvo%5==0):
			multa+=1
			return "Sinal" if luz else "Radar"
	var anterior:float=f.km
	var meta:float=f.proxima_parada if f.sentido>0 else 0
	f.km=clampf(f.km+f.sentido*velocidade*dt/105.0,0,meta if f.sentido>0 else total)
	f.resumo.km+=absf(anterior-f.km)
	f.posicao=malha.posicao(rota,f.km)
	if is_equal_approx(f.km,meta):return "Parada" if f.sentido>0 else "Retorno"
	return ""

