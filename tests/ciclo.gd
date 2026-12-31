extends SceneTree
const Empresa=preload("res://src/empresa.gd")
var erros:=0
func verificar(ok:bool, msg:String):
	if not ok:
		erros+=1
		if erros<6:printerr(msg)

func _initialize():
	var e=Empresa.new()
	e.proxima=1
	e.adquirir(1,false)
	e.instalar(1,1)
	e.transferir(1)
	e.equipe_acao(8,false)
	var estado:=""
	var anterior:=0
	for i in 36000:
		e.passo()
		if estado!=e.frota.status:
			estado=e.frota.status
			if i<11500:print("%.2f "%e.tempo,estado," N=",e.frota.carga.size()," R$ ",e.saldo)
		if i%60:continue
		var ocupados:=[]
		for p in e.frota.carga:
			verificar(p.slot not in ocupados,"Sobreposição")
			ocupados.append(p.slot)
		verificar(e.frota.peso()<=e.frota.modelo()[2],"Peso")
		verificar(e.saldo==e.caixa.mes.abertura+e.caixa.mes.entrada-e.caixa.mes.saida,"Conciliação")
		verificar(e.produtos.base.size()==e.na_base,"Palete divergente")
		verificar(e.produtos.itens.size()==e.produtos.seq-e.produtos.arquivo.size()+e.produtos.arquivo.size() or e.produtos.arquivo.size()==180,"Identificação")
		verificar(e.caixa.lancamentos>=anterior,"Extrato")
		anterior=e.caixa.lancamentos
	verificar(e.lotes>=3,"Rotas")
	verificar(e.pat.unidades[1].volume.size()==6,"Transferência")
	verificar(e.caixa.fechados.size()==1 and e.caixa.fechados[0].tributos>0,"Fechamento")
	verificar(e.fiscal_br.docs.any(func(d):return d.tipo.contains("MDF-e")),"MDF")
	print("Viagens ",e.lotes," | documentos ",e.fiscal_br.docs.size()," | caixa ",e.caixa.saldo," | meses ",e.caixa.fechados.size()," | erros ",erros)
	quit(1 if erros else 0)
