extends RefCounted
const DIA=120.0
const EPOCA=1738137600 # 29/01/2025 UTC
var empresa:WeakRef
var contexto:={}
var relogio:=0.0
var dia:=0
var saldo:=19200
var mes:Dictionary
var historico:=[]
var receber:=[]
var dividas:=[]
var fechados:=[]
var liquidado:={}
var ultimo:=0
var lancamentos:=0
var calendario:Dictionary
var mes_id:=""
var anterior:=0
var pago:=0
var parcelas:=0
var taxa:=0.0

func _init():
	calendario=Time.get_date_dict_from_unix_time(EPOCA)
	iniciar()

func data()->String:
	return "%02d/%02d/%d"%[calendario.day,calendario.month,calendario.year]

func iniciar():
	mes_id="%02d/%d"%[calendario.month,calendario.year]
	mes={"nome":mes_id,"abertura":saldo,"vendas":0,"municipal":0,"inter":0,"icms":0,"recebido":0,"despesas":0,"folha":0,"fgts":0,"dias":0,"custo":0,"saida":0,"entrada":0,"capital":0,"categorias":{},"pisos":{}}

func logar(nome:String,v:int):
	lancamentos+=1
	var min_dia:=posmod(int(relogio*12)+480,1440)
	var info:=contexto.duplicate()
	info.hora="%02d:%02d"%[floori(min_dia/60.0),min_dia%60]
	info.dia=dia
	info.categoria=classificar(nome)
	if nome.begins_with("Liquidação "):info.ct=nome.get_slice(" ",1)
	historico.push_front([lancamentos,data(),nome,v,saldo,info])

static func classificar(nome:String)->String:
	for prefixo in ["Tributos","Aluguel","Operação","Financiamento","Combustível","Salários","FGTS","Manutenção","Seguros","Acordo","Multa","Admissão","Despacho","Armazenagem","Energia","Água","Internet"]:
		if nome.begins_with(prefixo):return prefixo
	if nome.begins_with("Seguro de cargas"):return "Seguros"
	if nome.begins_with("Indenização"):return "Sinistros"
	if nome.begins_with("Equipe"):return "Pessoal"
	if nome.begins_with("A receber"):return "Provisão"
	if nome.begins_with("Adiantamento ") or nome.begins_with("Estorno "):return "Adiantamentos"
	if nome.begins_with("Frete ") or nome.begins_with("Liquidação"):return "Recebimentos"
	if nome.begins_with("Revenda"):return "Revenda"
	return "Investimentos"

func movimentar(nome:String,v:int):
	saldo+=v
	if v>0:mes.entrada+=v
	else:mes.saida-=v
	logar(nome,v)

func pagar(nome:String,v:int,despesa:=true,fixo:=false)->bool:
	if v<=0:return true
	if not fixo and saldo<v:return false
	if despesa:
		mes.despesas+=v
		if nome in ["Combustível","Manutenção","Frete de apoio"]:mes.custo+=v
		mes.categorias[nome]=mes.categorias.get(nome,0)+v
	var parte:=mini(saldo,v)
	if parte>0:movimentar(nome,-parte)
	if parte<v: dividas.append({"contexto":contexto.duplicate(),"nome":nome,"principal":v-parte,"multa":0,"juros":0,"dia":dia,"fiscal":nome.begins_with("Tributos")})
	return true

func faturar(id:String,v:int,rota:int,prazo:int)->bool:
	if empresa and empresa.get_ref() and not empresa.get_ref().cia.perfil.is_empty() and not id.begins_with("CT-"):return false
	if id.begins_with("CT-"):
		if not empresa or not empresa.get_ref():return false
		var e=empresa.get_ref()
		var c=e.cia.ofertas.get(id,{})
		if not c.get("faturando",false) or not e.cia.Ordem.completo(e,c):return false
	if liquidado.has(id):return false
	liquidado[id]=dia
	mes.vendas+=v
	if rota==1:mes.inter+=v
	else:mes.municipal+=v
	var adiantamento:int=empresa.get_ref().cia.ofertas[id].get("adiantamento",0) if id.begins_with("CT-") else 0
	if adiantamento:
		mes.recebido+=v
		if v>adiantamento:movimentar("Frete "+id,v-adiantamento)
	elif prazo>0:
		receber.append([dia+prazo,id,v])
		logar("A receber "+id,0)
	else:
		mes.recebido+=v
		movimentar("Frete "+id,v)
	return true

func aberto()->int:
	var n:=0
	for p in receber:n+=p[2]
	return n

func debitos()->int:
	var n:=0
	for d in dividas:n+=d.principal+d.multa+d.juros
	return n

func quitar(n:int):
	var verba:=mini(n,saldo)
	for d in dividas.duplicate():
		for k in ["juros","multa","principal"]:
			var v:=mini(verba,d[k])
			verba-=v
			d[k]-=v
			if v>0:
				var antigo=contexto
				contexto=d.get("contexto",{})
				movimentar("Acordo • "+d.nome,-v)
				contexto=antigo
		if d.principal+d.juros+d.multa==0:dividas.erase(d)
	if dividas.is_empty():parcelas=0

func fechamento(fiscal,pat,frota,malha):
	if mes.get("fechado",false):return
	contexto={}
	var dias:=maxi(1,calendario.day)
	var frac:float=mes.dias/float(dias)
	var folha:=roundi(mes.folha)
	mes.folha=folha
	mes.fgts=roundi(folha*fiscal.regras.fgts)
	pagar("Salários",folha,true,true)
	pagar("FGTS",mes.fgts,false,true)
	for i in pat.unidades:
		contexto={"unidade":i}
		var u:Dictionary=pat.unidades[i]
		var g:Dictionary=malha.cd[i]
		var uso:=minf(frac,(dia-u.inicio+1.0)/dias)
		if not u.propria:pagar("Aluguel "+g.id,roundi(g.aluguel*uso),true,true)
		var custo:=roundi((g.custo+u.get("manut",u.valor*0.012)+u.get("energia",0))*uso)
		var manut:=roundi(u.get("manut",0)*uso)
		pagar("Operação "+g.id,custo-manut,true,true)
		if u.get("adicional62",0):pagar("Energia e adicional de turno "+g.id,roundi(u.adicional62*uso),true,true)
		pagar("Manutenção "+g.id,manut,true,true)
	for v in frota.carros:
		if v.get("propriedade","Próprio")!="Próprio":continue
		contexto={"unidade":v.get("unidade",-1),"veiculo":frota.carros.find(v)}
		if not v.roubado and not pat.unidades.is_empty() and v.has("unidade"):
			var custo_km:=ceili((v.km-v.get("km_revisao",0.0))*frota.Perfil.MANUT[v.tipo])
			if custo_km>0:pagar("Manutenção da frota",custo_km,true,true);v.km_revisao=v.km
		if not v.roubado:pagar("Seguros",roundi(frota.MODELOS[v.tipo][7]*v.apolice*frac*(1 if frota.seguro else 0.74)),true,true)
		if v.meses>0:
			var parcela:=ceili(v.divida/float(v.meses))
			pagar("Financiamento",parcela,false,true)
			v.divida-=parcela
			v.meses-=1
	contexto={}
	for c in [["Energia",540],["Água",165],["Internet",140]]:
		if not pat.unidades.is_empty():pagar(c[0],roundi(c[1]*frac),true,true)
	mes.regime=fiscal.REGIMES[fiscal.regime]
	mes.impostos=fiscal.calcular(mes)
	mes.tributos=fiscal.total(mes.impostos)
	mes.bruto=mes.vendas-mes.custo
	mes.antes=mes.vendas-mes.despesas-mes.fgts
	mes.liquido=mes.antes-mes.tributos
	mes.encargos=mes.fgts+mes.impostos.get("CPP",0)
	mes.referencia2026=calendario.year>=2026 and fiscal.regime!=0
	mes.ibs=roundi(mes.vendas*fiscal.regras.referencia2026.ibs) if mes.referencia2026 else 0
	mes.cbs=roundi(mes.vendas*fiscal.regras.referencia2026.cbs) if mes.referencia2026 else 0
	pagar("Tributos "+mes_id,mes.tributos,false,true)
	mes.fechado=true
	mes.final=saldo
	mes.pendente=debitos()
	mes.aberto=aberto()
	fechados.push_front(mes.duplicate(true))
	fiscal.virar(mes.vendas)

func avancar(fiscal,pat,frota,malha)->bool:
	contexto={}
	mes.dias+=1
	var novo:=Time.get_date_dict_from_unix_time(EPOCA+86400*(dia+1))
	var fim:bool=novo.month!=calendario.month
	var dias:=int(Time.get_date_dict_from_unix_time(EPOCA+86400*(dia+32-int(calendario.day))).day)
	mes.folha+=pat.folha()/float(32-dias)
	for d in dividas:
		if d.fiscal and parcelas==0:
			var idade:int=dia-d.dia
			d.multa=roundi(d.principal*minf(fiscal.regras.teto,idade*fiscal.regras.mora))
			if idade>=30:d.juros=roundi(d.principal*fiscal.regras.jurosMesPagamento)
	if parcelas>0:
		var debito:=debitos()
		quitar(ceili(debito/float(parcelas)))
		if parcelas>0:parcelas-=1
	if fim:fechamento(fiscal,pat,frota,malha)
	dia+=1
	calendario=novo
	if fim:iniciar()
	for p in receber.duplicate():
		if p[0]<=dia:
			mes.recebido+=p[2]
			movimentar("Liquidação "+p[1],p[2])
			receber.erase(p)
	if dia%30==0:
		for id in liquidado.keys():
			if dia-liquidado[id]>90:liquidado.erase(id)
	return fim

