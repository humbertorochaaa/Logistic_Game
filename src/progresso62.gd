extends RefCounted
## O saldo, os ativos e o livro de XP continuam pertencendo à carreira.
const ITENS=[1,9,21,22,11,1,10,17,6,999,1,1,1,11,27,6,1,1,12,19,35,16,1]
const CARGOS=[1,5,7,22,7,18,31,12,13,17,4,6,6,15]
const VEICULOS=[6,7,11,14,18,21,31,9,24,32,41,43,46]
const MODOS=[7,1,23,9,6,12,31,41,36,16,45,11]
const DESBLOQUEIOS=["Chão, paleteira manual e expedição","Segundo auxiliar","Operação de armazenagem","Operador de paleteira","Conferente e armazenagem semanal","Ampliação, motocicleta e expedição","Utilitário e frete B2B","Expansão operacional","Porta-paletes, coleta e furgão","Segurança e compra de imóveis","Van e financiamento","Niveladora e logística reversa","Assistente fiscal","VUC e mezanino","Analista financeiro","Armazenagem mensal e frete recorrente","Sistema fiscal avançado","Caminhão leve e supervisão","Paleteira elétrica","Mais auxiliares","Esteiras e caminhão médio","Empilhadeira e operador","Distribuição de encomendas","Caminhão toco","Turno noturno","Inspeção de encomendas","Automação logística","Armazenagem de longa duração","Apólice ampliada","Operação em três turnos","Filiais e caminhão pesado","Caminhão truck","Centro de distribuição","Segundo pavimento","Empilhadeira industrial","Serviço portuário","Rede com três unidades","Mais auxiliares","Nova faixa de armazenagem","Centro de grande porte","Cavalo mecânico e indústria","Quarta unidade","Carreta baú","Seguro empresarial","Concorrência exclusiva","Porta-contêiner","Quinta unidade","Armazenagem em escala","Sexta unidade","Rede logística completa"]
const ESCALAS=["Comercial • 8–16h","Primeiro • 6–14h","Segundo • 14–22h","Noturno • 22–6h","24h • três equipes"]
const INICIO=[8,6,14,22,0]
const DURACAO=[1,7,30,60]
const PERFIL=[1,5,16,28]
const Risco=preload("res://src/risco62.gd")
static func ativo(s)->bool:return s.perfil.has("gestao62")
static func configurar(s):
	s.cfg.niveis=[]
	var xp:=0
	for i in 50:
		var porte:=0 if i<5 else (1 if i<10 else (2 if i<20 else (3 if i<30 else (4 if i<40 else 5))))
		s.cfg.niveis.append([xp,["Microempresa","Pequena operação","Transportadora local","Distribuidora regional","Operadora logística","Grande empresa"][porte],DESBLOQUEIOS[i]])
		xp+=38+4*i+floori(i*i*0.68)
	s.cfg.itens[0][1]=2200
	s.cfg.itens[8][1]=1650
	s.cfg.itens[1][0]="Porta-paletes industrial"
	# Uma demarcação custa a fração de uma prateleira por módulo de piso.
	if s.cfg.itens.size()==22:
		s.cfg.itens.append(["Área de armazenamento no chão",ceili(s.cfg.itens[11][1]/2.0),1,0,0,-1])

static func iniciar(s):
	s.perfil.gestao62={"minutos":120,"apolice":{},"eventos":[],"exposicao":[],"regioes":[1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0],"vistoria":false,"curso":false,"rastreador":false,"protocolo":0}
	configurar(s)

static func migrar(e):
	var s=e.cia
	if s.perfil.get("ensaio61",false):return
	if not ativo(s):
		iniciar(s)
		s.perfil.gestao62.legado=true
		for u in e.pat.unidades.values():
			u.anexos=int(u.equip[8])-int(u.has("ampliando"))
			u.linha62=e.Planta.linha(u)
			for p in u.planta:p.r=p.get("r",0)
		for c in s.ofertas.values():
			if c.estado=="Oferta":preparar(e,c)
	else:configurar(s)
	for u in e.pat.unidades.values():
		while u.equip.size()<s.cfg.itens.size():u.equip.append(0)
		for obj in u.planta:e.cia.Dep.instalar(u,obj)
	s.nivel=s.cfg.niveis.filter(func(v):return s.xp>=v[0]).size()

static func predio(g)->int:
	return 40 if g.area>1500 else (33 if g.area>950 else (21 if g.area>600 else (11 if g.area>330 else (6 if g.area>225 else 1))))
static func exigir(e,n:int,motivo:String)->bool:
	if not ativo(e.cia) or e.cia.nivel>=n:return true
	e.avisar("Nível %d necessário • "%n+motivo)
	return false

static func preparar(e,c):
	var s=e.cia
	var n:int=maxi(MODOS[c.modo],[1,1,11,21,31,41][clampi(c.nivel,1,5)])
	if c.modo==1:
		var faixa:=posmod(s.seq+int(c.cliente),4) if c.nivel>1 else 0
		if c.nivel==1:
			c.q=clampi(c.q,2,8)
			c.kg=4
			c.pg=0
			c.conf=0
		c.dias62=DURACAO[faixa]
		c.guarda62=c.dias62*120.0
		c.titulo="Só armazenagem"
		c.prazo=ceili(c.guarda62+600+c.q*9)
		var paletes:=ceili(c.q/16.0)
		c.itens62={"Reserva diária":340+95*c.dias62,"Recebimento":115,"Conferência":8*c.q,"Movimentação":11*c.q,"Palletização":22*paletes,"Separação":9*c.q,"Carregamento":95,"Pallet/dia":6*paletes*c.dias62,"m²/dia":ceili(paletes*1.2*8*c.dias62),"m³/dia":ceili(c.m3*c.q*11*c.dias62),"Caixas":19*c.q}
		c.valor=0
		for v in c.itens62.values():c.valor+=v
		n=maxi(n,PERFIL[faixa])
	elif c.modo==6:
		c.titulo="Transferência interna"
		c.valor=0
		c.antecipado=false
		c.pg=0
	else:
		if c.modo==2:
			c.q=2
			c.titulo="Encomendas B2C"
			c.valor=650+c.q*180
		c.prazo+=550
		c.valor=roundi(c.valor*(0.93+0.0014*e.pat.reputacao+0.001*s.clientes[c.cliente].pontos))
	c.min62=n
	c.base62=c.valor
	c.declarado=maxi(120,c.kg*22+posmod(c.cliente*37,620))
	c.inspecao=c.modo in [2,8,10] and c.nivel>=3

static func faltas(e,c,u,lista):
	var s=e.cia
	var n:int=c.get("min62",1)
	if n>=21 and e.pat.reputacao<45:lista.append("Reputação 45")
	if n>=31 and s.pessoal(e,e.unidade,0)<2:lista.append("Dois auxiliares")
	if n>=31 and (not s.pessoal(e,e.unidade,8) or not s.pessoal(e,e.unidade,13)):lista.append("Fiscal e financeiro")
	if c.modo==2 and not u.get("linha62",0):lista.append("Saída da esteira na triagem ou expedição")
	if c.get("inspecao",false) and (not s.perfil.gestao62.vistoria or not u.get("linha62",0)):lista.append("Inspeção na esteira")
	if n>=41 and u.equip[0]<2:lista.append("Duas docas")
	if c.modo==1 and not c.get("dias62",0):lista.append("Período de guarda inválido")

static func aberto(e,i:int)->bool:
	var u=e.pat.unidades[i]
	if not ativo(e.cia) or not u.has("escala62"):return true
	var turno:int=u.escala62
	if turno==4:return e.cia.pessoal(e,i,0)>=3
	return posmod(e.cia.Patio.Turno.hora(e)-INICIO[turno],24)<8

static func escala(e,i:int,n:int)->bool:
	if not exigir(e,[1,6,12,25,30][n],"turno"):return false
	if n==4 and e.cia.pessoal(e,i,0)<3:e.avisar("Contrate três auxiliares para cobrir o dia");return false
	var u=e.pat.unidades[i]
	u.escala62=n
	u.adicional62=[0,35,135,420,860][n]
	var pos:={}
	for a in e.pat.equipe:
		if a.unidade!=i:continue
		a.turno=INICIO[n] if n!=4 else 8*pos.get(a.cargo,0)
		pos[a.cargo]=(pos.get(a.cargo,0)+1)%3
	return true

static func imoveis(m):
	var j:=0
	for p in JSON.parse_string(FileAccess.get_file_as_string("res://data/imoveis62.json")):
		var tipo:=j%3
		var area:int=[120,320,720][tipo]
		if tipo==2 and int(p.cidade) in [0,2,4]:area=1200 if int(p.cidade)!=2 else 1800
		var i:=int(p.ancora)
		var ponto:=Vector2(p.p[0],p.p[1])
		var no:int=m.no_em(ponto)
		var km:float=m.nos[i].distance_to(ponto)*0.001
		for par in [[i,no],[no,i]]:m.arestas[par[0]].append([par[1],km,p.via,20,0])
		m.ramais[no]=i
		var valor:=roundi(area*(3.5+0.18*int(p.cidade)+0.12*km))
		m.cd.append({"id":"BS-%02d"%(j+1),"cidade":int(p.cidade),"endereco":p.via,"bairro":["Depósito compacto","Galpão comercial","Centro de distribuição"][tipo],"area":area,"terreno":area+60*(tipo+1),"expansao":60*(tipo+1),"docas":maxi(2,1+tipo),"compra":valor*58,"aluguel":valor,"custo":roundi(area*1.25),"bloqueado":false,"no":no,"lon":p.gps[0],"lat":p.gps[1],"largura":float([10,16,24][tipo]),"comprimento":area/float([10,16,24][tipo]),"acesso":"VUC" if not tipo else "Médio","status":"Disponível","capacidade":area*2,"confianca":"Oferta fictícia • acesso aproximado"})
		j+=1

static func enderecar(e,u):
	# O endereço interno tem a série do móvel, o módulo de piso e a vaga.
	var fila:=0
	for p in u.planta:
		if p.k not in [1,11]:continue
		var limite:int=e.cia.cfg.itens[p.k][2]
		for n in limite:
			if fila>=u.volume.size():return
			var id=u.volume[fila]
			fila+=1
			e.produtos.itens[id].vaga62={"serie":p.get("serie",str(p.c)),"vaga":n,"celula":p.c,"giro":p.get("r",0)}

# Mantém o seletor de duração gravado em partidas anteriores (60/120/180).
# A conversão acontece na leitura e nunca se acumula a cada recarga.
static func minutos_dia(s)->float:
	return s.perfil.gestao62.minutos*(75.0/120.0)

static func ritmo(s,velocidade:int)->float:
	return velocidade*2.0/minutos_dia(s)

# Só o trabalho mecânico recebe este ganho adicional. Prazos e diárias
# continuam seguindo exclusivamente o relógio da carreira.
const RITMO_MANOBRA:=1.125
static func ritmo_manobra(c)->float:
	return RITMO_MANOBRA if c.get("fisico",false) else 1.0
