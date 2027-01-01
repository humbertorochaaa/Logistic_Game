extends RefCounted
## O progresso automático depende dos objetos da carreira e das telas visitadas.
const P=preload("res://src/patio.gd")
const TITULOS=["Primeiros passos","Escolha do galpão","A unidade vazia","Instale o estoque","Monte uma equipe","Escolha o veículo","Primeiro contrato","Consulte os recebimentos","Acompanhe a chegada","Receba o veículo externo","Confira os volumes","Prepare a expedição","Acompanhe a carga","Acompanhe a viagem","Entenda o caixa","Confira o contrato","Conheça os tributos","Expanda a empresa"]
const AULAS=[
["Sua transportadora começa na Baixada com o capital escolhido. Faça uma entrega local para crescer.","Arraste o mapa ou o galpão. Use a roda para ampliar e Home para centralizar o galpão.","No alto, consulte o caixa e o calendário. Espaço pausa o jogo. Use 1, 2 ou 4 para mudar a velocidade."],
["Compare metragem e acesso viário. Macuco fica em Santos. A Náutica fica em São Vicente.","O aluguel preserva capital de giro e exige caução de um mês. Na compra, o imóvel entra no patrimônio.","Reserve dinheiro para um auxiliar, um motorista, uma prateleira e um utilitário."],
["A entrega é vazia. Abra a Loja com L. O piso verde aceita o item selecionado.","As duas últimas fileiras ficam perto da rua. Guarde espaço para o acesso da equipe e as docas.","Clique numa peça instalada para movê-la, substituir ou vender. Esc cancela a seleção."],
["Escolha Prateleira e clique no piso livre. Uma peça comporta 16 volumes. O porta-paletes comporta 64.","Instale docas na borda da rua. Uma baia de moto ocupa uma célula. Use a doca para os demais veículos.","Instale Triagem, Bancada, Expedição, Computador (estação completa). Preserve corredores."],
["Contrate auxiliar, motorista e assistente fiscal. Para paletes, inclua um operador habilitado.","A admissão custa 10% do salário. Confira o salário mensal antes de confirmar.","O auxiliar movimenta os volumes. Para outra viagem simultânea, tenha outro veículo e motorista."],
["Compre um utilitário de oito volumes ou financie. Financiamento tem entrada de 30% e dez parcelas.","Confira o limite de peso. Uma moto leva uma caixa pequena. Prefira a proposta de malote para começar.","O sistema vincula um motorista livre ao contrato. Na Frota, alterne a preferência de veículo."],
["Procure ViaMar Express em Santos ou Maré Boa em São Vicente. Escolha um serviço local de transporte.","Compare o prazo com o número de viagens. A margem já desconta custos diretos e tributos previstos.","Aceitar reserva o veículo e debita os custos da operação. Bloqueados mostra as exigências em falta."],
["Em Operação, abra Recebimentos para ver o envio do cliente.","Confira os volumes, o peso e a previsão de chegada. A placa EX identifica o veículo externo.","Clique em Acompanhar para voltar ao galpão e selecionar o contrato."],
["O veículo parte do cliente com as encomendas. Siga o trajeto pelo mapa.","Na chegada, o veículo entra na fila. Uma doca livre e compatível permite a aproximação.","Na coleta, sua própria equipe busca a carga e retorna à unidade."],
["Em Docas e fila, escolha Misto para receber e expedir na mesma baia.","O auxiliar só descarrega depois que o veículo estaciona. Aumente o zoom para ver a transferência.","A carga só entra no estoque após a conferência. Não despache antes de separar os pedidos."],
["Acompanhe recebimento, conferência e triagem. Cada volume recebe identificação única.","A equipe separa a carga por contrato. Os volumes aguardam o despacho na unidade.","Em coletas, o veículo parte vazio e traz os volumes do cliente. A guarda dispensa veículo."],
["Confira a unidade e o veículo em Operação. O manifesto seleciona automaticamente as caixas do contrato.","O fiscal assume a emissão. Com um analista financeiro, a saída também é automática. Uma dívida fiscal bloqueia a emissão.","A fila prioriza prazo, retorno e serviços urgentes. Libere uma baia em Operação se necessário."],
["Aguarde a manobra de ré. Use a roda do mouse sobre a baia para ver o manuseio detalhado.","A carroceria muda durante a carga. Na moto, a tampa abre e fecha. O contador segue o inventário.","O despacho manual pede autorização antes da saída. O automático também emite os documentos."],
["Sem financeiro, autorize a saída na barra. Pressione M. Ative Seguir veículo para acompanhar a viagem.","Confira o progresso em Operação. Um analista financeiro assume a validação de cada viagem.","No retorno, o veículo volta à unidade. A conciliação verifica prazo, integridade e documentos."],
["Clique no saldo e abra Rotas. Os custos da viagem foram debitados ao aceitar a proposta.","Faturamento é o valor contratado com bônus. Lucro desconta custos e impostos. Caixa é o saldo disponível.","D+ indica dias até o recebimento. Acompanhe a liquidação no extrato. Cada contrato só fatura uma vez."],
["Abra Contratos e veja Concluídos. Compare entregas, margem, bônus e experiência.","Só o ciclo completo concede XP. A entrega de uma caixa ou a volta de um veículo não gera XP.","Confira a reputação em Clientes. Com confiança suficiente, você pode renovar um contrato."],
["Abra Fiscal e confira o documento e a provisão do mês. A simulação não emite documentos reais.","Provisão é uma estimativa. O fechamento calcula o tributo e paga o que o caixa permitir.","Em Fechamento, confira o mês anterior. Regularize pendências na Central Financeira."],
["Compare imóveis e monte outra filial. Cada unidade mantém equipe, estoque, veículos e docas próprios.","Use Tab para alternar as unidades. Abra a Loja e deixe a frente de cada doca livre.","Mais docas e auxiliares permitem cargas em paralelo. Em Operação, alterne entre contratos."]]
const TELAS=["Mapa","Imóveis","","Loja","Equipe","Frota","Contratos","Recebimentos","Mapa","","","Operação","","Mapa","Financeiro","Contratos","Fiscal","Imóveis"]
static func nivel(e)->int:
	var s=e.cia
	var g=s.guia5
	if s.concluidos:
		if not g.get("fin",false):return 14
		if not g.get("hist",false):return 15
		if not g.get("fiscal",false):return 16
		return 18 if g.get("expansao",false) or e.pat.unidades.size()>1 else 17
	if e.unidade<0:return 1 if g.get("mapa",false) else 0
	var i:int=e.unidade
	var u=e.pat.unidades[i]
	var c=s.atual(e)
	if not c.is_empty():
		match c.fase:
			"Preparação do cliente","Envio programado","Regularização":return 7
			"A caminho do galpão":return 8
			"Conferência","Triagem","Separação":return 10
			"Documentação","Guarda","Expedição":return 11
			"Fila","Reservada","Aproximação","Estacionado","Carregando","Descarregando":return 9 if c.externo else 12
			_:return 10 if c.externo else 13
	if not s.capacidade(u):return 3 if g.get("loja",false) else 2
	if not (u.equip[16] and u.equip[10] and u.equip[17] and (u.equip[0] or u.equip[15])):return 3
	if not (u.equip[5]):return 3
	if not s.pessoal(e,i,0) or not (s.pessoal(e,i,4) or s.pessoal(e,i,11)) or not s.pessoal(e,i,8):return 4
	if not e.frota.carros.any(func(v):return v.unidade==i):return 5
	return 6

static func meta(h)->Array:
	var e=h.op
	var i:int=e.unidade
	var s=e.cia
	if h.pausado:return ["Jogo pausado. Retome o relógio para a operação avançar.","pausa","Retomar","pausa"]
	if i<0:
		if h.menu=="Imóveis":
			var livre:bool=h.im<e.mapa.cd.size() and not e.mapa.cd[h.im].bloqueado and e.mapa.cd[h.im].status!="Ocupado"
			if not livre:return ["Imóvel indisponível. Veja o Macuco ou a Náutica.","im4_0","Macuco","im4_0"]
			return ["Compare o acesso e a área. Alugue para preservar o capital de giro.","alugar4","Comparar","guia5"]
		if nivel(e)==0:return ["Arraste o mapa, use + para ampliar e compare os imóveis.","mapamais","Ver imóveis","catalogo"]
		return ["Escolha um imóvel para abrir sua primeira unidade.","catalogo","Ver imóveis","catalogo"]
	var u=e.pat.unidades[i]
	var c=s.atual(e)
	var atividades:=P.servicos(s,i)
	if e.caixa.dividas.any(func(d):return d.fiscal):
		return ["Dívida tributária pendente. Quite ou negocie o saldo.","caixa5","Financeiro","caixa5"]
	for a in atividades:
		if a.id!=u.ativo and a.fase in ["Documentação","Aguardando saída"] and c.get("fase") not in ["Documentação","Aguardando saída"]:
			return [a.id+" aguarda uma ação em "+e.mapa.cd[i].bairro+".","proxct","Selecionar","foco5_"+a.id]
	if not c.is_empty():
		var resta:=int(c.prazo+c.inicio-e.tempo)
		var pre:="Faltam %d s! "%resta if resta<35 else ""
		if c.fase=="Regularização":return [c.bloqueio if c.bloqueio else "Regularize a unidade para reagendar a carga.","pronto51","Prontidão","pronto51"]
		if c.bloqueio:
			if "inanceir" in c.bloqueio or "suspensa" in c.bloqueio or "janela" in c.bloqueio:return [c.bloqueio,"painel60","Automação","painel60"]
			if "otorista" in c.bloqueio or "uxiliar" in c.bloqueio or "quipe" in c.bloqueio:return [c.bloqueio,"sec3","Equipe","sec3"]
			if "stoque" in c.bloqueio:return [c.bloqueio,"pronto51","Prontidão","pronto51"]
			if "perador" in c.bloqueio:return [c.bloqueio,"tarefas51","Ver equipe","tarefas51"]
			if "omputador" in c.bloqueio or "quipamento" in c.bloqueio:return [c.bloqueio,"sec2","Ver loja","sec2"]
			if "ocument" in c.bloqueio or "iscal" in c.bloqueio:return [c.bloqueio,"sec10","Fiscal","sec10"]
			return [c.bloqueio,"baias5","Docas e fila","baias5"]
		if c.fase=="Documentação" and c.get("solicitado",false):return ["O fiscal prepara "+c.fiscal+". Aguarde a conferência.","tarefas51","Ver equipe","tarefas51"]
		if c.fase in ["Mover paletes","Validar manifesto","Conferir paletes"]:return [c.fase+" • acompanhe a equipe no galpão.","galpao4","Ver galpão","galpao4"]
		if c.externo:
			if c.fase in ["Preparação do cliente","Envio programado"]:
				if h.menu=="Recebimentos":return ["Confira a previsão e a placa do cliente.","chegada51_"+c.id,"Acompanhar","chegada51_"+c.id]
				return ["O cliente prepara a carga. Consulte a agenda de recebimentos.","agenda51","Recebimentos","agenda51"]
			if c.fase=="A caminho do galpão":return ["Acompanhe "+c.remessa.placa+" a caminho do galpão.","vermapa","Seguir","seguir5"]
			if c.fase=="Descarregando":return ["A equipe descarrega "+c.remessa.placa+". A conferência vem a seguir.","+","Ver baia","focobaia"]
		match c.fase:
			"Documentação":return [pre+"Conferência concluída. Solicite "+c.fiscal+" ao fiscal.","agir","Operação","sec0"]
			"Aguardando saída":
				if not P.Turno.manual(e,i) and P.Turno.tem_financeiro(e,i):return ["Financeiro em análise. A equipe libera a viagem.","painel60","Automação","painel60"]
				return [pre+"Carga liberada. Autorize a saída e pressione M para seguir.","agir","Operação","sec0"]
			"Fila","Fila de retorno":
				var t:int=P.tipo(e,c)
				var vagas=P.locais(e,i).filter(func(d):return P.permite(d,t,P.uso(c)) and d.estado=="Disponível")
				if not vagas:return [pre+"Sem baia livre. Confira ocupação, bloqueio ou manutenção.","baias5","Ver baias","baias5"]
				if P.empregado(e,i,0,"aux")<0:return [pre+"Auxiliares ocupados. Aguarde ou contrate mais um.","sec3","Equipe","sec3"]
				return [pre+"Aguarde o corredor de manobra ficar livre.","baias5","Ver fila","baias5"]
			"Carregando","Descarregando":
				return [pre+"%s  •  %d a bordo de %s. Use a roda para zoom."%[c.fase,c.carga.size(),c.modelo],"+","Ver baia","focobaia"]
			"Em rota","Retorno","Entrega","Fechando","Saída autorizada":
				return [pre+"Acompanhe o veículo e as entregas confirmadas pelo mapa.","seguir" if h.menu=="Mapa" else "vermapa","Seguir","seguir5"]
			_:return [pre+c.fase+" em andamento. Aguarde a equipe concluir.","galpao4","Ver galpão","galpao4"]
	for id in s.ativos:
		var outro=s.ofertas[id]
		if outro.unidade!=i and outro.fase in ["Documentação","Aguardando saída"]:
			return [e.mapa.cd[outro.unidade].bairro+"    •    "+outro.id+"    •    "+outro.fase,"unidades","Ir à unidade","alerta5_"+id]
	if s.concluidos and nivel(e)<18:
		return [["Abra o saldo e confira o resultado da viagem.","caixa5","Financeiro","caixa5"],["Confira a conclusão e o XP do primeiro contrato.","filtro2","Contratos","hist5"],["Confira a provisão e os documentos na aba Fiscal.","sec10","Fiscal","sec10"],["Compare um segundo imóvel. Tab alterna as unidades.","unidades","Imóveis","sec1"]][nivel(e)-14]
	if s.capacidade(u)==0:
		if h.menu=="Loja":
			if h.mapa.escolha==11:return ["Clique no piso verde. Reserve a última fileira para as docas.","","Posicionar","guia5"]
			return ["Selecione Prateleira. A compra ocorre ao posicionar.","peca11","Selecionar","peca11"]
		return ["A unidade está vazia. Instale uma prateleira na Loja.","loja","Abrir loja","sec2"]
	for k in [16,10,17,0,5]:
		if u.equip[k] or (k==0 and u.equip[15]):continue
		var nome:String={16:"Triagem",10:"Bancada",17:"Expedição",0:"Doca",5:"Computador",7:"Sistema fiscal"}[k]
		if h.menu=="Loja":
			if h.mapa.escolha==k:return ["Instale "+nome+(" na última fileira." if k==0 else " no piso verde."),"","Posicionar","guia5"]
			return ["Selecione "+nome+" para estruturar a unidade.","peca"+str(k),"Selecionar","peca"+str(k)]
		return ["Instale "+nome+" para operar o galpão.","loja","Loja","sec2"]
	for k in [0,4,8]:
		if k==4 and s.pessoal(e,i,11):continue
		if not s.pessoal(e,i,k):return ["Contrate um "+e.pat.CARGOS[k].to_lower()+" para esta unidade.","admitir4_"+str(k),"Ver equipe","sec3"]
	if not e.frota.carros.any(func(v):return v.unidade==i):return ["Adquira um veículo. O utilitário leva oito volumes.","avista1","Ver frota","sec4"]
	if s.capacidade(u)<=u.volume.size():return ["Estoque cheio. Instale uma prateleira ou aguarde a retirada.","loja","Abrir loja","sec2"]
	if h.menu=="Contratos" and h.filtro==3:return ["Confira as exigências em vermelho ou escolha outra oferta.","filtro0","Disponíveis","filtro0"]
	if h.menu=="Contratos" and h.filtro==0 and not h.ids4:return ["Sem oferta compatível. Confira as exigências e a preferência de frota.","bloqueados","Exigências","bloqueados"]
	return ["Compare margem e prazo. Escolha um transporte local.","aceitar4" if h.menu=="Contratos" else "sec5","Contratos","sec5"]

