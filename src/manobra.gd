extends RefCounted
## Via local em coordenadas de piso. A avenida tem sentido +X na faixa externa.
const V=preload("res://src/veiculos53.gd")
const DOCA:=Vector2(53,142)
const RAIO:=80.0
const INICIO:=180.0
const CENTRO:=Vector2(133,180)
const ARCO:=RAIO*PI/2
const PARTIDA:=4.95
const CHEGADA:=2.0
const ESPERA:=0.25
const RE:=2.7
const VOLTA:=CHEGADA+ESPERA+RE
const PORTA:=0.9
const APROXIMACAO:=1.25

static func escala(tipo:int)->float:
	return V.FORMA[tipo][6]

static func amostra(tipo:int,distancia:float)->Dictionary:
	var eixo:=17.0*escala(tipo)
	var raio:float=V.RAIO[tipo]
	var inicio:=260.0-raio
	var d:=distancia-(inicio-DOCA.y-eixo)
	var rad:=clampf(d/raio,0,PI*0.5)
	var frente:=Vector2(sin(rad),cos(rad))
	var p:=Vector2(DOCA.x+raio,inicio)+Vector2(-frente.y,frente.x)*raio
	if d<0:p.y+=d
	if d>raio*PI/2:p.x+=d-raio*PI/2
	return {"traseira":p-frente*eixo,"frente":frente,"angulo":rad,"distancia":distancia}

static func calcular(tipo:int,estado:String,segundos:float)->Dictionary:
	var t:=0.0
	match estado:
		"Fechando":t=clampf((segundos-PORTA)/PARTIDA,0,1)
		"Estacionando de volta":
			# Vem pela faixa da avenida. Para à frente da entrada e engata a ré.
			var ponta:float=260.0-V.RAIO[tipo]-DOCA.y-17.0*escala(tipo)+V.RAIO[tipo]*PI/2
			if segundos<CHEGADA:
				var p:=amostra(tipo,ponta)
				var resto:=1.0-segundos/CHEGADA
				p.traseira.x-=375.0*resto*resto
				p.distancia+=375.0*resto*resto
				return p
			return amostra(tipo,ponta*(1.0-smoothstep(CHEGADA+ESPERA,VOLTA,segundos)))
		"Estacionando":return amostra(tipo,18.0*(1.0-smoothstep(0,APROXIMACAO,segundos)))
	return amostra(tipo,480.0*t*t)

static func patio(tipo:int,fase:String,tempo:float,x:int)->Dictionary:
	var estado:=fase
	if fase=="Aproximação":estado="Estacionando de volta"
	if fase=="Recolhendo":estado="Fechando"
	var p:=calcular(tipo,estado,tempo)
	p.traseira.x+=x-DOCA.x
	if estado=="Estacionando de volta" and tempo<CHEGADA:
		var u:=tempo/CHEGADA
		# Velocidade de cruzeiro e frenagem uniforme no último terço da aproximação.
		var linear:=1.0-1.2*u if u<2.0/3.0 else 1.8*(1.0-u)*(1.0-u)
		var delta:float=(475.0+x)*linear-375.0*pow(1-u,2)
		p.traseira.x-=delta
		p.distancia+=delta
	elif estado=="Fechando" and tempo>PORTA:
		p.traseira.x+=maxf(0,110-x)*pow(smoothstep(PORTA+PARTIDA*0.7,PORTA+PARTIDA,tempo),2)
	return p
