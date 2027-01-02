extends "res://src/operacao.gd"
## Coordenação da operação. Mantém a linha de triagem e as tarefas do primeiro marco.
const Roteiro=preload("res://src/rota52.gd")
func avisar(frase:String)->void:
	super(frase)
	if cia and cia.perfil:Roteiro.registrar(self,frase)

const Malha=preload("res://src/malha.gd")
const Pat=preload("res://src/patrimonio.gd")
const Frota=preload("res://src/frota.gd")
const Produtos=preload("res://src/estoque.gd")
const Fiscal=preload("res://src/fiscal.gd")
const Caixa=preload("res://src/caixa.gd")
const Transito=preload("res://src/transito.gd")
const TEMPO_RETORNO_CAIXA:=1.65
const Planta=preload("res://src/planta.gd")
var cia=preload("res://src/carreira.gd").new()
var unidade:=0
var mapa:=Malha.new()
var pat:=Pat.new()
var frota:=Frota.new()
var produtos:=Produtos.new()
var fiscal_br:=Fiscal.new()
var caixa:=Caixa.new()
var trafego:=Transito.new()
var selecao:={}
var carregamento:=0
var ritmo:=1.0
var entregar_ja:=false
var autorizar:=false
var resultados:=[]
var aleatorio:=RandomNumberGenerator.new()
var sorte:=0
var aviso_mes:=false
var pedidos:=0
var perdas:=[]
var voltar:=[]
var indicado:=0
var turno:=0
var risco_extra:=0
var taxa_atual:=0
var risco_texto:="Risco reduzido"
var recusa:=0
var pedir_recusa:=false
var setores_entrega:=[0,0]
var pedir_emissao:=false
var pendencia:=""
var ultima_entrega:=0.0

func _init():
	super()
	caixa.empresa=weakref(self)
	aleatorio.seed=Malha.SEMENTE
	saldo=caixa.saldo
	frota.posicao=mapa.nos[0]
	for a in linha:
		produtos.itens[a.id].local="Leitura confirmada" if a.lida else "Esteira"

func despesas(nome:String,v:int,operacional:=true,obrigatoria:=false)->bool:
	if caixa.pagar(nome,v,operacional,obrigatoria):
		saldo=caixa.saldo
		return true
	avisar("Caixa insuficiente")
	return false

func melhorar()->void:
	if investimento:return
	if despesas("Motor",850,false):
		investimento=true
		pat.unidades[0].valor+=850
		avisar("Motor instalado • +25%")

func adquirir(i:int,comprar:bool):
	var g:Dictionary=mapa.cd[i]
	if g.bloqueado or g.status=="Ocupado" or g.no<0 or (not pat.unidades.has(i) and g.status!=("Comprar" if comprar else "Alugar")):return
	if i in pat.unidades and (pat.unidades[i].propria or not comprar):return
	if not despesas(g.id,g.compra if comprar else g.aluguel,false):return
	if i not in pat.unidades:pat.unidades[i]=pat.nova(comprar,caixa.dia)
	else:pat.unidades[i].propria=true
	avisar("Unidade incorporada • "+g.id)

func vender_cd(i:int):
	if i==0 or not pat.unidades.has(i):return
	var u:Dictionary=pat.unidades[i]
	for a in pat.envios:
		if a.origem==i or a.fim==i:return
	if not u.volume.is_empty():
		avisar("Transfira o estoque de volta primeiro")
		return
	var valor:=pat.valor(mapa.cd[i],i,caixa.dia)
	if not u.propria:valor+=mapa.cd[i].aluguel
	caixa.movimentar("Baixa "+mapa.cd[i].id,valor)
	pat.unidades.erase(i)
	if unidade==i:unidade=0
	saldo=caixa.saldo

func visitar(i:int)->bool:
	if i not in pat.unidades:return false
	unidade=i
	if not cia.perfil.is_empty():cia.vitrine(self)
	return true

func proxima_unidade(dir:int):
	var chaves:=pat.unidades.keys()
	chaves.sort()
	visitar(chaves[posmod(chaves.find(unidade)+dir,chaves.size())])

func instalar(i:int,k:int,cel:=Planta.AUTO,r:=0)->bool:
	if not cia.perfil.is_empty():
		if cel==Planta.AUTO:cel=Planta.livre(pat.unidades[i],i,k,r)
		return cia.comercial(self,i,k,cel,cia.substituindo,r)
	if i not in pat.unidades or k<0 or k>=Pat.ITENS.size():return false
	if not pat.limite(mapa.cd[i],i,k):
		avisar("Limite de área ou de instalações atingido")
		return false
	var u:Dictionary=pat.unidades[i]
	if k!=8:
		if cel==Planta.AUTO:cel=Planta.livre(u,i,k)
		if not Planta.cabe(u,i,k,cel):
			avisar("Doca só na borda da rua" if k==0 else "Escolha um espaço livre no piso")
			return false
	if not despesas(Pat.ITENS[k],Pat.CUSTOS[k],false):return false
	u.equip[k]+=1
	u.valor+=Pat.CUSTOS[k]
	if k!=8:
		u.ocupado+=Pat.ESPACO[k]
		u.planta.append({"k":k,"c":cel})
	avisar(Pat.ITENS[k]+" • instalação concluída")
	return true

func reposicionar(j:int,c:Vector2i,r:=-1)->bool:
	var u:Dictionary=pat.unidades[unidade]
	if j<0 or j>=u.planta.size():return false
	if cia.perfil and (cia.Dep.protegido(u.planta[j]) or cia.Estrutura.reservada(self,unidade) or (not cia.livre(u) and not cia.editar_estoque(self,unidade,u.planta[j].k,j))):
		avisar("Posição ocupada ou reservada • retire a carga primeiro")
		return false
	if r<0:r=u.planta[j].get("r",0)
	if not Planta.cabe(u,unidade,u.planta[j].k,c,j,r) or (cia.perfil and not Planta.corredores(u,u.planta[j].k,c,j,r)):
		avisar("Posição indisponível")
		return false
	if u.planta[j].get("andar",0)!=u.get("vista",0):return false
	if not cia.perfil.is_empty() and not u.get("vista",0) and not cia.Patio.acesso(u,u.planta[j].k,c,j):
		avisar("Acesso bloqueado • preserve o corredor da baia")
		return false
	u.planta[j].c=c
	u.planta[j].r=r
	cia.Dep.alinhar(u.planta[j])
	u.linha62=Planta.linha(u)
	avisar("Item reposicionado")
	return true

func transferir(i:int):
	if i==0 or i not in pat.unidades or pat.envios.size()>0:return
	var u:Dictionary=pat.unidades[i]
	var ida:bool=u.volume.is_empty()
	if ida and u.equip[1]==0:
		avisar("Instale um porta-paletes antes de receber volumes")
		return
	var n:=mini(6,produtos.reserva.count(-1) if not ida else produtos.reserva.size()-produtos.reserva.count(-1))
	if n==0 or (ida and u.volume.size()+n>pat.capacidade(mapa.cd[i],i)):return
	var via:=mapa.caminho(0,mapa.cd[i].no)
	if via.is_empty() or not despesas("Frete de apoio",35+roundi(mapa.distancia(via)*6)):return
	var ids:=[]
	for j in n:
		var id:int
		if ida:
			var lugar:int=produtos.reserva.size()-1
			while produtos.reserva[lugar]==-1:lugar-=1
			id=produtos.reserva[lugar]
			produtos.reserva[lugar]=-1
		else:id=u.volume.pop_back()
		ids.append(id)
		produtos.mover(id,"Transferência contratada",tempo)
	pat.envios.append({"origem":0 if ida else i,"fim":i if ida else 0,"ids":ids,"inicio":tempo,"ate":tempo+mapa.distancia(via)*3,"via":via})
	avisar("Seis volumes em transferência")

func recursos():
	for a in pat.envios.duplicate():
		if tempo>=a.ate:
			for id in a.ids:
				if a.fim==0:produtos.reserva[produtos.reserva.find(-1)]=id
				else:pat.unidades[a.fim].volume.append(id)
				produtos.mover(id,"Reserva • "+mapa.cd[a.fim].id,tempo)
			pat.envios.erase(a)
	for i in pat.unidades:
		if i==0:continue
		var u:Dictionary=pat.unidades[i]
		if u.volume.is_empty() or u.equip[1]==0:continue
		u.producao+=1+0.08*(u.equip[0]+u.equip[1]+u.equip[2]+u.equip[3]+u.equip[4]+u.equip[5])+0.04*(u.equip[6]+u.equip[7])
		if u.producao>=30:
			u.producao-=30
			pedidos+=1
			var valor:int=u.volume.size()*14
			u.receita+=valor
			caixa.faturar("CD-"+str(pedidos),valor,0,5)
	ritmo=pat.ritmo()
	fiscal_br.contador=pat.tem(8)
	fiscal_br.software=pat.unidades[0].equip[7]>0
	trafego.atualizar(tempo,int(fmod(tempo/5.0+8,24)),frota.numero)
	frota.risco=clampi(3+((caixa.dia+frota.numero*7)%8)+(5 if trafego.clima=="Chuva" else 0)+(6 if not frota.cuidadoso else 0)+int((100-frota.carro().estado)*0.09)-4*pat.unidades[0].equip[6],1,40)

func equipe_acao(k:int,treinar:bool):
	if treinar:
		var e:Dictionary=pat.equipe[k]
		if e.vivo and e.curso<4 and despesas("Treinamento",450):
			e.curso+=1
			e.nivel=mini(5,e.nivel+1)
			e.fadiga=0
			e.satisfacao=100
			avisar("Treinamento concluído")
	elif despesas("Admissão",roundi(Pat.SALARIOS[k]*0.25)):
		pat.contratar(k)
		avisar("Contratação • "+Pat.CARGOS[k])

func comprar_veiculo(k:int,financiar:bool):
	var valor:int=Frota.MODELOS[k][1]
	var entrada:=roundi(valor*0.25) if financiar else valor
	if despesas("Aquisição de veículo",entrada,false):
		frota.comprar(k,caixa.dia,valor-entrada)
		avisar("Veículo incorporado à frota")

func escalar(i:int)->bool:
	if i<0 or i>=frota.carros.size() or frota.carros[i].roubado or i==frota.ativo:return false
	if not (frota.livre() or frota.status=="Indisponível") or carregador>0 or not frota.carga.is_empty():return false
	if frota.carros[i].tipo==6 and not plano().pesado:
		avisar("Este roteiro não aceita veículos pesados")
		return false
	frota.ativo=i
	frota.posicao=mapa.nos[0]
	frota.trocar("Estacionando")
	entregar_ja=false
	autorizar=false
	return true

func vender_veiculo(i:int):
	if frota.ativo==i or frota.carros[i].divida>0:return
	var v:Dictionary=frota.carros[i]
	caixa.movimentar("Venda de veículo",frota.valor(v,caixa.dia))
	frota.carros.remove_at(i)
	if i<frota.ativo:frota.ativo-=1
	saldo=caixa.saldo

func motorista_ok()->bool:
	var e:Dictionary=pat.equipe[frota.motorista]
	return e.vivo and e.afastado<=0 and e.cargo==4

func cobrir_afastamento()->void:
	if motorista_ok() or not frota.automatico or frota.status!="Carregando" or not fiscal_br.pendentes.is_empty():return
	for i in pat.equipe.size():
		var candidato:Dictionary=pat.equipe[i]
		if candidato.cargo==4 and candidato.vivo and candidato.afastado<=0:
			frota.motorista=i
			avisar("Substituto na doca • "+candidato.nome)
			return

func aviso_doca()->String:
	if frota.status=="Indisponível":return "Veículo indisponível. Escale outro em Frota."
	if frota.status!="Carregando":return ""
	if not motorista_ok():
		if not pat.equipe[frota.motorista].vivo:return "Sem motorista. Contrate e designe um motorista em Equipe."
		return "Motorista afastado. Aguarde a volta ou escale um substituto."
	if frota.carro().tipo==6 and not plano().pesado:return "Corredor restrito. Selecione um veículo menor em Frota."
	if not frota.automatico and not frota.carga.is_empty() and (entregar_ja or not fiscal_br.pendentes.is_empty()):return "Aguardando autorização de saída"
	return ""

func _empilhadeira(dt:float)->void:
	var antes:=fase
	super(dt*ritmo)
	if antes==0 and fase==1:produtos.receber(nivel,tempo,pat.contrato)
	if antes==5 and fase==6:
		produtos.base=produtos.garfo
		produtos.garfo=[]
		for id in produtos.base:produtos.mover(id,"Base de separação",tempo)

func _separar(dt:float)->void:
	var antes:=em_maos
	super(dt*ritmo)
	if em_maos and not antes:
		produtos.mao=produtos.base.pop_back()
		produtos.mover(produtos.mao,"Separação",tempo)
	elif antes and not em_maos:
		linha.back().id=produtos.mao
		produtos.mover(produtos.mao,"Esteira",tempo)
		produtos.mao=-1

func _mover(dt:float)->void:
	super(dt*ritmo)
	for c in linha:
		if c.lida and produtos.itens[c.id].local=="Esteira":produtos.mover(c.id,"Leitura confirmada",tempo)

func _carregar(dt:float)->void:
	if frota.status!="Carregando":return
	if frota.carro().tipo==6 and not plano().pesado and frota.carga.is_empty():
		return
	var id:=-1
	if carregador==0 and not linha.is_empty() and linha[0].d>=FIM:
		if entregar_ja or autorizar or pedir_recusa or pedir_emissao or not fiscal_br.pendentes.is_empty():return
		selecao=frota.reservar(produtos.itens[linha[0].id])
		if selecao.is_empty():
			if frota.carga.is_empty():avisar("Troque o veículo • volume incompatível")
			else:entregar_ja=true
			return
	if not na_doca and not linha.is_empty():id=linha[0].id
	var antes:=na_doca
	super(dt*ritmo)
	if na_doca and not antes:
		produtos.doca=id
		produtos.mover(id,"Expedição",tempo)

func concluir()->void:
	var id:int=produtos.doca
	var item:Dictionary=produtos.itens[id]
	item.destino=plano().nome+" • "+CIDADES[rota]
	item.frete=roundi((Pat.VALOR[item.serv]+rota*12+(7 if item.expresso else 0)+(2 if prazo>0 else 0))*pat.mercado)
	item.prazo=tempo+(79.0 if item.expresso else 185.0)
	item.slot=selecao.slot
	frota.carga.append(selecao)
	selecao={}
	produtos.mover(id,"Baú • "+str(item.slot+1),tempo)
	produtos.doca=-1
	carregamento+=1
	despachadas+=1
	if carregamento>=frota.capacidade():entregar_ja=true

func plano()->Dictionary:
	var atual:int=frota.resumo.get("circuito",setores_entrega[rota])
	return mapa.roteiros.todas[rota][atual]

func escolher_roteiro(dir:int)->bool:
	if not frota.resumo.is_empty() or not fiscal_br.pendentes.is_empty() or pedir_recusa or pedir_emissao or frota.status=="Descarregando":return false
	setores_entrega[rota]=posmod(setores_entrega[rota]+dir,mapa.roteiros.todas[rota].size())
	for p in frota.carga:produtos.itens[p.id].destino=plano().nome+" • "+CIDADES[rota]
	return true

func emitir()->bool:
	if frota.carga.is_empty() or na_doca or carregador>0 or frota.status!="Carregando":return false
	if frota.carro().tipo==6 and not plano().pesado:
		frota.automatico=false
		avisar("Corredor restrito para pesados")
		return false
	mapa.roteiros.enderecar(frota.carga,produtos,plano(),CIDADES[rota])
	if not fiscal_br.gerar(frota,produtos,rota,caixa.data(),motorista_ok() and not frota.carro().roubado):
		avisar("Documento rejeitado • confira motorista e veículo")
		frota.automatico=false
		return false
	return true

func pedir_saida():
	if pedir_recusa or (frota.carga.is_empty() and not na_doca):return
	autorizar=true

func pedir_documentos():
	if frota.status!="Carregando" or frota.carga.is_empty() or pedir_recusa:return
	frota.automatico=false
	autorizar=false
	if carregador>0 or na_doca:
		pedir_emissao=true
		avisar("Emissão após posicionar a caixa atual")
	else:emitir()

func cancelar_documentos():
	if frota.status!="Carregando":return
	for p in frota.carga:
		var caixa_cancelada:Dictionary=produtos.itens[p.id]
		caixa_cancelada.doc=""
		caixa_cancelada.destino=plano().nome+" • "+CIDADES[rota]
		caixa_cancelada.erase("parada")
		caixa_cancelada.erase("ponto")
		p.erase("parada")
	fiscal_br.cancelar()
	pedir_emissao=false

func recusar():
	if frota.status!="Carregando" or frota.carga.is_empty():return
	autorizar=false
	pedir_emissao=false
	if na_doca or carregador>0:
		pedir_recusa=true
		avisar("Recusa registrada • aguardando a última caixa")
		return
	pedir_recusa=false
	cancelar_documentos()
	recusa+=1
	pat.reputacao=maxi(0,pat.reputacao-1)
	frota.trocar("Descarregando")
	frota.resumo={}
	avisar("Viagem recusada • devolução à reserva")

func iniciar_viagem():
	if not motorista_ok():
		avisar("Selecione um motorista disponível")
		return
	if not emitir():return
	frota.abrir_rota(tempo,rota,setores_entrega[rota],plano())
	autorizar=false
	if rota==1:
		for a in frota.carga:caixa.mes.icms+=produtos.itens[a.id].frete
	for a in frota.carga:produtos.mover(a.id,"Viagem "+str(frota.numero),tempo)
	sorte=aleatorio.randi_range(1,100)
	avisar("Saída autorizada • "+CIDADES[rota])

func risco():
	if sorte>frota.risco:return
	var k:=aleatorio.randi_range(0,99)
	var nome:="Avaria"
	var valor:=460
	if k<37:nome="Perda de carga"
	elif k<60:
		nome="Roubo de mercadoria"
		valor=930
	elif k<89:
		nome="Acidente"
		valor=1720
		frota.carro().estado-=8
	elif k<97:
		nome="Ferimento • afastamento"
		pat.equipe[frota.motorista].afastado=2
		valor=3200
	elif k<99:
		nome="Roubo de veículo"
		frota.carro().roubado=true
		valor=9000
	else:
		nome="Óbito • indenização familiar e jurídica"
		pat.equipe[frota.motorista].vivo=false
		valor=18000
	var custo:=roundi(valor*(0.23 if frota.seguro else 0.75))
	frota.resumo.evento=nome
	frota.resumo.custo+=custo
	despesas(nome,custo,true,true)
	pat.reputacao=maxi(0,pat.reputacao-4)
	frota.carro().apolice+=0.1
	if k<60 or k==97 or k==98:
		while not frota.carga.is_empty():
			var p:=frota.retirar()
			produtos.mover(p.id,nome,tempo)
			perdas.append(p.id)
			frota.resumo.falha+=1
			if not frota.carro().roubado:break
	if frota.carro().roubado:
		fechar_viagem()
		frota.trocar("Indisponível")
	elif not motorista_ok():
		frota.sentido=-1
		frota.trocar("Retorno")
		pendencia="Motorista indisponível • retorno assistido"

func entregar():
	var f=frota
	var r:Dictionary=f.resumo
	var esgotou:bool=f.carga.is_empty()
	if not esgotou and r.parada==0:
		esgotou=f.carga.back().get("parada",int(f.carga.size()<=int(r.total/2.0)))==1
	if esgotou:
		if r.parada==0 and not f.carga.is_empty():
			r.parada=1
			f.proxima_parada=mapa.distancia(mapa.trajeto(r))
			f.trocar("Em rota")
		else:
			f.sentido=-1
			f.trocar("Retorno")
			f.carga=r.pendentes.duplicate()
			f.carga.reverse()
			r.pendentes=[]
		return
	var p:=f.retirar()
	var item:Dictionary=produtos.itens[p.id]
	if item.has("ponto"):produtos.mover(p.id,"Parada %d • "%(r.parada+1)+item.destino,tempo)
	if aleatorio.randi_range(1,100)<=4:
		r.falha+=1
		produtos.mover(p.id,"Retorno • ausente",tempo)
		r.pendentes.append(p)
	else:
		var valor:int=item.frete
		var antes:=fiscal_br.total(fiscal_br.calcular(caixa.mes))
		if caixa.faturar("LE"+str(p.id),valor,rota,Pat.DIAS[item.serv]):
			r.ok+=1
			r.receita+=valor
			r.tributos+=fiscal_br.total(fiscal_br.calcular(caixa.mes))-antes
			produtos.finalizar(p.id,tempo)
			ultima_entrega=tempo
	f.relogio=0

func fechar_viagem():
	var f=frota
	var r:Dictionary=f.resumo
	if not r.is_empty() and r.viagem>lotes:
		r.litros=r.km/f.modelo()[6]
		var gasto:=ceili(r.litros*6.1)
		despesas("Combustível",gasto,true,true)
		r.custo+=gasto
		r.resultado=r.receita-r.custo-r.tributos
		f.carro().km+=r.km
		f.carro().estado=maxf(0,f.carro().estado-r.km*0.093)
		pat.reputacao=clampi(pat.reputacao+(1 if r.ok>r.falha else -1),0,100)
		lotes+=1
		f.ultima=r.duplicate(true)
		resultados.push_front(f.ultima)
		if resultados.size()>30:resultados.pop_back()
		avisar("Viagem %02d • %d entregas • R$ %d"%[lotes,r.ok,r.resultado])
	fiscal_br.encerrar()
	f.resumo={}
	rota=proxima
	carregamento=0
	prazo=PRAZO[rota]
	autorizar=false
	entregar_ja=false
	f.trocar("Abrindo")

func percurso():
	var f=frota
	f.relogio+=PASSO
	match f.status:
		"Estacionando":
			if f.relogio>=f.Manobra.APROXIMACAO:f.trocar("Abrindo")
		"Abrindo":
			if f.relogio>=0.9:f.trocar("Carregando")
		"Carregando":
			if carregador==0 and not f.carga.is_empty():
				if pedir_recusa:
					recusar()
					return
				if pedir_emissao:
					pedir_emissao=false
					emitir()
					return
				var urgente:bool=prazo<(14 if trafego.pico or trafego.clima=="Chuva" else 8) or (carregamento>=8 and tempo>=produtos.itens[f.carga.front().id].prazo-42)
				if autorizar or (f.automatico and motorista_ok() and (entregar_ja or urgente)):
					autorizar=false
					iniciar_viagem()
		"Fechando":
			if f.relogio>=f.Manobra.PORTA+f.Manobra.PARTIDA:
				f.trocar("Em rota")
				risco()
		"Em rota","Retorno":
			var sinal:=trafego.rodar(f,mapa,tempo,PASSO)
			if sinal=="Parada":f.trocar("Entrega")
			elif sinal=="Retorno":f.trocar("Estacionando de volta")
			elif sinal!="":
				despesas("Infração • "+sinal,130,true,true)
				f.resumo.custo+=130
				f.resumo.evento="Infração • "+sinal
		"Entrega":
			if f.relogio>=0.24:entregar()
		"Estacionando de volta":
			if f.relogio>=f.Manobra.VOLTA:f.trocar("Descarregando")
		"Descarregando":
			if f.relogio>=(0.35 if f.carga.is_empty() else TEMPO_RETORNO_CAIXA):
				if f.carga.is_empty():fechar_viagem()
				else:
					var id:int=f.retirar().id
					produtos.mover(id,"Devolvida • ST-01",tempo)
					voltar.append(id)
					f.relogio=0

func passo()->void:
	if not cia.perfil.is_empty():
		cia.passo(self)
		return
	saldo=caixa.saldo
	var custo:=saldo
	var antes:=prazo
	super()
	if saldo<custo:caixa.pagar("Reforço",custo-saldo)
	if frota.status!="Carregando":prazo=antes
	for k in 3:
		if not produtos.recebendo[k].is_empty():produtos.conferir(k,reposicao[k],tempo)
	turno+=1
	trafego.trafego+=PASSO*trafego.fator
	if turno%60==0:
		recursos()
		cobrir_afastamento()
	percurso()
	if (turno+2400)%7200==0:
		if caixa.avancar(fiscal_br,pat,frota,mapa):
			aviso_mes=true
			avisar("Mês fechado • veja Financeiro")
		pat.atualizar(caixa.dia)
	saldo=caixa.saldo

