extends RefCounted
const Pal=preload("res://src/paletes53.gd")
const T=preload("res://src/turno53.gd")
const V=preload("res://src/veiculos53.gd")
const Patio=preload("res://src/patio.gd")
## Máquina de estados com um manifesto próprio por unidade.
const Risco=preload("res://src/risco62.gd")
const Mercado=preload("res://src/mercado.gd")
static func aceitar(s,e,id:String)->bool:
	if id not in s.ofertas or id in s.encerrados:return false
	var c=s.ofertas[id]
	if c.estado!="Oferta" or c.expira<=e.caixa.dia:return false
	var plano=Mercado.analisar(s,e,c)
	if not plano.faltas.is_empty():e.avisar(plano.faltas[0]);return false
	if c.modo==10 and c.lance<c.valor*(1-0.001*s.clientes[c.cliente].pontos):
		c.estado="Vencido"
		e.avisar("Licitação vencida por "+s.rivais[c.rival].nome)
		return false
	e.caixa.contexto={"unidade":plano.unidade,"ct":c.id,"veiculo":plano.veiculo}
	for par in [["Combustível","comb"],["Equipe • adicional por serviço","mao"],["Armazenagem","est"],["Despacho","oper"]]:
		e.despesas(par[0],plano[par[1]])
	e.caixa.contexto={"unidade":e.unidade}
	c.merge(plano,true)
	if c.has('min62'):c.police62=Risco.vigente(e)
	c.motorista=-1 if c.arm else Patio.empregado(e,c.unidade,V.condutor(e.frota.carros[c.veiculo].tipo),"motorista")
	c.mao_id=-1
	c.rodado=0.0
	Patio.liberar(c)
	c.merge({"inicio":e.tempo,"t":0.0,"fase":"Recebimento","entregue":0,"entrada":0,"km":0.0,"posicao":e.mapa.nos[e.mapa.cd[e.unidade].no],"carga":[],"docs":[],"etapa":0,"avarias":0,"extravio":0,"multa":0,"bonus":0,"receita":0,"ids":[],"motivo":"","danos":false})
	c.estado="Ativo"
	var u=e.pat.unidades[c.unidade]
	u.ativo=id
	if c.outra>=0:e.pat.unidades[c.outra].reserva=id
	c.ritmo=1.0+0.08*s.pessoal(e,c.unidade,5)+0.06*s.pessoal(e,c.unidade,6)+0.15*u.equip[16]+0.12*u.equip[17]+0.05*u.equip[4]+0.03*u.equip[13]+0.05*u.equip[5]+0.2*u.get('linha62',0)+0.2*u.equip[14]+0.12*u.equip[10]+0.1*s.pessoal(e,c.unidade,1)+(0.25 if u.equip[3] and s.pessoal(e,c.unidade,3) else 0.0)
	if c.has("min62"):c.fisico=true
	iniciar_fluxo(e,c)
	if c.has("fisico"):s.Dep.reservar(e,c,c.grupos)
	s.ativos.append(id)
	s.vitrine(e)
	return true

static func fase(c,nome:String):
	c.fase=nome
	c.t=0.0

static func emitir(s,e,c):
	if c.get("fase")!="Documentação" or c.estado!="Ativo" or c.externo or c.docs or not c.preparado:return
	if not c.coleta and (c.conferidos.size()!=c.q or not c.guardado):return
	if e.caixa.dividas.any(func(d):return d.fiscal):
		e.avisar("Regularize a dívida tributária")
		return
	c.solicitado=true

static func registrar_docs(e,c):
	if c.docs or not c.has("emissor") or not c.get("cliente_ok",true) or T.fiscal(e,c.unidade,c.has("fisico") and c.arm):return
	if c.emissor<0 and not (T.manual(e,c.unidade) or T.tem_financeiro(e,c.unidade)):return
	if c.emissor>=0 and (not T.apto(e.pat.equipe[c.emissor],8) or e.pat.equipe[c.emissor].unidade!=T.central(e,c.unidade,8)):return
	for tipo in c.fiscal.split(" + "):
		e.fiscal_br.serie+=1
		var d={"nota_cliente":c.get("nota_cliente",{}),"responsavel":e.pat.equipe[c.emissor].nome if c.emissor>=0 else "Diretoria","emissor":c.emissor,"numero":e.fiscal_br.serie,"contrato":c.id,"tipo":tipo,"data":e.caixa.data(),"estado":"Autorizado","valor":c.valor if tipo!="MDF-e" else 0,"origem":c.origem_txt,"destino":c.destino,"placa":e.frota.carros[c.veiculo].placa if c.veiculo>=0 else "—","quantidade":c.q}
		e.fiscal_br.docs.append(d)
		c.docs.append(d.numero)
	c.fiscal_pronto=true

static func volume(s,e,c)->int:
	var id:int=e.produtos.novo("Aguardando envio",e.tempo,0)
	var v=e.produtos.itens[id]
	v.unidade=c.unidade
	v.andar=0
	v.origem=s.cfg.clientes[c.cliente].nome
	v.destino=c.destino
	v.remetente=s.cfg.clientes[c.cliente].nome
	v.mercadoria=s.cfg.clientes[c.cliente].segmento
	v.kg=c.kg
	v.m3=c.m3
	v.dim=c.get("dim",Vector3(0.32,0.4,0.25))
	v.contrato=c.id
	v.fragil=c.get("fragil",false)
	if c.get("paradas62",[]):
		var stop=c.paradas62[c.q-1-c.ids.size()]
		v.destino=stop.endereco
		v.cidade=stop.cidade
		v.destinatario="Cliente fictício %04d"%id
		v.declarado=c.declarado
		v.prazo=c.inicio+c.prazo
	c.ids.append(id)
	return id

static func tamanho(c)->int:
	return mini(c.cap,ceili(float(c.q-c.entregue)/maxi(1,c.viagens-c.etapa)))

static func embarcar(e,c,id:int)->bool:
	if c.estado!="Ativo" or c.id not in e.cia.ativos or c.externo or not frota_ok(e,c) or id not in c.ids or not e.produtos.itens.has(id):return false
	if c.coleta:
		if c.fase!="Entrega" or not chegou(e,c) or e.produtos.itens[id].local!="Aguardando coleta":return false
	elif c.get("agrupar",false) or c.fase!="Carregando" or c.mao_id!=id or id not in c.separados or id not in c.conferidos or not posto(e,c) or not c.get("fiscal_pronto",documentos(e,c)):return false
	if id in e.pat.unidades[c.unidade].volume or id in c.embarcados:return false
	var m=e.frota.MODELOS[e.frota.carros[c.veiculo].tipo]
	var v=e.produtos.itens[id]
	if v.contrato!=c.id or v.kg!=c.kg or v.m3!=c.m3:return false
	if c.carga.size()>=mini(tamanho(c),Patio.cabe(m,c)) or Patio.cabe(m,v)==0 or c.carga.any(func(p):return p.id==id):return false
	c.carga.append(Patio.lugar(m,c,id))
	c.embarcados[id]=c.etapa
	e.produtos.mover(id,"Embarcado",e.tempo)
	return true

static func autorizar(c,e=null)->bool:
	if not e or c.get("fase")!="Aguardando saída" or c.estado!="Ativo":return false
	c.bloqueio=pendencia(e,c)
	if c.bloqueio!="":e.avisar(c.bloqueio);return false
	if c.get("financeiro_ok",-1)!=c.etapa:
		T.liberar(c)
		T.registrar(e,c,-1)
	c.autorizada=c.etapa
	fase(c,"Saída autorizada")
	return true

static func manusear(e,c,u,retirar:bool):
	if c.has("fisico"):return
	if c.estado!="Ativo" or c.id not in e.cia.ativos or (not c.externo and not frota_ok(e,c)) or not posto(e,c) or c.fase!=("Descarregando" if retirar else "Carregando"):return
	if not retirar and (c.externo or c.get("agrupar",false) or not c.get("fiscal_pronto",documentos(e,c)) or c.coleta):return
	var r:float=c.t/Patio.segundos(e,c)
	if not retirar:
		if r>=0.10 and c.mao_id<0 and not c.get("passou",false):
			var id:int=c.ids[c.entregue+c.carga.size()]
			if not id in u.volume or id not in c.conferidos or id not in c.separados or e.produtos.itens[id].local!="Aguardando expedição":c.bloqueio="Mercadoria não conferida ou fora da expedição";return
			u.volume.erase(id)
			c.mao_id=id
			e.produtos.mover(id,"Empilhadeira" if c.operador>=0 else "Com auxiliar",e.tempo)
		if r>=0.76 and c.mao_id>=0:
			if not embarcar(e,c,c.mao_id):return
			c.mao_id=-1
			c.passou=true
	else:
		if r>=0.24 and c.mao_id<0 and not c.get("passou",false):
			if not c.carga:return
			var alvo:int=c.carga.back().id
			if alvo not in c.ids or alvo in u.volume or alvo in c.conferidos or alvo in c.pendentes:return
			if c.externo and (not c.remessa.chegou or alvo not in c.remessa.ids):return
			if not c.externo and (not c.coleta or alvo not in c.embarcados or c.retorno!=c.etapa):return
			c.mao_id=c.carga.pop_back().id
			e.produtos.mover(c.mao_id,"Descarga",e.tempo)
		if r>=0.90 and c.mao_id>=0:
			c.pendentes.append(c.mao_id)
			e.produtos.mover(c.mao_id,"Aguardando conferência",e.tempo)
			c.mao_id=-1
			c.passou=true
	if r<1.0 or not c.get("passou",false):return
	c.t=0.0
	c.passou=false
	if retirar:
		c.primeira_descarga=false
		if c.carga.is_empty():
			T.conta(e,c.aux)
			c.conferente=Patio.empregado(e,c.unidade,1,"conferente")
			fase(c,"Conferência")
	elif c.carga.size()>=tamanho(c):c.carregada=c.etapa;fase(c,"Validar manifesto")

static func notificar(s,e,c,final:bool):
	var num:=maxi(c.etapa,1)
	var chave:String=c.id+"-"+str(num)
	if not s.boletins.is_empty() and s.boletins[0].chave==chave:return
	var anterior:int=c.get("entregues_antes",0)
	var km:float=c.rodado-c.get("km_antes",0.0)
	var custo:=ratear(c.custo,num,c.viagens)
	var comb:=ratear(c.comb,num,c.viagens)
	var valor:=ratear(c.valor,num,c.viagens)
	var imposto:=ratear(c.trib,num,c.viagens)
	if final:
		valor+=c.bonus
		if c.estado!="Concluído":valor=0;imposto=0
	s.boletins.push_front({"chave":chave,"ct":c.id,"num":num,"final":final,"hora":e.tempo,"km":km,"q":c.entregue-anterior,"faltam":c.q-c.entregue,"bruto":valor,"comb":comb,"outros":custo-comb+c.multa,"tributo":imposto,"resultado":valor-custo-c.multa-imposto,"recebido":c.receita if final and not c.pg else 0,"aberto":c.receita if final and c.pg else 0})
	c.entregues_antes=c.entregue
	c.km_antes=c.rodado
	if s.boletins.size()>300:s.boletins.pop_back()

static func ratear(v:int,n:int,total:int)->int:
	return roundi(v*float(n)/total)-roundi(v*float(n-1)/total)

static func passo(s,e,c,dt:float):
	var u=e.pat.unidades[c.unidade]
	if c.estado!="Ativo" or c.id not in s.ativos:return
	if c.get("antecipado",false) and not c.get("adiantamento",0) and e.tempo>=c.inicio+3 and c.get("cliente_ok",true):
		c.adiantamento=c.valor
		e.caixa.contexto={"unidade":c.unidade,"ct":c.id}
		e.caixa.movimentar("Adiantamento "+c.id,c.valor)
	if c.fase=="Regularização":
		var falta:=Patio.minimo(e,c.unidade,c.arm)
		if not c.coleta and Patio.entrada(e,c.unidade,c).is_empty():falta.append("Recebimento")
		if not c.arm and not Patio.tem(e,c.unidade,Patio.tipo(e,c),"Expedição"):falta.append("Baia de expedição")
		if falta:c.bloqueio="Instale na loja • "+", ".join(falta);return
		iniciar_fluxo(e,c)
		c.inicio=e.tempo
	if e.tempo>c.inicio+c.prazo:
		fechar(s,e,c,"Prazo excedido")
		return
	if c.fase not in Patio.FILA:c.bloqueio=""
	if c.fase in ["Carregando","Descarregando","Conferência","Triagem","Aguardando saída","Validar manifesto","Estacionado"]:
		if not posto(e,c):c.bloqueio="Verifique a posição do veículo, equipe e baia";return
		if not c.externo and not frota_ok(e,c):c.bloqueio="Motorista ou veículo indisponível";return
	if c.fase=="Fechando":
		# Uma partida já autorizada não deve perder o despacho ao migrar.
		if c.get("autorizada",-1)==c.etapa and not c.has("pareceres") and c.get("legado60",false):T.registrar(e,c,-1)
		c.bloqueio=pendencia(e,c)
		if c.autorizada!=c.etapa or c.bloqueio!="":return
	if c.fase in Patio.MOVIMENTO or c.fase in ["Estacionado","Saída da filial"]:
		c.t+=dt*s.P62.ritmo_manobra(c)
	else:c.t+=dt
	match c.fase:
		"Preparação do cliente":
			if c.t<2.0:return
			if c.ids.is_empty():
				for j in c.q:volume(s,e,c)
			if c.has("fisico"):s.Dep.identificar(e,c)
			c.preparado=true
			# Remessa de terceiros. A referência não entra na série da transportadora.
			c.nota_cliente={"numero":"NF-CLI-"+c.id,"emitente":s.cfg.clientes[c.cliente].nome,"volumes":c.q}
			for id in c.ids:e.produtos.itens[id].nf=c.nota_cliente.numero
			if c.coleta:
				for id in c.ids:e.produtos.mover(id,"Aguardando coleta",e.tempo)
				fase(c,"Documentação")
			elif c.remessa:programar(e,c)
		"Envio programado","A caminho do galpão","Conferência","Triagem":recepcao(e,c,u,dt)
		"Separação":
			if c.aux<0:
				c.aux=Patio.empregado(e,c.unidade,2,"aux")
				if c.aux<0:c.aux=Patio.empregado(e,c.unidade,0,"aux")
			if not Patio.presente(e,c,"aux",0) and not Patio.presente(e,c,"aux",2):c.aux=-1;c.t=0;c.bloqueio="Auxiliar ou separador indisponível";return
			if not c.guardado or c.conferidos.size()!=c.q:return
			if c.t<(0.9 if c.get("agrupar",false) else (0.12 if e.pat.equipe[c.aux].cargo==2 else 0.25))/c.ritmo:return
			var id:int=c.ids[c.separados.size()]
			if id not in u.volume or id not in c.conferidos:return
			c.separados[id]=e.tempo
			e.produtos.mover(id,"Em separação",e.tempo)
			c.t=0
			if c.get("agrupar",false):Pal.montar(e,c,id)
			if c.separados.size()==c.q:
				T.conta(e,c.aux)
				c.aux=-1
				fase(c,"Conferir paletes" if c.get("agrupar",false) else "Documentação")
		"Conferir paletes":
			if not Patio.presente(e,c,"conferente",1):c.conferente=T.escolher(e,c.unidade,1)
			if c.conferente<0:c.t=0;c.bloqueio="Aguarde conferência dos paletes";return
			if c.t<1.1*c.paletes.size():return
			for p in c.paletes:
				p.filme=true
				p.estado="Conferido"
			if c.has("min62") and not c.has("fisico"):e.cia.P62.enderecar(e,u)
			T.conta(e,c.conferente)
			c.conferente=-1
			fase(c,"Mover paletes")
		"Mover paletes":Pal.mover(e,c,dt,false)
		"Expedição":
			if not c.get("fiscal_pronto",documentos(e,c)) or c.t<1:return
			if not c.coleta and not c.has("fisico"):
				if c.separados.size()!=c.q:return
				for id in c.ids:
					if id not in u.volume or id not in c.separados:return
				for id in c.ids:e.produtos.mover(id,"Aguardando expedição",e.tempo)
			fase(c,"Fila")
		"Documentação":
			if not T.manual(e,c.unidade) and s.pessoal(e,T.central(e,c.unidade,8),8) and not c.get("solicitado",false):emitir(s,e,c)
			if c.get("solicitado",false) and T.processar(e,c,dt):
				c.fiscal_pronto=true
				if c.arm or c.coleta:registrar_docs(e,c)
				fase(c,"Guarda" if c.arm else "Expedição")
		"Validar manifesto":
			if c.carregada!=c.etapa or c.carga.size()!=tamanho(c):c.bloqueio="Conferir carga antes de emitir";return
			if c.get("fiscal_pronto",false) and c.etapa not in c.get("manifestos",{}):
				if not T.processar(e,c,dt):return
				registrar_docs(e,c)
			if documentos(e,c):
				if c.has("manifestos"):
					c.manifestos[c.etapa]=c.carga.map(func(p):return p.id)
					if not c.has("validacoes"):c.validacoes={}
					c.validacoes[c.etapa]={"fiscal":c.get("emissor",-1),"hora":e.tempo,"placa":c.placa}
				fase(c,"Aguardando saída")
		"Guarda":
			if c.has("mudanca"):
				s.Dep.reorganizar(e,c,dt)
				return
			if c.guardado and documentos(e,c) and c.conferidos.size()==c.q and c.t>=c.get('guarda62',minf(c.prazo*0.68,35.0 if c.nivel==1 else 180.0)):
				for id in c.ids:
					if id not in u.volume:return
				c.guarda_ok=true
				if c.has('guarda62'):
					retirada(e,c)
					return
				for id in c.ids:c.recibos[id]=e.tempo
				for id in c.ids:
					u.volume.erase(id)
					e.produtos.finalizar(id,e.tempo)
				c.entregue=c.q
				fase(c,"Conciliação")
		"Retirada em trânsito","Devolvendo ao cliente":
			var r=c.remessa
			var ida:bool=c.fase=="Retirada em trânsito"
			var via=r.via if ida else r.saida
			if not via:return
			r.km=minf(e.mapa.distancia(via),r.km+dt*0.30)
			c.posicao=e.mapa.posicao(via,r.km)
			if r.km<e.mapa.distancia(via):return
			if ida:
				r.chegou=true
				fase(c,"Fila")
			elif c.posicao.distance_to(e.mapa.nos[r.origem])<0.01 and c.carga.size()==r.ids.size():
				for id in r.ids:
					if id in c.recibos or not c.carga.any(func(p):return p.id==id):return
				for id in r.ids:
					e.produtos.finalizar(id,e.tempo)
					c.recibos[id]=e.tempo
					c.entregue+=1
				c.carga.clear()
				if c.has("fisico"):
					for p in c.paletes:
						if p.ids[0] in r.ids:p.estado="Entregue";p.local="Cliente"
				if c.entregue<c.q:retirada(e,c)
				else:
					c.externo=false
					c.retirando=false
					c.retirada_ok=true
					fase(c,"Conciliação")
		"Separando retirada":
			if c.has("fisico"):
				if posto(e,c):s.Dep.retirar(e,c,dt)
				return
			if c.t<0.7/c.ritmo or not posto(e,c):return
			var r=c.remessa
			var id:int=r.ids[c.carga.size()]
			if id not in u.volume or id not in c.conferidos or id in c.recibos:return
			if not e.produtos.itens[id].has("vaga62"):return
			u.volume.erase(id)
			e.produtos.itens[id].erase("vaga62")
			c.separados[id]=e.tempo
			c.carga.append(Patio.lugar(e.frota.MODELOS[r.tipo],c,id))
			e.produtos.mover(id,"Retirada externa",e.tempo)
			c.t=0
			if c.carga.size()==r.ids.size():fase(c,"Ir à garagem")
		"Reservada":
			if c.t>=0.2:fase(c,c.proxima_fase)
		"Aproximação":
			if c.t>=e.frota.Manobra.VOLTA:
				estacionar(e,c)
				fase(c,"Estacionado")
		"Estacionado":
			if c.t>0.45:
				c.primeira_descarga=true
				fase(c,"Separando retirada" if c.get("retirando",false) else "Descarregando" if c.externo else ("Aguardando saída" if c.coleta else "Carregando"))
		"Carregando":
			if c.has("fisico"):s.Dep.retirar(e,c,dt)
			elif c.get("agrupar",false):Pal.mover(e,c,dt,true)
			else:manusear(e,c,u,false)
		"Aguardando saída":
			if c.t>0.3:
				c.bloqueio=pendencia(e,c,false)
				if c.bloqueio:
					if c.get("financeiro_id",-1)>=0:T.liberar(c)
					return
				if T.manual(e,c.unidade) or not T.tem_financeiro(e,c.unidade):
					if c.get("financeiro_id",-1)>=0:T.liberar(c)
					c.bloqueio="Confira as condições e autorize a saída ou contrate um analista financeiro"
					return
				if T.processar(e,c,dt,13):autorizar(c,e)
		"Fechando":
			if c.t>=e.frota.Manobra.PORTA+e.frota.Manobra.PARTIDA:
				c.partidas[c.etapa]={"instante":e.tempo,"baia":c.baia,"placa":c.placa,"financeiro":c.get("analista",-1),"ids":c.carga.map(func(p):return p.id)}
				for p in c.carga:e.produtos.mover(p.id,"Em transporte",e.tempo)
				Patio.liberar(c)
				c.km=0.0
				c.parcial=0.0
				if c.get("paradas62",[]):c.parcial=c.paradas62[0].km
				elif c.modo==2 and c.via.size()>1 and c.carga.size()>1:
					c.parcial=e.mapa.distancia(c.via.slice(0,maxi(1,floori(c.via.size()/2.0))))
					c.sobra=floori(c.carga.size()/2.0)
				fase(c,"Em rota")
		"Em rota","Retorno":
			var indo:bool=c.fase=="Em rota"
			if not frota_ok(e,c) or c.etapa not in c.partidas or (indo and not c.coleta and not c.carga):c.bloqueio="Verifique o veículo e o manifesto";return
			var via=c.via if indo else c.volta
			var dist:float=c.parcial if indo and c.parcial>0 else e.mapa.distancia(via)
			var velocidade:float=V.VELOCIDADE[Patio.tipo(e,c)]
			var trecho_km:float=c.km
			var limite:float=dist-c.km
			for tramo in via:
				if trecho_km<tramo[2]-0.00000001:
					var tipo_atlas:=int(Patio.tipo(e,c))
					var dia_atlas=e.mapa.Geo.data(e)
					if tramo.size()>6 and tramo[6] and trecho_km<0.0000001 and not e.mapa.Geo.permite(tramo[6],tipo_atlas,T.hora(e),dia_atlas,c.get("inflamavel",false) or c.get("explosiva",false)):
						c.bloqueio="Balsa • aguarde dia útil, das 00h às 08h"
						return
					velocidade*=e.mapa.Geo.ritmo(tramo,T.hora(e),dia_atlas,tipo_atlas,e.trafego.clima=="Chuva")
					if tramo.size()>6:limite=minf(limite,tramo[2]-trecho_km)
					break
				trecho_km-=tramo[2]
			var km:float=minf(dt*velocidade,limite)
			c.litros=maxf(0,c.litros-km/e.frota.MODELOS[Patio.tipo(e,c)][6])
			c.km+=km
			c.rodado+=km
			e.frota.carros[c.veiculo].km+=km
			c.posicao=e.mapa.posicao(via,c.km)
			if c.km>=dist-0.000001:
				if indo:c.chegada=c.etapa
				else:c.retorno=c.etapa
				fase(c,"Entrega" if indo else "Fila de retorno")
		"Entrega":
			if not chegou(e,c) or not documentos(e,c):c.bloqueio="Chegada ou comprovante pendente";return
			if c.outra>=0:
				if destino_pronto(e,c):
					c.primeira_descarga=true
					c.passou=false
					fase(c,"Descarga na filial")
				return
			if c.t>=0.32:
				c.t=0.0
				if c.coleta:
					if not embarcar(e,c,c.ids[c.entregue+c.carga.size()]):return
					if c.carga.size()<tamanho(c):return
					if c.has("fisico"):
						var num:=0
						for p in c.paletes:
							if p.viagem!=c.etapa:continue
							p.estado="A bordo"
							p.local=c.placa
							p.vaga=num
							num+=1
							for v in c.carga:
								if v.id in p.ids:v.palete=p.id
				else:
					if not c.carga:return
					var entregue_id:int=c.carga.back().id
					if entregue_id not in c.partidas[c.etapa].ids or entregue_id in c.recibos or entregue_id not in c.embarcados or entregue_id not in c.conferidos:return
					if not e.produtos.itens.has(entregue_id) or e.produtos.itens[entregue_id].local!="Em transporte":return
					if c.get("paradas62",[]):
						var stop=c.paradas62[c.entregue]
						if c.posicao.distance_to(e.mapa.nos[stop.no])>0.01:return
						e.produtos.itens[entregue_id].destino=stop.endereco
					if c.get("taxa62",0)>0:
						var evento:=Risco.entrega(e,c,entregue_id)
						if evento in ["Extravio","Avaria","Acidente","Endereço indisponível"]:
							c.carga.pop_back()
							e.produtos.mover(entregue_id,"Extravio definitivo" if evento=="Extravio" else "Devolução por "+evento,e.tempo)
							c.extravio=int(evento=="Extravio")
							c.avarias=int(evento in ["Avaria","Acidente"])
							fechar(s,e,c,evento)
							return
						elif evento!="Entregue":
							c.t=-8.0
							c.bloqueio=evento+" • reagendado"
							return
					var pacote=c.carga.pop_back()
					if pacote.has("palete"):
						for p in c.paletes:
							if p.id==pacote.palete and not c.carga.any(func(l):return l.get("palete","")==p.id):
								p.estado="Entregue"
								p.local=p.destino
					c.recibos[pacote.id]={"hora":e.tempo,"local":c.posicao,"viagem":c.etapa}
					e.produtos.finalizar(pacote.id,e.tempo)
					c.entregue+=1
					e.despachadas+=1
					if c.get("paradas62",[]):
						if c.entregue<c.q:
							c.parcial=c.paradas62[c.entregue].km
							fase(c,"Em rota")
							return
						c.parcial=0.0
					elif c.parcial>0 and c.carga.size()==c.sobra:
						c.parcial=0.0
						fase(c,"Em rota")
						return
					if not c.carga.is_empty():return
				c.km=0.0
				c.dest_baia=-1
				fase(c,"Retorno")
		"Descarga na filial":
			if chegou(e,c) and documentos(e,c) and destino_pronto(e,c):
				if c.has("fisico"):s.Dep.receber(e,c,dt)
				elif c.get("agrupar",false) and c.get("descarga_mecanica",false):Pal.mover(e,c,dt,false,true)
				else:transferir(e,c)
			else:c.t=maxf(0,c.t-dt)
		"Saída da filial":
			if c.t>=Patio.M.PORTA+Patio.M.PARTIDA:
				c.dest_baia=-1
				c.dest_aux=-1
				c.km=0.0
				fase(c,"Retorno")
		"Estacionando de volta":
			if c.t>=e.frota.Manobra.VOLTA and c.retorno==c.etapa:
				estacionar(e,c)
				c.primeira_descarga=true
				fase(c,"Descarregando" if c.coleta else "Retorno confirmado")
		"Descarregando":
			if c.has("fisico"):s.Dep.receber(e,c,dt)
			else:manusear(e,c,u,true)
		"Retorno confirmado":
			c.etapa+=1
			if c.entregue==c.q:fase(c,"Ir à garagem")
			else:
				notificar(s,e,c,false)
				fase(c,"Ir à garagem")
		"Recolhendo":
			if c.t>=e.frota.Manobra.PORTA+e.frota.Manobra.PARTIDA:
				Patio.liberar(c)
				if c.externo:
					if c.get("retirando",false):
						c.remessa.km=0.0
						fase(c,"Devolvendo ao cliente")
					elif c.entrada<c.q:programar(e,c)
					else:
						c.externo=false
						c.guardado=true
						fase(c,"Documentação" if c.arm or c.has("fisico") else "Separação")
				else:fase(c,"Conciliação" if c.entregue==c.q else "Fila")
		"Conciliação":
			if c.t>2:
				var risco:float=0.015 if c.nivel>=2 and not u.equip[6] else 0.0
				if not c.has("min62") and risco>0 and e.aleatorio.randf()<risco:
					if e.aleatorio.randf()<0.6:c.avarias=1
					else:c.extravio=1
				fechar(s,e,c)

static func fechar(s,e,c,motivo:="")->bool:
	if c.estado!="Ativo" or c.id not in s.ativos or s.encerrados.has(c.id):return false
	if motivo=="" and not completo(e,c):return false
	if motivo=="":
		if c.avarias:motivo="Avaria"
		elif c.extravio:motivo="Extravio"
		elif e.tempo>c.inicio+c.prazo:motivo="Prazo excedido"
		elif c.docs.is_empty() or e.caixa.dividas.any(func(d):return d.fiscal):motivo="Irregularidade fiscal"
	var ok:bool=motivo==""
	var u=e.pat.unidades[c.unidade]
	var a=s.clientes[c.cliente]
	var preco=s.cfg.economia
	var excelente:bool=ok and e.tempo-c.inicio<=0.78*c.prazo
	var ganho:int=roundi(c.valor*preco.bonus) if excelente else 0
	var provisao:int=e.fiscal_br.total(e.fiscal_br.calcular(e.caixa.mes))
	e.caixa.contexto={"unidade":c.unidade,"ct":c.id,"veiculo":c.veiculo}
	if ok:
		c.faturando=true
		var pago=e.caixa.faturar(c.id,c.valor+ganho,int(c.inter),c.pg)
		c.faturando=false
		if not pago:return false
	if c.has("fisico"):s.Dep.limpar(e,c,ok)
	s.encerrados[c.id]=true
	s.ativos.erase(c.id)
	if c.has("paletes"):Pal.liberar(c)
	if not ok:
		for p in c.get("paletes",[]):
			if p.estado not in ["Transferido","Entregue"]:
				p.estado="Devolvido"
				p.local="Cliente"
	if c.motorista>=0 and ok:T.conta(e,c.motorista)
	Patio.liberar(c)
	c.mao_id=-1
	u.ativo=""
	for outro in Patio.servicos(s,c.unidade):
		u.ativo=outro.id
		if outro.fase in ["Documentação","Aguardando saída"]:break
	if c.outra>=0:e.pat.unidades[c.outra].reserva=""
	c.motivo=motivo
	c.estado="Concluído" if ok else ("Cancelado" if motivo=="Rescisão" else "Malsucedido")
	c.fim=e.tempo
	c.bonus=ganho
	c.vence=e.caixa.dia+c.pg
	var antes:int=a.pontos
	var rep:int=e.pat.reputacao
	if ok:
		if c.inter:e.caixa.mes.icms+=c.valor+ganho
		c.receita=c.valor+ganho
		c.trib=maxi(0,e.fiscal_br.total(e.fiscal_br.calcular(e.caixa.mes))-provisao)
		c.xp=mini(int(s.cfg.faixas[c.cat][1]),roundi(c.prev*(1.08 if excelente else 1.0)))
		if c.get("noturna",false):c.xp+=ceili(c.xp*0.08)
		if c.has("min62") and c.modo==6:c.xp=0
		s.xp+=c.xp
		s.concluidos+=1
		s.faturamento+=c.receita
		u.receita+=c.receita
		if c.outra>=0:
			var retirada_local={"unidade":c.outra,"ids":c.ids.duplicate(),"ate":e.tempo+e.caixa.DIA}
			if c.has("fisico"):retirada_local.ct=c.id
			s.retiradas.append(retirada_local)
		a.pontos=mini(100,a.pontos+(13 if excelente else 9))
		a.ganhos+=1
		e.pat.reputacao=mini(100,rep+2)
		var nivel:int=s.cfg.niveis.filter(func(v):return s.xp>=v[0]).size()
		if nivel>s.nivel:
			s.nivel=nivel
			c.novo62=s.cfg.niveis[nivel-1][2]
			s.historico.append(e.caixa.data()+" • "+s.cfg.niveis[nivel-1][1])
		if antes<40 and a.pontos>=40:
			var novo:int=(c.cliente+1)%s.clientes.size()
			Mercado.gerar(s,e,novo,s.cfg.clientes[novo].modos[0],"Indicação de "+s.cfg.clientes[c.cliente].nome)
		if s.tutorial_fim==0:s.tutorial_fim=1
	else:
		if c.get("adiantamento",0):e.despesas("Estorno "+c.id,c.adiantamento,false,true)
		c.multa=roundi(c.valor*preco.multa)
		e.despesas("Multa "+c.id,c.multa,true,true)
		a.pontos=maxi(0,antes-15)
		e.pat.reputacao=maxi(0,rep-6)
		s.falhas+=1
		for id in c.ids:
			u.volume.erase(id)
			if c.outra>=0:e.pat.unidades[c.outra].volume.erase(id)
			if e.produtos.itens.has(id) and id not in c.get("recibos",{}) and c.get("avaliados",{}).get(id,"") not in ["Extravio","Avaria","Acidente"]:e.produtos.mover(id,"Devolução ao cliente",e.tempo)
		c.carga.clear()
	for d in e.fiscal_br.docs:
		if d.numero in c.docs:d.estado="Encerrado" if ok else "Cancelado"
	c.delta=a.pontos-antes
	c.rep=e.pat.reputacao-rep
	c.resultado=c.receita-c.custo-c.multa-c.get("perda62",0)-(c.trib if ok else 0)
	e.caixa.contexto={"unidade":e.unidade}
	if ok and c.veiculo>=0 and c.etapa>0:notificar(s,e,c,true)
	c.via=[]
	c.volta=[]
	a.hist.push_front(c.id)
	s.historico.append(e.caixa.data()+" • "+c.id+" • "+c.estado+" • "+str(c.xp)+" XP")
	e.avisar(c.id+" • "+c.estado+" • "+str(c.xp)+" XP"+(" • "+c.novo62 if c.has("novo62") else ""))
	e.saldo=e.caixa.saldo
	return true

static func renovar(s,e,c):
	if c.estado!="Concluído" or c.renovou or s.clientes[c.cliente].pontos<20:return
	c.renovou=true
	Mercado.gerar(s,e,c.cliente,c.modo,"Renovação "+c.id)


static func iniciar_fluxo(e,c):
	c.merge({"descarga_mecanica":true,"cliente_ok":true,"fiscal_id":-1,"manifestos":{},"paletes":[],"paleteiro":-1,"transporte":{},"maquina":"","estoquista":-1,"externo":not c.coleta,"preparado":false,"guardado":false,"conferidos":{},"separados":{},"embarcados":{},"recibos":{},"pendentes":[],"partidas":{},"carregada":-1,"autorizada":-1,"retorno":-1,"bloqueio":"","chegada":-1,"guarda_ok":false,"passou":false,"faturando":false,"eixo":-1,"estacionado":false,"litros":0.0,"placa_doca":"","dest_baia":-1,"dest_aux":-1,"conferente":-1,"remessa":{}},true)
	c.fase="Preparação do cliente"
	c.alvo_via=c.via.back()[1] if c.via else -1
	if c.externo:
		c.remessa=Patio.entrada(e,c.unidade,c)
		if c.remessa:
			var extra:float=ceili(float(c.q)/c.remessa.cap)*(17+e.mapa.distancia(c.remessa.via)/0.30)+c.q*1.48+9
			if c.has("guarda62"):
				var r=c.remessa
				var volta=e.mapa.viagem(e,r.destino,r.origem,r.tipo)
				extra+=ceili(float(c.q)/r.cap)*(17+(e.mapa.distancia(r.via)+e.mapa.distancia(volta))/0.30)
			c.prazo+=ceili(extra)
	if c.veiculo>=0:
		c.placa=e.frota.carros[c.veiculo].placa
		c.litros=c.dist/e.frota.MODELOS[e.frota.carros[c.veiculo].tipo][6]
	c.prazo+=c.viagens*12
	if c.outra>=0:c.prazo+=ceili(c.q*Patio.DURACAO[Patio.tipo(e,c)])
	if c.get("agrupar",false):
		var lotes:int=ceili(float(c.q)/maxi(1,Pal.limite(c,e.frota.MODELOS[Patio.tipo(e,c)])))+c.viagens
		c.prazo+=lotes*(42 if c.outra>=0 else 24)

static func documentos(e,c)->bool:
	var exigidos:=Array(c.fiscal.split(" + "))
	if c.docs.size()!=exigidos.size():return false
	for numero in c.docs:
		var encontrado:=false
		for d in e.fiscal_br.docs:
			if d.numero==numero and d.tipo in exigidos and d.contrato==c.id and d.estado=="Autorizado" and d.quantidade==c.q and (c.arm or d.placa==c.placa):
				exigidos.erase(d.tipo)
				encontrado=true
				break
		if not encontrado:return false
	return true

static func posto(e,c)->bool:
	if not Patio.alinhado(e,c) or not Patio.presente(e,c,"aux",0):return false
	if c.operador>=0 and (not e.pat.unidades[c.unidade].equip[3] or not Patio.presente(e,c,"operador",3)):return false
	if c.modo in [7,8,10] and not c.get("agrupar",false) and c.operador<0:return false
	return Patio.minimo(e,c.unidade,c.arm).is_empty()

static func frota_ok(e,c)->bool:
	if c.veiculo<0 or c.veiculo>=e.frota.carros.size():return false
	var v=e.frota.carros[c.veiculo]
	return V.contratado(v) and v.unidade==c.unidade and v.placa==c.placa and v.estado>=20 and not v.roubado and Patio.presente(e,c,"motorista",V.condutor(v.tipo))

static func pendencia(e,c,exigir_financeiro:=true)->String:
	var bloqueio:=T.condicoes(e,c,exigir_financeiro)
	if bloqueio:return bloqueio
	if c.externo or c.arm or c.id not in e.cia.ativos or c.estado!="Ativo":return "Veículo próprio ainda não designado"
	if not frota_ok(e,c):return "Verifique o veículo ou o motorista da unidade"
	if not posto(e,c):return "Veículo fora da baia ou equipe indisponível"
	if e.tempo>c.inicio+c.prazo:return "Prazo excedido"
	if c.uso!="Expedição" or c.mao_id>=0:return "Carregamento pendente"
	if not c.get("cliente_ok",true):return "Documentação do cliente pendente"
	if c.has("nota_cliente") and (c.nota_cliente.get("volumes",-1)!=c.q or not c.nota_cliente.get("numero","")):return "Nota do cliente divergente"
	if not documentos(e,c) or e.caixa.dividas.any(func(d):return d.fiscal):return "Documentação ou tributos pendentes"
	if not c.via or not c.volta or c.via.back()[1]!=c.alvo_via or c.via[0][0]!=e.mapa.cd[c.unidade].no or c.volta[0][0]!=c.via.back()[1] or c.volta.back()[1]!=c.via[0][0]:return "Rota inválida"
	var m=e.frota.MODELOS[Patio.tipo(e,c)]
	if c.litros+0.00001<(e.mapa.distancia(c.via)+e.mapa.distancia(c.volta))/m[6]:return "Combustível reservado insuficiente"
	if c.has("manifestos") and not c.coleta and c.manifestos.get(c.etapa,[])!=c.carga.map(func(p):return p.id):return "Manifesto divergente"
	if c.get("agrupar",false):
		var erro:=Pal.validar(e,c,Patio.tipo(e,c))
		if erro:return erro
	if c.coleta:return "" if c.carga.is_empty() and c.preparado and c.ids.size()==c.q and c.entregue<c.q else "Coleta inválida"
	if not c.carga or c.carga.size()!=tamanho(c) or c.carregada!=c.etapa:return "Espere concluir a carga"
	var kg:=0.0
	var m3:=0.0
	var vistos:={}
	for p in c.carga:
		var v=e.produtos.itens.get(p.id,{})
		if v.is_empty() or v.contrato!=c.id or v.local!="Embarcado" or p.id in vistos or p.id in e.pat.unidades[c.unidade].volume:return "Custódia da carga inválida"
		if c.embarcados.get(p.id,-1)!=c.etapa or p.id not in c.separados or p.id not in c.conferidos or p.id in c.recibos:return "Conferência incompleta"
		if Patio.cabe(m,v)==0:return "Dimensões incompatíveis"
		vistos[p.id]=true
		kg+=v.kg
		m3+=v.m3
	if kg>m[2] or m3>m[3]*m[4]*m[5] or c.carga.size()>Patio.cabe(m,c):return "Sobrecarga"
	return ""

static func chegou(e,c)->bool:
	if c.etapa not in c.partidas or c.chegada!=c.etapa or not c.via or c.via.back()[1]!=c.alvo_via or not frota_ok(e,c):return false
	var alvo:float=c.parcial if c.parcial>0 else e.mapa.distancia(c.via)
	return absf(c.km-alvo)<0.0001 and c.posicao.distance_to(e.mapa.posicao(c.via,alvo))<0.01

static func completo(e,c)->bool:
	if c.fase!="Conciliação" or c.entregue!=c.q or c.carga or c.t<2 or c.mao_id>=0 or c.externo or c.pendentes or c.baia>=0:return false
	if c.get("recibos",{}).size()!=c.q or c.ids.size()!=c.q or not documentos(e,c):return false
	if c.arm:
		if c.has("guarda62") and not c.get("retirada_ok",false):return false
		if not c.guarda_ok or not c.guardado:return false
	elif c.etapa!=c.viagens or c.partidas.size()!=c.viagens or c.embarcados.size()!=c.q or c.retorno!=c.etapa-1:return false
	if c.conferidos.size()!=c.q:return false
	for id in c.ids:
		if id not in c.recibos or id not in c.conferidos or not e.produtos.itens.has(id):return false
		var v=e.produtos.itens[id]
		if v.contrato!=c.id or v.local not in ["Entregue","Transferido"]:return false
		if not c.arm and (id not in c.embarcados or c.embarcados[id] not in c.partidas):return false
	return true

static func programar(e,c):
	var r=c.remessa
	r.ordem+=1
	r.placa="EX-%03d-%02d"%[int(c.id.right(5)),r.ordem]
	r.empresa=e.cia.cfg.clientes[c.cliente].nome
	r.ids=c.ids.slice(c.entrada,mini(c.q,c.entrada+r.cap))
	if c.has("fisico"):
		for p in c.paletes:
			if p.inicio==c.entrada:r.ids=p.ids.duplicate();break
	r.km=0.0
	r.chegou=false
	r.eta=e.tempo+2.0+e.mapa.distancia(r.via)/0.30
	c.posicao=e.mapa.nos[r.origem]
	fase(c,"Envio programado")

static func recepcao(e,c,u,dt):
	var r=c.remessa
	match c.fase:
		"Envio programado":
			if c.t<2:return
			if c.carga or not r.ids:return
			for id in r.ids:
				if e.produtos.itens[id].local!="Aguardando envio":return
			for id in r.ids:
				var slot=Patio.lugar(e.frota.MODELOS[r.tipo],c,id)
				if c.has("fisico"):
					slot.palete=e.produtos.itens[id].palete
					for p in c.paletes:
						if p.id==slot.palete:p.estado="A bordo";p.local=r.placa
				c.carga.append(slot)
				e.produtos.mover(id,"Em trânsito • "+r.placa,e.tempo)
			fase(c,"A caminho do galpão")
		"A caminho do galpão":
			r.km=minf(e.mapa.distancia(r.via),r.km+dt*0.30)
			c.posicao=e.mapa.posicao(r.via,r.km)
			if r.km>=e.mapa.distancia(r.via) and c.posicao.distance_to(e.mapa.nos[r.destino])<0.01:
				r.chegou=true
				for id in r.ids:e.produtos.mover(id,"Aguardando descarga",e.tempo)
				fase(c,"Fila")
		"Conferência":
			if not posto(e,c) or (c.carga and not (c.has("fisico") and c.coleta)) or not c.pendentes:return
			if c.conferente>=0 and not Patio.presente(e,c,"conferente",1):c.conferente=-1
			if c.conferente<0:c.conferente=T.escolher(e,c.unidade,1)
			if c.conferente<0 and T.apto(e.pat.equipe[c.aux],1):c.conferente=c.aux
			if c.conferente<0:c.bloqueio="Conferente indisponível";c.t=0;return
			if c.t<(1.15 if c.conferente>=0 else 1.65)/c.ritmo:return
			if c.externo and (not r.chegou or c.pendentes.size()!=r.ids.size()):return
			if not c.has("fisico") and u.volume.size()+c.pendentes.size()>e.cia.capacidade(u):c.bloqueio="Estoque sem espaço disponível";return
			for id in c.pendentes:
				if id in u.volume or id in c.conferidos or e.produtos.itens[id].local!="Aguardando conferência":return
			for id in c.pendentes:
				if not c.has("fisico"):u.volume.append(id)
				c.entrada+=1
				c.conferidos[id]=e.tempo
				e.produtos.mover(id,"Triagem",e.tempo)
			if c.has("min62") and not c.has("fisico"):e.cia.P62.enderecar(e,u)
			T.conta(e,c.conferente)
			c.conferente=-1
			fase(c,"Triagem")
		"Triagem":
			if c.has("fisico") and not c.coleta:e.cia.Dep.guardar(e,c,dt);return
			if c.get("estoquista",-1)<0:c.estoquista=T.escolher(e,c.unidade,12)
			if c.estoquista<0 and T.apto(e.pat.equipe[c.aux],12):c.estoquista=c.aux
			if c.estoquista<0 or not Patio.presente(e,c,"estoquista",12):c.estoquista=-1;c.t=0;c.bloqueio="Aguarde um estoquista";return
			if not posto(e,c) or c.t<1.5/c.ritmo:return
			T.conta(e,c.estoquista)
			c.estoquista=-1
			for id in c.pendentes:
				if not c.has("fisico"):e.produtos.mover(id,"Armazenada",e.tempo)
				if c.coleta:
					u.volume.erase(id)
					e.produtos.finalizar(id,e.tempo)
					c.recibos[id]=e.tempo
					c.entregue+=1
			if c.has("fisico") and c.coleta:
				for p in c.paletes:
					if p.ids[0] in c.pendentes:p.estado="Entregue";p.local="Recebimento"
			c.pendentes=[]
			if c.externo:
				r.recebidos=c.entrada
				fase(c,"Ir à garagem")
			elif c.carga and c.has("fisico"):fase(c,"Descarregando")
			else:fase(c,"Retorno confirmado")


static func estacionar(e,c):
	var p:=Patio.M.patio(Patio.tipo(e,c),c.fase,c.t,c.baia)
	c.estacionado=p.traseira.distance_to(Vector2(c.baia,142))<0.01 and p.angulo<0.001
	c.eixo=roundi(p.traseira.x)
	c.placa_doca=Patio.placa(e,c)

static func destino_pronto(e,c)->bool:
	var u=e.pat.unidades[c.outra]
	if not Patio.minimo(e,c.outra,true).is_empty() or u.reserva!=c.id or (not c.has("fisico") and c.carga and not c.passou and u.volume.size()>=e.cia.capacidade(u)):c.bloqueio="Destino sem capacidade de receber";return false
	if c.dest_aux<0 or not e.pat.equipe[c.dest_aux].vivo or e.pat.equipe[c.dest_aux].afastado:
		c.dest_aux=Patio.empregado(e,c.outra,0,"aux")
	if c.dest_aux<0:c.bloqueio="Aguarde o auxiliar na filial";return false
	if c.dest_baia<0:
		for d in Patio.locais(e,c.outra):
			if Patio.permite(d,Patio.tipo(e,c),"Recebimento") and d.estado=="Disponível":
				if not c.has("fisico") and c.get("agrupar",false) and c.get("descarga_mecanica",false) and not Pal.caminho(u,d.cel,Pal.zona(u,16)):continue
				c.dest_baia=d.x
				c.dest_inicio=e.tempo
				break
		if c.dest_baia<0:c.bloqueio="Aguarde a doca de destino";return false
	for d in Patio.locais(e,c.outra):
		if d.x==c.dest_baia and d.ct==c.id and Patio.permite(d,Patio.tipo(e,c),"Recebimento"):
			if (e.tempo-c.dest_inicio)*e.cia.P62.ritmo_manobra(c)<Patio.M.VOLTA:return false
			var p:=Patio.M.patio(Patio.tipo(e,c),"Aproximação",Patio.M.VOLTA,d.x)
			return p.traseira.distance_to(Vector2(d.x,142))<0.01
	return false

static func transferir(e,c):
	var progresso:float=c.t/Patio.segundos(e,c)
	if progresso>=0.24 and c.mao_id<0 and not c.passou:
		if not c.carga:return
		var id:int=c.carga.back().id
		if id not in c.partidas[c.etapa].ids or id in c.recibos or id not in c.conferidos or id not in c.embarcados or e.produtos.itens[id].local!="Em transporte":return
		c.mao_id=c.carga.pop_back().id
		e.produtos.mover(id,"Descarga na filial",e.tempo)
	if progresso>=0.90 and c.mao_id>=0:
		var id:int=c.mao_id
		var u=e.pat.unidades[c.outra]
		if id in u.volume or id in c.recibos or e.produtos.itens[id].local!="Descarga na filial":return
		u.volume.append(id)
		e.produtos.itens[id].unidade=c.outra
		e.produtos.mover(id,"Transferido",e.tempo)
		c.recibos[id]={"hora":e.tempo,"local":c.posicao,"viagem":c.etapa,"baia":c.dest_baia,"auxiliar":c.dest_aux}
		c.mao_id=-1
		c.passou=true
		c.entregue+=1
		e.despachadas+=1
	if progresso>=1.0 and c.passou:
		c.t=0
		c.passou=false
		c.primeira_descarga=false
		if not c.carga:fase(c,"Saída da filial")


static func retirada(e,c):
	c.retirando=true
	c.externo=true
	programar(e,c)
	var r=c.remessa
	r.ids=c.ids.slice(c.entregue,mini(c.q,c.entregue+r.cap))
	r.saida=e.mapa.viagem(e,r.destino,r.origem,r.tipo)
	fase(c,"Retirada em trânsito")
