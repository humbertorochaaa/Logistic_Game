extends RefCounted
## Única autoridade sobre estoque, deslocamentos, filas, dinheiro e pedidos.
## Não depende de nós, cenas, relógio da máquina ou texturas.
const PASSO := 1.0 / 60.0
const FIM := 178.0 # 55 + 43 + 80
const LOTE := 24
const CIDADES := ["Santos","São Vicente","Cubatão","Praia Grande","Guarujá","Bertioga","Mongaguá","Itanhaém","Peruíbe"]
const PRECO := [15, 20]
const PRAZO := [95.0, 74.0]
const BONUS := [90, 160]
const CUSTO := [90, 240]
const FASES := ["Elevação", "Coleta", "Recuo", "Manobra", "Avanço", "Descarga", "Retorno", "Manobra", "Aproximação"]
const TEMPOS := [1.85, 0.70, 2.40, 1.80, 1.75, 1.05, 1.70, 1.80, 1.65]
const CARGA := Vector2(70,89)
const INICIO := Vector2(97,74)
const SAIDA := Vector2(72,117)
const DOCA := Vector2(53,139)

var tempo := 0.0
var saldo := 1250
var rota := 0
var proxima := 0
var lotes := 0
var despachadas := 0
var prazo := PRAZO[0]
var ultimo_resultado := ""
var aviso_ate := -1.0
var turbo := false
var investimento := false

# Estados da empilhadeira. O nível é reservado antes do deslocamento.
var fase := 0
var progresso := 0.0
var nivel := 2
var lugar := Vector2(70,36)
var angulo := PI
var altura := 2.0
var carregada := false
var estoque := [true,true,true]
var reposicao := [0.0,0.0,0.0]
var retirados := 0
var depositados := 0
var na_base := 5
var serie := 7
var linha: Array[Dictionary] = []
var motor := 0.0
var separador := 0.0
var carregador := 0.0
var em_maos := false
var na_doca := false
var leituras := 0
var inventario := 0.0
var fiscal := 0.0
var digitacao := 0.0

func _init() -> void:
	# O turno começa com uma remessa já em trânsito.
	for i in 7:
		var d := 172.0 - i*27.0
		linha.append({"d":d,"id":i,"lida":d>=28.0})

func avisar(frase: String) -> void:
	ultimo_resultado = frase
	aviso_ate = tempo + 4.0

func melhorar() -> void:
	if investimento or saldo < 850:
		return
	saldo -= 850
	investimento = true
	avisar("Motor instalado   •   +25% de ritmo")

func concluir() -> void:
	despachadas += 1
	if despachadas % LOTE != 0:
		return
	var pontual := prazo >= 0.0
	var valor: int = LOTE*PRECO[rota] - CUSTO[rota]
	if pontual:
		valor += BONUS[rota]
	saldo += valor
	lotes += 1
	avisar(("%s   •   +R$ %d   •   " % [CIDADES[rota],valor]) + ("No prazo" if pontual else "Sem bônus"))
	rota = proxima
	prazo = PRAZO[rota]

func passo() -> void:
	tempo += PASSO
	prazo -= PASSO
	# As tarefas do escritório, da conferência e da inspeção têm ciclos próprios.
	digitacao = fmod(digitacao+PASSO, 4.0)
	inventario = fmod(inventario+PASSO, 12.0)
	fiscal = fmod(fiscal+PASSO, 8.0)
	var dt := PASSO * (1.25 if investimento else 1.0)
	if turbo:
		dt *= 1.25
		if int(tempo*2.0) > int((tempo-PASSO)*2.0):
			saldo -= 1
			if saldo <= 0:
				turbo = false
				avisar("Reforço encerrado")
	for i in 3:
		if not estoque[i]:
			reposicao[i] -= dt
			if reposicao[i] <= 0.0:
				estoque[i] = true
	motor += dt
	_empilhadeira(dt)
	_separar(dt)
	_mover(dt)
	_carregar(dt)

func _empilhadeira(dt: float) -> void:
	if (fase==0 and not estoque[nivel]) or (fase==4 and na_base>0):
		return
	progresso = minf(1.0,progresso+dt/TEMPOS[fase])
	var t := smoothstep(0.0,1.0,progresso)
	var alvo := 2.0 + nivel*21.0
	match fase:
		0: altura = lerpf(2.0,alvo,t)
		1: altura = alvo + 3*t
		2:
			lugar.y = lerpf(36,51,t)
			altura = lerpf(alvo+3,5,smoothstep(0.42,1.0,t))
		3: angulo = PI*(1.0-t)
		4: lugar.y = lerpf(51,67,t)
		5:
			if na_base>0:
				progresso = 0.0
				return
			altura = lerpf(5,0,t)
		6:
			lugar.y = lerpf(67,51,t)
			altura = 2*t
		7: angulo = PI*t
		8: lugar.y = lerpf(51,36,t)
	if progresso < 1.0:
		return
	progresso = 0.0
	if fase==0:
		carregada = true
		estoque[nivel] = false
		reposicao[nivel] = 35.0
		retirados += 1
	elif fase==5:
		carregada = false
		na_base = 6
		depositados += 1
	elif fase==8:
		nivel = (nivel+2)%3
	fase = (fase+1)%TEMPOS.size()

func _separar(dt: float) -> void:
	if separador==0.0 and na_base==0:
		return
	var anterior := separador
	separador = minf(3.25,separador+dt)
	if anterior < 0.50 and separador>=0.50:
		na_base -= 1
		em_maos = true
	if em_maos and separador>=1.86:
		if not linha.is_empty() and linha.back().d < 14.0:
			separador = 1.86
			return
		linha.append({"id":serie,"d":0.0,"lida":false})
		serie += 1
		em_maos = false
	if separador>=3.25:
		separador = 0.0

func _mover(dt: float) -> void:
	var limite := FIM
	for caixa in linha:
		caixa.d = minf(limite,caixa.d+8.45*dt)
		if caixa.d>=28.0 and not caixa.lida:
			leituras += 1
			caixa.lida = true
		limite = caixa.d-14.0

func _carregar(dt: float) -> void:
	if carregador==0.0 and (linha.is_empty() or linha.front().d < FIM):
		return
	var anterior := carregador
	carregador = minf(3.15,carregador+dt)
	if anterior<0.32 and carregador>=0.32:
		linha.pop_front()
		na_doca = true
	if na_doca and carregador>=1.82:
		na_doca = false
		concluir()
	if carregador>=3.15:
		carregador = 0.0

func centro_palete() -> Vector2:
	return lugar+Vector2(sin(angulo),cos(angulo))*22.0

func posicao_caixa(d: float) -> Vector2:
	if d<55:
		return INICIO+Vector2(d,0)
	if d<98:
		return Vector2(152,74+d-55)
	return Vector2(152-(d-98),117)

func trajeto(t: float, partida: Vector2, chegada: Vector2, a: float, b: float, c: float, fim: float) -> Vector2:
	return partida.lerp(chegada,clampf((t-a)/(b-a),0,1)-clampf((t-c)/(fim-c),0,1))

func pessoa(id: int) -> Vector2:
	match id:
		0: return trajeto(separador,Vector2(83,90),Vector2(92,82),0.5,1.63,1.95,3.18)
		1: return trajeto(carregador,Vector2(62,117),Vector2(53,135),0.32,1.62,1.94,3.12)
		2: return trajeto(inventario,Vector2(113,51),Vector2(149,51),1.7,5.6,7.7,11.6)
		3: return trajeto(fiscal,Vector2(163,93),Vector2(163,68),1.2,3.5,5.2,7.5)
	return Vector2(22,42)


