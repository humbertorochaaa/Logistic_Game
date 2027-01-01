extends RefCounted
## Leitura do razão. Nenhuma rotina de visualização movimenta o caixa.
var aba:=0
var filtros:=[0,0,0,0,0,0]
var opcoes:=[]
var pagina:=0
var rota:=0
var periodo:=0
var agrupamento:=0
var pagina_grupo:=0
const ABAS=["Visão geral","Extrato","Rotas","Resultados"]
const PERIODOS=["Todo o período","Hoje","7 dias","Mês atual"]
const DIM=["Unidade","Veículo","Contrato"]
const TIPOS=["Todos","Entradas","Saídas","Tributos"]
const CAT=["Salários","FGTS","Aluguel","Combustível","Manutenção","Seguros","Financiamento","Multa","Investimentos","Operação","Admissão","Pessoal","Armazenagem","Despacho","Energia","Água","Internet","Recebimentos","Revenda","Provisão","Tributos","Acordo","Adiantamentos"]
func valores(e)->Dictionary:
	var caixa=e.caixa
	var fiscal=e.fiscal_br
	var prov:=int(fiscal.total(fiscal.calcular(caixa.mes)))
	var d:={"Recebido":caixa.mes.recebido,"Provisão":prov,"Lucro":caixa.mes.vendas-caixa.mes.despesas-prov-roundi(caixa.mes.folha*(1.0+fiscal.regras.fgts)),"Despesas":caixa.mes.despesas,"Financiado":0}
	for k in CAT:d[k]=0
	for a in caixa.historico:
		var cat:=str(a[5].categoria) if a.size()>5 else str(caixa.classificar(a[2]))
		if a[3]<0:d[cat]=d.get(cat,0)-a[3]
		if a[2].begins_with("Acordo • Tributos"):d.Tributos-=a[3]
	for m in caixa.fechados:
		d.Recebido+=m.recebido
		d.Lucro+=m.liquido
		d.Despesas+=m.despesas
	for v in e.frota.carros:d.Financiado+=v.divida
	d["Provisão"]=prov
	return d
func info(e,a:Array)->Dictionary:
	var m:Dictionary=a[5].duplicate() if a.size()>5 else {}
	var c=e.cia.ofertas.get(m.get("ct",""),{})
	var i:int=c.get("unidade",m.get("unidade",-1))
	var j:int=c.get("veiculo",m.get("veiculo",-1))
	var docs:=[]
	for n in c.get("docs",[]):docs.append(str(n))
	return {"data":a[1],"hora":m.get("hora","—"),"dia":m.get("dia",-1),"cat":m.get("categoria",e.caixa.classificar(a[2])),"unidade":e.mapa.cd[i].id if i>=0 else "Empresa","placa":e.frota.carros[j].placa if j>=0 and j<e.frota.carros.size() else "—","ct":c.get("id","—"),"doc":"/".join(docs) if docs else "—","valor":a[3],"saldo":a[4],"desc":a[2]}
func linhas(e)->Array:
	var result:=[]
	var locais:=["Unidades"]
	for i in e.pat.unidades:locais.append(e.mapa.cd[i].id)
	var placas:=["Veículos"]
	for v in e.frota.carros:placas.append(v.placa)
	var contratos:Array=["Contratos"]+e.cia.ativos+e.cia.encerrados.keys()
	opcoes=[PERIODOS,locais,placas,contratos,["Categorias"]+CAT,TIPOS]
	for k in 6:filtros[k]=posmod(filtros[k],opcoes[k].size())
	for a in e.caixa.historico:
		var d:=info(e,a)
		if filtros[0]==1 and d.dia!=e.caixa.dia:continue
		if filtros[0]==2 and d.dia<maxi(0,e.caixa.dia-6):continue
		if filtros[0]==3 and d.data.right(7)!=e.caixa.mes_id:continue
		var ok:=true
		for k in [1,2,3,4]:
			if filtros[k] and opcoes[k][filtros[k]]!=[null,d.unidade,d.placa,d.ct,d.cat][k]:ok=false
		if not ok:continue
		if filtros[5]==1 and d.valor<=0:continue
		if filtros[5]==2 and d.valor>=0:continue
		if filtros[5]==3 and "Tributos" not in d.desc:continue
		result.append(d)
	return result
func acao(k:String):
	var sentido:=1 if k.ends_with("+") else -1
	if k.begins_with("finaba"):aba=int(k.right(1))
	elif k.begins_with("finf"):
		var n:=int(k.right(1))
		filtros[n]=(filtros[n]+1)%opcoes[n].size()
		pagina=0
	elif k=="finultima":aba=2;rota=0
	elif k=="finlimpar":filtros.fill(0);pagina=0
	elif k.begins_with("finpag"):pagina+=sentido
	elif k.begins_with("finrota"):rota+=sentido
	elif k=="finperiodo":periodo=(periodo+1)%3
	elif k=="fingrupo":agrupamento=(agrupamento+1)%3;pagina_grupo=0
	elif k.begins_with("finlin"):pagina_grupo+=sentido
func desenhar(h):
	for i in 4:h.b("finaba"+str(i),ABAS[i],i*203,6,193,i==aba)
	h.b("finlimpar","Limpar filtros",826,6,221,false,aba!=1)
	match aba:
		0:painel(h)
		1:extrato(h)
		2:viagens(h)
		3:resultados(h)
func painel(h):
	var e=h.op
	var x:float=h.x
	var y:float=h.y
	var c=e.caixa
	var d:=valores(e)
	var dados=[["Saldo disponível",e.saldo],["Faturamento",e.cia.faturamento],["Recebido",d.Recebido],["A receber",c.aberto()],["Contas vencidas",c.debitos()],["Financiado em aberto",d.Financiado],["Despesas incorridas",d.Despesas],["Provisão do mês",d["Provisão"]],["Tributos pagos",d.Tributos],["Salários pagos",d["Salários"]],["FGTS pago",d.FGTS],["Aluguéis pagos",d.Aluguel],["Combustível",d["Combustível"]],["Manutenção paga",d["Manutenção"]],["Seguros",d.Seguros],["Parcelas pagas",d.Financiamento],["Multas pagas",d.Multa],["Investimentos",d.Investimentos],["Patrimônio líquido",e.cia.patrimonio(e)],["Lucro líquido estimado",d.Lucro],["A pagar com parcelas",c.debitos()+d.Financiado]]
	for i in dados.size():
		var px:float=x+352*(i%3)
		var py:float=y+63+54*floori(i/3.0)
		h.bloco(Rect2(px,py,342,48),h.FUNDO)
		h.txt(dados[i][0],px+10,py+29,14,h.NEVE)
		h.txt(h.moedas(dados[i][1]),px+180,py+30,17,h.SALMAO if dados[i][1]<0 else h.MENTA if i<3 or i==19 else h.CLARO,true,150,HORIZONTAL_ALIGNMENT_RIGHT)
	h.txt("Acumulado da empresa. A provisão do mês é uma estimativa. O débito ocorre no fechamento.",x,y+471,15,h.NEVE)
	h.b("pagar","Quitar pendências",0,493,215,false,c.debitos()==0)
	h.b("parcela","Negociar em 6 dias",225,493,225,false,c.debitos()==0 or c.parcelas>0)
	if e.cia.P62.ativo(e.cia):h.b("extrato62","Por cliente ou modalidade",462,493,305)
	h.b("finultima","Ver última rota",780,493,268,true,not e.cia.boletins)
func extrato(h):
	var dados:=linhas(h.op)
	for k in 6:
		h.botao("finf"+str(k),Rect2(h.x+176*k,h.y+58,168,33),str(opcoes[k][filtros[k]]).left(19)+"  ›",filtros[k]>0,13)
	var n:=maxi(1,ceili(dados.size()/6.0))
	pagina=posmod(pagina,n)
	for i in mini(6,dados.size()-6*pagina):
		var d=dados[i+6*pagina]
		var x:float=h.x
		var y:float=h.y+104+62*i
		h.bloco(Rect2(x,y,1048,57),h.FUNDO)
		h.txt(d.data+"   "+d.hora,x+12,y+24,14,h.NEVE)
		h.txt(d.desc,x+176,y+24,16,h.CLARO,true,455)
		h.txt(("+" if d.valor>0 else "")+h.moedas(d.valor),x+632,y+25,17,h.MENTA if d.valor>0 else h.SALMAO if d.valor<0 else h.OURO,true,163,HORIZONTAL_ALIGNMENT_RIGHT)
		h.txt("Saldo   "+h.moedas(d.saldo),x+808,y+25,15,h.CLARO,true,225,HORIZONTAL_ALIGNMENT_RIGHT)
		h.txt("   /   ".join([d.cat,d.unidade,d.placa,d.ct,"Doc. "+d.doc]),x+176,y+45,13,h.NEVE)
	if not dados:h.txt("Nenhum lançamento nesta seleção.",h.x,h.y+164,18)
	h.b("finpag-","‹",0,493,56)
	h.b("finpag+","›",244,493,56)
	h.txt("Página %d de %d"%[pagina+1,n],h.x+84,h.y+519,16)
	h.txt("%d lançamentos   •   Clique em cada filtro para alternar as opções."%dados.size(),h.x+373,h.y+519,15,h.NEVE)
func viagens(h):
	var e=h.op
	if not e.cia.boletins:
		h.txt("Ao voltar da primeira viagem, o veículo terá um resumo aqui.",h.x,h.y+138,19)
		return
	rota=posmod(rota,e.cia.boletins.size())
	var r=e.cia.boletins[rota]
	var c=e.cia.ofertas[r.ct]
	var v=e.frota.carros[c.veiculo]
	h.txt("%s   /   %s   •   %s   •   %s"%[e.mapa.cd[c.unidade].bairro,c.id,c.titulo,v.placa+"  "+c.modelo],h.x,h.y+93,19,h.MENTA)
	h.txt("Viagem %d de %d    •    %.1f km    •    %d confirmadas    •    %d pendentes"%[r.num,c.viagens,r.km,r.q,r.faltam],h.x,h.y+132,17)
	var lista=[["Bruto previsto",r.bruto],["Combustível",r.comb],["Demais custos",r.outros],["Tributos estimados",r.tributo],["Margem da viagem",r.resultado],["Faturado no contrato",c.receita],["Recebido ao voltar",r.recebido],["A receber na volta",r.aberto]]
	for k in 8:
		var x:float=h.x+526*(k%2)
		var y:float=h.y+158+61*floori(k/2.0)
		h.bloco(Rect2(x,y,514,53),h.FUNDO)
		h.txt(lista[k][0],x+14,y+33,16,h.NEVE)
		h.txt(h.moedas(lista[k][1]),x+285,y+34,18,h.MENTA if k in [4,6] else h.CLARO,true,208,HORIZONTAL_ALIGNMENT_RIGHT)
	h.txt("Custos e previsão por viagem são rateados. Só o contrato concluído gera faturamento e XP.",h.x,h.y+435,16,h.NEVE)
	h.txt("O caixa muda quando o cliente paga. Confira a liquidação no extrato.",h.x,h.y+464,15,h.NEVE)
	h.b("finrota-","‹",0,493,56)
	h.b("finrota+","›",240,493,56)
	h.txt("%d / %d"%[rota+1,e.cia.boletins.size()],h.x+92,h.y+520,16)
	h.b("finabrir","Abrir contrato",779,493,268,true)


func chave(e,dia:int)->String:
	var data:=Time.get_date_dict_from_unix_time(e.caixa.EPOCA+dia*86400)
	if periodo==1:return "S%d"%(floori(dia/7.0)+1)
	if periodo==2:return "%02d/%d"%[data.month,data.year]
	return "%02d/%02d"%[data.day,data.month]
func resumo(e)->Dictionary:
	var series:={}
	var grupos:={}
	for dia in range(e.caixa.dia+1):
		var k:=chave(e,dia)
		if k not in series:series[k]=[0,0,e.cia.perfil.capital]
	for n in range(e.caixa.historico.size()-1,-1,-1):
		var d:=info(e,e.caixa.historico[n])
		if d.dia<0:continue
		var ponto=series[chave(e,d.dia)]
		if d.valor<0:ponto[1]-=d.valor
		ponto[2]=d.saldo
	var saldo:int=e.cia.perfil.capital
	for k in series:
		var p=series[k]
		if p[2]==e.cia.perfil.capital and p[1]==0:p[2]=saldo
		saldo=p[2]
	for id in e.cia.encerrados:
		var c=e.cia.ofertas[id]
		var data:=chave(e,mini(e.caixa.dia,floori(c.fim/e.caixa.DIA)))
		series[data][0]+=c.receita
		var grupo:String=[e.mapa.cd[c.unidade].id,e.frota.carros[c.veiculo].placa if c.veiculo>=0 else "Só armazenagem",c.id][agrupamento]
		if grupo not in grupos:grupos[grupo]=[0,0,0]
		grupos[grupo][0]+=c.receita
		grupos[grupo][1]+=c.custo+c.multa+c.get("trib",0) if c.receita else c.custo+c.multa
		grupos[grupo][2]+=c.resultado
	return {"series":series,"grupos":grupos}
func resultados(h):
	var r:=resumo(h.op)
	var x:float=h.x
	var y:float=h.y
	h.b("finperiodo",["Dia","Semana","Mês"][periodo]+"  ›",0,59,145)
	var cores=[h.MENTA,h.SALMAO,h.OURO]
	for n in 3:h.txt(["Faturamento","Saídas","Caixa"][n],x+175+143*n,y+85,15,cores[n])
	var datas:Array=r.series.keys().slice(maxi(0,r.series.size()-8))
	var maximos:=[1,1,1]
	for k in datas:
		for j in 3:maximos[j]=maxi(maximos[j],r.series[k][j])
	for i in datas.size():
		var p=r.series[datas[i]]
		for j in 3:
			var altura:float=138.0*p[j]/maximos[j]
			h.draw_rect(Rect2(x+i*79+10+j*17,y+258-altura,14,altura),cores[j])
		h.txt(datas[i],x+i*79+6,y+281,13,h.NEVE)
	h.txt("Cada série usa sua própria escala.",x+652,y+104,14,h.NEVE)
	var ultimo=r.series[datas.back()]
	for j in 3:h.txt(["Faturado","Saídas","Saldo final"][j]+"   "+h.moedas(ultimo[j]),x+652,y+151+37*j,17,cores[j])
	h.b("fingrupo","Por "+DIM[agrupamento].to_lower()+"  ›",0,301,204)
	h.txt("Receita              Custos + tributos           Margem direta           Rentabilidade",x+242,y+327,15,h.NEVE)
	var linhas5:Array=r.grupos.keys()
	var n:=maxi(1,ceili(linhas5.size()/4.0))
	pagina_grupo=posmod(pagina_grupo,n)
	for i in mini(4,linhas5.size()-4*pagina_grupo):
		var g=linhas5[4*pagina_grupo+i]
		var p=r.grupos[g]
		var py:float=y+367+i*31
		h.txt(g,x+5,py,15)
		for j in 3:h.txt(h.moedas(p[j]),x+[242,397,607][j],py,15)
		h.txt("%.1f%%"%(p[2]*100.0/p[0]) if p[0] else "—",x+805,py,15,h.MENTA if p[2]>=0 else h.SALMAO)
	h.b("finlin-","‹",0,495,56)
	h.b("finlin+","›",209,495,56)
	h.txt("%d / %d"%[pagina_grupo+1,n],x+91,y+520,14)
	h.txt("Margem dos contratos encerrados, antes dos custos fixos.",x+326,y+519,15,h.NEVE)

