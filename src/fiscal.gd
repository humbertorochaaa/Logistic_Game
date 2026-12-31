extends RefCounted
const REGIMES=["Simples Nacional","Lucro Presumido","Lucro Real"]
var regras:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/fiscal.json"))
var regime:=0
var opcao:=0
var anteriores:=[]
var docs:=[]
var serie:=0
var pendentes:=[]
var contador:=false
var software:=false

func anual(base:float)->float:
	if anteriores.is_empty():return maxf(1,base*12.0)
	var v:=0.0
	for a in anteriores:v+=a
	return maxf(1,v*12/anteriores.size())

func calcular(m:Dictionary)->Dictionary:
	var r:=regras
	var valor:float=m.vendas
	var t:={}
	var faixa:Array=r.simples.back()
	var acumulado:=anual(valor)
	if regime==0:
		for f in r.simples:
			if acumulado<=f[0]:
				faixa=f
				break
		var a:float=maxf(0,faixa[1]-faixa[2]/acumulado)
		var b:float=maxf(0,faixa[4]-faixa[5]/acumulado)
		var iss:=minf(a*faixa[3],0.05)
		t["DAS federal"]=roundi(valor*(a-iss))
		t["DAS • ISS"]=roundi(m.municipal*iss)
		t["DAS • ICMS"]=roundi(m.inter*b*faixa[6])
	else:
		var base:=maxf(0,valor-m.icms*r.icms)
		t["ISS"]=roundi(m.municipal*r.iss)
		t["ICMS"]=roundi(m.icms*r.icms)
		t["PIS"]=roundi(base*r.pis[regime-1])
		t["COFINS"]=roundi(base*r.cofins[regime-1])
		t["CPP"]=roundi(m.folha*r.cpp)
		var real:=maxf(0,valor-m.despesas-total(t)-m.fgts)
		var ir:float=valor*r.presuncao[0] if regime==1 else real
		var cs:float=valor*r.presuncao[1] if regime==1 else real
		t["IRPJ"]=roundi(ir*r.ir+maxf(0,ir-r.limite)*r.adicional)
		t["CSLL"]=roundi(cs*r.csll)
	return t

func total(t:Dictionary)->int:
	var n:=0
	for i in t.values():n+=i
	return n

func gerar(v,est,rota:int,data:String,ok:bool)->bool:
	if not pendentes.is_empty():return true
	var valor:=0
	var ids:=[]
	for p in v.carga:
		var c:Dictionary=est.itens[p.id]
		valor+=c.frete
		ids.append(p.id)
		serie+=1
		var d:={"numero":serie,"viagem":v.numero+1,"tipo":"CT-e • DACTE" if rota else "NFS-e","nf":c.nf,"data":data,"remetente":c.remetente,"destino":c.destino,"origem":"Macuco • Santos","tomador":c.cliente,"valor":c.frete,"ids":[p.id],"placa":v.carro().placa,"tributos":"DAS" if regime==0 else ("ICMS" if rota else "ISS"),"estado":"Autorizado" if ok else "Rejeitado"}
		docs.append(d)
		if not ok:return false
		c.doc=d.tipo+" "+str(serie)
		pendentes.append(d)
	if rota and ids.size()>1:
		serie+=1
		var md:={"numero":serie,"viagem":v.numero+1,"tipo":"MDF-e • DAMDFE","nf":"CT-e vinculados","data":data,"remetente":"Costa Express","tomador":"Remessa fracionada","destino":"São Vicente","origem":"Santos","valor":valor,"ids":ids,"placa":v.carro().placa,"tributos":"Sem novo débito","estado":"Autorizado"}
		docs.append(md)
		pendentes.append(md)
	return true

func cancelar():
	for d in pendentes:d.estado="Cancelado"
	pendentes.clear()

func corrigir():
	if docs.is_empty():return
	var d:Dictionary=docs.back()
	if d.estado=="Rejeitado":d.estado="Rejeitado • revisar motorista"
	elif d in pendentes and d.tipo.begins_with("CT-e"):
		d.observacao="Identificação interna conferida"
		d.estado="Autorizado • CC-e descritiva"

func encerrar():
	for d in pendentes:
		if d.tipo.begins_with("MDF"): d.estado="Encerrado"
	pendentes.clear()
	if docs.size()>360:docs=docs.slice(-360)

func virar(vendas:int):
	anteriores.append(vendas)
	if anteriores.size()>12:anteriores.pop_front()
	regime=opcao
	if anual(vendas)>3600000 and regime==0:regime=1
	if anual(vendas)>78000000:regime=2
	opcao=regime

