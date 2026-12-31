extends SceneTree
const Empresa = preload("res://src/empresa.gd")
var erros:=0
func checar(c:bool,nome:String):
	if not c:
		printerr("Falha: ",nome)
		erros+=1
func _initialize():
	var e:=Empresa.new()
	var f=e.frota
	f.automatico=false
	for i in 5500:e.passo()
	checar(f.carga.size()==24 and e.lotes==0 and f.status=="Carregando","manual")
	checar(f.reservar(e.produtos.itens[0]).is_empty(),"limite")
	checar(e.emitir() and e.fiscal_br.pendentes.size()==24,"NFS")
	e.fiscal_br.cancelar()
	checar(e.fiscal_br.docs.back().estado=="Cancelado","cancelamento")
	e.pedir_saida()
	for i in 4800:e.passo()
	checar(e.lotes==1,"retorno manual")
	e.frota.automatico=true
	var c=e.caixa
	var p=e.pat
	for k in [4,5,6]:
		e.adquirir(k,true)
		checar(not p.unidades.has(k),"bloqueio territorial")
	c.movimentar("Fixture",280000)
	e.adquirir(2,true)
	e.instalar(2,8)
	checar(p.unidades[2].propria and p.unidades[2].equip[8]==0,"compra sem ampliação")
	e.comprar_veiculo(2,true)
	checar(f.carros.size()==2 and f.carros[1].divida>0,"financiamento")
	var k:=e.fiscal_br
	for regime in 3:
		c=e.Caixa.new()
		k=e.Fiscal.new()
		k.regime=regime
		checar(c.faturar("t",10000,0,10) and not c.faturar("t",10000,0,10) and c.aberto()==10000,"idempotência")
		c.faturar("x",1000,1,0)
		c.mes.icms=1000
		var t=k.calcular(c.mes)
		if regime==0:checar(t.size()==3 and not t.has("ISS") and t["DAS federal"]==439 and t["DAS • ISS"]==201 and t["DAS • ICMS"]==14 and k.total(t)==654,"DAS")
		else:checar(t.ICMS==120 and t.ISS==300 and not t.has("DAS federal"),"separado")
		c.fechamento(k,p,f,e.mapa)
		var s:int=c.saldo
		c.fechamento(k,p,f,e.mapa)
		checar(s==c.saldo and c.fechados.size()==1,"repetição do mês")
	c=e.Caixa.new()
	c.saldo=0
	for i in 3:c.avancar(k,p,f,e.mapa)
	checar(c.debitos()>0 and c.saldo==0,"inadimplência")
	for i in 32:c.avancar(k,p,f,e.mapa)
	c.movimentar("Fixture",1000000)
	c.quitar(c.saldo)
	checar(c.debitos()==0,"liquidação")
	for modelo in 7:
		f=e.Frota.new()
		f.comprar(modelo,0,0)
		f.ativo=1
		for i in f.capacidade():
			var d:Dictionary=f.reservar({"dim":Vector3(0.34,0.4,0.29),"kg":5,"m3":0.03944,"id":i})
			checar(not d.is_empty(),"modelo %d"%modelo)
			if d.is_empty():break
			for outra in f.carga:
				var dist:Vector3=(d.metros-outra.metros).abs()
				checar(dist.x>=0.339 or dist.y>=0.399 or dist.z>=0.289,"interseção")
			f.carga.append(d)
	print("Frota, imóveis, notas, três regimes, cobrança e inadimplência • erros ",erros)
	quit(1 if erros else 0)
