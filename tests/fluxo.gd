extends SceneTree
const Op = preload("res://src/operacao.gd")
var falhas := 0

func validar(ok:bool, causa:String) -> void:
	if not ok:
		if falhas<4: printerr(causa)
		falhas += 1

func _initialize() -> void:
	var normal := Op.new()
	var rapido := Op.new()
	var reforco := Op.new()
	rapido.melhorar()
	rapido.melhorar()
	validar(rapido.saldo==400,"Compra duplicada")
	reforco.turbo = true
	var alturas := {}
	for i in 36000:
		if i==1200:
			reforco.turbo = false
		if i==3000:
			normal.proxima = 1
			rapido.proxima = 1
		normal.passo()
		rapido.passo()
		reforco.passo()
		if normal.fase==1: alturas[normal.nivel]=true
		for op in [normal,rapido,reforco]:
			var conta:int = op.na_base + int(op.em_maos) + op.linha.size() + int(op.na_doca) + op.despachadas
			validar(conta==12+6*op.depositados, "Caixa perdida ou duplicada")
			validar(op.retirados==op.depositados+int(op.carregada),"Palete perdido ou duplicado")
			validar(op.na_base>=0 and op.na_base<=6,"Base excedida")
			validar(op.saldo>=0 and op.altura>=0 and op.altura<=47,"Limites violados")
			var frente := Op.FIM+14.1
			for caixa in op.linha:
				validar(frente-caixa.d>=13.999 and caixa.d>=0.0,"Colisão na esteira")
				validar(caixa.lida==(caixa.d>=28),"Falha de leitura")
				frente = caixa.d
		if i==1201: validar(absi(reforco.saldo-1210)<=1,"Custo de reforço")
		if i==5900:
			validar(normal.lotes==1 and normal.rota==1 and normal.saldo==1610,"Liquidação de Santos")
	validar(alturas.size()==3,"Nível ignorado")
	validar(normal.lotes>=7 and rapido.despachadas>normal.despachadas*1.2,"Vazão insuficiente")
	validar(rapido.saldo>normal.saldo,"Bônus por prazo")
	print("600s | normal ",normal.despachadas," caixas / ",normal.lotes," lotes / R$ ",normal.saldo," | motor ",rapido.despachadas," caixas / ",rapido.lotes," lotes / R$ ",rapido.saldo," | falhas ",falhas)
	quit(1 if falhas else 0)

