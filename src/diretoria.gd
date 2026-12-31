extends "res://src/central.gd"
## Painel da carreira. O turno clássico mantém o controlador anterior.
const Mercado=preload("res://src/mercado.gd")
const Ordem=preload("res://src/ordem.gd")
const SECOES=["Operação","Imóveis","Loja","Equipe","Frota","Contratos","Clientes","Empresa","Mapa","Financeiro","Fiscal","Fechamento","Partida"]
const FILTROS=["Disponíveis","Ativos","Concluídos","Bloqueados","Vencidos","Cancelados","Malsucedidos","Recusados"]
const ESTADOS=["Oferta","Ativo","Concluído","Oferta","Vencido","Cancelado","Malsucedido","Recusado"]
const CORES=["#58e4c1","#ffb549","#8bbcff","#fe9083","#d4a7ff","#f8eb93"]
const Guia=preload("res://src/guia5.gd")
const Patio=preload("res://src/patio.gd")
const Fin=preload("res://src/financeiro5.gd")
var fin=Fin.new()
var aula:=0
var acao_meta:=""
var aba_baia:=0
var pagina51:=0
var campos4:=["Baixada Logística","Rota do Cais","Alex","FIC-001"]
var campo:=-1
var limpar_campo:=false
var capital:=1
var municipio:=0
var cor4:=0
var logo4:=0
var guia:=true
var filtro:=0
var alvo4:=""
var ids4:=[]
var cl4:=0
var peca:=11
var copia:=false
var confirmar:=""
var existe_auto:=false
var s
var inicio4:=false
var historico4:=0
var cliente_filtro:=-1
var mensagem4:=""
var passo_guia:=0

func zerar():
	super()
	fin=Fin.new()
	alvo4=""
	filtro=0
	cliente_filtro=-1
	confirmar=""
	historico4=0
	campo=-1
	cl4=0
	peca=11
	ids4=[]
	inicio4=false
	mapa.limpar()
	if not op.cia.perfil.is_empty() and op.unidade<0:menu="Mapa"

func carreira()->bool:return menu=="Fundação" or not op.cia.perfil.is_empty()

func escrever(ev:InputEventKey):
	if ev.keycode in [KEY_ENTER,KEY_TAB,KEY_KP_ENTER]:
		campo=(campo+1)%4
		limpar_campo=true
	elif ev.keycode==KEY_ESCAPE:campo=-1
	elif campo>=0:
		var valor:String=campos4[campo]
		if ev.keycode==KEY_BACKSPACE:valor="" if limpar_campo else valor.left(-1)
		elif ev.unicode>=32 and ev.unicode!=127:
			if limpar_campo:valor=""
			if valor.length()<24:valor+=String.chr(ev.unicode)
		else:return
		limpar_campo=false
		campos4[campo]=valor
	queue_redraw()

func simbolo(p:Vector2,tom:Color,k:int,letra:String):
	bloco(Rect2(p,Vector2(55,55)),tom,Color.TRANSPARENT,8 if k%3 else 26)
	for n in 3:
		var a:=p+Vector2(7+n*7,41-n*3)
		risco(a.x,a.y,a.x+6,a.y,AZUL,2)
	central(letra.left(2).to_upper(),Rect2(p.x,p.y+2,55,36),AZUL,22)
	if k%3==1:risco(p.x+40,p.y+39,p.x+47,p.y+32,AZUL,3)
	if k%3==2:draw_circle(p+Vector2(43,39),4,AZUL)

func fundacao():
	draw_rect(Rect2(0,0,largura+2,altura+2),Color("#081c2b"))
	x=roundf((largura-1080)/2)
	y=roundf((altura-642)/2)
	moldura(x,y,1080,642)
	bloco(Rect2(x+12,y+12,389,618),FUNDO)
	draw_texture_rect(LOGO,Rect2(x+37,y+40,62,62),false)
	txt("LOGISTICS EMPIRE",x+108,y+68,23)
	txt("SANTOS & SÃO VICENTE",x+109,y+91,14,MENTA)
	txt("CARREIRA "+str(ProjectSettings.get_setting("application/config/version")),x+40,y+132,15,OURO)
	txt("O primeiro frete",x+40,y+175,33)
	var historia=["O turno começa na Baixada Santista.","Você tem capital para abrir a empresa","e uma decisão pela frente.","","Qual galpão vai receber a primeira","encomenda? Monte a equipe, negocie","seu preço e cumpra o combinado.","","A experiência vem no fim do contrato.","Cada cliente lembra do seu trabalho."]
	for i in historia.size():txt(historia[i],x+41,y+221+26*i,16,NEVE,false)
	b("inicio","‹   Voltar ao menu",38,510,326)
	b("manual4","Carregar carreira salva   •   F9",38,560,326,false,not copia)
	txt("Fundar transportadora",x+435,y+63,28)
	simbolo(Vector2(x+980,y+26),Color(CORES[cor4]),logo4,campos4[1])
	for n in 4:
		var xx:=435+310*(n%2)
		var yy:=112+89*floori(n/2.0)
		txt(["Razão social","Nome fantasia","Proprietário","Identificação fictícia"][n],x+xx,y+yy,14,NEVE)
		var r:=Rect2(x+xx,y+yy+10,292,45)
		bloco(r,FUNDO,OURO if n==campo else BORDA)
		botoes["campo"+str(n)]=r
		txt(campos4[n]+(" |" if campo==n else ""),r.position.x+12,r.position.y+29,16,CLARO,true,270)
	txt("Município de origem",x+435,y+299,14,NEVE)
	for n in 2:b("cidade"+str(n),op.CIDADES[n],435+310*n,312,292,n==municipio)
	txt("Capital inicial",x+435,y+377,14,NEVE)
	for n in s.cfg.capital.size():b("capital"+str(n),moedas(s.cfg.capital[n]),435+153*n,389,144,n==capital)
	txt("Identidade visual",x+435,y+457,14,NEVE)
	for n in CORES.size():
		var r:=Rect2(x+435+44*n,y+469,36,36)
		bloco(r,Color(CORES[n]),CLARO if n==cor4 else FUNDO)
		botoes["tom"+str(n)]=r
		if n==cor4:draw_circle(r.get_center(),6,FUNDO)
	for n in 3:b("logo"+str(n),["Selo","Rota","Porto"][n],745+100*n,468,92,n==logo4)
	b("guia","Guia inicial   •   "+("Ligado" if guia else "Desligado"),435,543,264)
	b("fundar","Confirmar nova carreira" if confirmar=="substituir" else "Criar empresa   →",712,543,325,true,campos4.any(func(v):return v.strip_edges()==""))
	txt(mensagem4 if mensagem4!="" else "O jogo salva a carreira e o turno clássico em arquivos separados.",x+436,y+610,14,NEVE)

func _draw():
	if not carreira():
		super()
		return
	s=op.cia
	botoes.clear()
	zonas.clear()
	atlas.visible=menu=="Mapa"
	if menu=="Fundação":
		fundacao()
		return
	cabecalho()
	botoes["caixa5"]=Rect2(largura-573,20,172,68)
	if sobre=="caixa5":draw_rect(botoes.caixa5,MENTA,false,2)
	bloco(Rect2(28,25,260,57),AZUL)
	simbolo(Vector2(32,26),Color(CORES[s.perfil.cor]),s.perfil.logo,s.perfil.fantasia)
	txt(s.perfil.fantasia,97,50,17,CLARO,true,185)
	txt("NÍVEL %d    /    %d XP"%[s.nivel,s.xp],98,72,13,MENTA)
	if op.unidade>=0:seletor()
	else:botao("atalho_im",Rect2(320,28,320,48),"Escolher o primeiro galpão",true)
	if menu=="":
		galpao4()
	elif menu=="Loja":loja4()
	else:
		var a:=roundf((largura-1318)/2)
		var t:=roundf((altura-670)/2)+47
		moldura(a,t,1318,654)
		x=a+232
		y=t+52
		w=1057
		h=556
		txt("DIRETORIA",a+24,t+36,14,MENTA)
		for n in SECOES.size():
			botao("sec"+str(n),Rect2(a+16,t+53+n*45,186,39),SECOES[n],menu==SECOES[n],15,n==2 and op.unidade<0)
		risco(a+214,t+19,a+214,t+632,BORDA,1)
		txt("CENTRAL DE CONTRATOS" if menu=="Contratos" else menu.to_upper(),x,t+35,15,MENTA)
		txt(s.evento+"     /     "+op.caixa.data(),x+320,t+35,14,NEVE,true,675,HORIZONTAL_ALIGNMENT_RIGHT)
		botao("fechar",Rect2(a+1260,t+10,40,35),"×",false,22)
		match menu:
			"Operação":operacao4()
			"Imóveis":imoveis4()
			"Equipe":equipe4()
			"Frota":frota4()
			"Mapa":mapa4()
			"Contratos":central4()
			"Clientes":clientes4()
			"Empresa":empresa4()
			"Financeiro":fin.desenhar(self)
			"Guia":aula5()
			"Docas":docas5()
			"Recebimentos":agenda51()
			"Prontidão":situacao51()
			"Tarefas":tarefas51()
			"Fiscal":fiscal4()
			"Fechamento":mensal()
			"Partida":partida4()
	if menu!="Guia":barra5()
	if menu=="":boletim5()

func galpao4():
	var i:=op.unidade
	if i<0:return
	var u=op.pat.unidades[i]
	var c=s.atual(op)
	var yy:=altura-142
	var xx:=roundf(largura*0.5-649)
	moldura(xx,yy,1298,91)
	botao("pronto51",Rect2(xx+12,yy+6,353,34),estado51(i)+"    •    %d em estoque   ›"%u.volume.size(),false,14)
	var info:String="Galpão vazio" if u.planta.is_empty() else "Sem contrato ativo"
	if not c.is_empty():info=c.id+"  •  "+c.fase+"   %d/%d"%[c.entregue,c.q]
	txt(info,xx+20,yy+63,17,CLARO,true,362)
	for n in 4:botao(["loja","vermapa","sec5","gestao"][n],Rect2(xx+383+n*128,yy+22,121,46),["Loja   L","Mapa   M","Contratos","Gestão   G"][n],n==2,15)
	if not c.is_empty() and c.fase in ["Documentação","Aguardando saída"]:
		botao("agir",Rect2(xx+900,yy+22,246,46),"Emitir documentos" if c.fase=="Documentação" else "Autorizar saída",true)
	else:botao("agenda51",Rect2(xx+900,yy+22,246,46),"Recebimentos",false,15)
	for n in 2:botao(["-","+"][n],Rect2(xx+1160+60*n,yy+22,52,46),["−","+"][n],false,20)

func mapa4():
	atlas.position=Vector2(x,y+58)
	atlas.desenhar(op,forte,magn,pan,Vector2(w,421),seguir)
	botoes["mapa_drag"]=Rect2(atlas.position,atlas.size)
	txt("Baixada Santista   /   Santos e São Vicente",x,y+34,22)
	b("mapamenos","−",w-204,5,48)
	b("mapamais","+",w-149,5,48)
	b("recentrar","Centro",w-94,5,94)
	b("catalogo","Comparar imóveis",0,495,219,true)
	b("seguir","Seguir veículo",230,495,166,seguir,op.frota.ativo<0 and not s.atual(op).get("externo",false))
	txt("Cubatão    •    acesso industrial em validação",x+426,y+520,15,NEVE)


func imoveis4():
	var cb=s.cfg.cubatao
	txt("Rede de galpões",x,y+36,23)
	var total:int=op.mapa.cd.size()
	for n in total+cb.imoveis.size():
		var leg:String
		if n<total:
			var g=op.mapa.cd[n]
			leg=g.id+"    "+g.bairro+("   •   em uso" if n in op.pat.unidades else "")
		else:leg=cb.imoveis[n-total][0]+"   Cubatão • "+cb.imoveis[n-total][2]
		b("im4_"+str(n),leg,0,62+49*n,310,n==im)
	var a:=x+343
	if im>=total:
		var gd=cb.imoveis[im-total]
		txt(gd[1],a,y+95,22)
		txt("CUBATÃO    /    "+gd[2].to_upper()+"    /    %d m²"%gd[3],a,y+140,16,MENTA)
		txt(cb.relevo,a,y+207,18)
		txt("   •   ".join(cb.acessos),a,y+244,15,NEVE)
		txt("Bloqueado até a validação do acesso viário industrial.",a,y+332,17,OURO)
		return
	var g=op.mapa.cd[im]
	var adquirido:bool=im in op.pat.unidades
	var impedido:bool=g.bloqueado or g.status=="Ocupado" or g.no<0
	txt(g.endereco,a,y+85,23)
	txt(op.CIDADES[g.cidade]+"    /    "+g.bairro+"    /    "+g.confianca,a,y+117,15,MENTA)
	var linhas=[["Área construída","%d m²    •    %.1f × %.1f m"%[g.area,g.largura,g.comprimento]],["Acesso",g.acesso+"    •    até 3 docas na fachada"],["Expansão","%d m² de terreno livre"%g.expansao],["Operação",moedas(g.custo)+" / mês + equipamentos"],["Compra",moedas(g.compra)],["Aluguel",moedas(g.aluguel)+" / mês    •    caução de um mês"]]
	for j in linhas.size():
		bloco(Rect2(a,y+141+45*j,709,40),FUNDO)
		txt(linhas[j][0],a+15,y+166+45*j,15,NEVE)
		txt(linhas[j][1],a+199,y+166+45*j,16)
	if adquirido:unidade5(a)
	var tipo:String="Próprio" if adquirido and op.pat.unidades[im].propria else "Alugado"
	txt(tipo if adquirido else (g.status if impedido else "Entrega vazia    •    equipe e instalações por sua conta"),a,y+446,16,OURO)
	b("comprar4","Comprar",343,472,196,true,impedido or op.saldo<g.compra or (adquirido and tipo=="Próprio"))
	b("alugar4","Alugar",549,472,196,false,impedido or adquirido or op.saldo<g.aluguel)
	b("visitar4","Ir para a unidade",755,472,230,adquirido,not adquirido)

func loja4():
	x=largura-377
	y=112
	w=355
	moldura(x-14,y-12,371,altura-152)
	txt("Loja do galpão",x+8,y+26,21)
	b("fechar","×",300,-2,41)
	var u=op.pat.unidades[op.unidade]
	var lista=[11,1,9,5,10,12,2,3,0,6,7,4,13,14,8,15,16,17]
	for n in lista.size():
		var k:int=lista[n]
		var r:=Rect2(x+4+170*(n%2),y+45+38*floori(n/2.0),165,34)
		botao("peca"+str(k),r,["Doca","Porta-paletes","Esteira","Empilhadeira","Escritório","Computador","Segurança","Sistema fiscal","Ampliação","Mesa e cadeira","Bancada","Prateleira","Paleteira","Arquivo","Automação","Baia de motos","Triagem","Expedição"][k],peca==k,14)
	if mapa.mover>=0:peca=mapa.escolha
	var item=s.cfg.itens[peca]
	var d=op.Planta.MEDIDAS[peca]
	var req:int=item[5]
	txt(item[0],x+7,y+399,17,MENTA)
	txt(moedas(item[1])+"    /    %d × %d    /    Cap. %d"%[d.x,d.y,item[2]],x+7,y+426)
	txt("%d kWh/mês    •    Manutenção %s"%[item[3],moedas(item[4])],x+7,y+452,14,NEVE)
	txt("Exige "+s.cfg.itens[req][0] if req>=0 else "Instalados aqui    •    "+str(u.equip[peca]),x+7,y+478,14,NEVE)
	if mapa.mover>=0:
		b("vender4","Vender "+moedas(roundi(item[1]*s.cfg.economia.revenda)),5,495,140)
		b("troca","Substituir",155,495,180,true)
		txt("Mova pelo piso ou escolha uma ação.",x+7,y+560,14,MENTA)
	elif peca==8:b("expandir4","Ampliar em 20 m²",5,495,330,true)
	else:
		b("cancelaritem","Cancelar seleção   •   Esc",5,495,330,false,mapa.escolha<0 and s.substituindo<0)
		var dica4:="Selecione uma peça para comprar ou mover."
		if mapa.escolha>=0:dica4="Clique no piso verde para instalar."
		if s.substituindo>=0:dica4="Escolha a nova peça e clique no piso."
		txt(dica4,x+7,y+559,14,MENTA)
	txt("Revenda por %d%% do preço original."%roundi(s.cfg.economia.revenda*100),x+7,y+590,14,NEVE)

func equipe4():
	txt("Equipe da unidade",x,y+40,23)
	if op.unidade>=0:b("tarefas51","Tarefas da equipe",785,11,251)
	if op.unidade<0:txt("Escolha um imóvel para começar.",x,y+100);return
	for j in op.pat.CARGOS.size():
		var px:float=545*(j%2)
		var py:float=74+85*floori(j/2.0)
		bloco(Rect2(x+px,y+py,510,75),FUNDO)
		txt(op.pat.CARGOS[j],x+px+16,y+py+29,17)
		txt("%d na unidade    •    %s / mês"%[s.pessoal(op,op.unidade,j),moedas(op.pat.SALARIOS[j])],x+px+16,y+py+55,14,NEVE)
		b("admitir4_"+str(j),"Contratar",px+350,py+18,143,j in [0,4] and s.pessoal(op,op.unidade,j)==0)
	txt("Admissão de 10% do salário    •    Folha da empresa "+moedas(op.pat.folha())+" / mês",x,y+530,16,MENTA)

func frota4():
	txt("Aquisição de veículos",x,y+39,23)
	if op.unidade<0:txt("Escolha um imóvel para começar.",x,y+100);return
	var f=op.frota
	var g=op.mapa.cd[op.unidade]
	var pref:int=op.pat.unidades[op.unidade].get("preferencia",-1)
	b("pref5","Usar    •    "+(f.carros[pref].placa+"  "+f.MODELOS[f.carros[pref].tipo][0] if pref>=0 else "Melhor disponível")+"    ›",627,10,397)
	for j in f.MODELOS.size():
		var m=f.MODELOS[j]
		var py:int=63+55*j
		var bloqueio:bool=(g.acesso=="VUC" and j>3) or (j==6 and not s.pesado(op,op.unidade))
		bloco(Rect2(x,y+py,w,49),FUNDO)
		txt(m[0],x+14,y+py+30,16)
		txt("%d kg    /    %d volumes"%[m[2],m[8]*m[9]*m[10]],x+220,y+py+30,15,NEVE)
		txt(moedas(m[1]),x+450,y+py+30,16,OURO)
		b("avista"+str(j),"Comprar" if not bloqueio else "Sem acesso",646,py+5,170,j==1 and not bloqueio,bloqueio or op.saldo<m[1])
		b("fin4_"+str(j),"Financiar",830,py+5,190,false,bloqueio or op.saldo<roundi(m[1]*0.3))
	var v:=[]
	for carro in f.carros:
		if carro.unidade==op.unidade:v.append(carro.placa+" • "+f.MODELOS[carro.tipo][0])
	txt("Entrada de 30% e 10 parcelas sobre o saldo acrescido de 12%.",x,y+465,15,NEVE)
	txt("Pesado • acesso médio, segurança, doca e ampliação ou área a partir de 600 m².",x,y+491,14,NEVE)
	txt("Na unidade    /    "+("   ·   ".join(v) if v else "Nenhum veículo"),x,y+517,16,MENTA,true,w)

func operacao4():
	txt("Operação",x,y+44,22)
	if op.unidade<0:txt("Escolha um imóvel para começar.",x,y+100);return
	var c=s.atual(op)
	var u=op.pat.unidades[op.unidade]
	linha("Em estoque","%d / %d"%[u.volume.size(),s.capacidade(u)],0)
	linha("Equipamentos","%d instalados"%u.planta.size(),0,1)
	linha("Custos extras",moedas(u.energia+u.manut)+" / mês",1)
	linha("Veículo",Patio.placa(op,c) if c and c.externo else (op.frota.carro().placa if op.frota.ativo>=0 else "Sem veículo"),1,1)
	b("agenda51","Recebimentos",745,295,248,true)
	b("pronto51",estado51(op.unidade)+"   ›",690,11,323)
	if not c.is_empty() and c.veiculo>=0 and not c.externo:
		var motorista=op.pat.equipe[c.motorista].nome if c.motorista>=0 else "Alocado"
		txt("Motorista  "+motorista+"    •    %d no veículo    •    %d em execução"%[c.carga.size(),Patio.servicos(s,op.unidade).size()],x+146,y+42,14,MENTA,true,530)
	if c.is_empty():
		txt("Sem contrato em andamento" if not u.reserva else "Destino reservado para "+u.reserva,x,y+240,20,OURO)
		b("sec5op","Ver oportunidades",0,278,256,true)
	else:
		txt(c.id+"    •    "+s.cfg.clientes[c.cliente].nome+"    /    "+c.fase,x,y+220,21,OURO)
		txt("%d de %d volumes confirmados    •    %d s restantes    •    %s"%[c.entregue,c.q,maxi(0,c.inicio+c.prazo-op.tempo),c.fiscal],x,y+258,16)
		b("agir","Autorizar saída" if c.fase=="Aguardando saída" else "Emitir documentos",0,295,226,true,c.fase not in ["Documentação","Aguardando saída"])
		b("cancelar4","Confirmar rescisão" if confirmar==c.id else "Rescindir contrato",240,295,220)
		b("rota4","Acompanhar no mapa",475,295,252)
		txt("Multa por rescisão    "+moedas(roundi(c.valor*s.cfg.economia.multa)),x,y+377,15,NEVE)
	b("auto4","Despacho automático   •   "+("Ligado" if s.automatico else "Desligado"),0,448,307,s.automatico)
	b("galpao4","Ver galpão",320,448,206)
	b("baias5","Docas e fila",539,448,198,true)
	b("proxct","Alternar contrato    ›",750,448,242,false,Patio.servicos(s,op.unidade).size()<2)
	txt("O despacho automático emite os documentos e autoriza a saída em todas as unidades.",x,y+528,14,NEVE)
	if s.retiradas.any(func(r):return r.unidade==op.unidade):txt("O cliente retira a carga transferida após um dia.",x,y+411,15,MENTA)
	elif not c.is_empty() and c.veiculo>=0:
		var id_caixa:int=c.mao_id if c.mao_id>=0 else (c.carga.back().id if c.carga else -1)
		var kg:=0.0
		for item in c.carga:kg+=item.kg
		var info5:="Carga  %d/%d volumes    •    %.1f kg    •    %.3f m³"%[c.carga.size(),c.remessa.get("cap",0) if c.externo else c.cap,kg,c.m3*c.carga.size()]
		if id_caixa>=0:info5+="    /    Último volume  #%05d    •    "%id_caixa+op.produtos.itens[id_caixa].local
		txt(info5,x,y+411,15,MENTA,true,w)


func central4():
	for n in FILTROS.size():botao("filtro"+str(n),Rect2(x+132*n,y+8,126,36),FILTROS[n],filtro==n,14)
	ids4=[]
	var planos:={}
	for c in s.ofertas.values():
		if c.estado!=ESTADOS[filtro] or (cliente_filtro!=-1 and c.cliente!=cliente_filtro):continue
		if c.estado=="Oferta":
			var p=Mercado.analisar(s,op,c)
			if (filtro==3)!=bool(p.faltas.size()):continue
			planos[c.id]=p
		ids4.append(c.id)
	if filtro not in [0,3]:ids4.reverse()
	if cliente_filtro>=0:b("todos","Remover filtro de cliente",0,53,286,true)
	else:txt("%d registros"%ids4.size(),x,y+80,16,NEVE)
	if ids4.is_empty():
		txt("Nenhum contrato nesta seleção.",x+320,y+194,21)
		txt("Confira os requisitos das propostas ou aguarde a rodada diária.",x+320,y+233,16,NEVE)
		b("bloqueados","Ver exigências",320,265,224,true)
		return
	if alvo4 not in ids4:alvo4=ids4[0]
	var ini:=floori(ids4.find(alvo4)/7.0)*7
	for j in mini(7,ids4.size()-ini):
		var id:String=ids4[ini+j]
		var item=s.ofertas[id]
		var r:=Rect2(x,y+100+j*55,291,50)
		botoes["ver_"+id]=r
		bloco(r,MEIO if alvo4==id or sobre=="ver_"+id else FUNDO,OURO if alvo4==id else Color.TRANSPARENT)
		txt(s.cfg.clientes[item.cliente].nome,x+10,r.position.y+21,15,CLARO,true,271)
		txt(id+"    /    "+item.titulo,x+10,r.position.y+40,13,MENTA)
	b("ant4","‹",0,496,60)
	b("prox4","›",231,496,60)
	central("%d / %d"%[ids4.find(alvo4)+1,ids4.size()],Rect2(x+66,y+495,160,38),NEVE)
	var c=s.ofertas[alvo4]
	var cl=s.cfg.clientes[c.cliente]
	var arquivo:bool=c.estado in ["Vencido","Recusado"]
	var p=Mercado.analisar(s,op,c) if arquivo else planos.get(c.id,c)
	var a:=x+317
	simbolo(Vector2(a,y+61),Color(cl.cor),c.cliente,cl.nome)
	txt(cl.nome,a+72,y+83,20)
	txt(c.id+"    /    "+c.titulo+"    /    "+("Bloqueado" if filtro==3 else c.estado),a+73,y+109,15,MENTA)
	txt(p.origem_txt+"   →   "+p.destino+"    •    %.1f km"%p.dist,a,y+145,16,CLARO,true,731)
	if arquivo:
		txt("Oferta encerrada sem contratação.",a,y+211,21,OURO)
		txt("Valor oferecido    "+moedas(c.valor)+"    •    %d volumes    •    0 XP"%c.q,a,y+273,16)
		if c.estado=="Vencido" and c.no>=0:txt("Concorrente    "+s.rivais[c.rival].nome+"    /    "+moedas(c.lance),a,y+320,16,NEVE)
	elif c.estado in ["Oferta","Ativo"]:
		var linhas=[
			["Receita prevista",moedas(c.valor),"Pagamento","D+%d"%c.pg if c.pg else "Imediato"],
			["Despesas",moedas(p.custo),"Tributos",moedas(p.trib)],
			["Margem prevista",moedas(p.lucro),"Experiência","%d XP + bônus"%p.prev],
			["Armazenar","%d volumes"%c.q,"Carga","%d kg • %.2f m³"%[c.kg*c.q,c.m3*c.q]],
			["Transporte",p.modelo,"Documentos",p.fiscal],
			["Prazo","%d s"%c.prazo,"Critérios","Nív. %d • Conf. %d"%[p.exige,c.conf]],
			["Multa",moedas(roundi(c.valor*s.cfg.economia.multa)),"Bônus",moedas(roundi(c.valor*s.cfg.economia.bonus))]]
		resumo4(linhas)
		var info:String="Risco de atraso"+(" e avaria" if c.nivel>=2 else "")+"   •   "+str(p.viagens)+" viagem(ns)"
		if c.modo==2 and p.via.size()>1:info+="   •   Distribuição em duas paradas"
		if c.estado=="Ativo":info=c.fase+"   •   %d/%d volumes   •   %d s restantes"%[c.entregue,c.q,maxi(0,c.inicio+c.prazo-op.tempo)]
		if p.faltas:
			var faltas:String="   /   ".join(p.faltas)
			txt(faltas.left(81),a,y+435,14,SALMAO,true,734)
			txt(faltas.substr(81),a,y+459,14,SALMAO,true,734)
		else:
			txt(info,a,y+438,15,OURO)
			txt(c.origem if c.origem!="" else ("Lance de "+s.rivais[c.rival].nome+"    "+moedas(c.lance)+"    •    Oferta por %d dia(s)"%maxi(0,c.expira-op.caixa.dia)),a,y+466,14,NEVE)
		if c.estado=="Oferta":
			b("aceitar4","Disputar" if c.modo==10 else "Aceitar",317,496,165,true,not p.faltas.is_empty())
			b("negociar4","Negociar",490,496,165,false,c.negociado)
			b("recusar4","Recusar",663,496,150)
		else:b("abrir4","Abrir operação",317,496,240,true)
	else:
		var recebido:int=0 if op.caixa.receber.any(func(r):return r[1]==c.id) else c.receita
		resumo4([["Contratado",moedas(c.valor),"Recebido",moedas(recebido)],["A receber",moedas(c.receita-recebido),"Bônus",moedas(c.bonus)],["Combustível",moedas(c.comb),"Equipe extra",moedas(c.mao)],["Armazenagem",moedas(c.est),"Operação",moedas(c.oper)],["Tributos prov.",moedas(c.trib if c.receita else 0),"Multa",moedas(c.multa)],["Lucro estimado",moedas(c.resultado),"Experiência","%d XP"%c.xp],["Confiança","%+d"%c.delta,"Reputação","%+d"%c.rep]])
		txt(c.motivo if c.motivo else "%d volumes confirmados    •    %d viagem(ns)    •    Pagamento D+%d"%[c.entregue,c.etapa,c.pg],a,y+444,16,OURO)
		b("renovar4","Renovar   •   Confiança 20",317,496,273,true,c.renovou or s.clientes[c.cliente].pontos<20 or c.estado!="Concluído")
	b("perfil4","Ver cliente",833,496,222)

func resumo4(lista:Array):
	for j in lista.size():
		for k in 2:
			var xx:=x+317+370*k
			var yy:=y+161+37*j
			bloco(Rect2(xx,yy,362,33),FUNDO)
			txt(lista[j][k*2],xx+10,yy+22,14,NEVE)
			txt(lista[j][k*2+1],xx+141,yy+22,15,MENTA if j==2 or j==5 else CLARO,true,210,HORIZONTAL_ALIGNMENT_RIGHT)

func clientes4():
	var c=s.cfg.clientes[cl4]
	var a=s.clientes[cl4]
	topo("Carteira de clientes",cl4,s.clientes.size(),"cl4")
	simbolo(Vector2(x,y+90),Color(c.cor),cl4,c.nome)
	txt(c.nome,x+78,y+112,22)
	txt(c.segmento+"   /   "+c.cidade,x+78,y+140,16,NEVE)
	txt("%d / 100    •    "%a.pontos+s.relacao(a.pontos),x+552,y+113,18,MENTA)
	barra4(x+552,y+134,480,a.pontos/100.0)
	var tipos:=[]
	for m in c.modos:tipos.append(s.cfg.tipos[m])
	txt("Porte "+c.porte+"    •    Crédito "+moedas(c.credito)+"    •    Nível %d    •    %d volumes a cada %d dia(s)"%[c.nivel,c.vol,c.periodo],x,y+203,16)
	txt("   /   ".join(tipos),x,y+242,16,NEVE)
	var disp=s.ofertas.values().filter(func(v):return v.cliente==cl4 and v.estado=="Oferta")
	txt("Histórico de serviços   /   "+str(a.hist.size()),x,y+294,19,OURO)
	for j in mini(4,a.hist.size()):
		var ct=s.ofertas[a.hist[j]]
		txt(ct.id+"     "+ct.titulo+"    •    "+ct.estado+"    •    "+moedas(ct.receita)+"    •    %d XP    •    Confiança %+d"%[ct.xp,ct.delta],x,y+330+j*33,15)
	b("oportunidades","Ver propostas   •   "+str(disp.size()),0,482,266,true)
	b("hist4","Concluídos",282,482,200)
	b("ofertabloq","Ver bloqueios",496,482,200)

func barra4(px,py,l,f):
	bloco(Rect2(px,py,l,11),FUNDO)
	if f>0:bloco(Rect2(px,py,l*clampf(f,0,1),11),MENTA)

func empresa4():
	var n=s.cfg.niveis[s.nivel-1]
	var proximo=s.cfg.niveis[s.nivel] if s.nivel<s.cfg.niveis.size() else []
	topo(s.perfil.nome,historico4,maxi(1,ceili(s.historico.size()/3.0)),"historico4")
	txt(s.perfil.dono+"   /   "+s.perfil.codigo+"   /   "+s.perfil.cidade,x,y+79,15,NEVE)
	txt("NÍVEL %d    •    "%s.nivel+n[1],x,y+128,22)
	txt("%d XP"%s.xp+("   /   Faltam %d XP"%(proximo[0]-s.xp) if proximo else "   •   Nível máximo"),x+546,y+127,18,MENTA,true,489,HORIZONTAL_ALIGNMENT_RIGHT)
	barra4(x,y+145,1040,1.0 if not proximo else float(s.xp-n[0])/(proximo[0]-n[0]))
	txt("Próximo nível    /    "+proximo[2] if proximo else "Todas as categorias de maturidade liberadas",x,y+192,16,OURO)
	var clientes_ativos:=[]
	for id in s.ativos:
		if s.ofertas[id].cliente not in clientes_ativos:clientes_ativos.append(s.ofertas[id].cliente)
	var dados=[["Reputação","%d / 100"%op.pat.reputacao],["Contratos concluídos",s.concluidos],["Insucessos e rescisões",s.falhas],["Clientes ativos",clientes_ativos.size()],["Fidelizados",s.clientes.filter(func(a):return a.pontos>=80).size()],["Patrimônio",moedas(s.patrimonio(op))],["Faturamento",moedas(s.faturamento)],["Unidades",op.pat.unidades.size()]]
	for j in dados.size():
		var a:=x+j%4*264
		var l:=y+210+floori(j/4.0)*79
		bloco(Rect2(a,l,252,72),FUNDO)
		txt(dados[j][0],a+12,l+25,14,NEVE)
		txt(str(dados[j][1]),a+12,l+55,21)
	txt("Trajetória",x,y+405,17,OURO)
	txt("Concorrentes",x+570,y+405,17,OURO)
	for j in 3:
		var r=s.rivais[j]
		var idx:int=historico4*3+j
		if idx<s.historico.size():txt(s.historico[-1-idx],x,y+442+34*j,14,CLARO,true,550)
		txt(r.nome+"   /   %d veículos    •    %d bases    •    %d clientes"%[r.veiculos,r.bases,r.clientes.size()],x+570,y+442+34*j,14,NEVE)

func fiscal4():
	var f=op.fiscal_br
	var c=op.caixa
	topo("Documentos simulados",doc,maxi(1,f.docs.size()),"doc")
	linha("Regime",f.REGIMES[f.regime],0)
	linha("Provisão",moedas(f.total(f.calcular(c.mes))),0,1)
	for n in 3:b("reg"+str(n),f.REGIMES[n],n*225,152,214,f.opcao==n)
	txt("Regime escolhido para o próximo mês. O fechamento debita o valor devido uma única vez.",x,y+229,15,NEVE)
	if f.docs:
		var d=f.docs[-doc-1]
		txt("%05d    /   "%d.numero+d.tipo+"    /   "+d.contrato+"    /   "+d.estado,x,y+314,22,MENTA)
		txt(d.origem+"   →   "+d.destino+"    /   "+d.data,x,y+354,17)
		txt("%d volumes    /    "%d.quantidade+d.placa+"    /    "+moedas(d.valor),x,y+395)
	txt("Simulação sem valor fiscal. Nenhum documento é enviado.",x,y+503,15,OURO)

func partida4():
	txt("Sua carreira",x,y+45,24)
	b("salvar","Salvar   •   F5",0,82,233,true)
	b("carregar","Carregar   •   F9",244,82,235)
	b("nova4","Confirmar nova carreira" if confirmar=="nova" else "Nova carreira",490,82,260)
	b("guia","Tutorial   •   "+("Ligado" if s.tutorial else "Desligado"),0,163,233)
	b("licenca","Licenças",244,163,235)
	b("inicio","Salvar e voltar ao menu",490,163,260)
	txt("A nova empresa substitui o salvamento automático ao ser fundada. Use F5 para guardar esta partida.",x,y+251,15,NEVE)
	for n in 5:txt(["L   Loja    /    G   Operação    /    C   Contratos    /    M   Mapa","Tab   Alternar galpões    /    Esc   Fechar ou cancelar uma seleção","Espaço   Pausa    /    1, 2, 4   Velocidade    /    F11   Tela cheia","Arraste o cenário para navegar. Use a roda do mouse para ampliar.","A carreira e o terminal clássico têm salvamentos separados."][n],x,y+317+n*40,16)


func janela4(nome:String):
	var cia=op.cia
	if nome=="Loja":cia.guia5.loja=true
	if nome=="Imóveis":cia.guia5.mapa=true
	if cia.concluidos:
		if nome=="Financeiro":cia.guia5.fin=true
		if nome=="Fiscal":cia.guia5.fiscal=true
		if nome=="Imóveis" and cia.guia5.get("fiscal",false):cia.guia5.expansao=true
	menu=nome
	if menu=="" and op.unidade<0:menu="Mapa"
	confirmar=""
	mapa.limpar()
	alvo4=""
	cliente_filtro=-1
	filtro=0
	var f=op.cia.tutorial_fim
	if f in [1,2,3,4] and menu==["Financeiro","Empresa","Clientes","Loja"][f-1]:op.cia.tutorial_fim+=1
	sincronizar()
	queue_redraw()

func acao(k:String)->void:
	if not carreira():
		super(k)
		return
	s=op.cia
	if menu=="Fundação":
		if k.begins_with("campo"):campo=int(k.right(1));limpar_campo=true
		elif k.begins_with("logo"):logo4=int(k.right(1))
		elif k.begins_with("tom"):cor4=int(k.right(1))
		elif k.begins_with("cidade"):municipio=int(k.right(1))
		elif k.begins_with("capital"):capital=int(k.right(1))
		elif k=="guia":guia=not guia
		elif k=="inicio":acao_sistema.emit("inicio")
		elif k=="manual4":acao_sistema.emit("manual4")
		elif k=="fundar" and not campos4.any(func(v):return v.strip_edges()==""):
			if existe_auto and confirmar!="substituir":
				confirmar="substituir"
				mensagem4="Confirmar substitui o salvamento automático. O manual será mantido."
				queue_redraw()
				return
			var p={"nome":campos4[0],"fantasia":campos4[1],"dono":campos4[2],"codigo":campos4[3],"cor":cor4,"logo":logo4,"cidade":op.CIDADES[municipio]}
			s.iniciar(op,p,int(s.cfg.capital[capital]),guia)
			im=0 if municipio==0 else 3
			campo=-1
			janela4("Mapa")
			acao_sistema.emit("fundada")
		queue_redraw()
		return
	var i:=op.unidade
	var c=s.ofertas.get(alvo4,{})
	var dir:=1 if k.ends_with("+") else -1
	if acao5(k):queue_redraw();return
	if k=="sec5op":janela4("Contratos")
	elif k.begins_with("sec"):
		var n:=int(k.substr(3))
		if n!=2 or i>=0:janela4(SECOES[n])
	elif k.begins_with("im4_"):im=int(k.substr(4))
	elif k.begins_with("peca"):
		peca=int(k.substr(4))
		mapa.mover=-1
		mapa.escolha=peca if peca!=8 else -1
	elif k.begins_with("admitir4_"):s.contratar(op,i,int(k.right(1)))
	elif k.begins_with("avista") or k.begins_with("fin4_"):s.comprar_veiculo(op,i,int(k.right(1)),k.begins_with("fin"))
	elif k.begins_with("filtro"):filtro=int(k.right(1));alvo4=""
	elif k.begins_with("ver_"):alvo4=k.substr(4)
	elif k.begins_with("reg"):super(k)
	else:
		match k:
			"pausa","1","2","4","-","+","centro","licenca","acelerar","recentrar","mapamais","mapamenos","seguir","salvar","carregar","pag-","pag+","mes-","mes+","pagar","parcela","doc-","doc+":super(k)
			"filial-","filial+":
				if op.pat.unidades.size()>1:
					op.proxima_unidade(dir)
					im=op.unidade
					mapa.reiniciar_camera()
					janela4("Loja" if menu=="Loja" else "")
				else:janela4("Imóveis")
			"ajuda":janela4("Partida")
			"gestao":janela4("" if menu=="Operação" else "Operação")
			"loja":janela4("Imóveis" if i<0 else ("" if menu=="Loja" else "Loja"))
			"vermapa","rota4":janela4("" if menu=="Mapa" else "Mapa")
			"atalho_im","catalogo","unidades":janela4("Imóveis")
			"fechar","galpao4":janela4("")
			"visitar4","comprar4","alugar4":
				if op.visitar(im) if k=="visitar4" else s.adquirir(op,im,k=="comprar4"):
					mapa.reiniciar_camera()
					janela4("")
			"expandir4":op.instalar(i,8)
			"cancelaritem":mapa.limpar()
			"vender4":
				if mapa.mover>=0 and s.comercial(op,i,-1,Vector2i.ZERO,mapa.mover):mapa.limpar()
			"troca":
				s.substituindo=mapa.mover
				mapa.escolha=-1
				mapa.mover=-1
			"todos":cliente_filtro=-1;alvo4=""
			"bloqueados":filtro=3
			"ant4","prox4":
				if ids4:alvo4=ids4[posmod(ids4.find(alvo4)+(1 if k=="prox4" else -1),ids4.size())]
			"aceitar4":
				if Ordem.aceitar(s,op,alvo4):janela4("")
			"negociar4":Mercado.negociar(s,op,c)
			"recusar4":
				if c.get("estado")=="Oferta":c.estado="Recusado";alvo4=""
			"renovar4":Ordem.renovar(s,op,c);filtro=0;alvo4="CT-%05d"%s.seq
			"perfil4":cl4=c.cliente;janela4("Clientes")
			"abrir4":op.visitar(c.unidade);op.pat.unidades[c.unidade].ativo=c.id;s.vitrine(op);mapa.reiniciar_camera();janela4("Operação")
			"cl4-","cl4+":cl4=posmod(cl4+dir,s.clientes.size())
			"historico4-","historico4+":historico4=posmod(historico4+dir,maxi(1,ceili(s.historico.size()/3.0)))
			"oportunidades","hist4","ofertabloq":
				janela4("Contratos")
				filtro=0 if k=="oportunidades" else (3 if k=="ofertabloq" else 2)
				cliente_filtro=cl4
			"auto4":s.automatico=not s.automatico
			"agir":
				var atual=s.atual(op)
				if atual.get("fase")=="Documentação":Ordem.emitir(s,op,atual)
				else:Ordem.autorizar(atual,op)
				s.vitrine(op)
			"cancelar4":
				var atual=s.atual(op)
				if not atual.is_empty():
					if confirmar==atual.id:Ordem.fechar(s,op,atual,"Rescisão");s.vitrine(op);confirmar=""
					else:confirmar=atual.id
			"guia":s.tutorial=not s.tutorial
			"inicio":acao_sistema.emit("inicio")
			"nova4":
				if confirmar=="nova":acao_sistema.emit("nova4")
				else:confirmar="nova"
	mapa.queue_redraw()
	queue_redraw()


func unidade5(a:float):
	var u=op.pat.unidades[im]
	var pontos=Patio.locais(op,im).filter(func(d):return d.tipo=="D")
	var livres=pontos.filter(func(d):return d.estado=="Disponível").size()
	var emuso=pontos.filter(func(d):return d.ct!="").size()
	var equipe=op.pat.equipe.filter(func(p):return p.unidade==im).size()
	var total5=op.frota.carros.filter(func(v):return v.unidade==im).size()
	var margem:=0
	for ct in s.encerrados:
		if s.ofertas[ct].unidade==im:margem+=s.ofertas[ct].resultado
	bloco(Rect2(a,y+320,709,99),FUNDO)
	txt("%d funcionários    •    %d veículos    •    %d docas livres / %d em uso"%[equipe,total5,livres,emuso],a+14,y+344,15,MENTA)
	txt("%d no estoque    •    %d contratos ativos    •    Margem direta %s"%[u.volume.size(),Patio.servicos(s,im).size(),moedas(margem)],a+14,y+373,15)
	txt("Instalações "+moedas(u.energia+u.manut)+"/mês    •    Compra "+moedas(op.mapa.cd[im].compra)+"    •    Aluguel "+moedas(op.mapa.cd[im].aluguel),a+14,y+401,14,NEVE)
	var alertas=Patio.servicos(s,im).filter(func(c):return c.fase in ["Documentação","Aguardando saída","Fila","Fila de retorno"] or c.inicio+c.prazo-op.tempo<35)
	if alertas:
		var al=alertas[0]
		botao("alerta5_"+al.id,Rect2(a+135,y+422,555,35),"Ver "+al.id+"    •    "+al.fase+"    /    %d s restantes"%maxi(0,al.inicio+al.prazo-op.tempo),true,14)

func barra5():
	var etapa:=Guia.nivel(op)
	var meta:=Guia.meta(self)
	var px:=x if menu not in ["","Loja"] else (largura-1055)*0.5
	var py:=y+550 if menu not in ["","Loja"] else altura-44
	var area:=Rect2(px,py,1054,36)
	zonas.append(area)
	bloco(area,FUNDO,BORDA)
	var msg:String=meta[0]
	if menu=="Loja" and mapa.escolha in [0,15]:msg="Clique na última fileira junto à rua. Deixe livre o corredor atrás da baia."
	if menu=="Loja" and mapa.escolha in [16,17]:msg="Instale a área no piso verde. Triagem recebe a carga e Expedição libera os pedidos."
	if op.tempo<op.aviso_ate:msg=op.ultimo_resultado
	if not menu in ["","Financeiro"] and s.boletins:
		var r=s.boletins[0]
		if op.tempo-r.hora<19 and s.guia5.get("lido","")!=r.chave:
			msg="ROTA FINALIZADA   "+r.ct+"    •    Recebido "+moedas(r.recebido)+"    /    A receber "+moedas(r.aberto)
			meta[2]="Ver resultado"
			meta[1]="meta5"
			meta[3]="boletim5"
	botoes.erase("meta5")
	acao_meta=meta[3]
	var guia_txt:="Guia %02d / 18"%(etapa+1) if s.tutorial and etapa<18 and etapa not in s.guia5.get("pulos",[]) else "Objetivos"
	botao("guia5",Rect2(px+3,py+3,130,30),guia_txt,false,14)
	txt(msg,px+146,py+24,14,MENTA,true,713)
	botao("meta5",Rect2(px+865,py+3,185,30),meta[2]+"   ›",true,14)
	if not s.tutorial or etapa>=18 or etapa in s.guia5.get("pulos",[]):return
	var chave:String=meta[1]
	if not botoes.has(chave):return
	var alvo:Rect2=botoes[chave]
	draw_rect(alvo.grow(3),MENTA,false,2)
	var a:=Vector2(alvo.get_center().x,alvo.position.y-5)
	draw_colored_polygon(PackedVector2Array([a,a-Vector2(7,9),a+Vector2(7,-9)]),MENTA)

func aula5():
	txt("Guia de carreira   /   %02d de 18"%(aula+1),x,y+43,18,MENTA)
	txt(Guia.TITULOS[aula],x,y+98,28)
	barra4(x,y+123,1020,(aula+1)/18.0)
	for i in 3:
		var py:=y+154+68*i
		bloco(Rect2(x,py,1030,58),FUNDO)
		txt(str(i+1),x+19,py+36,19,OURO)
		txt(Guia.AULAS[aula][i],x+48,py+35,16,CLARO,true,968)
	txt("Objetivo atual    •    "+str(Guia.meta(self)[0]),x,y+393,16,MENTA,true,1030)
	b("aula-","‹  Rever",0,421,135)
	b("aula+","Pular  ›",147,421,135)
	b("aulaauto","Voltar ao objetivo",294,421,191)
	b("guia","Desativar guia" if s.tutorial else "Reativar guia",497,421,196)
	b("aulaire","Abrir "+(Guia.TELAS[aula] if Guia.TELAS[aula] else "galpão"),704,421,323,true)
	txt("O guia acompanha o que você já fez. Rever uma etapa não desfaz ações nem repete gastos.",x,y+514,15,NEVE)

func docas5():
	if op.unidade<0:return
	var loc:=Patio.locais(op,op.unidade)
	var ativos:=Patio.servicos(s,op.unidade)
	var fila=ativos.filter(func(c):return c.fase in Patio.FILA)
	fila.sort_custom(Patio.ordenar)
	txt("Pátio de "+op.mapa.cd[op.unidade].bairro,x,y+41,22)
	txt("%d operações    •    %d na fila    •    Entrada e saída pela rua frontal"%[ativos.size(),fila.size()],x+395,y+39,15,NEVE)
	aba_baia=posmod(aba_baia,maxi(1,ceili(loc.size()/5.0)))
	for j in mini(5,loc.size()-aba_baia*5):
		var d=loc[aba_baia*5+j]
		var py:=66+65*j
		bloco(Rect2(x,y+py,1040,57),FUNDO)
		txt(d.id+"   /   "+("Moto" if d.moto else "Até "+op.frota.MODELOS[d.maximo][0]),x+13,y+py+34,15,CLARO)
		txt(d.estado,x+262,y+py+34,16,MENTA if d.estado=="Disponível" else OURO)
		if d.ct:
			var c=s.ofertas[d.ct]
			txt(d.ct+"   •   "+Patio.placa(op,c),x+481,y+py+34,15)
			b("foco5_"+d.ct,"Acompanhar",769,py+9,257,true)
		else:
			b("uso51_"+str(d.x),d.uso+"   ›",482,py+9,238)
			b("manut5_"+str(d.x),{"Disponível":"Pôr em manutenção","Manutenção":"Bloquear","Bloqueada":"Liberar"}.get(d.estado,"Sem acesso"),769,py+9,257,false,d.estado=="Sem via")
	txt("Fila por prioridade    •    "+("   /   ".join(fila.map(func(c):return c.id)) if fila else "Nenhum veículo aguardando"),x,y+419,15,MENTA,true,1035)
	txt("Clique no uso da baia livre para alternar entre misto, recebimento e expedição. M atende motos.",x,y+456,15,NEVE)
	b("sec0patio","Operação",0,483,204)
	b("proxct","Próximo contrato",217,483,231,false,ativos.size()<2)
	b("maisbaias","Mais baias  ›",787,483,242,false,loc.size()<=5)

func boletim5():
	if not s.boletins:return
	var r=s.boletins[0]
	if op.tempo-r.hora>19 or s.guia5.get("lido","")==r.chave:return
	var c=s.ofertas[r.ct]
	var a:=largura-408
	moldura(a,102,383,236)
	txt("ROTA FINALIZADA    /    "+r.ct,a+17,130,16,MENTA)
	txt(c.modelo+"   •   "+op.mapa.cd[c.unidade].bairro+"   •   %.1f km"%r.km,a+17,157,15)
	txt(c.titulo+"   •   %d confirmadas   /   %d pendentes"%[r.q,r.faltam],a+17,179,14,NEVE,true,351)
	txt("Bruto "+moedas(r.bruto)+"    •    Margem "+moedas(r.resultado),a+17,207,15,OURO)
	txt("Recebido    "+moedas(r.recebido)+"    /    A receber    "+moedas(r.aberto),a+17,232,14)
	txt("Contrato encerrado" if r.final else "Previsão até encerrar o contrato",a+17,255,14,NEVE)
	botao("boletim5",Rect2(a+16,277,284,42),"Ver custos e tributos",true)
	botao("lido5",Rect2(a+310,277,54,42),"×")

func acao5(k:String)->bool:
	var i:=op.unidade
	var u=op.pat.unidades.get(i,{})
	if k in ["mapamais","mapamenos","catalogo","atalho_im"]:s.guia5.mapa=true
	if k=="filtro2" and s.concluidos:s.guia5.hist=true
	if k.begins_with("req51_"):acao(requisitos51(i)[int(k.substr(6))][2])
	elif k=="agenda51":pagina51=0;janela4("Recebimentos")
	elif k=="pronto51":janela4("Prontidão")
	elif k=="tarefas51":pagina51=0;janela4("Tarefas")
	elif k=="mais51":pagina51+=1
	elif k.begins_with("uso51_"):Patio.configurar(op,i,int(k.substr(6)))
	elif k.begins_with("chegada51_"):
		var id=k.substr(10)
		if id in s.ativos:
			if s.ofertas[id].unidade==i:u.ativo=id
			s.vitrine(op)
			mapa.reiniciar_camera()
			janela4("")
	elif k=="finabrir":
		var c=s.ofertas[s.boletins[fin.rota].ct]
		janela4("Contratos")
		alvo4=c.id
		filtro=ESTADOS.find(c.estado)
		if filtro==2:s.guia5.hist=true
	elif k.begins_with("fin") and not k.begins_with("fin4_"):fin.acao(k)
	elif k=="caixa5":fin.aba=0;janela4("Financeiro")
	elif k=="boletim5" or k=="lido5":
		s.guia5.lido=s.boletins[0].chave
		if k=="boletim5":fin.aba=2;fin.rota=0;janela4("Financeiro")
	elif k=="pref5":
		var lista:=[-1]
		for j in op.frota.carros.size():
			if op.frota.carros[j].unidade==i:lista.append(j)
		u.preferencia=lista[(lista.find(u.get("preferencia",-1))+1)%lista.size()]
		s.vitrine(op)
	elif k.begins_with("alerta5_"):
		var alvo=k.substr(8)
		if alvo in s.ativos:
			op.visitar(s.ofertas[alvo].unidade)
			mapa.reiniciar_camera()
			acao5("foco5_"+alvo)
	elif k=="baias5":janela4("Docas")
	elif k=="maisbaias":aba_baia+=1
	elif k=="sec0patio":janela4("Operação")
	elif k.begins_with("manut5_"):Patio.alternar(op,i,int(k.substr(7)))
	elif k=="proxct" or k.begins_with("foco5_"):
		var ids=Patio.servicos(s,i).map(func(c):return c.id)
		if k.begins_with("foco5_") and k.substr(6) not in ids:
			acao5("alerta5_"+k.substr(6));return true
		if not ids:return true
		u.ativo=ids[(ids.find(u.ativo)+1)%ids.size()] if k=="proxct" else k.substr(6)
		s.vitrine(op)
		janela4("Operação")
	elif k=="guia5":
		aula=mini(17,Guia.nivel(op))
		janela4("Guia")
	elif k in ["aula-","aula+"]:
		if not s.guia5.has("pulos"):s.guia5.pulos=[]
		if k=="aula+" and aula not in s.guia5.pulos:s.guia5.pulos.append(aula)
		aula=posmod(aula+(1 if k=="aula+" else -1),18)
		if k=="aula-":s.guia5.pulos.erase(aula)
	elif k=="aulaauto":aula=mini(17,Guia.nivel(op));s.guia5.pulos=[]
	elif k=="aulaire":
		var destino:String=Guia.TELAS[aula]
		if i<0 and destino in ["Loja",""]:destino="Imóveis"
		janela4(destino)
		if aula==15:filtro=2;s.guia5.hist=true
	elif k=="meta5":acao(acao_meta)
	elif k=="hist5":janela4("Contratos");filtro=2;s.guia5.hist=true
	elif k=="seguir5":janela4("Mapa");seguir=true
	elif k=="focobaia":
		var c=s.atual(op)
		janela4("")
		mapa.zoom=1.8
		mapa.foco=mapa.iso(Vector2(c.get("baia",75),151))
		mapa.ajustar()
	else:return false
	mapa.queue_redraw()
	return true


func requisitos51(i:int)->Array:
	var u=op.pat.unidades[i]
	var a=u.equip
	var entrada:=false
	var saida:=false
	for t in 7:
		if Patio.tem(op,i,t,"Recebimento"):entrada=true
		if op.frota.carros.any(func(v):return v.unidade==i and v.tipo==t) and Patio.tem(op,i,t,"Expedição"):saida=true
	var no:int=op.mapa.cd[i].no
	return [
		["Triagem de entrada",a[16]>0,"sec2"],["Bancada de conferência",a[10]>0,"sec2"],
		["Prateleira ou porta-paletes",a[11]+a[1]>0,"sec2"],["Área de expedição",a[17]>0,"sec2"],
		["Doca ou baia de motos",a[0]+a[15]>0,"sec2"],["Auxiliar na unidade",s.pessoal(op,i,0)>0,"sec3"],
		["Motorista na unidade",s.pessoal(op,i,4)>0,"sec3"],["Veículo próprio",op.frota.carros.any(func(v):return v.unidade==i),"sec4"],
		["Baia de recebimento",entrada,"baias5"],["Expedição compatível com a frota",saida,"baias5"],
		["Espaço no estoque",s.capacidade(u)>u.volume.size(),"sec2"],["Via e corredor livres",no>=0 and not op.mapa.arestas[no].is_empty() and Patio.acesso(u,-1,Vector2i.ZERO,-1),"galpao4"]]

func estado51(i:int)->String:
	var u=op.pat.unidades[i]
	if not u.planta:return "Galpão vazio"
	var l:=requisitos51(i)
	if not l[11][1] or op.caixa.dividas.any(func(d):return d.fiscal):return "Bloqueado"
	if not l[4][1] or not l[0][1] or not l[1][1] or not l[2][1]:return "Em estruturação"
	if not l[8][1] or not l[10][1] or not l[5][1]:return "Comprometido"
	return "Operacional" if l.all(func(a):return a[1]) else "Parcialmente operacional"

func situacao51():
	var i:=op.unidade
	txt(op.mapa.cd[i].bairro+"    /    "+estado51(i),x,y+40,22)
	b("caixa5","Dívida fiscal" if op.caixa.dividas.any(func(d):return d.fiscal) else "Financeiro",810,10,222)
	var l:=requisitos51(i)
	for j in l.size():
		var a=l[j]
		var px:=530*(j%2)
		var py:=68+62*floori(j/2.0)
		bloco(Rect2(x+px,y+py,510,54),FUNDO)
		txt(a[0],x+px+14,y+py+33,16)
		b("req51_"+str(j),"OK   ›" if a[1] else "Resolver   ›",px+342,py+8,156,not a[1])
	txt("A guarda dispensa frota e expedição. Confira peso, acesso e requisitos extras na proposta.",x,y+463,15,NEVE)
	b("agenda51","Recebimentos",0,485,239,true)
	b("tarefas51","Tarefas da equipe",253,485,237)
	b("baias5","Docas e fila",505,485,240)
	b("sec5","Contratos",760,485,270)

func agenda51():
	var i:=op.unidade
	if i<0:txt("Abra uma unidade para agendar recebimentos.",x,y+43,18);return
	var lista:=Patio.servicos(s,i).filter(func(c):return c.externo or c.coleta or c.fase=="Regularização")
	txt("Recebimentos    /    "+op.mapa.cd[i].bairro,x,y+40,22)
	b("baias5","Docas e fila",780,10,245)
	if op.pat.unidades[i].reserva in s.ativos:lista.append(s.ofertas[op.pat.unidades[i].reserva])
	if not lista:txt("Nenhuma chegada prevista. Aceite um serviço compatível em Contratos.",x,y+111,17,NEVE)
	pagina51=posmod(pagina51,maxi(1,ceili(lista.size()/4.0)))
	for j in mini(4,lista.size()-pagina51*4):
		var c=lista[pagina51*4+j]
		var r=c.remessa
		var cli=s.cfg.clientes[c.cliente]
		var py:=64+102*j
		bloco(Rect2(x,y+py,1030,95),FUNDO)
		var eta:String="Coleta própria" if c.coleta else "A programar"
		if r.get("chegou",false):eta="No pátio"
		elif r.get("eta",0)>0:eta="Chega em %d s"%maxi(0,ceili(r.eta-op.tempo))
		if c.outra==i:eta="Transferência"
		var doca:="Sem baia"
		for d in Patio.locais(op,i):
			if d.ct==c.id:doca=d.id
		var placa:String=Patio.placa(op,c)
		txt(cli.nome+"   •   "+c.id+"   /   "+c.titulo+"   •   "+cli.segmento,x+14,y+py+24,16,CLARO,true,790)
		txt("%d de %d recebidos   •   %d kg   •   %s   /   %s   •   %s"%[c.entregue if c.outra==i else c.entrada,c.q,c.kg*c.q,placa if placa else "A definir",doca,eta],x+14,y+py+53,15,NEVE,true,790)
		txt(c.fase+("    /    "+c.bloqueio if c.bloqueio else ""),x+14,y+py+79,15,OURO if c.bloqueio else MENTA,true,790)
		b("chegada51_"+c.id,"Acompanhar",815,py+27,201,true)
	b("sec5","Contratos",0,485,229)
	b("pronto51","Ver prontidão",246,485,228)
	b("mais51","Mais chegadas  ›",785,485,238,false,lista.size()<=4)

func tarefas51():
	var i:=op.unidade
	var lista:=[]
	for j in op.pat.equipe.size():
		var a=op.pat.equipe[j]
		if a.vivo and a.unidade==i:lista.append(j)
	txt("Equipe    /    "+op.mapa.cd[i].bairro,x,y+41,22)
	if not lista:txt("Nenhum funcionário contratado nesta unidade.",x,y+107,17,NEVE)
	pagina51=posmod(pagina51,maxi(1,ceili(lista.size()/7.0)))
	for n in mini(7,lista.size()-pagina51*7):
		var j=lista[pagina51*7+n]
		var a=op.pat.equipe[j]
		var tarefa:String=["Disponível","Aguarda conferência","Aguarda separação","Aguarda palete","Aguarda viagem","Supervisão do turno","Gestão da unidade","Administração","Apuração fiscal","Manutenção preventiva"][a.cargo]
		for c in Patio.servicos(s,i):
			if j in [c.aux,c.motorista,c.operador,c.get("conferente",-1)]:
				tarefa=c.id+"   /   "+("Aguarda expedição" if j==c.motorista and c.externo else c.fase)
		var reserva=op.pat.unidades[i].reserva
		if reserva in s.ativos and s.ofertas[reserva].get("dest_aux",-1)==j:tarefa=reserva+"   /   Receber transferência"
		if a.afastado:tarefa="Afastado"
		var py:=66+58*n
		bloco(Rect2(x,y+py,1030,51),FUNDO)
		txt(a.nome,x+14,y+py+31,16)
		txt(op.pat.CARGOS[a.cargo],x+207,y+py+31,15,NEVE)
		txt(tarefa,x+422,y+py+31,15,MENTA,true,415)
		txt(moedas(op.pat.SALARIOS[a.cargo])+" / mês",x+850,y+py+31,15,OURO)
	b("sec3","Contratar",0,487,231)
	b("mais51","Mais pessoas   ›",782,487,238,false,lista.size()<=7)

