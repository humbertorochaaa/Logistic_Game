extends "res://src/painel.gd"
signal acao_sistema(comando:String)
const Atlas=preload("res://src/atlas.gd")
const ABAS=["Expedição","Mapa","Imóveis","Equipe","Frota","Encomendas","Contratos","Financeiro","Fiscal","Fechamento","Viagens","Partida"]
const SALMAO=Color("#ff8a69")
var atlas:=Atlas.new()
var pan:=Vector2.ZERO
var magn:=1.0
var seguir:=false
var rapido:=false
var im:=0
const LOJA_W:=344.0
var pes:=0
var funcao:=0
var auto:=0
var mod:=4
var enc:=0
var foco_volume:=-1
var doc:=0
var mes:=0
var viagem:=0
var contrato:=0
var pedir_nova:=false
var x:=0.0
var y:=0.0
var w:=0.0
var h:=0.0
var pagina:=0
var aba_logs:=0

func _ready():
	super()
	add_child(atlas)
	atlas.visible=false

func zerar():
	im=0
	pes=0
	auto=0
	enc=0
	foco_volume=-1
	doc=0
	mes=0
	viagem=0
	pagina=0
	pedir_nova=false
	seguir=false
	pan=Vector2.ZERO
	magn=1.0

func b(k:String,t:String,px:float,py:float,l:float,on:=false,off:=false):
	botao(k,Rect2(x+px,y+py,l,38),t,on,15,off)

func linha(t:String,v:String,i:int,col:=0,cor:=CLARO):
	var a:=x+col*(w/2+8)
	var yy:=y+77+i*47
	bloco(Rect2(a,yy,w*0.5-9,42),FUNDO)
	txt(t,a+13,yy+26,14,NEVE,false)
	if t in ["Volume","Dimensões","Quilometragem","Consumo","Carga","Medidas","Distância","Combustível","Demanda","Ritmo geral","Conservação","Peso e volume"]:
		v=v.replace(".",",")
	txt(v,a+125,yy+27,15,cor,true,w*0.5-151,HORIZONTAL_ALIGNMENT_RIGHT)

func topo(t:String,i:int,n:int,k:String):
	txt(t,x,y+46,22,CLARO,true,w-188)
	b(k+"-","‹",w-173,19,40)
	b(k+"+","›",w-42,19,40)
	central("%d / %d"%[i+1,n],Rect2(x+w-131,y+20,87,38),MENTA,15)

func _draw():
	if op==null:return
	# O painel compacto continua disponível pelo atalho de ritmo.
	super()
	atlas.visible=menu=="Mapa"
	if menu in ["gestao","ajuda"]:return
	if menu in ["","Loja"]:seletor()
	if menu in ["","Loja"]:botoes["aba7"]=Rect2(largura-573,20,172,68)
	if menu=="Loja":
		loja()
		return
	var f=op.frota
	if menu=="":
		var left:float=round((largura-490)/2)-49
		moldura(left,altura-86,500,64)
		botao("loja",Rect2(left+10,altura-75,123,42),"Loja    L",false,16)
		botao("focar",Rect2(left+139,altura-75,90,42),"Doca" if op.unidade==0 else "Matriz",false,15)
		botao("vermapa",Rect2(left+235,altura-75,104,42),"Mapa   M",false,15)
		var aviso:=""
		if op.unidade==0:
			botao("sair",Rect2(left+345,altura-75,144,42),"Autorizar saída" if not op.autorizar else "Solicitada",not f.automatico,14,f.carga.is_empty() or f.status!="Carregando")
			aviso=op.aviso_doca()
		else:
			var u:Dictionary=op.pat.unidades[op.unidade]
			var pendente:=not op.pat.envios.is_empty()
			botao("frete",Rect2(left+345,altura-75,144,42),"Em trânsito" if pendente else ("Receber caixas" if u.volume.is_empty() else "Devolver caixas"),false,14,pendente)
			if u.planta.is_empty():aviso="Galpão vazio   •   Abra a loja com L"
		if op.tempo<op.aviso_ate or pausado or rapido or aviso!="":
			var t:String="Pausa" if pausado else ("Até o fechamento • clique para parar" if rapido else (op.ultimo_resultado if op.tempo<op.aviso_ate else aviso))
			var ww:=maxf(146,forte.get_string_size(t,0,-1,16).x+32)
			var rr:=Rect2((largura-ww)/2,altura-143,ww,39)
			moldura(rr.position.x,rr.position.y,ww,39)
			central(t,rr,OURO,16)
			if rapido:botoes["acelerar"]=rr
		return
	draw_rect(Rect2(0,0,largura,altura),Color(0.015,0.06,0.11,0.67))
	botoes.clear()
	zonas.clear()
	botoes["fechar"]=Rect2(largura-86,43,44,40)
	var a:=roundf((largura-minf(1430,largura-54))/2)
	var width:=largura-2*a
	var alto:=minf(820,altura-48)
	var top:=roundf((altura-alto)/2)
	moldura(a,top,width,alto)
	txt("COSTA EXPRESS",a+24,top+43,17,MENTA)
	txt(menu,a+240,top+45,24)
	txt(op.caixa.data()+"     •     "+moedas(op.saldo)+"     •     "+("Pausado" if pausado else ("120×" if rapido else str(velocidade)+"×")),a+width-583,top+42,16,NEVE,true,409,HORIZONTAL_ALIGNMENT_RIGHT)
	botao("pausa",Rect2(a+width-161,top+16,88,39),"Retomar" if pausado else "Pausar",pausado,14)
	botao("fechar",Rect2(a+width-63,top+16,39,39),"×",false,23)
	risco(a+20,top+71,a+width-20,top+71,BORDA,1)
	for i in ABAS.size():
		var t:String=ABAS[i]
		var r:=Rect2(a+18,top+88+i*48,192,41)
		var col:=botao("aba"+str(i),r,"",menu==t)
		txt("%02d"%[i+1],r.position.x+14,r.position.y+26,13,AZUL if t==menu else MENTA)
		txt(t,r.position.x+49,r.position.y+27,16,col)
	x=a+236
	y=top+76
	w=width-265
	h=alto-91
	risco(x-14,y+13,x-14,y+h-14,BORDA,1)
	match menu:
		"Expedição":expedicao()
		"Mapa":mapa_vivo()
		"Imóveis":imoveis()
		"Equipe":equipe()
		"Frota":frota()
		"Encomendas":encomendas()
		"Contratos":contratos()
		"Financeiro":financeiro()
		"Fiscal":tributos()
		"Fechamento":mensal()
		"Viagens":viagens()
		"Partida":partida()
	if op.tempo<op.aviso_ate:txt(op.ultimo_resultado,x,y+h-3,14,OURO)
	elif menu in ["Expedição","Equipe","Frota"]:txt(op.aviso_doca(),x,y+h-3,14,OURO)

func expedicao():
	var f=op.frota
	var m:Array=f.modelo()
	txt("Doca 01   /   "+m[0]+"   •   "+f.status,x,y+46,21)
	b("focar","Inspecionar doca",w-188,18,188,true)
	linha("Carregamento","%d / %d volumes"%[f.carga.size(),f.capacidade()],0)
	linha("Peso","%d / %d kg"%[f.peso(),m[2]],1)
	linha("Volume","%.2f / %.2f m³"%[f.volume(),m[3]*m[4]*m[5]],2)
	linha("Motorista",op.pat.equipe[f.motorista].nome if op.motorista_ok() else "Indisponível",3)
	linha("Destino",op.plano().nome+" • "+op.CIDADES[op.rota],0,1)
	linha("Próximo",op.CIDADES[op.proxima],1,1)
	linha("Risco simulado","%d%%"%f.risco,2,1,OURO)
	linha("Prazo","%d s"%maxi(0,ceili(op.prazo)),3,1)
	txt("A lateral do baú fica transparente quando o veículo encosta na doca.",x,y+305,16,MENTA)
	b("automatico","Saída automática" if f.automatico else "Saída manual",0,338,194,f.automatico)
	b("sair","Autorizar saída",204,338,175,true,f.carga.is_empty() or f.status!="Carregando")
	b("recusa","Recusa solicitada" if op.pedir_recusa else "Recusar viagem",389,338,176,false,f.status!="Carregando" or f.carga.is_empty() or op.pedir_recusa)
	b("seguro","Cobertura extra • "+("sim" if f.seguro else "não"),575,338,207,f.seguro)
	b("direcao","Condução prudente" if f.cuidadoso else "Condução rápida",0,393,194,f.cuidadoso)
	b("rota0","Santos",204,393,175,op.proxima==0)
	b("rota1","São Vicente",389,393,176,op.proxima==1)
	b("ritmo","Motor e reforço",575,393,207)
	txt("Clique numa posição para rastrear a caixa de cima. Os números indicam os níveis ocupados.",x,y+472,15,NEVE)
	for j in m[9]:
		for i in m[8]:
			var count:=0
			var id:=-1
			var cima:=-1
			for p in f.carga:
				if p.x==i and p.y==j:
					count+=1
					if p.z>cima:
						cima=p.z
						id=p.id
			var r:=Rect2(x+96+j*58,y+488+i*23,53,20)
			var codigo:="volume"+str(id)
			if id>=0:botoes[codigo]=r
			bloco(r,OURO if sobre==codigo else (MENTA if count>0 else MEIO),Color.TRANSPARENT,3)
			central(str(count) if count else "–",r,AZUL if count else NEVE,13)
	txt("Cabine",x,y+518,15,NEVE)
	txt("Portas",x+110+m[9]*58,y+518,15,NEVE)
	b("vermapa","Roteiro e mapa   M",w-228,502,228,true)

func mapa_vivo():
	var f=op.frota
	var plano:=op.plano()
	var livre:bool=f.resumo.is_empty() and op.fiscal_br.pendentes.is_empty() and not op.pedir_recusa and not op.pedir_emissao and f.status!="Descarregando"
	txt(op.CIDADES[op.rota]+"   /   "+f.status,x,y+41,19,CLARO,true,352)
	b("roteiro-","‹",w-650,12,42,false,not livre)
	central(plano.nome+"   "+str(op.setores_entrega[op.rota]+1)+"/3",Rect2(x+w-606,y+12,225,38),MENTA if livre else CLARO,16)
	b("roteiro+","›",w-379,12,42,false,not livre)
	b("seguir","Seguir",w-316,12,100,seguir)
	b("mapamenos","−",w-200,12,45)
	b("recentrar","Centrar",w-148,12,93)
	b("mapamais","+",w-48,12,48)
	atlas.position=Vector2(x,y+65)
	var tam:=Vector2(w,h-178)
	atlas.desenhar(op,forte,magn,pan,tam,seguir)
	for i in op.mapa.cd.size():
		var no:int=op.mapa.cd[i].no
		if no<0:continue
		var pos:=atlas.proj(op.mapa.nos[no])
		if Rect2(Vector2(10,10),tam-Vector2(20,20)).has_point(pos):
			botoes["pontocd"+str(i)]=Rect2(atlas.position+pos-Vector2(10,10),Vector2(20,20))
	botoes["mapa_drag"]=Rect2(atlas.position,tam)
	var v:String=op.trafego.via if f.status in ["Em rota","Retorno","Entrega"] else "ST-01 • Macuco"
	txt(v,x,y+h-78,17,CLARO,true,w*0.4)
	txt("%s     %s     %s     %d km/h"%[op.trafego.clima,op.trafego.evento,"Pico" if op.trafego.pico else "Normal",int(op.trafego.velocidade) if f.status in ["Em rota","Retorno"] else 0],x,y+h-47,15,MENTA)
	var unica:bool=f.resumo.get("total",0)==1 or (f.resumo.is_empty() and f.capacidade()==1)
	for i in 2:
		var ponto:=x+w*0.40
		var tom:=OURO if f.resumo.get("parada",-1)==i and f.status in ["Em rota","Entrega","Fechando"] else MENTA
		if unica and i==0:continue
		txt(str(i+1)+"   "+plano.ruas[i],ponto,y+h-78+i*31,14,tom,true,w*0.34)
	txt(("Ida   %.2f km"%plano.km).replace(".",","),x+w-213,y+h-78,17,OURO,true,210,HORIZONTAL_ALIGNMENT_RIGHT)
	var legenda:="Escolha antes de emitir" if livre else "Roteiro confirmado"
	if f.status in ["Em rota","Retorno","Entrega"]:
		var falta:float=f.km if f.sentido<0 else maxf(0.0,f.proxima_parada-f.km)
		legenda=("Faltam %.2f km"%falta).replace(".",",")
	txt(legenda,x+w-213,y+h-47,14,NEVE,true,210,HORIZONTAL_ALIGNMENT_RIGHT)

func imoveis():
	var p=op.pat
	var g:Dictionary=op.mapa.cd[im]
	var meu:bool=im in p.unidades
	var u:Dictionary=p.unidades.get(im,{})
	topo(g.id+"   •   "+g.endereco,im,op.mapa.cd.size(),"im")
	linha("Local",g.bairro+" • "+op.CIDADES[g.cidade],0)
	linha("Situação",("Próprio" if u.get("propria",false) else "Alugado") if meu else g.status,1,0,MENTA)
	linha("Área / terreno","%d / %d m²"%[g.area,g.terreno] if g.terreno else "Não verificado",2)
	linha("Dimensões","%.1f × %.1f m"%[g.largura,g.comprimento] if g.area else "Sem medição",3)
	linha("Ponto","%.5f   %.5f"%[g.lat,g.lon] if g.no>=0 else "Acesso controlado",4)
	linha("Confiança",g.confianca,5)
	linha("Aquisição",moedas(g.compra),0,1)
	linha("Aluguel / mês",moedas(g.aluguel),1,1)
	linha("Operação",moedas(g.custo),2,1)
	linha("Capacidade","%d volumes"%(p.capacidade(g,im) if meu else g.capacidade),3,1)
	linha("Docas / acesso","%d • até %s"%[(1 if im==0 else 0)+(u.equip[0] if meu else 0),g.acesso],4,1)
	linha("Ampliação","%d m² disponíveis"%[g.expansao-(u.equip[8]*20 if meu else 0)],5,1)
	if meu:
		b("visitar","Visitar unidade",0,371,192,true)
		b("lojacd","Loja de equipamentos",204,371,225)
		txt("%d itens instalados   •   %d m² livres"%[u.planta.size(),p.area_util(g,im)+u.equip[8]*20-u.ocupado],x+452,y+397,15,NEVE)
		b("comprar","Comprar",0,439,157,false,u.propria)
		b("vendercd","Vender / devolver",166,439,192,false,im==0)
		b("transf","Recolher 6 volumes" if u.volume.size() else "Transferir 6 volumes",368,439,221,false,im==0)
		b("predial","Manutenção R$ 240",600,439,210,false,u.estado>=100)
		txt("Receita acumulada    "+moedas(u.receita)+"    •    Estoque externo    %d    •    Conservação    %d%%"%[u.volume.size(),u.estado],x,y+521,16,MENTA)
	else:
		b("comprar","Comprar",0,391,195,true,g.status!="Comprar")
		b("alugar","Alugar",205,391,195,true,g.status!="Alugar")
		txt("Galpão vazio. Monte a unidade pela loja após a aquisição. A caução equivale a um aluguel.",x,y+478,15,NEVE)
	txt("Localização aproximada por rua. Restrições e capacidade são estimativas do cenário.",x,y+561,14,NEVE)

func equipe():
	var p=op.pat
	var e:Dictionary=p.equipe[pes]
	topo(e.nome+"  /  "+p.CARGOS[e.cargo],pes,p.equipe.size(),"pes")
	linha("Salário",moedas(e.salario),0)
	linha("Jornada","%d h"%e.jornada,1)
	linha("Experiência","%d h"%int(e.xp),2)
	linha("Nível",str(e.nivel),3)
	linha("Fadiga","%d%%"%int(e.fadiga),0,1)
	linha("Satisfação","%d%%"%int(e.satisfacao),1,1)
	linha("Estado",("Em atividade" if e.afastado==0 else "Afastado") if e.vivo else "Falecimento",2,1)
	linha("Ritmo geral","%.1f%%"%(100*op.ritmo),3,1)
	b("treinar","Treinar • R$ 450",0,299,193,false,e.curso>=4 or not e.vivo)
	b("turno","Alternar jornada",205,299,192,false,not e.vivo)
	b("motorista","Designar motorista",410,299,209,false,e.cargo!=4 or e.afastado>0 or not e.vivo or op.frota.status!="Carregando" or not op.fiscal_br.pendentes.is_empty())
	txt("Contratação",x,y+399,19,MENTA)
	txt(p.CARGOS[funcao]+"  •  "+moedas(p.SALARIOS[funcao])+" / mês",x,y+444,17)
	b("func-","‹",w-363,416,41)
	b("func+","›",w-315,416,41)
	b("admitir","Admitir • "+moedas(roundi(p.SALARIOS[funcao]*0.25)),w-262,416,262,true)
	txt("Folha mensal   "+moedas(p.folha()),x,y+531,18,OURO)

func frota():
	var f=op.frota
	var v:Dictionary=f.carros[auto]
	var m:Array=f.MODELOS[v.tipo]
	topo(v.placa+"  /  "+m[0],auto,f.carros.size(),"auto")
	linha("Conservação","%.1f%%"%v.estado,0)
	linha("Quilometragem","%.2f km"%v.km,1)
	linha("Consumo","%.1f km/l"%m[6],2)
	linha("Seguro",moedas(roundi(m[7]*v.apolice)),3)
	linha("Valor atual",moedas(f.valor(v,op.caixa.dia)),0,1)
	linha("Saldo financiado",moedas(v.divida),1,1)
	linha("Carga","%d kg   •   %.2f m³"%[m[2],m[3]*m[4]*m[5]],2,1)
	linha("Situação","Sinistro" if v.roubado else ("Na escala" if f.ativo==auto else "Livre"),3,1)
	b("usar","Escalar veículo",0,294,182,false,v.roubado or auto==f.ativo or not (f.livre() or f.status=="Indisponível") or op.carregador>0)
	b("manter","Manutenção • R$ 390",192,294,231,false,v.estado>=100 or v.roubado)
	b("vender","Vender",433,294,139,false,f.ativo==auto or v.divida>0)
	txt("Fornecedor • Rodas de Maré",x,y+393,19,MENTA)
	var a:Array=f.MODELOS[mod]
	txt(a[0]+"   /   %d kg   /   "%a[2]+moedas(a[1]),x,y+442,18)
	b("mod-","‹",w-108,416,45)
	b("mod+","›",w-53,416,45)
	b("novo","Comprar à vista",0,483,191,true)
	b("fin","Banco Farol   •   25% + 10 parcelas",204,483,342)
	txt("Troque na doca vazia. Caminhões pesados têm restrição no corredor de São Vicente.",x,y+563,14,NEVE)


func encomendas():
	var ids:Array=op.produtos.itens.keys()
	if foco_volume>=0 and op.produtos.itens.has(foco_volume):enc=ids.find(foco_volume)
	enc=clampi(enc,0,ids.size()-1)
	foco_volume=ids[enc]
	var c:Dictionary=op.produtos.itens[ids[enc]]
	topo("LE-%06d   /   %s"%[c.id,c.local],enc,ids.size(),"enc")
	linha("Remetente",c.remetente,0)
	linha("Destinatário",c.cliente,1)
	linha("Origem",c.origem,2)
	linha("Destino",c.destino,3)
	linha("Declarado",moedas(c.seguro),4)
	linha("Mercadoria",c.nf,5)
	linha("Peso e volume","%d kg   /   %.3f m³"%[c.kg,c.m3],0,1)
	linha("Medidas","%.2f × %.2f × %.2f m"%[c.dim.x,c.dim.y,c.dim.z],1,1)
	linha("Prioridade","Expressa" if c.expresso else "Normal",2,1)
	var fim:float=op.tempo
	if c.local=="Entregue":fim=c.historico.back()[0]
	var segundos:=ceili(c.prazo-fim)
	var texto:=("Restam %d s"%segundos) if segundos>=0 else ("Atraso de %d s"%absi(segundos))
	if c.local=="Entregue" and segundos>=0:texto="No prazo"
	if c.local.begins_with("Devolvida"):texto="Devolvida à base"
	linha("Prazo",texto,3,1,SALMAO if segundos<0 else CLARO)
	linha("Frete",moedas(c.frete),4,1)
	linha("Prestação",c.doc if c.doc else "Aguardando",5,1)
	for i in mini(5,c.historico.size()):
		var e:Array=c.historico[-1-i]
		txt("%06.1f s    •    %s"%[e[0],e[1]],x,y+400+i*32,15,MENTA if i==0 else NEVE)
	b("vercarga","Localizar no baú",w-225,387,225,false,op.frota.carga.is_empty())
	b("recente","Última entrada",w-225,437,225)
	b("expedir","Ver expedição",w-225,487,225)

func contratos():
	var p=op.pat
	topo(p.SERVICOS[contrato],contrato,p.CLIENTES.size(),"con")
	linha("Cliente",p.CLIENTES[contrato],0)
	linha("Frete base",moedas(p.VALOR[contrato]),1)
	linha("Recebimento","D + %d dias"%p.DIAS[contrato] if p.DIAS[contrato] else "À vista",2)
	linha("Reputação","%d / 100"%p.reputacao,0,1)
	linha("Demanda","%.1f%%"%(p.mercado*100),1,1)
	linha("Concorrência","Rota Pontal" if op.caixa.dia%2 else "Giro Oceano",2,1)
	txt("Contrato ativo   •   "+p.CLIENTES[p.contrato],x,y+292,19,MENTA)
	txt("A escolha vale para os próximos recebimentos. Cada volume mantém o frete contratado.",x,y+335,15,NEVE)
	txt("Carga industrial requer reputação 60. Pagamentos a prazo entram em contas a receber.",x,y+367,15,NEVE)
	b("contratar","Ativar contrato",0,412,211,true,contrato==p.contrato or (contrato==5 and p.reputacao<60))
	b("rota0","Próximo • Santos",222,412,205,op.proxima==0)
	b("rota1","Próximo • São Vicente",438,412,242,op.proxima==1)

func financeiro():
	var c=op.caixa
	var p=op.pat
	var ativos:int=c.saldo+c.aberto()
	var div:int=c.debitos()
	for i in p.unidades:ativos+=p.valor(op.mapa.cd[i],i,c.dia)
	for v in op.frota.carros:
		ativos+=op.frota.valor(v,c.dia)
		div+=v.divida
	var n:=maxi(1,ceili(c.historico.size()/7.0))
	pagina=clampi(pagina,0,n-1)
	topo("Extrato   /   "+c.mes_id,pagina,n,"pag")
	linha("Saldo",moedas(c.saldo),0,0,MENTA)
	linha("A receber",moedas(c.aberto()),1)
	linha("Patrimônio líq.",moedas(ativos-div),2)
	linha("Faturamento",moedas(c.mes.vendas),0,1)
	linha("Dívidas",moedas(div),1,1)
	linha("A pagar",moedas(c.debitos()),2,1)
	for i in 7:
		var idx:=pagina*7+i
		if idx>=c.historico.size():break
		var a:Array=c.historico[idx]
		var py:=y+256+i*35
		txt("#%05d   %s"%[a[0],a[1]],x,py,14,NEVE)
		txt(a[2],x+202,py,15)
		txt("%+d"%a[3],x+w-350,py,15,MENTA if a[3]>=0 else SALMAO,true,145,HORIZONTAL_ALIGNMENT_RIGHT)
		txt(moedas(a[4]),x+w-194,py,15,CLARO,true,185,HORIZONTAL_ALIGNMENT_RIGHT)
	b("pagar","Quitar pendências",0,505,220,false,c.debitos()==0)
	b("parcela","Negociar • 6 dias" if c.parcelas==0 else "%d parcelas"%c.parcelas,229,505,217,false,c.debitos()==0 or c.parcelas>0)

func tributos():
	var a=op.fiscal_br
	var c=op.caixa
	txt(a.REGIMES[a.regime]+"   /   "+c.mes_id,x,y+40,20)
	txt("Provisão    "+moedas(a.total(a.calcular(c.mes))),x+w-290,y+40,17,OURO,true,285,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 3:b("reg"+str(i),a.REGIMES[i],i*210,74,201,a.opcao==i)
	txt("Opção para o próximo mês   •   Contador "+("ativo" if a.contador else "ausente")+"   •   Sistema "+("instalado" if a.software else "manual"),x,y+146,15,NEVE)
	risco(x,y+172,x+w,y+172,BORDA,1)
	if a.docs.size()>0:
		doc=mini(doc,a.docs.size()-1)
		var d:Dictionary=a.docs[-doc-1]
		txt("Nº %05d   /   %s   /   %s"%[d.numero,d.tipo,d.estado],x,y+218,19,MENTA)
		b("doc-","‹",w-99,190,43)
		b("doc+","›",w-49,190,43)
		txt(d.data+"    •    "+d.placa+"    •    "+d.origem+"   →   "+d.destino,x,y+263)
		txt(d.remetente+"   /   "+d.tomador+"   /   "+d.nf,x,y+301,16,NEVE)
		txt("Prestação    "+moedas(d.valor)+"     •     "+d.tributos+"     •     %d volume(s)"%d.ids.size(),x,y+339)
		txt("IDs   "+str(d.ids),x,y+377,14,NEVE,true,w)
	else:txt("O primeiro documento aparece na preparação da saída.",x,y+246,17,NEVE)
	var fora:=op.frota.status!="Carregando"
	b("emitir","Aguardando caixa" if op.pedir_emissao else "Emitir na doca",0,432,193,true,fora or op.frota.carga.is_empty() or op.pedir_emissao or not a.pendentes.is_empty())
	b("cancelar","Cancelar manifesto",203,432,209,false,fora or a.pendentes.is_empty())
	b("corrigir","Corrigir observação",422,432,210,false,fora or a.pendentes.is_empty())
	txt("Documentos fictícios sem valor fiscal. Nenhum dado é transmitido.",x,y+529,15,OURO)

func mensal():
	var c=op.caixa
	var a=op.fiscal_br
	var n:int=c.fechados.size()
	mes=mini(mes,maxi(0,n-1))
	var r:Dictionary=c.fechados[mes] if n>0 else c.mes
	topo(("Fechado   •   " if n>0 else "Prévia   •   ")+r.nome+"   /   "+r.get("regime",a.REGIMES[a.regime]),mes,maxi(1,n),"mes")
	var t:Dictionary=r.get("impostos",a.calcular(r))
	linha("Saldo inicial",moedas(r.abertura),0)
	linha("Receita reconhecida",moedas(r.vendas),1)
	linha("Recebido",moedas(r.recebido),2)
	linha("Contas a receber",moedas(r.get("aberto",c.aberto())),3)
	linha("Despesas",moedas(r.despesas),4)
	linha("Folha",moedas(roundi(r.folha)),5)
	linha("Encargos",moedas(r.get("encargos",0)),6)
	linha("Lucro bruto",moedas(r.vendas-r.custo),0,1)
	linha("Antes dos tributos",moedas(r.vendas-r.despesas-r.fgts),1,1)
	linha("Tributos",moedas(a.total(t)),2,1,OURO)
	var resultado:int=r.vendas-r.despesas-r.fgts-a.total(t)
	linha("Lucro líquido" if resultado>=0 else "Prejuízo líquido",moedas(resultado),3,1,MENTA if resultado>=0 else SALMAO)
	linha("Saldo final",moedas(r.get("final",c.saldo)),4,1)
	linha("Em aberto",moedas(r.get("pendente",c.debitos())),5,1)
	linha("IBS / CBS indicativos","%d / %d"%[r.get("ibs",0),r.get("cbs",0)],6,1)
	var j:=0
	for chave in t:
		txt(chave+"    "+moedas(t[chave]),x+j%3*288,y+437+floori(j/3.0)*25,14,NEVE)
		j+=1
	b("acelerar","Parar avanço" if rapido else "Avançar até o fechamento",0,526,298,true)
	txt("Simulação acelerada. A doca continua em operação.",x+321,y+550,14,NEVE)

func viagens():
	var n:int=op.resultados.size()
	viagem=mini(viagem,maxi(0,n-1))
	if n==0:
		txt("A primeira viagem ainda não terminou.",x,y+56,20)
		b("vermapa","Acompanhar veículo",0,97,229,true)
		return
	var r:Dictionary=op.resultados[viagem]
	topo("Viagem %03d    /    %s"%[r.viagem,op.CIDADES[r.rota]]+"    "+r.get("bairro",""),viagem,n,"via")
	linha("Transportadas",str(r.total),0)
	linha("Entregues",str(r.ok),1,0,MENTA)
	linha("Falhas",str(r.falha),2)
	linha("Distância","%.2f km"%r.km,3)
	linha("Combustível","%.2f L"%r.litros,4)
	linha("Receita",moedas(r.receita),0,1)
	linha("Custos diretos",moedas(r.custo),1,1)
	linha("Provisão estimada",moedas(r.tributos),2,1)
	linha("Resultado estimado",moedas(r.resultado),3,1,MENTA if r.resultado>=0 else SALMAO)
	txt("Ocorrência     "+r.evento,x,y+365,18)
	b("vermapa","Acompanhar veículo",0,421,222,true)
	b("verextrato","Ver extrato",235,421,182)

func partida():
	txt("Costa Express    /    "+op.caixa.data(),x,y+49,23)
	txt("A partida é salva ao fechar e a cada 25 s simulados (250 s no avanço mensal).",x,y+109,16,NEVE)
	txt("O salvamento manual ocupa um espaço separado. F5 grava e F9 restaura.",x,y+150,16,NEVE)
	b("salvar","Salvar partida",0,192,192,true)
	b("carregar","Carregar manual",204,192,214)
	b("nova","Confirmar reinício" if pedir_nova else "Nova empresa",430,192,217,pedir_nova)
	txt("Ao reiniciar, apenas o salvamento automático é substituído.",x,y+289,15,OURO)
	txt("Logistics Empire    •    0.6.2    /    Godot 4.8    /    Windows x64",x,y+370,17)
	txt("Malha municipal simplificada do IBGE via geodata-br. Corredores aproximados.",x,y+413,15,NEVE)
	b("licenca","Licenças",0,455,160)
	b("ajuda","Controles",172,455,170)


func acao(k:String)->void:
	var f=op.frota
	var p=op.pat
	var c=op.caixa
	var a=op.fiscal_br
	var dir:=1 if k.ends_with("+") else -1
	var ch:=k.left(-1) if k.ends_with("+") or k.ends_with("-") else k
	if k!="nova":pedir_nova=false
	if k.begins_with("produto"):
		var n:=int(k.substr(7))
		mapa.limpar()
		if not p.limite(op.mapa.cd[op.unidade],op.unidade,n) or op.saldo<p.CUSTOS[n]:
			op.avisar("Caixa insuficiente" if op.saldo<p.CUSTOS[n] else "Instalação indisponível neste imóvel")
		elif n==8:
			op.instalar(op.unidade,8)
		else:mapa.escolha=n
	elif k.begins_with("volume"):
		foco_volume=int(k.substr(6))
		menu="Encomendas"
	elif k.begins_with("pontocd"):
		im=int(k.substr(7))
		menu="Imóveis"
	elif k.begins_with("aba"):
		menu=ABAS[int(k.substr(3))]
		zerar()
		if menu=="Imóveis":im=op.unidade
	elif k.begins_with("reg"):
		var n:=int(k.right(1))
		if (n==0 and a.anual(c.mes.vendas)>3600000) or (n==1 and a.anual(c.mes.vendas)>78000000):op.avisar("Faixa incompatível")
		else:a.opcao=n
	else:
		match ch:
			"gestao":menu="Expedição" if menu=="" else ""
			"ritmo":menu="gestao"
			"verextrato":menu="Financeiro";pagina=0
			"expedir":menu="Expedição"
			"vermapa":menu="" if menu=="Mapa" else "Mapa"
			"loja":menu="" if menu=="Loja" else "Loja"
			"cancelaritem":mapa.limpar()
			"unidades":
				menu="Imóveis"
				im=op.unidade
			"filial":
				if p.unidades.size()>1:
					op.proxima_unidade(dir)
					im=op.unidade
					mapa.limpar()
					mapa.reiniciar_camera()
				else:
					menu="Imóveis"
					im=1
			"frete":op.transferir(op.unidade)
			"focar","carregar","salvar","acelerar":acao_sistema.emit(k)
			"nova":
				if pedir_nova:acao_sistema.emit(k)
				else:pedir_nova=true
			"automatico":f.automatico=not f.automatico
			"direcao":f.cuidadoso=not f.cuidadoso
			"seguro":f.seguro=not f.seguro
			"sair":
				if f.status=="Carregando":op.pedir_saida()
			"recusa":op.recusar()
			"recentrar":magn=1;pan=Vector2.ZERO;seguir=false
			"seguir":
				seguir=not seguir
				pan=Vector2.ZERO
				magn=maxf(magn,2.4) if seguir else 1.0
			"roteiro":
				if op.escolher_roteiro(dir):
					pan=Vector2.ZERO
					seguir=false
					magn=1.0
			"mapamais","mapamenos":
				var antes61:=float(magn)
				magn=clampf(magn*(1.28 if k=="mapamais" else 0.78125),0.044,12)
				pan*=magn/antes61
			"im":im=posmod(im+dir,op.mapa.cd.size())
			"visitar","lojacd":
				if op.visitar(im):
					menu="Loja" if k=="lojacd" else ""
					mapa.reiniciar_camera()
			"comprar","alugar":
				var nova:bool=im not in p.unidades
				op.adquirir(im,k=="comprar")
				if nova and op.visitar(im):
					menu=""
					mapa.reiniciar_camera()
			"vendercd":op.vender_cd(im)
			"transf":op.transferir(im)
			"predial":
				if op.despesas("Manutenção",240):p.unidades[im].estado=100
			"pes":pes=posmod(pes+dir,p.equipe.size())
			"func":funcao=posmod(funcao+dir,p.CARGOS.size())
			"treinar":op.equipe_acao(pes,true)
			"admitir":op.equipe_acao(funcao,false)
			"turno":p.equipe[pes].jornada=6 if p.equipe[pes].jornada==8 else 8
			"motorista":
				if f.status=="Carregando" and a.pendentes.is_empty():f.motorista=pes
			"auto":auto=posmod(auto+dir,f.carros.size())
			"mod":mod=posmod(mod+dir,7)
			"manter":
				if op.despesas("Manutenção",390):f.carros[auto].estado=100
			"usar":op.escalar(auto)
			"novo","fin":op.comprar_veiculo(mod,k=="fin")
			"vender":op.vender_veiculo(auto);auto=0
			"enc":enc=posmod(enc+dir,op.produtos.itens.size());foco_volume=-1
			"vercarga":
				if not f.carga.is_empty():foco_volume=f.carga.back().id
			"recente":enc=op.produtos.itens.size()-1;foco_volume=-1
			"con":contrato=posmod(contrato+dir,p.CLIENTES.size())
			"contratar":p.contrato=contrato
			"pag":pagina=posmod(pagina+dir,maxi(1,ceili(c.historico.size()/7.0)))
			"pagar":c.quitar(c.saldo);op.saldo=c.saldo
			"parcela":c.parcelas=6
			"emitir":
				op.pedir_documentos()
				doc=0
			"corrigir":a.corrigir()
			"cancelar":op.cancelar_documentos()
			"doc":doc=posmod(doc+dir,maxi(1,a.docs.size()))
			"mes":mes=posmod(mes+dir,maxi(1,c.fechados.size()))
			"via":viagem=posmod(viagem+dir,maxi(1,op.resultados.size()))
			_:super(k)
	sincronizar()
	queue_redraw()

func sincronizar():
	mapa.editar(menu=="Loja",(LOJA_W+32)*escala)
	mapa.queue_redraw()

func seletor():
	var n:=op.pat.unidades.size()
	var g:Dictionary=op.mapa.cd[op.unidade]
	var a:=roundf((largura-279-350)*0.5)
	moldura(a,20,350,68)
	botao("filial-",Rect2(a+10,32,39,44),"‹",false,26,n==1)
	botao("filial+",Rect2(a+301,32,39,44),"›" if n>1 else "+",false,24)
	botoes["unidades"]=Rect2(a+52,24,246,60)
	if sobre=="unidades":bloco(botoes.unidades,MEIO)
	central(g.id+"   •   "+g.bairro,Rect2(a+50,28,250,25),CLARO,17)
	var faixa:="VER IMÓVEIS" if n==1 else "%d UNIDADES    /    TAB"%n
	central(faixa,Rect2(a+50,53,250,22),MENTA,12)

func loja():
	var p:=op.pat
	var i:=op.unidade
	var u:Dictionary=p.unidades[i]
	var g:Dictionary=op.mapa.cd[i]
	var a:=largura-LOJA_W-22
	var top:=104.0
	var linha_h:=minf(63.0,floorf((altura-top-161)/9.0))
	moldura(a,top,LOJA_W,linha_h*9+141)
	txt("Loja de equipamentos",a+17,top+34,20)
	botao("fechar",Rect2(a+LOJA_W-49,top+11,36,35),"×",false,21)
	var area:int=p.area_util(g,i)+u.equip[8]*20
	txt("%s    •    %d de %d m² livres"%[g.id,area-u.ocupado,area],a+18,top+59,14,MENTA)
	for k in p.ITENS.size():
		var r:=Rect2(a+13,top+77+k*linha_h,LOJA_W-26,linha_h-5)
		var chave:="produto"+str(k)
		var ativo:=mapa.escolha==k
		var limite:=not p.limite(g,i,k)
		var caro:bool=p.CUSTOS[k]>op.saldo
		var travado:bool=limite or caro
		var fundo:=Color("#175159") if ativo else (MEIO if sobre==chave else FUNDO)
		bloco(r,fundo,MENTA if ativo else (BORDA if sobre==chave else Color.TRANSPARENT),7)
		botoes[chave]=r
		var t:=r.get_center().y
		var z:float=0.49 if k in [1,3,4,6] else 0.6
		var dy:float=[107,83,105,94,98,99,91,99,111][k]
		draw_texture_rect(mapa.atlas["item"+str(k)],Rect2(Vector2(a+48-z*82,t-z*dy),Vector2(164,164)*z),false)
		txt(p.ITENS[k],a+87,t-1,15,NEVE if travado else CLARO)
		var info:="Expande 20 m²" if k==8 else ("%d m²   •   %d instal."%[p.ESPACO[k],u.equip[k]])
		if limite:info="Exige imóvel próprio" if k==8 and not u.propria else "Limite atingido"
		elif caro:info="Saldo insuficiente"
		txt(info,a+87,t+16,12,NEVE,false)
		txt(moedas(p.CUSTOS[k]),a+217,t+5,15,NEVE if travado else OURO,true,100,HORIZONTAL_ALIGNMENT_RIGHT)
	var baixo:=top+linha_h*9+84
	if mapa.escolha<0:
		txt("Escolha um item e clique no piso.",a+19,baixo+12,14,MENTA)
		txt("Clique na base de um item para movê-lo.",a+19,baixo+34,13,NEVE,false)
	else:
		txt(("Mover " if mapa.mover>=0 else "Colocar ")+p.ITENS[mapa.escolha],a+18,baixo+11,15,MENTA)
		txt("Na borda da rua" if mapa.escolha==0 else "Clique em uma área livre",a+18,baixo+32,13,NEVE,false)
		botao("cancelaritem",Rect2(a+231,baixo-3,96,39),"Cancelar",false,14)
	var centro:=roundf(a/2)
	var msg:="Roda para zoom    •    Arraste com o botão direito    •    Esc para voltar"
	if op.aviso_ate>op.tempo:msg=op.ultimo_resultado
	var ww:=maxf(258,forte.get_string_size(msg,0,-1,15).x+45)
	moldura(centro-ww/2,altura-75,ww,48)
	central(msg,Rect2(centro-ww/2,altura-75,ww,48),OURO if op.aviso_ate>op.tempo else CLARO,15)

