extends "res://src/central.gd"
## Painel da carreira. O turno clássico mantém o controlador anterior.
const Tutorial62=preload("res://src/tutorial62.gd")
var so_armazenagem:=false
var motivos62:=[]
const Mercado=preload("res://src/mercado.gd")
const Ordem=preload("res://src/ordem.gd")
const SECOES=["Operação","Imóveis","Loja","Equipe","Frota","Contratos","Clientes","Empresa","Mapa","Financeiro","Fiscal","Fechamento","Partida"]
const FILTROS=["Disponíveis","Ativos","Concluídos","Bloqueados","Vencidos","Cancelados","Malsucedidos","Recusados"]
const ESTADOS=["Oferta","Ativo","Concluído","Oferta","Vencido","Cancelado","Malsucedido","Recusado"]
const CORES=["#58e4c1","#ffb549","#8bbcff","#fe9083","#d4a7ff","#f8eb93","#000000","#808080","#FFFFFF"]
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
var pagina_chao:=0
var de_chao:=""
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
	so_armazenagem=false
	motivos62=[]
	pagina53=0
	modelo53=1
	segunda53=1
	ultimo52=""
	ate52=0
	marca52=null
	imagem52=PackedByteArray()
	usuario52=false
	local52=-1
	estado_mapa=[]
	destacar52=""
	origem_pan=Vector2.ZERO
	if op.cia.perfil:restaurar_marca52()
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
		if ev.ctrl_pressed and ev.keycode==KEY_V:
			var colado:=DisplayServer.clipboard_get().replace("\n"," ").replace("\r"," ").replace("\t"," ")
			valor=("" if limpar_campo else valor)+colado
			if campo>0:valor=valor.left(24)
		elif ev.ctrl_pressed and ev.keycode==KEY_A:limpar_campo=true;return
		elif ev.keycode==KEY_BACKSPACE:valor="" if limpar_campo else valor.left(-1)
		elif ev.unicode>=32 and ev.unicode!=127:
			if limpar_campo:valor=""
			if campo==0 or valor.length()<24:valor+=String.chr(ev.unicode)
		else:return
		limpar_campo=false
		campos4[campo]=valor
	queue_redraw()

func simbolo(p:Vector2,tom:Color,k:int,letra:String):
	if marca52:
		bloco(Rect2(p,Vector2(55,55)),tom,BORDA,4)
		var tam:=marca52.get_size()
		tam*=49.0/maxf(tam.x,tam.y)
		draw_texture_rect(marca52,Rect2(p+(Vector2(55,55)-tam)/2,tam),false)
		return
	var tinta:=tinta52(tom)
	bloco(Rect2(p,Vector2(55,55)),tom,BORDA,8 if k%3 else 26)
	for n in 3:
		var a:=p+Vector2(7+n*7,41-n*3)
		risco(a.x,a.y,a.x+6,a.y,tinta,2)
	central(letra.left(2).to_upper(),Rect2(p.x,p.y+2,55,36),tinta,22)
	if k%3==1:risco(p.x+40,p.y+39,p.x+47,p.y+32,tinta,3)
	if k%3==2:draw_circle(p+Vector2(43,39),4,tinta)

# Cada linha representa cinco pixels do ícone da seção.
const ICONES_SECOES_54=[
	[14,17,21,17,14], [4,14,31,21,21], [31,21,0,17,31],
	[10,10,0,27,27], [28,30,31,0,10], [30,18,30,18,30],
	[4,14,4,14,17], [17,21,21,21,31], [25,11,21,26,19],
	[4,15,20,14,4], [31,16,23,18,28], [14,17,21,17,31], [4,14,31,14,4]]
func icone_secao(p:Vector2,n:int,tinta:Color):
	for j in 5:
		for i in 5:
			if ICONES_SECOES_54[n][j] & (16>>i):
				draw_rect(Rect2(p+Vector2(3*i,3*j),Vector2(3,3)),tinta)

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
		var exibir:String=campos4[n]
		if n==campo and forte.get_string_size(exibir.right(80),0,-1,16).x>248:
			exibir=exibir.right(60)
			while forte.get_string_size(exibir,0,-1,16).x>226:exibir=exibir.substr(1)
			exibir="…"+exibir
		txt(caber52(exibir+(" |" if campo==n else ""),265),r.position.x+12,r.position.y+29,16,CLARO,true,270)
	txt("Município de origem",x+435,y+299,14,NEVE)
	b("origem60","‹",435,312,72)
	b("cidade"+str(municipio),op.CIDADES[municipio],518,312,435,true)
	b("origemmais60","›",966,312,72)
	txt("Capital inicial",x+435,y+377,14,NEVE)
	for n in s.cfg.capital.size():b("capital"+str(n),moedas(s.cfg.capital[n]),435+153*n,389,144,n==capital)
	txt("Cor da frota",x+435,y+457,14,NEVE)
	for n in CORES.size():
		var r:=Rect2(x+435+33*n,y+470,30,34)
		bloco(r,Color(CORES[n]),CLARO if n==cor4 else FUNDO)
		botoes["tom"+str(n)]=r
		if n==cor4:central("✓",r,tinta52(Color(CORES[n])),18)
	txt("Faixa",x+435,y+529,13,NEVE)
	for n in CORES.size():
		var af:=Rect2(x+480+n*27,y+511,24,22)
		botoes["faixa53_"+str(n)]=af
		bloco(af,Color(CORES[n]),CLARO if segunda53==n else FUNDO)
		if segunda53==n:central("✓",af,tinta52(Color(CORES[n])),14)
	for n in 3:b("logo"+str(n),["Selo","Rota","Porto"][n],745+100*n,468,92,n==logo4 and imagem52.is_empty())
	b("png52","Trocar PNG" if imagem52 else "Importar PNG",741,428,161)
	b("remover52","Remover",910,428,126,false,imagem52.is_empty())
	botao("nome52",Rect2(x+595,y+85,129,32),"Ver completo",false,13)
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
	if menu!="Fundação" and not usuario52 and s.perfil:restaurar_marca52()
	bloqueados52.clear()
	if menu=="Fundação":
		fundacao()
		tooltip52()
		return
	cabecalho()
	botoes["caixa5"]=Rect2(largura-573,20,172,68)
	if sobre=="caixa5":draw_rect(botoes.caixa5,MENTA,false,2)
	bloco(Rect2(28,25,260,57),AZUL)
	simbolo(Vector2(32,26),Color(CORES[s.perfil.cor]),s.perfil.logo,s.perfil.fantasia)
	botoes["secempresa52"]=Rect2(22,20,272,68)
	txt(caber52(s.perfil.fantasia,183,17),97,50,17,CLARO,true,185)
	var piso:int=s.cfg.niveis[s.nivel-1][0]
	var meta:int=s.cfg.niveis[s.nivel][0] if s.nivel<s.cfg.niveis.size() else s.xp
	var f:=clampf(float(s.xp-piso)/maxi(1,meta-piso),0,1)
	txt("N%d   %d/%d XP   %d%%"%[s.nivel,s.xp,meta,floori(f*100)],98,69,12,MENTA)
	barra4(98,75,176,f)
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
			var r:=Rect2(a+16,t+53+n*45,186,39)
			var tinta:=botao("sec"+str(n),r,"",menu==SECOES[n],15,n==2 and op.unidade<0)
			icone_secao(r.position+Vector2(13,10),n,tinta)
			txt(SECOES[n],r.position.x+44,r.position.y+25,15,tinta,true,137)
		risco(a+214,t+19,a+214,t+632,BORDA,1)
		txt("CENTRAL DE CONTRATOS" if menu=="Contratos" else menu.to_upper(),x,t+35,15,MENTA)
		txt(s.evento+"     /     "+op.caixa.data(),x+320,t+35,14,NEVE,true,675,HORIZONTAL_ALIGNMENT_RIGHT)
		botao("fechar",Rect2(a+1260,t+10,40,35),"×",false,22)
		match menu:
			"Operação":operacao4()
			"Armazenagem":armazenagem()
			"Automação":unidade60()
			"Imóveis":imoveis4()
			"Equipe":equipe4()
			"Frota":frota4()
			"Mapa":mapa4()
			"Contratos":central4()
			"Clientes":clientes4()
			"Empresa":empresa4()
			"Financeiro":fin.desenhar(self)
			"Guia":guia62()
			"Seguro de cargas":seguro62()
			"Extrato":extrato62()
			"Docas":docas5()
			"Recebimentos":agenda51()
			"Prontidão":situacao51()
			"Tarefas":tarefas51()
			"Inspeção":inspecao53()
			"Marcos":metas52()
			"Avisos":avisos52()
			"Fiscal":fiscal4()
			"Fechamento":mensal()
			"Partida":partida4()
	if s.P62.ativo(s):rodape62()
	elif menu!="Guia":barra5()
	if menu=="" and not s.guia5.get("foco",false):boletim5()
	tooltip52()

func galpao4():
	var i:=op.unidade
	if i<0:return
	var u=op.pat.unidades[i]
	var c=s.atual(op)
	seletor60(u)
	var yy:=altura-168
	var xx:=roundf(largura*0.5-649)
	moldura(xx,yy,1298,91)
	botao("pronto51",Rect2(xx+12,yy+6,353,34),estado51(i)+"    •    %d em estoque   ›"%u.volume.size(),false,14)
	var info:String="Galpão vazio" if u.planta.is_empty() else "Sem contrato ativo"
	if c and c.fase in ["Carregando","Descarregando"] and not c.externo:
		info="%s   •   %d a bordo"%[c.fase,c.carga.size()]
	elif not c.is_empty():info=c.fase+"   •   %d/%d recebidos"%[c.entrada,c.q] if c.externo else c.fase+"   •   %d/%d entregues"%[c.entregue,c.q]
	txt(info,xx+20,yy+63,17,CLARO,true,362)
	if s.guia5.get("foco",false):
		botao("gestao",Rect2(xx+385,yy+22,169,46),"Gestão   G",false,15)
		botao("avisos52",Rect2(xx+573,yy+22,200,46),"Avisos",false,15)
	else:
		for n in 4:botao(["loja","vermapa","sec5","gestao"][n],Rect2(xx+383+n*128,yy+22,121,46),["Loja   L","Mapa   M","Contratos","Gestão   G"][n],false,15)
	if not c.is_empty() and c.fase=="Aguardando saída" and rotulo60(c)=="Validação financeira":
		botao("fila60",Rect2(xx+900,yy+22,246,46),"Validação financeira",false,15)
	elif not c.is_empty() and c.fase in ["Documentação","Aguardando saída"]:
		botao("agir",Rect2(xx+900,yy+22,246,46),("Fiscal em andamento" if c.get("solicitado",false) else "Solicitar documentos") if c.fase=="Documentação" else rotulo60(c),true)
	else:botao("agenda51",Rect2(xx+900,yy+22,246,46),"Recebimentos",false,15)
	for n in 2:botao(["-","+"][n],Rect2(xx+1160+60*n,yy+22,52,46),["−","+"][n],false,20)

func mapa4():
	var boas:bool=s.guia5.get("boas_vindas",false) and op.unidade<0 and s.tutorial
	var topo_mapa:=136 if boas else 58
	var tam:=Vector2(w,479-topo_mapa)
	atlas.position=Vector2(x,y+topo_mapa)
	atlas.realce52=-1
	if local52>=0:
		var g=op.mapa.cd[local52]
		var t:=1.0 if s.guia5.get("reduzir",false) else smoothstep(0.0,320.0,float(Time.get_ticks_msec()-inicio52))
		if inicio52>=0:
			var fator:=minf(tam.x/12140.0,tam.y/5370.0)*3.6
			magn=lerpf(origem_zoom,3.6,t)
			pan=origem_pan.lerp(-(op.mapa.nos[g.no]+Vector2(65,185))*fator,t)
		atlas.realce52=local52 if inicio52>=0 and Time.get_ticks_msec()-inicio52<5500 else -1
		txt(g.id+"   /   "+g.bairro+"   •   %d m²   •   Acesso "%g.area+g.acesso,x,y+34,19,CLARO,true,802)
	elif boas:
		txt("Você dirige a "+caber52(s.perfil.fantasia,449,22),x,y+34,22)
		txt("Seu caixa de "+moedas(op.saldo)+" precisa cobrir galpão, equipe e frota. Você começa em "+s.perfil.cidade+".",x,y+66,16,CLARO,true,1032)
		txt("Primeiro, escolha um imóvel. Alugar preserva dinheiro para equipá-lo. Comprar elimina o aluguel mensal.",x,y+92,16,NEVE,true,1032)
		txt("Cumpra seu primeiro frete com lucro e reinvista para ligar Santos e São Vicente com suas próprias filiais.",x,y+118,15,MENTA,true,1032)
	elif op.mapa.geo.info:
		txt("Baixada Santista",x,y+32,21)
		b("camada61",atlas.CAMADAS[atlas.camada],205,5,145,atlas.camada>0)
		b("rua61","Buscar rua",360,5,122,atlas.busca)
		b("balsa61","Travessias",492,5,136,atlas.travessias)
		b("preferir61","Bertioga • "+("balsa" if s.guia5.get("balsa61",false) else "auto"),637,5,179,s.guia5.get("balsa61",false))
	else:txt("Baixada Santista   /   Corredores regionais",x,y+34,22)
	atlas.desenhar(op,forte,magn,pan,tam,seguir)
	botoes["mapa_drag"]=Rect2(atlas.position,atlas.size)
	b("mapamenos","−",w-204,5,48)
	b("mapamais","+",w-149,5,48)
	b("recentrar","Centro",w-94,5,94)
	if local52>=0:
		b("retorno52","‹  Voltar ao imóvel",0,495,241,true)
		var g=op.mapa.cd[local52]
		txt(g.endereco+"    •    Aluguel "+moedas(g.aluguel)+"/mês",x+263,y+520,15,NEVE,true,780)
	else:
		b("catalogo","Comparar imóveis",0,495,219,not s.tutorial)
		b("seguir","Seguir veículo",230,495,166,seguir,op.frota.ativo<0 and not s.atual(op).get("externo",false))
		b("regional60","Toda a região",412,495,175,magn<0.2)
		b("municipio60",op.CIDADES[op.mapa.cd[im].cidade]+"   ›",599,495,212)
		b("local60","Ver município",825,495,220)

func imoveis4():
	txt("Rede de galpões",x,y+36,23)
	if im<op.mapa.cd.size() and op.mapa.cd[im].no>=0:
		b("no_mapa52","    Ver no mapa",832,4,218)
		var p:=Vector2(x+865,y+21)
		draw_circle(p,7,MENTA)
		draw_circle(p,3,AZUL)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-6,3),p+Vector2(6,3),p+Vector2(0,12)]),MENTA)
	var total:int=op.mapa.cd.size()
	var pagina:=floori(im/7.0)
	for n in range(7*pagina,mini(total,7*pagina+7)):
		var base=op.mapa.cd[n]
		var leg:String=base.id+"   "+(base.bairro if n<7 else op.CIDADES[base.cidade])+("  •  em uso" if n in op.pat.unidades else "")
		b("im4_"+str(n),leg,0,62+49*(n%7),310,n==im)
	b("antim62","‹  Anterior",0,422,145,false,pagina==0)
	b("proxim62","Mais imóveis  ›",153,422,157,false,7*(pagina+1)>=total)
	txt("Página %d de %d"%[pagina+1,ceili(total/7.0)],x,y+502,15,NEVE)
	var a:=x+343
	var g=op.mapa.cd[im]
	var adquirido:bool=im in op.pat.unidades
	var impedido:bool=g.bloqueado or g.status=="Ocupado" or g.no<0
	txt(caber52(g.endereco,689,22),a,y+85,22)
	txt(op.CIDADES[g.cidade]+"    /    "+g.bairro+"    /    "+g.confianca,a,y+117,15,MENTA)
	var linhas=[["Área construída","%d m²    •    %.1f × %.1f m"%[g.area,g.largura,g.comprimento]],["Acesso",g.acesso+"    •    até %d doca(s)"%g.get("docas",3)],["Expansão","%d m² de terreno livre"%g.expansao],["Operação",moedas(g.custo)+" / mês + equipamentos"],["Compra",moedas(g.compra)],["Aluguel",moedas(g.aluguel)+" / mês    •    caução de um mês"]]
	for j in linhas.size():
		bloco(Rect2(a,y+141+45*j,709,40),FUNDO)
		txt(linhas[j][0],a+15,y+166+45*j,15,NEVE)
		txt(linhas[j][1],a+199,y+166+45*j,16)
	if adquirido:unidade5(a)
	var tipo:String="Próprio" if adquirido and op.pat.unidades[im].propria else "Alugado"
	txt(tipo if adquirido else (g.status if impedido else "Aluguel N%d   /   Compra N%d   •   entrega sem equipamentos"%[s.P62.predio(g),maxi(10,s.P62.predio(g))]),a,y+446,16,OURO)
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
	seletor60(u)
	var lista=[11,1,5,10,12,2,3,0,6,7,4,13,14,8,15,16,17,18,19,20,21]
	if s.P62.ativo(s):
		lista=[22,1,5,10,12,2,3,0,6,7,4,13,14,8,15,16,17,18,19,20,21]
		if not u.get("vista",0):
			botao("posicoes",Rect2(x+4,y+39,335,28),"Armazenagem   •   Ver posições   ›",true,14)
	if u.get("vista",0):lista=[5,7,4,13]
	for n in lista.size():
		var k:int=lista[n]
		var r:=Rect2(x+4+170*(n%2),y+(70+27*floori(n/2.0) if s.P62.ativo(s) and not u.get("vista",0) else 39+30*floori(n/2.0)),165,26)
		botao("peca"+str(k),r,["Doca","Porta-paletes","Esteira","Empilhadeira","Escritório","Computador","Segurança","Fiscal avançado","Ampliação","Legado","Bancada","Prateleira","Paleteira","Arquivo","Automação","Baia de motos","Triagem","Expedição","Niveladora","Paleteira elétrica","Empilh. industrial","Semielétrica","Área no chão"][k],peca==k,13)
	if mapa.mover>=0:peca=mapa.escolha
	if s.P62.ativo(s) and peca==11 and mapa.mover<0:peca=22
	var item=s.cfg.itens[peca]
	var d=op.Planta.dim(peca,mapa.giro)
	var req:int=item[5]
	txt(item[0]+"   /   N%d"%s.P62.ITENS[peca],x+7,y+393,17,MENTA)
	var detalhe:="Mesa + PC + cadeira" if peca==5 else "Cap. %d"%item[2]
	if peca==0:detalhe="Docas • %d de %d"%[u.equip[0],mini(3,op.mapa.cd[op.unidade].get("docas",3))]
	if peca==22:detalhe="1 palete • 1.200 kg"
	if peca==1:detalhe="2 vagas × 3 níveis"
	if peca in Pal53.MAQUINAS:detalhe="%d kg  •  %d un/s"%[Pal53.KG[peca],Pal53.VELOCIDADE[peca]]
	txt(moedas(item[1])+"    /    %d × %d    /    "%[d.x,d.y]+detalhe,x+7,y+426,15)
	txt("%d kWh/mês    •    Manutenção %s"%[item[3],moedas(item[4])],x+7,y+452,14,NEVE)
	txt("Exige "+s.cfg.itens[req][0] if req>=0 else "Instalados aqui    •    "+str(u.equip[peca]),x+7,y+478,14,NEVE)
	if mapa.mover>=0:
		b("vender4","Vender "+moedas(roundi(item[1]*s.cfg.economia.revenda)),5,495,140)
		b("troca","Substituir",155,495,180,true)
		txt("Q / E • girar    |    Clique para mover",x+7,y+560,14,MENTA)
	elif peca==8:
		var livre:int=op.mapa.cd[op.unidade].expansao-int(u.equip[8])*20
		b("expandir4","Obra em curso" if u.has("ampliando") else "+20 m²   /   1h12 de obra",5,495,330,true,livre<20 or u.has("ampliando"))
		txt("Terreno livre    •    %d m²"%livre,x+7,y+559,14,MENTA)
	else:
		b("cancelaritem","Cancelar seleção   •   Esc",5,495,330,false,mapa.escolha<0 and s.substituindo<0)
		var dica4:="Selecione uma peça para comprar ou mover."
		if mapa.escolha>=0:dica4="Q / E • girar    |    Verde para instalar"
		if mapa.escolha==0:dica4="Duas células na fachada • acesso por trás"
		if s.substituindo>=0:dica4="Escolha a nova peça e clique no piso."
		txt(dica4,x+7,y+559,14,MENTA)
	var rodape:="Revenda por %d%% do preço original."%roundi(s.cfg.economia.revenda*100)
	if peca==22:rodape="Pinte as vagas e preserve a frente livre."
	if peca==1:rodape="Elevação exige empilhadeira e operador."
	if peca in [12,19]:rodape="Requer operador e doca nivelada ou plataforma."
	if peca in [3,20,21]:rodape="Requer operador de empilhadeira."
	txt(rodape,x+7,y+590,14,NEVE)

func equipe4():
	txt("Equipe da unidade",x,y+40,23)
	if op.unidade>=0:b("tarefas51","Tarefas da equipe",785,11,251)
	if op.unidade<0:txt("Escolha um imóvel para começar.",x,y+100);return
	for j in op.pat.CARGOS.size():
		var px:float=545*(j%2)
		var py:float=64+64*floori(j/2.0)
		bloco(Rect2(x+px,y+py,510,60),FUNDO)
		txt(op.pat.CARGOS[j],x+px+16,y+py+23,16)
		txt("%d na unidade    •    %s / mês"%[s.pessoal(op,op.unidade,j),moedas(op.pat.SALARIOS[j])],x+px+16,y+py+46,14,NEVE)
		b("admitir4_"+str(j),"Nível %d"%s.P62.CARGOS[j] if s.nivel<s.P62.CARGOS[j] else "Contratar",px+350,py+10,143,j in [0,4,8,13] and s.pessoal(op,op.unidade,j)==0)
	txt("Admissão de 10% do salário    •    Folha da empresa "+moedas(op.pat.folha())+" / mês",x,y+530,16,MENTA)

var segunda53:=1
var modelo53:=1
var pagina53:=0
var categoria53:=""
var id53
var funcao53:=0
var pagina_palete:=0
var pre53=preload("res://src/carroceria53.gd").new()
const Pal53=preload("res://src/paletes53.gd")
const V53=preload("res://src/veiculos53.gd")
const ORDEM53=[0,1,7,2,3,4,5,8,6,9,10,11,12]

func frota4():
	txt("Garagem",x,y+39,23)
	if op.unidade<0:txt("Escolha um imóvel para começar.",x,y+100);return
	var f=op.frota
	var pref:int=op.pat.unidades[op.unidade].get("preferencia",-1)
	b("garagem53","Meus veículos",380,10,210,false,not f.carros.any(func(a):return a.unidade==op.unidade))
	b("pref5","Usar    •    "+(f.carros[pref].placa+"  "+f.MODELOS[f.carros[pref].tipo][0] if pref>=0 else "Melhor disponível")+"    ›",610,10,420)
	for n in 7:
		var idx:=pagina53*7+n
		if idx>=ORDEM53.size():break
		var j:int=ORDEM53[idx]
		var m=f.MODELOS[j]
		var py:=67+57*n
		var off:=not V53.acesso(op,op.unidade,j)
		b("modelo53_"+str(j),m[0],0,py,180,j==modelo53)
		txt(moedas(m[1]),x+192,y+py+25,14,OURO)
		b("avista"+str(j),"Nível %d"%s.P62.VEICULOS[j] if s.nivel<s.P62.VEICULOS[j] else ("Comprar" if not off else "Sem acesso"),300,py,119,false,off or op.saldo<m[1])
		b("fin4_"+str(j),"Financiar",426,py,116,false,off or op.saldo<roundi(m[1]*0.3))
	b("pag53","Linha pesada   ›" if not pagina53 else "‹   Linha urbana",0,477,205)
	txt("Entrada de 30% + 10 parcelas com 12% sobre o saldo.",x+218,y+501,12,NEVE)
	var m=f.MODELOS[modelo53]
	bloco(Rect2(x+568,y+64,472,452),FUNDO,BORDA)
	txt(m[0],x+591,y+101,21)
	if modelo53 in [0,1,2,7]:b("locar62","Locar • "+moedas(ceili(m[1]*0.08))+"/mês",790,75,239,true)
	var forma=V53.FORMA[modelo53]
	var tamanho:float=forma[1]+forma[3]
	var escala53:=minf(2.4,139/(tamanho*1.02+forma[2]))
	for r in 7:risco(x+598+r*45,y+186,x+695+r*45,y+234,BORDA,1)
	pre53.pintar(self,Vector2(x+802+tamanho*escala53,y+176-(tamanho-18)*escala53/2),modelo53,0,0,s.perfil,"LE-001",false,{},escala53)
	var info:=[
		"%d kg    /    %.1f m³    /    %d paletes"%[m[2],m[3]*m[4]*m[5],V53.PALETES[modelo53]],
		"%d eixos   •   %.1f km/l    •    %.0f km por tanque"%[forma[5].size(),m[6],V53.autonomia(m,modelo53)],
		"Manutenção   R$ %.2f/km     •     Seguro %s/mês"%[V53.MANUT[modelo53],moedas(m[7])],
		("Baia de moto" if not modelo53 else ("Doca • acesso médio + segurança + área" if V53.CATEGORIA[modelo53]==6 else "Doca • "+Patio.METODO[modelo53])),
		"Engate um implemento em Meus veículos." if modelo53==10 else ("Acesso liberado nesta unidade" if V53.acesso(op,op.unidade,modelo53) else "Consulte o acesso e a área em Imóveis.")]
	for j in info.size():txt(info[j],x+590,y+307+42*j,15,MENTA if not j else NEVE)

func operacao4():
	txt("Operação",x,y+44,22)
	if op.unidade<0:txt("Escolha um imóvel para começar.",x,y+100);return
	var c=s.atual(op)
	var u=op.pat.unidades[op.unidade]
	if s.P62.ativo(s):
		var d=s.Dep.capacidade(op,op.unidade)
		linha("Posições","%d ocupadas • %d livres"%[d.ocupadas,d.disponivel],0)
		b("posicoes","Armazenagem   ›",444,11,226,true)
	else:linha("Em estoque","%d / %d"%[u.volume.size(),s.capacidade(u)],0)
	linha("Equipamentos","%d instalados"%u.planta.size(),0,1)
	linha("Custos extras",moedas(u.energia+u.manut)+" / mês",1)
	linha("Veículo","Do cliente" if c and c.modo==1 else Patio.placa(op,c) if c and c.externo else (op.frota.carro().placa if op.frota.ativo>=0 else "Sem veículo"),1,1)
	b("agenda51","Recebimentos",745,186,248,true)
	b("pronto51",estado51(op.unidade)+"   ›",690,11,323)
	if not c.is_empty() and c.veiculo>=0 and not c.externo and not s.P62.ativo(s):
		var motorista=op.pat.equipe[c.motorista].nome if c.motorista>=0 else "Alocado"
		txt("Motorista  "+motorista+"    •    %d no veículo    •    %d em execução"%[c.carga.size(),Patio.servicos(s,op.unidade).size()],x+146,y+42,14,MENTA,true,530)
	if c.is_empty():
		txt("Sem contrato em andamento" if not u.reserva else "Destino reservado para "+u.reserva,x,y+240,20,OURO)
		b("sec5op","Ver oportunidades",0,278,256,true)
	else:
		txt(caber52(c.id+"   •   "+("Só armazenagem" if c.modo==1 else s.cfg.clientes[c.cliente].nome)+"   /   "+c.fase,731,19),x,y+220,19,OURO)
		txt("%d de %d volumes confirmados    •    %.1f h até o prazo    •    %s"%[c.entregue,c.q,maxf(0,c.inicio+c.prazo-op.tempo)/5.0,c.fiscal],x,y+258,16)
		var fiscal_pendente:bool=c.fase=="Documentação" and not c.get("solicitado",false)
		var acao:=rotulo60(c) if c.fase=="Aguardando saída" else ("Emitir documentos" if fiscal_pendente else "Em andamento")
		b("agir",acao,0,295,226,true,not fiscal_pendente and c.fase!="Aguardando saída")
		b("cancelar4","Confirmar rescisão" if confirmar==c.id else "Rescindir contrato",240,295,220)
		b("rota4","Acompanhar no mapa",475,295,252)
		txt("Multa por rescisão    "+moedas(roundi(c.valor*s.cfg.economia.multa)),x,y+377,15,NEVE)
		if c.get("paletes",[]):
			b("lotes54","Paletes  /  %d   ›"%c.paletes.size(),742,295,249)
			var tr=c.transporte
			if tr:
				txt(tr.palete+"   •   "+Pal53.ETAPAS[tr.passo],x+375,y+377,15,MENTA)
				draw_rect(Rect2(x+772,y+367,219,6),BORDA)
				draw_rect(Rect2(x+772,y+367,219*(tr.passo+minf(1,tr.tempo/tr.tempos[tr.passo]))/9,6),MENTA)
	b("painel60","Automação e obras   ›",0,448,307,true)
	b("galpao4","Ver galpão",320,448,206)
	b("baias5","Docas e fila",539,448,198,true)
	b("proxct","Alternar contrato    ›",750,448,242,false,Patio.servicos(s,op.unidade).size()<2)
	var aviso:String=c.get("bloqueio","")
	txt(caber52(aviso,1000,15) if aviso else "Com fiscal e financeiro na escala, a equipe confere a carga e libera o veículo.",x,y+528,15,OURO if aviso else NEVE)
	if s.retiradas.any(func(r):return r.unidade==op.unidade):txt("O cliente retira a carga transferida após um dia.",x,y+411,15,MENTA)
	elif not c.is_empty() and c.veiculo>=0:
		var id_caixa:int=c.mao_id if c.mao_id>=0 else (c.carga.back().id if c.carga else -1)
		var kg:=0.0
		for item in c.carga:kg+=item.kg
		var bases:int=c.get("paletes",[]).filter(func(p):return p.estado=="A bordo").size()
		var info5:="Carga  %d/%d volumes    •    %.1f kg    •    %.3f m³"%[c.carga.size(),c.remessa.get("cap",0) if c.externo else c.cap,kg+20*bases,c.m3*c.carga.size()+0.16*bases]
		if id_caixa>=0:info5+="    /    Último volume  #%05d    •    "%id_caixa+op.produtos.itens[id_caixa].local
		txt(info5,x,y+411,15,MENTA,true,w)


func central4():
	for n in FILTROS.size():botao("filtro"+str(n),Rect2(x+132*n,y+8,126,36),FILTROS[n],filtro==n,14)
	ids4=[]
	var planos:={}
	for c in s.ofertas.values():
		if so_armazenagem and c.modo!=1:continue
		if c.estado!=ESTADOS[filtro] or (cliente_filtro!=-1 and c.cliente!=cliente_filtro):continue
		if c.estado=="Oferta":
			var p=Mercado.analisar(s,op,c)
			if (filtro==3)!=bool(p.faltas.size()):continue
			planos[c.id]=p
		ids4.append(c.id)
	if filtro not in [0,3]:ids4.reverse()
	if filtro in [0,3] and op.unidade>=0:
		# Prioriza a oferta local de entrada, sem esconder as demais modalidades.
		var cidade_local=op.CIDADES[op.mapa.cd[op.unidade].cidade]
		var locais=[]
		var diarias=[]
		var outras=[]
		for id in ids4:
			var item=s.ofertas[id]
			if not Mercado.diaria(item):outras.append(id)
			elif s.cfg.clientes[item.cliente].cidade==cidade_local:locais.append(id)
			else:diarias.append(id)
		ids4=locais+diarias+outras
	if cliente_filtro>=0:b("todos","Remover filtro de cliente",0,53,286,true)
	else:
		b("todos62","Todos",0,53,86,not so_armazenagem)
		b("armazenagem62","Só armazenagem",94,53,197,so_armazenagem)
	if ids4.is_empty():
		if filtro==0 and cliente_filtro<0 and s.P62.ativo(s):
			inicio_armazenagem62()
		else:
			txt("Nenhum contrato nesta seleção.",x+320,y+194,21)
			b("todos62v","Ver todas as modalidades",320,265,270,true)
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
		txt(caber52(id+"    /    "+("Só armazenagem" if item.modo==1 else item.titulo),271,13),x+10,r.position.y+40,13,MENTA)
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
	var armazenagem:bool=c.modo==1
	var indefinido:bool=not armazenagem and p.veiculo<0
	var nome_tipo:String=c.titulo
	if armazenagem:
		nome_tipo="SÓ ARMAZENAGEM"
		if c.has("dias62"):nome_tipo+="   •   "+("1 dia" if c.dias62==1 else "%d dias"%c.dias62)
	txt(c.id+"    /    "+nome_tipo+"    /    "+("Bloqueado" if filtro==3 else c.estado),a+73,y+109,15,MENTA)
	if armazenagem:
		txt("O cliente entrega e retira a carga. Você não precisa de veículo nem motorista.",a,y+145,15,OURO,true,731)
	else:
		var trecho:String="   •   Selecione uma frota compatível" if indefinido else "    •    %.1f km no total"%p.dist
		txt(caber52(p.origem_txt+"   →   "+p.destino+trecho,731,15),a,y+145,15,CLARO)
	if arquivo:
		txt("Oferta encerrada sem contratação.",a,y+211,21,OURO)
		txt("Valor oferecido    "+moedas(c.valor)+"    •    %d volumes    •    0 XP"%c.q,a,y+273,16)
		if c.estado=="Vencido" and c.no>=0:txt("Concorrente    "+s.rivais[c.rival].nome+"    /    "+moedas(c.lance),a,y+320,16,NEVE)
	elif c.estado in ["Oferta","Ativo"]:
		var linhas=[
			["Receita prevista",moedas(p.valor),"Pagamento","Antecipado" if c.get("antecipado",false) else ("D+%d"%c.pg if c.pg else "Na entrega")],
			["Despesas",moedas(p.custo),"Tributos",moedas(p.trib)],
			["Margem prevista",moedas(p.lucro),"Experiência","%d XP + bônus"%p.prev],
			["Armazenar","%d volumes"%c.q,"Carga","%d kg • %.2f m³"%[c.kg*c.q,c.m3*c.q]],
			["Transporte",p.modelo,"Documentos",p.fiscal],
			["Prazo","%.1f dias"%(c.prazo/120.0),"Critérios","Nív. %d • Conf. %d"%[p.exige,c.conf]],
			["Multa",moedas(roundi(p.valor*s.cfg.economia.multa)),"Bônus",moedas(roundi(p.valor*s.cfg.economia.bonus))]]
		if armazenagem:
			linhas[0][3]="Após a retirada" if c.pg==0 else "Retirada + %d dias"%c.pg
			linhas[4]=["Transporte","Pelo cliente","Motorista próprio","Dispensado"]
			if c.has("dias62"):
				linhas[5][0]="Armazenagem"
				linhas[5][1]="1 dia" if c.dias62==1 else "%d dias"%c.dias62
		elif indefinido:
			linhas[1]=["Despesas","A calcular","Tributos","A calcular"]
			linhas[2]=["Margem prevista","A calcular","Experiência","A calcular"]
			linhas[6][1]="A calcular"
			linhas[6][3]="A calcular"
		resumo4(linhas)
		var info:String="Risco de atraso"+(" e avaria" if c.nivel>=2 else "")+"   •   "+str(p.viagens)+" viagem(ns)"
		if c.modo==2 and p.via.size()>1:info+="   •   Distribuição em duas paradas"
		if c.estado=="Oferta" and not indefinido and p.via:
			var travessia61=p.via.filter(func(t):return t.size()>6 and t[6]!=0)
			if travessia61:info=travessia61[0][3]+"    •    tarifas previstas "+moedas(p.tarifa)
		if c.estado=="Ativo":info=("Armazenando" if c.fase=="Guarda" else c.fase)+"   •   %d/%d volumes   •   %.1f h até o prazo"%[c.entregue,c.q,maxf(0,c.inicio+c.prazo-op.tempo)/5.0]
		if c.estado=="Oferta" and p.get("taxa62",0):info="Risco estimado %.2f%%  •  adicional %s  •  %.1f km  •  %d paradas"%[p.taxa62*100,moedas(p.valor-c.valor),p.dist,maxi(1,p.paradas62.size())]
		if armazenagem and c.estado=="Oferta":
			info="Sua equipe recebe, confere, armazena e separa os volumes para a retirada."
			if c.has("min62") and p.grupos:
				var livres:int=s.Dep.capacidade(op,p.unidade,20+p.grupos[0].q*c.kg).disponivel
				info="Posições necessárias • %d    /    Livres • %d    /    A equipe atende em fila."%[p.grupos.size(),livres]
		if c.estado=="Ativo" and c.get("paradas62",[]) and c.entregue<c.q:info="Próxima • "+c.paradas62[c.entregue].endereco+"   /   %d de %d entregues"%[c.entregue,c.q]
		if p.faltas:
			motivos62=p.faltas
			txt(caber52(p.faltas[0],465,15),a,y+438,15,SALMAO)
			txt(caber52(p.faltas[1],465,14) if p.faltas.size()>1 else "Resolva o requisito para aceitar.",a,y+462,14,NEVE)
			b("motivos62","Ver requisitos (%d)"%p.faltas.size(),792,426,262)
		else:
			txt(caber52(info,730,15),a,y+438,15,OURO)
			txt(c.origem if c.origem!="" else ("Lance de "+s.rivais[c.rival].nome+"    "+moedas(c.lance)+"    •    Oferta por %d dia(s)"%maxi(0,c.expira-op.caixa.dia)),a,y+466,14,NEVE)
		if c.estado=="Oferta":
			if p.faltas and not armazenagem and s.nivel<6 and s.P62.ativo(s):
				b("buscar62","Só armazenagem",317,496,193,true)
			else:b("aceitar4","Disputar" if c.modo==10 else "Aceitar",317,496,165,true,not p.faltas.is_empty())
			b("negociar4","Negociar",518,496,137,false,c.negociado)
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
	topo(caber52(s.perfil.nome,697,22),historico4,maxi(1,ceili(s.historico.size()/3.0)),"historico4")
	b("nome52","Nome completo",708,15,166)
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
		var nota:Dictionary=d.get("nota_cliente",{})
		var origem:String=nota.get("numero","Sem referência")+"   /   "+nota.get("emitente","Cliente")
		txt(caber52("Fiscal   "+d.get("responsavel","Arquivo anterior")+"     •     Nota do cliente   "+origem,1000,15),x,y+442,15,MENTA)
	txt("Simulação sem valor fiscal. Nenhum documento é enviado.",x,y+503,15,OURO)

func partida4():
	txt("Sua carreira",x,y+45,24)
	b("foco52","Foco   •   "+("Ligado" if s.guia5.get("foco",false) else "Desligado"),772,82,256)
	b("mov52","Movimento   •   "+("Reduzido" if s.guia5.get("reduzir",false) else "Normal"),772,163,256)
	b("avisos52","Avisos",772,9,256)
	b("salvar","Salvar   •   F5",0,82,233,true)
	b("carregar","Carregar   •   F9",244,82,235)
	b("nova4","Confirmar nova carreira" if confirmar=="nova" else "Nova carreira",490,82,260)
	b("guia","Tutorial   •   "+("Ligado" if s.tutorial else "Desligado"),0,163,233)
	b("licenca","Licenças",244,163,235)
	b("inicio","Salvar e voltar ao menu",490,163,260)
	txt("A nova empresa substitui o salvamento automático ao ser fundada. Use F5 para guardar esta partida.",x,y+251,15,NEVE)
	for n in 5:txt(["L   Loja    /    G   Operação    /    C   Contratos    /    M   Mapa","Tab   Alternar galpões    /    Esc   Fechar ou cancelar uma seleção","Espaço   Pausa    /    1, 5, 0   Ritmo 1×, 5×, 10×    /    F11   Tela cheia","Arraste o cenário para navegar. Use a roda do mouse para ampliar.","A carreira e o terminal clássico têm salvamentos separados."][n],x,y+317+n*40,16)


func janela4(nome:String):
	var cia=op.cia
	if nome!="Mapa":cia.guia5.boas_vindas=false;local52=-1;estado_mapa=[]
	if nome=="Loja":cia.guia5.loja=true
	if nome=="Imóveis":cia.guia5.mapa=true
	if cia.concluidos:
		if nome=="Financeiro":cia.guia5.fin=true
		if nome=="Fiscal":cia.guia5.fiscal=true
		if nome=="Imóveis" and cia.guia5.get("fiscal",false):cia.guia5.expansao=true
	menu=nome
	so_armazenagem=false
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
	if k not in ["indicar52","meta5"]:destacar52=""
	if s.P62.ativo(s) and acao62(k):queue_redraw();return
	if acao60(k):queue_redraw();return
	if acao53(k):queue_redraw();return
	if acao52(k):queue_redraw();return
	if menu=="Fundação":
		if k.begins_with("campo"):campo=int(k.right(1));limpar_campo=true
		elif k.begins_with("logo"):logo4=int(k.right(1));limpar_logo52();mensagem4=""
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
			var p={"secundaria":segunda53,"png":imagem52,"nome":campos4[0],"fantasia":campos4[1],"dono":campos4[2],"codigo":campos4[3],"cor":cor4,"logo":logo4,"cidade":op.CIDADES[municipio]}
			s.iniciar(op,p,int(s.cfg.capital[capital]),guia)
			s.guia5.boas_vindas=false
			usuario52=true
			im=14+3*municipio
			campo=-1
			janela4("Imóveis")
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
		mapa.giro=0
		mapa.previa62=peca==8
		mapa.escolha=peca if peca!=8 else -1
		mapa.sugestao52=op.Planta.AUTO
		if s.tutorial and not s.concluidos and menu=="Loja":Tutorial62.sugerir(self)
	elif k.begins_with("admitir4_"):s.contratar(op,i,int(k.get_slice("_",1)))
	elif k.begins_with("avista") or k.begins_with("fin4_"):s.comprar_veiculo(op,i,int(k.substr(6) if k.begins_with("avista") else k.substr(5)),k.begins_with("fin"))
	elif k.begins_with("filtro"):filtro=int(k.right(1));alvo4=""
	elif k.begins_with("ver_"):alvo4=k.substr(4)
	elif k.begins_with("reg"):super(k)
	else:
		match k:
			"pausa","1","2","4","5","10","-","+","centro","licenca","acelerar","recentrar","mapamais","mapamenos","seguir","salvar","carregar","pag-","pag+","mes-","mes+","pagar","parcela","doc-","doc+":super(k)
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
			"auto4":op.pat.unidades[i].manual=not Patio.Turno.manual(op,i)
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
			"guia":s.tutorial=not s.tutorial;s.guia5.recolher=false;s.guia5.pulos=[]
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
	barra_objetivo52()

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
		if menu!="Automação":janela4("Operação")
	elif k=="guia5":
		aula=mini(17,Guia.nivel(op))
		janela4("Guia")
	elif k in ["aula-","aula+"]:
		if not s.guia5.has("pulos"):s.guia5.pulos=[]
		if k=="aula+" and aula not in s.guia5.pulos:s.guia5.pulos.append(aula)
		aula=posmod(aula+(1 if k=="aula+" else -1),18)
		if k=="aula-":s.guia5.pulos.erase(aula)
	elif k=="aulaauto":s.tutorial=true;s.guia5.recolher=false;aula=mini(17,Guia.nivel(op));s.guia5.pulos=[]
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
	for t in op.frota.MODELOS.size():
		if Patio.tem(op,i,t,"Recebimento"):entrada=true
		if op.frota.carros.any(func(v):return v.unidade==i and v.tipo==t) and Patio.tem(op,i,t,"Expedição"):saida=true
	var no:int=op.mapa.cd[i].no
	return [
		["Triagem de entrada",a[16]>0,"sec2"],["Equipamento com operador",not s.Dep.maquinas(op,i).is_empty(),"sec2"],
		["Chão ou porta-paletes",a[1]>0 or (a.size()>22 and a[22]>0),"sec2"],["Área de expedição",a[17]>0,"sec2"],
		["Doca ou baia de motos",a[0]+a[15]>0,"sec2"],["Auxiliar na unidade",s.pessoal(op,i,0)>0,"sec3"],
		["Condutor na unidade",s.pessoal(op,i,4)+s.pessoal(op,i,11)>0,"sec3"],["Veículo próprio",op.frota.carros.any(func(v):return v.unidade==i),"sec4"],
		["Baia de recebimento",entrada,"baias5"],["Expedição compatível com a frota",saida,"baias5"],
		["Espaço no estoque",s.Dep.capacidade(op,i).disponivel>0,"sec2"],["Via e corredor livres",no>=0 and not op.mapa.arestas[no].is_empty() and Patio.acesso(u,-1,Vector2i.ZERO,-1),"galpao4"]]

func estado51(i:int)->String:
	var u=op.pat.unidades[i]
	if not u.planta:return "Galpão vazio"
	if s.P62.ativo(s) and not op.frota.carros and Patio.minimo(op,i,true).is_empty() and s.pessoal(op,i,0):return "Armazenagem"
	var l:=requisitos51(i)
	if not l[11][1] or op.caixa.dividas.any(func(d):return d.fiscal):return "Bloqueado"
	if not l[4][1] or not l[0][1] or not l[1][1] or not l[2][1]:return "Em estruturação"
	if not l[8][1] or not l[10][1] or not l[5][1]:return "Comprometido"
	if Patio.Turno.fiscal(op,i):return "Fiscal pendente"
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
	var aviso:=Patio.Turno.fiscal(op,i,true)
	txt(aviso if aviso else "Fiscal pronto. Para paletes, confira o equipamento, o operador e o nivelamento da doca.",x,y+463,15,OURO if aviso else MENTA)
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
		var tarefa:String=["Disponível","Aguarda conferência","Aguarda separação","Aguarda palete","Aguarda viagem","Supervisão do turno","Gestão da unidade","Administração","Apuração fiscal","Manutenção preventiva","Aguarda paleteira","Aguarda malote","Aguarda estoque","Validação financeira"][a.cargo]
		for c in Patio.servicos(s,i):
			if j in [c.aux,c.motorista,c.operador,c.get("conferente",-1)]:
				tarefa=c.id+"   /   "+("Aguarda expedição" if j==c.motorista and c.externo else c.fase)
		var reserva=op.pat.unidades[i].reserva
		if reserva in s.ativos and s.ofertas[reserva].get("dest_aux",-1)==j:tarefa=reserva+"   /   Receber transferência"
		if a.afastado:tarefa="Afastado"
		if a.has("viagem"):tarefa="Em transferência • "+op.mapa.cd[a.viagem.para].id
		var py:=66+58*n
		bloco(Rect2(x,y+py,1030,51),FUNDO)
		b("pessoa53_"+str(j),a.nome+"  ›",8,py+6,181)
		txt(op.pat.CARGOS[a.cargo],x+207,y+py+31,15,NEVE)
		var trabalho:=Patio.Turno.ocupado(op,j)
		if trabalho:tarefa=trabalho.id+" • "+trabalho.funcao+" • "+trabalho.fase
		txt(caber52(tarefa,393,14),x+433,y+py+31,14,MENTA,true,393)
		txt(moedas(a.salario)+" / mês",x+850,y+py+31,15,OURO)
	b("sec3","Contratar",0,487,231)
	b("mais51","Mais pessoas   ›",782,487,238,false,lista.size()<=7)


# Experiência da carreira 0.5.2
const Rota52=preload("res://src/rota52.gd")
var destacar52:=""
var ate52:=0
var ultimo52:=""
var pagina_avisos:=0
var bloqueados52:={}
var dica52:=""
var local52:=-1
var inicio52:=0
var origem_pan:=Vector2.ZERO
var origem_zoom:=1.0
var estado_mapa:=[]
var avanco52:=-10000
var imagem52:=PackedByteArray()
var marca52:Texture2D
var usuario52:=false
var seletor_png:FileDialog
var consulta52:AcceptDialog
var texto52:TextEdit

func _ready():
	super()
	seletor_png=FileDialog.new()
	seletor_png.access=FileDialog.ACCESS_FILESYSTEM
	seletor_png.file_mode=FileDialog.FILE_MODE_OPEN_FILE
	seletor_png.filters=PackedStringArray(["*.png ; Logotipo PNG"])
	seletor_png.title="Escolher logotipo da empresa"
	seletor_png.file_selected.connect(importar52)
	add_child(seletor_png)
	consulta52=AcceptDialog.new()
	consulta52.title="Razão social completa"
	texto52=TextEdit.new()
	texto52.editable=false
	texto52.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	texto52.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	texto52.custom_minimum_size=Vector2(560,185)
	consulta52.add_child(texto52)
	add_child(consulta52)

func caber52(t:String,lim:float,pt:int=16)->String:
	if t.length()<150 and forte.get_string_size(t,0,-1,pt).x<=lim:return t
	var a:=0
	var b:=mini(t.length(),150)
	while a<b:
		var m:=ceili((a+b)*0.5)
		if forte.get_string_size(t.left(m)+"…",0,-1,pt).x<=lim:a=m
		else:b=m-1
	return t.left(a)+"…"

func registrar52():
	var g=s.guia5
	var hist:Array=g.get("avisos",[])
	if hist:
		var id:String=str(hist[0])
		if id!=ultimo52:
			ultimo52=id
			ate52=Time.get_ticks_msec()+8500

func metas52():
	var g=s.guia5
	var a:=Rota52.valores(op)
	txt("Crescimento da empresa",x,y+43,23)
	b("avisos52","Histórico de avisos",771,11,260)
	txt("Metas opcionais    •    Escolha sua estratégia. Os marcos não alteram o saldo nem concedem XP.",x,y+80,15,NEVE)
	for j in Rota52.ALVOS.size():
		var py:=97+j*52
		var item=Rota52.ALVOS[j]
		var feito:bool=j in g.get("marcos",[])
		bloco(Rect2(x,y+py,1042,46),FUNDO)
		txt(["Início","Início","Início","Expansão","Expansão","Rede","Rede","Rede"][j],x+13,y+py+28,14,MENTA)
		txt(item[0],x+127,y+py+29,16)
		txt("Concluído" if feito else ("%d de %d"%[a[j],Rota52.LIMITE[j]]),x+457,y+py+28,14,MENTA if feito else CLARO)
		barra4(x+617,y+py+18,209,1.0 if feito else float(a[j])/Rota52.LIMITE[j])
		b("alvo52_"+str(j),"Consultar" if feito else "Mostrar onde",852,py+4,175)

func avisos52():
	txt("Histórico de avisos",x,y+40,22)
	b("metas52","Metas da empresa",774,10,259)
	var lista:Array=s.guia5.get("avisos",[])
	if not lista:txt("As mensagens da operação aparecerão aqui.",x,y+108,16,NEVE)
	pagina_avisos=posmod(pagina_avisos,maxi(1,ceili(lista.size()/8.0)))
	for n in mini(8,lista.size()-pagina_avisos*8):
		var item=lista[pagina_avisos*8+n]
		var yy:=y+69+50*n
		bloco(Rect2(x,yy,1040,45),FUNDO)
		txt(item[0],x+14,yy+28,15,MENTA)
		txt(caber52(item[1],922,15),x+98,yy+28,15)
	b("anterior52","Anteriores",0,487,224,false,lista.size()<=8)

func barra_objetivo52():
	var g=s.guia5
	var proximo:=Rota52.atualizar(op)
	var etapa:=Guia.nivel(op)
	var meta:=Rota52.abrir(self,etapa,proximo)
	var habilitado:bool=s.tutorial and etapa not in g.get("pulos",[])
	var aberto:bool=habilitado and not g.get("recolher",false)
	var no_mundo:=menu=="" or menu=="Loja"
	var px:=roundf((largura-1298)*0.5) if menu=="" else (26.0 if menu=="Loja" else x)
	var py:=altura-68 if no_mundo else y+543
	var tam:=1298.0 if menu=="" else (largura-425.0 if menu=="Loja" else 1057.0)
	var item:String=Guia.TITULOS[etapa] if etapa<18 else (Rota52.ALVOS[proximo][0] if proximo>=0 else "Rede consolidada")
	var motivo:String=Rota52.PORQUE[etapa] if etapa<18 else "Você escolhe o próximo investimento."
	var c=s.atual(op) if op.unidade>=0 else {}
	if c and s.concluidos:
		item=c.fase
		motivo=c.id+"   •   %d de %d entregues"%[c.entregue,c.q]
	if pausado:item="Simulação em pausa"
	var titulo:String=("OBJETIVO ATUAL    %02d/18"%mini(18,etapa+1)) if etapa<18 else "PRÓXIMO MARCO"
	if c and s.concluidos:titulo="OPERAÇÃO ATIVA"
	var tempo:=Time.get_ticks_msec()
	var orientacao:String=meta[0]
	var alvo:String=meta[1]
	if g.get("ultima",etapa)!=etapa and etapa>int(g.get("ultima",0)):
		avanco52=tempo
	g.ultima=etapa
	registrar52()
	var altura52:=53.0
	if not aberto:
		botao("recolher52" if habilitado else "guia5",Rect2(px,py+8,255,38),"Exibir objetivo   +" if habilitado else "Consultar guia",false,15)
		if habilitado:botao("guia5",Rect2(px+266,py+8,121,38),"Guia",false,15)
		if c and c.bloqueio:txt(caber52(c.bloqueio,tam-600,15),px+408,py+34,15,OURO)
		botao("metas52",Rect2(px+tam-163,py+8,162,38),"Metas e avisos",false,14)
	else:
		var r:=Rect2(px,py,tam,altura52)
		zonas.append(r)
		bloco(r,FUNDO,BORDA,3)
		draw_rect(Rect2(px,py,5,altura52),MENTA)
		botao("guia5",Rect2(px+10,py+7,188,38),titulo,false,13)
		var frac:float=float(etapa)/18.0 if etapa<18 else g.marcos.size()/8.0
		draw_rect(Rect2(px+11,py+47,186*frac,3),MENTA)
		var limite:=tam-525
		txt(caber52(item+"   •   "+orientacao,limite,15) if item.length()+orientacao.length()<56 else caber52(orientacao,limite,15),px+211,py+21,15)
		txt(caber52(motivo,limite,14),px+211,py+42,14,MENTA if tempo-avanco52<2800 else NEVE)
		botao("metas52",Rect2(px+tam-305,py+7,93,38),"Metas",false,14)
		botao("meta5",Rect2(px+tam-205,py+7,155,38),meta[2]+"  ›",true,14)
		botao("recolher52",Rect2(px+tam-43,py+7,36,38),"−",false,19)
		acao_meta=meta[3]
		if botoes.has(alvo):
			var dest:Rect2=botoes[alvo]
			draw_rect(dest.grow(2),MENTA,false,2)
			if destacar52==alvo:
				draw_rect(dest.grow(5),OURO,false,2)
	if not no_mundo and s.boletins and menu!="Financeiro":
		var bo=s.boletins[0]
		if op.tempo-bo.hora<19 and g.get("lido","")!=bo.chave:
			botao("resultado52",Rect2(x+490,y-45,490,37),"Rota "+bo.ct+" finalizada   •   Ver resultado",false,14)
	if g.get("avisos",[]) and tempo<ate52 and not g.get("foco",false) and menu not in ["","Loja","Avisos","Marcos"] and not botoes.has("resultado52") and not botoes.has("avisos52"):
		botao("avisos52",Rect2(x+320,y-45,674,37),caber52(g.avisos[0][1],626,14)+"  ›",false,14)
	if g.get("avisos",[]) and tempo<ate52 and menu=="" and not g.get("foco",false):
		var r:=Rect2(px,altura-218,655,46)
		botao("avisos52",r,caber52(g.avisos[0][1],610,15)+"  ›",false,15)


static func tinta52(c:Color)->Color:
	return Color.BLACK if c.get_luminance()>0.179 else Color.WHITE

func limpar_logo52():
	marca52=null
	imagem52=PackedByteArray()
	mensagem4=""
	queue_redraw()

func restaurar_marca52():
	usuario52=true
	imagem52=op.cia.perfil.get("png",PackedByteArray())
	if imagem52.is_empty():return
	var img:=Image.new()
	if img.load_png_from_buffer(imagem52)==OK:marca52=ImageTexture.create_from_image(img)
	else:limpar_logo52()

func importar52(path:String)->bool:
	var erro:=ler_png52(path)
	mensagem4=erro if erro else "Prévia atualizada. O PNG será salvo com esta empresa."
	queue_redraw()
	return erro.is_empty()

func ler_png52(path:String)->String:
	if path.get_extension().to_lower()!="png":return "Escolha um arquivo com extensão PNG."
	var arquivo:=FileAccess.open(path,FileAccess.READ)
	if not arquivo:return "Não foi possível abrir o arquivo. Confira o acesso."
	if arquivo.get_length()>16777216:return "O PNG deve ter até 16 MB."
	var bytes:=arquivo.get_buffer(arquivo.get_length())
	if bytes.size()<57 or bytes.slice(0,8).hex_encode()!="89504e470d0a1a0a" or bytes.slice(-12).hex_encode()!="0000000049454e44ae426082":return "PNG inválido ou incompleto. Selecione outra imagem."
	var cab:=bytes.slice(16,24)
	cab.reverse()
	var a:=cab.decode_u32(0)
	var l:=cab.decode_u32(4)
	if a<1 or l<1 or a>8192 or l>8192 or a*l>16777216:return "Use um PNG de até 16 megapixels e 8192 px por lado."
	var img:=Image.new()
	if img.load_png_from_buffer(bytes)!=OK or img.is_empty():return "Não foi possível decodificar o PNG."
	img.convert(Image.FORMAT_RGBA8)
	if not img.get_used_rect().has_area():return "O PNG está totalmente transparente."
	var fator:=minf(1.0,384.0/maxi(a,l))
	if fator<1:img.resize(maxi(1,roundi(l*fator)),maxi(1,roundi(a*fator)),Image.INTERPOLATE_LANCZOS)
	imagem52=img.save_png_to_buffer()
	marca52=ImageTexture.create_from_image(img)
	return ""

func acao52(k:String)->bool:
	if k in ["mapamais","mapamenos","recentrar"] and local52>=0:inicio52=-1
	if k=="nome52":
		consulta52.title="Razão social completa"
		texto52.text=campos4[0] if menu=="Fundação" else s.perfil.nome
		consulta52.popup_centered(Vector2i(620,260))
		return true
	if menu=="Fundação":
		if k=="png52":seletor_png.popup_centered_ratio(0.77);return true
		if k=="remover52":limpar_logo52();mensagem4="Logotipo removido. Escolha um símbolo ou importe outro PNG.";return true
		return false
	var g=s.guia5
	match k:
		"recolher52":g.recolher=not g.get("recolher",false)
		"metas52":janela4("Marcos")
		"avisos52":pagina_avisos=0;janela4("Avisos")
		"anterior52":pagina_avisos+=1
		"foco52":g.foco=not g.get("foco",false)
		"mov52":g.reduzir=not g.get("reduzir",false)
		"secempresa52":janela4("Empresa")
		"resultado52":acao5("boletim5")
		"indicar52":destacar52=Guia.meta(self)[1]
		"piso52":
			var k52:int=mapa.escolha
			if k52>=0:
				var u=op.pat.unidades[op.unidade]
				for j in 48:
					var cel:=Vector2i(j%8,j/8)
					if op.Planta.cabe(u,op.unidade,k52,cel,-1) and Patio.acesso(u,k52,cel,-1):
						mapa.sugestao52=cel
						mapa.foco=mapa.iso(op.Planta.centro(k52,cel))
						mapa.ajustar()
						mapa.queue_redraw()
						return true
				op.avisar("Sem posição livre. Reorganize a planta.")
		"no_mapa52":
			if im<0 or im>=op.mapa.cd.size() or op.mapa.cd[im].no<0:return true
			estado_mapa=[pan,magn,seguir,filtro,cliente_filtro,alvo4]
			origem_pan=pan
			origem_zoom=magn
			seguir=false
			local52=im
			inicio52=Time.get_ticks_msec()
			janela4("Mapa")
		"retorno52","fechar","catalogo":
			if local52<0 or not estado_mapa:return false
			var salvo:=estado_mapa.duplicate()
			im=local52
			janela4("Imóveis")
			pan=salvo[0];magn=salvo[1];seguir=salvo[2];filtro=salvo[3];cliente_filtro=salvo[4];alvo4=salvo[5]
		_:
			if k.begins_with("alvo52_"):acao(Rota52.ALVOS[int(k.substr(7))][2])
			else:return false
	return true

func botao(chave:String,r:Rect2,t:String,ativo:bool=false,pt:int=16,travado:bool=false)->Color:
	if travado and carreira():
		var dica:="Verifique os requisitos em Operação → Prontidão."
		if chave.begins_with("avista") or chave.begins_with("fin4_"):dica="Confira saldo, acesso viário e requisitos do modelo."
		if chave.begins_with("sec"):dica="Adquira um galpão para abrir a loja."
		if chave.begins_with("manut"):dica="Não há acesso viário disponível."
		if chave.begins_with("alugar") or chave.begins_with("comprar"):dica="Confira o saldo e se o imóvel está disponível para esta operação."
		dica={"fundar":"Preencha todos os campos. Espaços sozinhos não são válidos.","remover52":"Importe um PNG antes de remover.","visitar4":"Compre ou alugue esta unidade primeiro.","seguir":"Não há veículo selecionado para seguir.","proxct":"É preciso ter dois contratos ativos na unidade.","manual4":"Nenhuma partida manual encontrada.","filial-":"A empresa tem apenas uma unidade.","agir":"Aguarde a etapa de documentação ou de saída.","mais51":"Todos os itens já estão nesta página.","anterior52":"Todas as mensagens já estão nesta página.","maisbaias":"Todas as baias já estão nesta página."}.get(chave,dica)
		if chave.begins_with("obra60_"):dica=s.Estrutura.requisito(op,op.unidade,int(chave.right(1)))
		bloqueados52[chave]=[r,dica]
	return super(chave,r,t,ativo,pt,travado)

func detectar(p:Vector2)->String:
	if carreira():
		for k in bloqueados52:
			if bloqueados52[k][0].has_point(p/escala):return "off52_"+k
	return super(p)

func tooltip52():
	var ret:Rect2
	var t:String={"caixa5":"Ver saldo, pagamentos e valores a receber.","secempresa52":"Abrir perfil e consultar a razão social completa.","guia5":"Revisar instruções ou pausar a orientação.","meta5":"Localizar a próxima ação da carreira.","pronto51":"Consultar o que falta para operar o galpão.","pausa":"Pausar ou retomar a simulação. Atalho Espaço.","foco52":"Recolhe atalhos e o boletim no galpão. O histórico continua disponível.","mov52":"Reduz movimentos do cenário, do mapa e da câmera.","no_mapa52":"Localizar esta unidade e voltar à mesma ficha."}.get(sobre,"")
	if sobre.begins_with("off52_") and bloqueados52.has(sobre.substr(6)):
		var dados=bloqueados52[sobre.substr(6)]
		ret=dados[0]
		t=dados[1]
	elif t and botoes.has(sobre):ret=botoes[sobre]
	else:return
	var l:=minf(largura-24,forte.get_string_size(t,0,-1,14).x+30)
	var xx:=clampf(ret.get_center().x-l*0.5,12,largura-12-l)
	var yy:=ret.position.y-40 if ret.position.y>100 else ret.end.y+4
	var pos:=Rect2(xx,yy,l,36)
	bloco(pos,FUNDO,MENTA,2)
	central(t,pos,CLARO,14)


func inspecionar53(pos:Vector2)->bool:
	var ponto:Vector2=(pos-mapa.position)/mapa.scale
	var menor:=32.0
	var selecionado:=[]
	for alvo in mapa.pontos53:
		var dist:float=alvo[0].distance_to(ponto)
		if dist<menor:menor=dist;selecionado=alvo
	if not selecionado:return false
	abrir53(selecionado[1],selecionado[2])
	return true

func abrir53(tipo:String,indice):
	categoria53=tipo
	id53=indice
	funcao53=0
	pagina_palete=0
	janela4("Inspeção")

func acao53(k:String)->bool:
	if k.begins_with("faixa53_"):segunda53=int(k.get_slice("_",1));return true
	if op.unidade<0 or not s.perfil:return false
	var i:=op.unidade
	if k.begins_with("modelo53_"):modelo53=int(k.get_slice("_",1));return true
	if k.begins_with("pessoa53_"):abrir53("pessoa",int(k.get_slice("_",1)));return true
	if k=="sec4voltar":janela4("Frota");return true
	if k=="pag53":pagina53=1-pagina53;modelo53=ORDEM53[pagina53*7];return true
	if k in ["garagem53","proximo53"]:
		var lista:=[]
		for j in op.frota.carros.size():
			if op.frota.carros[j].unidade==i:lista.append(j)
		if lista:abrir53("carro",lista[0 if k=="garagem53" else (lista.find(id53)+1)%lista.size()])
		return true
	if k=="lotes54":
		var ct=s.atual(op)
		if ct and ct.get("paletes",[]):abrir53("palete",[ct.id,0])
		return true
	if menu!="Inspeção":return false
	if k in ["anterior54","proximo54"] and categoria53=="palete":
		id53[1]=posmod(id53[1]+(1 if k=="proximo54" else -1),s.ofertas[id53[0]].paletes.size())
		pagina_palete=0
		return true
	if k=="volumes54":pagina_palete+=1;return true
	if k=="escolher53":funcao53=(funcao53+1)%op.pat.CARGOS.size();return true
	if k.begins_with("gest53_") and categoria53=="pessoa":
		var comando:=k.get_slice("_",1)
		var alvo:=funcao53
		if comando=="transferir":
			var lista:Array=op.pat.unidades.keys()
			alvo=lista[(lista.find(i)+1)%lista.size()]
		Patio.Turno.alterar(op,id53,comando,alvo)
		if op.pat.equipe[id53].unidade!=i:janela4("Equipe")
		return true
	if k in ["bau53","container53"]:
		V53.acoplar(op,id53,11 if k=="bau53" else 12)
		return true
	if k=="manut53" and categoria53=="maquina":
		var obj=op.pat.unidades[i].planta[id53]
		if s.livre(op.pat.unidades[i]) and op.despesas("Revisão • "+Pal53.serie(obj),120):obj.estado=100.0
		return true
	return false

func inspecao53():
	var i:=op.unidade
	var u=op.pat.unidades[i]
	var g=op.mapa.cd[i]
	var titulo:=""
	var linhas:=[]
	match categoria53:
		"palete":
			var ct=s.ofertas[id53[0]]
			var p=ct.paletes[id53[1]]
			titulo="Palete  /  "+p.id
			var etapa:String=p.estado
			if ct.transporte and ct.transporte.palete==p.id:etapa=Pal53.ETAPAS[ct.transporte.passo]
			linhas=[["Contrato",ct.id],["Destino",p.destino],["Local",p.local],["Etapa",etapa],["Peso e volume","%.1f kg  /  %.3f m³"%[p.kg,p.m3]],["Altura","%.2f m"%p.altura],["Viagem",str(p.viagem+1)],["Proteção","Filme aplicado" if p.filme else "Em preparação"]]
			var paginas:=maxi(1,ceili(p.ids.size()/8.0))
			pagina_palete=posmod(pagina_palete,paginas)
			txt("%d volumes    /    Página %d de %d"%[p.ids.size(),pagina_palete+1,paginas],x+6,y+301,16,MENTA)
			for n in mini(8,p.ids.size()-pagina_palete*8):
				var id:int=p.ids[pagina_palete*8+n]
				var px:=x+6+249*(n%4)
				var py:=y+324+42*floori(n/4.0)
				bloco(Rect2(px,py,242,37),FUNDO)
				draw_rect(Rect2(px+8,py+10,17,17),OURO)
				draw_rect(Rect2(px+15,py+10,3,9),FUNDO)
				txt("#%05d   /   %.1f kg"%[id,op.produtos.itens[id].kg],px+36,py+25,15)
			b("volumes54","Mais volumes   ›",770,270,225,false,paginas<2)
			b("sec0","‹  Operação",0,466,204)
			b("anterior54","‹   Anterior",523,466,225,false,ct.paletes.size()<2)
			b("proximo54","Próximo palete   ›",765,466,230,false,ct.paletes.size()<2)
		"pessoa":
			var a=op.pat.equipe[id53]
			var trabalho:=Patio.Turno.ocupado(op,id53)
			titulo=a.nome+"   /   "+op.pat.CARGOS[a.cargo]
			var prioridade:int=a.get("prioridade",1)
			var livre:bool=not trabalho and not a.has("viagem") and not a.has("subida")
			var dests:Array=op.pat.unidades.keys()
			var destino=op.mapa.cd[dests[(dests.find(i)+1)%dests.size()]]
			var habilitado:bool=funcao53 in a.get("qualificacoes",[a.cargo])
			linhas=[["Salário mensal",moedas(a.salario)],["Tarefas concluídas",str(a.get("tarefas",0))],["Atividade",trabalho.funcao+" • "+trabalho.fase if trabalho else ("Disponível" if a.get("habilitado",true) and not a.afastado else "Fora de escala")],["Equipamento",trabalho.get("equip","") if trabalho.get("equip","") else "Livre"],["Setor",("Em transferência" if a.has("viagem") else g.bairro+" • piso "+str(a.get("andar",0)))],["Curso selecionado",op.pat.CARGOS[funcao53]]]
			b("gest53_prioridade","Prioridade • "+["Baixa","Normal","Alta"][prioridade],0,303,242,false,not livre)
			b("gest53_escala","Pausar escala" if a.get("habilitado",true) else "Retomar escala",254,303,237,false,not livre or not s.livre(u))
			b("gest53_promover","Promover   +10%",503,303,245,false,not livre or a.get("promocoes",0)>=4)
			b("gest53_transferir","Transferir • "+destino.id,760,303,259,false,not livre or not s.livre(u) or dests.size()<2)
			b("escolher53","Curso    /    "+op.pat.CARGOS[funcao53]+"    ›",0,363,384)
			b("gest53_curso","Habilitado" if habilitado else "Treinar • R$ 450",396,363,297,false,habilitado or not livre)
			b("gest53_cargo","Assumir cargo",705,363,314,true,not livre or not habilitado or not s.livre(u))
			txt("A escala escolhe a maior prioridade entre as pessoas habilitadas e livres.",x,y+448,15,NEVE)
			b("tarefas51","‹  Equipe",0,475,230)
			if a.cargo in [8,13]:b("turno60","Turno • "+("%02dh + %dh"%[a.turno,a.jornada] if a.has("turno") else "Flexível"),250,475,323,false,not livre)
		"carro","veiculo":
			var c=s.ofertas[id53] if categoria53=="veiculo" else {}
			if not c:
				for ct in Patio.servicos(s,i):
					if ct.veiculo==id53:c=ct;break
			var ext:bool=c and c.externo and categoria53=="veiculo"
			var v=c.remessa if ext else op.frota.carros[c.veiculo if c else id53]
			var neutro:bool=ext or not V53.identificado(v)
			var tipo:int=c.remessa.tipo if ext else v.tipo
			var m=op.frota.MODELOS[tipo]
			var placa:String=c.remessa.placa if ext else v.placa
			titulo=m[0]+"  /  "+placa
			var proprio:bool=c and not c.externo and c.estado=="Ativo"
			var volumes:int=c.carga.size() if ext or proprio else 0
			var onde:String=c.fase if ext or proprio else "Garagem • "+g.bairro
			linhas=[["Proprietário",s.cfg.clientes[c.cliente].nome if ext else s.perfil.fantasia],["Capacidade","%d kg   •   %d paletes"%[m[2],V53.PALETES[tipo]]],["Condutor","Cliente" if ext else (op.pat.equipe[c.motorista].nome if c and c.motorista>=0 else "Sem escala")],["Estado",onde],["Volumes a bordo",str(volumes)],["Combustível reservado","Cliente" if ext else "%.2f L"%c.get("litros",0.0)]]
			pre53.pintar(self,Vector2(x+575,y+313),tipo,0,0,s.perfil,placa,neutro,{},1.25)
			var dono:String=v.get("propriedade","Externo" if ext else "Próprio")
			var conteudo:String=(s.cfg.clientes[c.cliente].segmento+"   /   "+c.destino) if volumes else "Sem carga"
			txt(caber52(dono+"   •   "+g.bairro+"   /   "+conteudo,875,16),x,y+371,16,MENTA)
			if categoria53=="carro":
				b("proximo53","Próximo veículo   ›",780,468,249)
				if tipo==10:
					b("bau53","Engatar baú • R$ 41.000",0,397,315)
					b("container53","Porta-contêiner • R$ 60.000",330,397,327)
			b("sec4voltar","‹  Frota",0,470,225)
		"maquina":
			var m=u.planta[id53]
			var operador:="Livre"
			var local:="Base %d, %d"%[m.c.x+1,m.c.y+1]
			for chave in s.ativos:
				var ct=s.ofertas[chave]
				if ct.get("maquina","")==Pal53.serie(m) and ct.transporte.get("unidade",ct.unidade)==i:
					operador=op.pat.equipe[ct.paleteiro].nome
					local=ct.id+" • "+Pal53.ETAPAS[ct.transporte.passo]
			txt(local,x,y+267,16,MENTA)
			titulo=s.cfg.itens[m.k][0]+"  /  "+Pal53.serie(m)
			linhas=[["Operador",operador],["Conservação","%.1f%%"%m.get("estado",100)],["Carga máxima","%d kg"%Pal53.KG[m.k]],["Velocidade","%d un/s"%Pal53.VELOCIDADE[m.k]],["Unidade",g.bairro],["Manutenção",moedas(s.cfg.itens[m.k][4])+" / mês"]]
			b("manut53","Revisar • R$ 120",0,312,260,false,not s.livre(u) or m.get("estado",100)>=100)
		"doca":
			for d in Patio.locais(op,i):
				if d.x!=id53:continue
				titulo="Baia "+d.id+"   /   "+g.bairro
				var fila:=Patio.servicos(s,i).filter(func(c):return c.fase in Patio.FILA and Patio.permite(d,Patio.tipo(op,c),Patio.uso(c)))
				linhas=[["Operação",d.uso],["Situação",d.estado],["Placa",Patio.placa(op,s.ofertas[d.ct]) if d.ct else "Livre"],["Fila",str(fila.size())],["Contrato",d.ct if d.ct else "Livre"]]
				b("baias5","Gerenciar docas",0,308,270)
	txt(titulo,x,y+44,24)
	for n in linhas.size():
		linha(linhas[n][0],caber52(linhas[n][1],258,15),n/2,n%2)


var destino60:=-1
var ativo60:=0
func rotulo60(c)->String:
	if not Patio.Turno.manual(op,c.unidade) and Patio.Turno.tem_financeiro(op,c.unidade):return "Validação financeira"
	return "Autorizar saída"

func seletor60(u):
	var a:=Rect2(24,111,248,40)
	var n:int=u.get("vista",0)
	botao("piso60",a,("Térreo  •  Logística" if n==0 else "%dº  •  Administração"%n)+"   ›",false,15)
	botao("painel60",Rect2(24,157,248,36),"Automação e obras",false,14)

func bens60(i:int)->Array:
	var lista:=[]
	var u=op.pat.unidades[i]
	for n in u.planta.size():
		var p=u.planta[n]
		if p.k in [3,5,7,12,13,19,20,21] and not p.get("andar",0):
			lista.append(["item",n,s.cfg.itens[p.k][0]+" • "+p.get("serie",str(n))])
	for n in op.frota.carros.size():
		var v=op.frota.carros[n]
		if v.unidade==i:lista.append(["frota",n,v.placa+" • "+op.frota.MODELOS[v.tipo][0]])
	return lista

func unidade60():
	var i:=op.unidade
	var u=op.pat.unidades[i]
	var lista:=Patio.servicos(s,i)
	var f:=Patio.Turno.central(op,i,8)
	var fin:=Patio.Turno.central(op,i,13)
	var manual:=Patio.Turno.manual(op,i)
	var fila:=lista.filter(func(c):return c.fase in ["Validar manifesto","Documentação"])
	var saida:=lista.filter(func(c):return c.fase=="Aguardando saída")
	var outras:Array=op.pat.unidades.keys().filter(func(j):return j!=i)
	if destino60 not in outras:destino60=outras.front() if outras else -1
	var bens:=bens60(i)
	ativo60=posmod(ativo60,maxi(1,bens.size()))
	txt(op.mapa.cd[i].id+"    /    Expedição",x,y+31,22)
	b("voltar60","‹  Operação",832,0,200)
	b("auto4","Manual" if manual else "Por equipe",0,51,190,not manual)
	b("suspender60","Retomar saídas" if u.get("suspensa",false) else "Suspender saídas",202,51,220,u.get("suspensa",false))
	b("horario60","Saídas   •   "+["24 horas","06h–18h","08h–17h","18h–00h"][u.get("janela",0)],434,51,261)
	b("central60","Atendimento   •   "+op.mapa.cd[u.get("central",i)].id,707,51,325,false,not outras)
	txt("Fiscal    %s    /    %d na escala    •    %d na fila"%[op.mapa.cd[f].id,s.pessoal(op,f,8),fila.size()],x,y+124,16,MENTA)
	txt("Financeiro    %s    /    %d na escala    •    %d aguardando saída"%[op.mapa.cd[fin].id,s.pessoal(op,fin,13),saida.size()],x+473,y+124,16,MENTA)
	var c=s.atual(op)
	b("proxct",c.get("id","Sem serviço")+"   ›",0,140,185,false,lista.size()<2)
	b("prioridade60","Prioridade   •   "+["Normal","Alta"][c.get("prioridade",0)],195,140,225,false,not c)
	txt(caber52(c.get("bloqueio","") if c.get("bloqueio","") else c.get("fase","Aceite uma proposta para iniciar."),575,15),x+436,y+166,15,OURO)
	risco(x,y+196,x+1032,y+196,BORDA,1)
	txt("Estrutura    /    %d pavimento(s)"%(1+u.get("andares",0)),x,y+228,19)
	var obra=u.get("obra",{})
	var msg:String="Compre o imóvel para construir." if not u.propria else "Mezanino com escada. Laje a partir de 300 m² e segundo andar a partir de 500 m²."
	if obra:msg=s.Estrutura.OBRAS[obra.k]+"    •    %d s restantes"%ceili(obra.fim-op.tempo)
	txt(msg,x,y+253,14,NEVE)
	for n in 4:
		var px:=n*261
		var erro:String=s.Estrutura.requisito(op,i,n)
		b("obra60_"+str(n),s.Estrutura.OBRAS[n],px,269,249,false,erro!="")
		txt(moedas(s.Estrutura.CUSTOS[n])+"    •    %d s"%s.Estrutura.PRAZOS[n],x+px+10,y+332,15,MENTA)
	risco(x,y+349,x+1032,y+349,BORDA,1)
	txt("Transferências    /    frete de apoio",x,y+382,19)
	var r=u.get("frete",{})
	if r:
		txt("A caminho de "+op.mapa.cd[r.para].id+"    •    %d s restantes"%ceili(r.fim-op.tempo),x,y+433,17,OURO)
	elif outras and bens:
		var rota:Dictionary=s.Estrutura.trajeto(op,i,destino60)
		b("bem60",caber52(bens[ativo60][2],384,15)+"    ›",0,402,436)
		b("destino60","Destino   •   "+op.mapa.cd[destino60].id+"   ›",448,402,238)
		b("enviar60","Enviar   •   "+moedas(ceili(45+rota.get("km",0)*3)),698,402,334,true,not rota or not s.livre(u))
	else:txt("Adquira outra unidade e deixe um equipamento ou veículo livre no térreo.",x,y+430,15,NEVE)
	txt("Transfira pessoas em Equipe e mercadorias por contrato de transferência.",x,y+468,14,NEVE)
	b("piso60","Alternar pavimento   ›",0,491,301,false,not u.get("andares",0))
	b("loja","Instalar equipamento",313,491,295)
	b("tarefas51","Escalas e funcionários",620,491,412)

func acao60(k:String)->bool:
	if k=="preferir61":
		s.guia5.balsa61=not s.guia5.get("balsa61",false)
		op.avisar("Novas rotas leves Guarujá ↔ Bertioga • "+("via balsa" if s.guia5.balsa61 else "automáticas"))
		return true
	if k=="camada61":atlas.camada=(atlas.camada+1)%3;atlas.busca=false;atlas.travessias=false;return true
	if k=="rua61":atlas.busca=not atlas.busca;atlas.travessias=false;return true
	if k=="balsa61":atlas.travessias=not atlas.travessias;atlas.busca=false;return true
	if k in ["origem60","origemmais60"]:
		municipio=posmod(municipio+(1 if k=="origemmais60" else -1),9)
		return true
	if k in ["regional60","municipio60","local60"]:
		if k=="municipio60":im=[0,3,7,8,9,10,11,12,13][(op.mapa.cd[im].cidade+1)%9]
		if k=="local60":janela4("Imóveis");return true
		seguir=false
		magn=0.055 if k=="regional60" else 1.6
		var alvo:=Vector2(-9900,10400) if k=="regional60" else Vector2(op.mapa.nos[op.mapa.cd[im].no])
		pan=-(alvo+Vector2(65,185))*minf(atlas.size.x/12140.0,atlas.size.y/5370.0)*magn
		return true
	var i:=op.unidade
	if i<0 or not s.perfil:return false
	var u=op.pat.unidades[i]
	if k.begins_with("obra60_"):s.Estrutura.construir(op,i,int(k.right(1)));return true
	match k:
		"voltar60":janela4("Operação")
		"painel60","fila60":janela4("Automação")
		"piso60":
			if not u.get("andares",0):janela4("Automação");return true
			u.vista=(u.get("vista",0)+1)%(u.andares+1)
			mapa.limpar()
			peca=5 if u.vista else 11
			if menu=="Automação":janela4("")
			mapa.reiniciar_camera()
			mapa.queue_redraw()
		"suspender60":u.suspensa=not u.get("suspensa",false)
		"horario60":u.janela=(u.get("janela",0)+1)%4
		"central60":
			var filiais:Array=op.pat.unidades.keys()
			if s.livre(u):u.central=filiais[(filiais.find(u.get("central",i))+1)%filiais.size()]
			else:op.avisar("Conclua as operações antes de mudar a central")
		"turno60":
			var a=op.pat.equipe[id53]
			if not a.has("turno"):a.turno=0
			elif a.turno==16:a.erase("turno")
			else:a.turno+=8
		"prioridade60":
			var c=s.atual(op)
			if c:c.prioridade=1-c.get("prioridade",0)
		"bem60":ativo60+=1
		"destino60":
			var outras:Array=op.pat.unidades.keys().filter(func(j):return j!=i)
			if outras:destino60=outras[(outras.find(destino60)+1)%outras.size()]
		"enviar60":
			var bens:=bens60(i)
			if ativo60<bens.size() and not s.Estrutura.remanejar(op,i,destino60,bens[ativo60][0],bens[ativo60][1]):op.avisar("Confira capacidade, dependências e disponibilidade das unidades")
		_:return false
	return true

var plano62:=0
var prazo62:=0
var pagina62:=0
var ciclo62:=0
var selecao62:=[-1,-1,-1,-1,-1]
var filtros62:=[]
var sinistro62:=0

func inicio_armazenagem62():
	var a:=x+317
	txt("Só armazenagem",a,y+99,24,MENTA)
	txt("O cliente entrega e retira a carga. Você não precisa de frota ou motorista.",a,y+133,16,CLARO)
	var c=s.atual(op)
	if c:
		var vagas=s.Dep.capacidade(op,op.unidade)
		txt("Posições livres • %d    /    Ocupadas • %d    /    Reservadas • %d"%[vagas.disponivel,vagas.ocupadas,vagas.reservadas],a,y+190,17,MENTA)
		txt("Confira os requisitos das propostas bloqueadas ou aguarde a próxima rodada." if vagas.disponivel else "Sem posições livres. Amplie a área ou aguarde a retirada de um palete.",a,y+231,16,OURO)
		b("galpao4","Acompanhar operação",317,260,268,true)
		b("bloqueados","Ver bloqueados",610,260,221)
		return
	var req:=Tutorial62.requisitos(op)
	if not req:
		b("catalogo","Escolher um depósito",317,190,266,true)
		return
	txt("Confira o que falta na unidade "+op.mapa.cd[op.unidade].id,a,y+177,17,NEVE)
	for n in req.size():
		var r:=Rect2(a+360*(n%2),y+197+55*floori(n/2.0),348,46)
		bloco(r,FUNDO)
		txt(Tutorial62.NOMES[n],r.position.x+13,r.position.y+29,16,CLARO)
		txt("Pronto" if req[n] else "Falta",r.position.x+243,r.position.y+29,15,MENTA if req[n] else OURO)
	var alvo:=Tutorial62.diaria(op)
	if alvo:
		var p=Mercado.analisar(s,op,alvo)
		txt(caber52(p.faltas[0] if p.faltas else "Proposta de armazenagem pronta para análise",733,16),a,y+396,16,OURO)
		b("buscar62","Ver proposta de armazenagem",317,438,320,true)
	else:
		txt("Sem propostas diárias nesta rodada. Use F6 para avançar um dia.",a,y+396,16,OURO)
	b("bloqueados","Todos os bloqueados",659,438,259)

func cartao_guia62(passo):
	var n:int=passo[0]
	var pos:=Vector2(24,207)
	var r:=Rect2(pos,Vector2(296,157))
	bloco(r,AZUL,BORDA)
	zonas.append(r)
	txt("PRIMEIRO CONTRATO",pos.x+14,pos.y+25,13,MENTA)
	txt("%02d / 14"%n,pos.x+218,pos.y+25,13,NEVE)
	barra4(pos.x+14,pos.y+37,268,float(n-1)/14)
	var prontas:=Tutorial62.requisitos(op).count(true)
	var c=s.atual(op)
	var etapa:String="Preparação • %d de 6"%prontas if n<=7 else ((c.titulo if c and not c.arm else "Só armazenagem") if n<=12 else "Contrato concluído")
	txt(etapa,pos.x+14,pos.y+71,18,CLARO)
	txt(caber52(passo[1],268,13),pos.x+14,pos.y+95,13,NEVE)
	botao("tarefa62",Rect2(pos+Vector2(14,107),Vector2(268,37)),passo[2],true,15)

func rodape62():
	var px:float=(largura-1298)*0.5 if menu=="" else (26 if menu=="Loja" else x)
	var py:float=altura-66 if menu in ["","Loja"] else y+545
	var tam:float=1298 if menu=="" else (largura-425 if menu=="Loja" else 1057)
	bloco(Rect2(px,py,tam,46),AZUL)
	var etapa:=Tutorial62.passo(self)
	var guiando:bool=s.tutorial and (s.concluidos==0 or s.tutorial_fim in [1,2])
	var painel:bool=guiando and menu==""
	if painel:cartao_guia62(etapa)
	botao("roteiro62",Rect2(px+5,py+4,110,37),"Tutorial  F1",menu=="Guia",14)
	var acao_visivel:bool=not painel and etapa[2]!="" and (guiando or menu=="Guia" or (menu=="Contratos" and not ids4))
	var dica:String=etapa[1] if guiando or acao_visivel or s.atual(op) else "Reputação %d   /   "%op.pat.reputacao+("Próximo • "+s.cfg.niveis[s.nivel][2] if s.nivel<50 else "Grande empresa logística")
	if painel and etapa[0]<=8:dica="Só armazenagem   •   O cliente entrega e retira a carga. Dispensa veículo e motorista."
	if acao_visivel:
		botao("passo62",Rect2(px+tam-511,py+4,203,37),etapa[2],true,14)
		if guiando and not painel and menu!="Loja":dica="Passo %02d   /   "%etapa[0]+dica
	txt(caber52(dica,tam-(649 if acao_visivel else 438),14),px+127,py+28,14,NEVE)
	registrar52()
	if menu in ["","Loja"] and Time.get_ticks_msec()<ate52 and s.guia5.get("avisos",[]):
		var linha:String=s.guia5.avisos[0][1]
		var topo_aviso:=altura-215 if menu=="" else altura-116
		var largura_aviso:=minf(720,tam-24)
		botao("avisos52",Rect2(px+tam-largura_aviso,topo_aviso,largura_aviso,36),caber52(linha,largura_aviso-44,14)+"  ›",false,14)
	botao("apolice62",Rect2(px+tam-301,py+4,135,37),"Seguro de cargas",menu=="Seguro de cargas",13)
	botao("adiantar62",Rect2(px+tam-159,py+4,154,37),"Avançar   F6",false,14,pausado)

func guia62():
	txt("Do primeiro depósito à distribuição",x,y+36,24)
	b("guia","Tutorial   •   "+("Ligado" if s.tutorial else "Desligado"),795,4,241,s.tutorial)
	var textos=[
		["Fundação","Escolha nome, marca e capital. Confira o saldo no topo da tela."],
		["Imóveis","Busque um depósito compacto na sua cidade. O catálogo abre na primeira opção local."],
		["Aluguel","A caução equivale a um aluguel. Conte também com o custo mensal do imóvel."],
		["Loja","Use L. Instale doca, recebimento, área no chão, expedição e paleteira manual."],
		["Layout","Deixe passagem entre a doca e as estações. Clique na peça instalada para movê-la."],
		["Rotação","Q e E giram em quartos de volta. Confirme no piso quando a prévia ficar verde."],
		["Equipe","Contrate um auxiliar. A primeira operação dispensa motorista e veículo próprio."],
		["Só armazenagem","Filtre Só armazenagem. O cliente entrega e retira. Você dispensa frota e motorista."],
		["Recebimento","O veículo do cliente aguarda baia, estaciona e entrega os volumes à equipe."],
		["Conferência","Acompanhe a triagem e solicite os documentos quando a carga estiver guardada."],
		["Estoque","O espaço fica comprometido até a retirada. Acompanhe as vagas em Operação."],
		["Paleteira","O auxiliar opera a manual no piso. Nos níveis elevados, use empilhadeira com operador."],
		["Tempo","Teclas 1, 5 e 0 para 1×, 5× e 10×. F6 avança até uma decisão ou um dia."],
		["Retirada","Mantenha a doca livre. O cliente retorna, recebe os volumes e volta à origem."],
		["Pagamento","Abra o caixa. Compare faturamento, recebíveis e dinheiro disponível."],
		["Experiência","O XP vem com a conciliação. Confira a trajetória e o próximo nível em Empresa."],
		["Ampliação","No nível 6, confira o terreno livre e a prévia da obra na Loja."],
		["Transporte","Use um utilitário com doca, bancada e estação fiscal. Contrate um motorista."],
		["Automação","Habilite a equipe fiscal e financeira com estações próprias e desligue o modo manual."],
		["Proteção","Confira as cotações antes de aceitar. A apólice vale apenas para novos contratos."]]
	for j in 10:
		var k:=j+10*pagina62
		var py:=y+66+j*42
		txt("%02d   %s"%[k+1,textos[k][0]],x,py+17,15,MENTA)
		txt(textos[k][1],x+195,py+17,15,NEVE)
	b("pag62","Próximas etapas  ›" if not pagina62 else "‹  Primeiras etapas",0,491,236,true)
	b("extrato62","Extrato",254,491,170)
	b("ritmo62","Dia a 1× • %s min reais"%str(s.P62.minutos_dia(s)).replace(".",","),443,491,235)
	if op.unidade>=0:b("turno62",s.P62.ESCALAS[op.pat.unidades[op.unidade].get("escala62",0)],696,491,340)

func seguro62():
	var d=s.perfil.gestao62
	var a=s.P62.Risco.cotar(op,plano62,[1,3,12][prazo62])
	var ativa=s.P62.Risco.vigente(op)
	txt("Proteção da operação",x,y+35,22)
	b("extrato62","Extrato e filtros",824,4,213)
	for j in 4:b("plano62"+str(j),s.P62.Risco.PLANOS[j][0],j*260,57,250,plano62==j)
	b("vig62",["Mensal","Trimestral","Anual"][prazo62]+"   ›",0,111,181)
	txt("%s / mês   •   franquia %s   •   limite %s"%[moedas(a.mensal),moedas(a.franquia),moedas(a.limite)],x+202,y+136,16,MENTA)
	b("assinar62","Vigente" if ativa else ("Nível %d"%a.nivel if s.nivel<a.nivel else "Pagar "+moedas(a.total)),800,111,235,true,ativa>0 or op.saldo<a.total)
	txt("Cobre "+", ".join(a.cobre)+"   •   pagamento antecipado, somente novos contratos",x,y+174,15,NEVE)
	txt("%s • %s/mês • %d dias restantes • disponível %s"%[d.apolice.nome,moedas(d.apolice.mensal),d.apolice.fim-op.caixa.dia,moedas(d.apolice.restante)] if ativa else "Sem cobertura vigente. O histórico inclui operações sem seguro.",x,y+204,16,OURO)
	var reg:int=op.mapa.cd[op.unidade].cidade if op.unidade>=0 else 0
	txt("%s   /   risco regional fictício %.2f×   •   %d volumes avaliados nos últimos 90 dias"%[op.CIDADES[reg],d.regioes[reg],d.exposicao.size()],x,y+244,16)
	var j:=0
	for k in s.P62.Risco.MEDIDAS:
		b("mitigar_"+k,["Treinamento","Rastreamento","Inspeção de esteira"][j]+("  ✓" if d[k] else "   "+moedas(s.P62.Risco.MEDIDAS[k])),j*346,262,334,d[k],d[k])
		j+=1
	txt("Ocorrências   /   %d"%d.eventos.size(),x,y+342,18,MENTA)
	b("mais62","Ver anteriores",833,315,201,false,d.eventos.size()<=4)
	for n in 4:
		var i:int=d.eventos.size()-1-n-sinistro62*4
		if i<0:break
		var r=d.eventos[i]
		txt("Dia %d    %s   /   #%d    %s    •    perda %s    •    franquia %s    •    pago %s"%[r.dia+1,r.ct,r.id,r.tipo,moedas(r.perda),moedas(r.franquia),moedas(r.pago)],x,y+385+n*38,15,NEVE)

func extrato62():
	txt("Fluxo de caixa   /   "+moedas(op.saldo),x,y+36,22)
	b("ciclo62",["Hoje","7 dias","30 dias","Histórico"][ciclo62]+"   ›",814,4,221)
	filtros62=[[],[],[],[],[]]
	var soma:={}
	var entradas:=0
	var saidas:=0
	for l in op.caixa.historico:
		if l.size()<6:continue
		var d=l[5]
		if op.caixa.dia-d.get("dia",0)>=[1,7,30,999999][ciclo62]:continue
		var ct=d.get("ct","")
		var c=s.ofertas.get(ct,{})
		var i:int=d.get("unidade",-1)
		var campos=[op.mapa.cd[i].id if i>=0 else "",op.CIDADES[op.mapa.cd[i].cidade] if i>=0 else "",ct,s.cfg.clientes[c.cliente].nome if c else "",("Só armazenagem" if c.modo==1 else ("B2C" if c.modo==2 else ("Interna" if c.modo==6 else "B2B"))) if c else ""]
		var exibir:=true
		for j in 5:
			if campos[j] and campos[j] not in filtros62[j]:filtros62[j].append(campos[j])
			if selecao62[j]>=0 and filtros62[j].find(campos[j])!=selecao62[j]:exibir=false
		if not exibir:continue
		var nome:String=l[2].split(" CT-")[0]
		if l[3]>0 and c and not nome.begins_with("Indenização"):nome="Recebimentos • "+campos[4]
		soma[nome]=soma.get(nome,0)+l[3]
		entradas+=maxi(0,l[3])
		saidas+=maxi(0,-l[3])
	for j in 5:
		var k:int=selecao62[j]
		b("filt62"+str(j),caber52(filtros62[j][k] if k>=0 and k<filtros62[j].size() else ["Galpão","Município","Contrato","Cliente","Modalidade"][j],160,16)+"  ›",208*j,57,197,k>=0)
	txt("Entradas %s    /    saídas %s    /    variação %s"%[moedas(entradas),moedas(saidas),moedas(entradas-saidas)],x,y+133,17,MENTA)
	for j in mini(18,soma.size()):
		var k=soma.keys()[j]
		var px:=x+520*(j%2)
		var py:=y+175+38*floori(j/2.0)
		txt(caber52(k,345,15),px,py,15,NEVE)
		txt(moedas(soma[k]),px+355,py,15,OURO)
	b("sec9","Demonstrativo financeiro",0,489,299,true)
	b("zerar62","Redefinir filtros",315,489,242)
	txt("%d categorias • totais incluem todas"%soma.size(),x+601,y+515,14,NEVE)

func acao62(k:String)->bool:
	var d=s.perfil.gestao62
	if k=="posicoes":
		pagina_chao=0
		de_chao=""
		janela4("Armazenagem")
	elif k=="voltar_chao":janela4("Loja")
	elif k in ["chao_mais","chao_menos"]:pagina_chao+=1 if k=="chao_mais" else -1
	elif k.begins_with("vaga_"):
		var nome=k.trim_prefix("vaga_")
		if de_chao==nome:de_chao=""
		elif not de_chao:de_chao=nome
		elif s.Dep.mover_para(op,op.unidade,de_chao,nome):
			op.avisar("Movimentação solicitada • "+de_chao+" → "+nome)
			de_chao=""
			janela4("")
		else:op.avisar("Aguarde a guarda e confira o peso, a altura e o operador")
	elif k.begins_with("plano62"):plano62=int(k.right(1))
	elif k.begins_with("mitigar_"):s.P62.Risco.comprar(op,k.trim_prefix("mitigar_"))
	elif k.begins_with("filt62"):
		var j:=int(k.right(1))
		selecao62[j]=(selecao62[j]+2)%(filtros62[j].size()+1)-1
	else:
		match k:
			"passo62","tarefa62":Tutorial62.seguir(self)
			"buscar62":Tutorial62.buscar(self)
			"todos62","todos62v":so_armazenagem=false;alvo4="";cliente_filtro=-1
			"armazenagem62":so_armazenagem=true;alvo4=""
			"motivos62":
				consulta52.title="Requisitos pendentes • "+alvo4
				texto52.text="• "+"\n\n• ".join(motivos62)
				consulta52.popup_centered(Vector2i(670,415))
			"proxim62":im=mini(op.mapa.cd.size()-1,(floori(im/7.0)+1)*7)
			"antim62":im=maxi(0,(floori(im/7.0)-1)*7)
			"locar62":s.comprar_veiculo(op,op.unidade,modelo53,false,true)
			"roteiro62","ajuda","guia5":
				pagina62=0 if Tutorial62.passo(self)[0]<=10 else 1
				janela4("Guia")
			"apolice62":janela4("Seguro de cargas")
			"extrato62":janela4("Extrato")
			"vig62":prazo62=(prazo62+1)%3
			"mais62":sinistro62=(sinistro62+1)%ceili(d.eventos.size()/4.0)
			"assinar62":s.P62.Risco.assinar(op,plano62,[1,3,12][prazo62])
			"pag62":pagina62=1-pagina62
			"zerar62":selecao62.fill(-1)
			"ciclo62":ciclo62=(ciclo62+1)%4;selecao62.fill(-1)
			"ritmo62":d.minutos={120:180,180:60,60:120}[d.minutos]
			"turno62":
				var atual:int=op.pat.unidades[op.unidade].get("escala62",0)
				var proximo:=(atual+1)%5
				if not s.P62.escala(op,op.unidade,proximo) and atual!=0:s.P62.escala(op,op.unidade,0)
			"adiantar62":
				if pausado:return true
				var antes:int=s.ativos.size()
				for j in 7200:
					op.passo()
					if s.ativos.size()!=antes:break
					if decisao_pendente62():break
			_:return false
	return true

func decisao_pendente62()->bool:
	if op.unidade<0 or not s.ativos or not s.P62.aberto(op,op.unidade):return false
	for id in s.ativos:
		var c=s.ofertas[id]
		if c.unidade!=op.unidade:continue
		if (c.fase=="Documentação" and not c.get("solicitado",false)) or c.fase=="Aguardando saída":
			op.pat.unidades[op.unidade].ativo=id
			s.vitrine(op)
			return true
	return false

func armazenagem():
	var i:=op.unidade
	if i<0:return
	var u=op.pat.unidades[i]
	var d=s.Dep.capacidade(op,i)
	var lista:Array=s.Dep.vagas(u)
	var paginas:=maxi(1,ceili(lista.size()/6.0))
	pagina_chao=posmod(pagina_chao,paginas)
	if de_chao and not s.Dep.buscar(u,de_chao).get("palete",""):de_chao=""
	txt("Posições de paletes",x,y+38,22)
	b("voltar_chao","Construir   ›",825,9,206,true)
	txt("Físicas  %d      Chão  %d      Porta-paletes  %d      Ocupadas  %d      Reservadas  %d"%[d.fisica,d.chao,d.vertical,d.ocupadas,d.reservadas],x,y+82,17)
	txt("Disponíveis para venda  %d       Sem equipamento ou operador  %d"%[d.disponivel,d.inacessiveis],x,y+115,17,MENTA)
	txt("Escolha uma vaga livre para o palete de "+de_chao if de_chao else "Durante a guarda, selecione um palete para mudar de posição.",x,y+148,16,OURO)
	for n in 6:
		var j:=6*pagina_chao+n
		if j>=lista.size():break
		var v=lista[j]
		var py:=169+51*n
		var estado:String="Livre" if v.id in d.livres else "Inacessível"
		if v.reserva:estado="Reservada • "+v.reserva
		if v.palete:
			var vol=op.produtos.itens[v.ids[0]]
			estado="%s • %s • %d kg"%[v.palete,vol.mercadoria,v.ids.size()*vol.kg+20]
		bloco(Rect2(x,y+py,1030,46),FUNDO)
		txt(v.id,x+10,y+py+29,15,MENTA)
		txt("N%d   %d/1   até %d kg"%[v.nivel+1,int(v.palete!=""),v.limite],x+181,y+py+29,14,NEVE)
		txt(caber52(estado,448,14),x+364,y+py+29,14)
		var selecionada:bool=de_chao==v.id
		var ativo:bool=selecionada or (v.id in d.livres if de_chao else v.palete!="")
		b("vaga_"+v.id,"Cancelar" if selecionada else ("Mover aqui" if de_chao else "Remanejar"),827,py+4,193,ativo,not ativo)
	b("chao_menos","‹   Anterior",0,486,181,false,paginas==1)
	txt("%d / %d"%[pagina_chao+1,paginas],x+211,y+514,16)
	b("chao_mais","Próxima   ›",298,486,181,false,paginas==1)
