extends SceneTree
const Empresa=preload("res://src/empresa.gd")
const Save=preload("res://src/partida.gd")
const P=preload("res://src/paletes53.gd")
const T=preload("res://src/turno53.gd")
const V=preload("res://src/veiculos53.gd")
const Via=preload("res://src/canal53.gd")
var erros:={}
func ok(valor,nome):
	if valor or erros.has(nome):return
	erros[nome]=true
	printerr("FALHA ",nome)
func base(t:int)->RefCounted:
	var e=Empresa.new()
	var s=e.cia
	s.iniciar_base(e,{"fantasia":"Santa Cruz","cor":3,"logo":1,"cidade":"Santos","secundaria":7},700000)
	s.automatico=true
	s.adquirir(e,0,true)
	for a in [[0,3,5],[1,0,0],[5,7,0],[7,7,1],[16,1,2],[10,0,1],[17,3,4],[6,7,3]]:
		ok(e.instalar(0,a[0],Vector2i(a[1],a[2])),"montagem do galpão")
	if t==0:e.instalar(0,15,Vector2i(0,5))
	if V.CATEGORIA[t]>=6 and not s.pesado(e,0):e.instalar(0,8)
	s.contratar(e,0,0)
	s.contratar(e,0,11 if t==0 else 4)
	s.comprar_veiculo(e,0,t)
	return e
func _initialize():
	ok(Via.passa(0) and Via.passa(1) and not Via.passa(2),"gabarito da ponte")
	for n in 1600:
		for k in 3:
			var p=Via.rota(k,n*0.12)
			if k<2:ok(p.y+p.x/2<=210 and p.y+p.x/2>95,"canal")
			else:ok(p.y<-110,"navio fora da passagem")
	for t in 13:
		var e=base(t)
		var s=e.cia
		ok(e.frota.carros.size()==1,"aquisição "+str(t))
		if not e.frota.carros:continue
		if t==10:
			ok(not s.Ordem.aceitar(s,e,"CT-00011"),"cavalo sem implemento")
			V.acoplar(e,0,11)
			ok(e.frota.carros[0].tipo==11,"engate")
		var c=s.ofertas["CT-00011"]
		var id=c.id
		c.q=1 if not t else (25 if V.CATEGORIA[t]>=3 else 5)
		var u=e.pat.unidades[0]
		ok(not s.Ordem.aceitar(s,e,id),"sem fiscal")
		s.contratar(e,0,8)
		s.contratar(e,0,13)
		if c.q>=6:
			ok(not s.Ordem.aceitar(s,e,id),"sem paleteira")
			ok(e.instalar(0,12,Vector2i(1,4)),"paleteira")
			ok(not s.Ordem.aceitar(s,e,id),"sem operador")
			s.contratar(e,0,10)
			if t!=4:ok(not s.Ordem.aceitar(s,e,id),"sem niveladora")
			ok(e.instalar(0,18,Vector2i(6,4)),"niveladora")
		var r=s.Mercado.analisar(s,e,c)
		ok(s.Ordem.aceitar(s,e,id),"aceite "+str(t)+str(r.faltas))
		if c.estado!="Ativo":continue
		var salvo:=false
		var testou:=false
		var etapas:={}
		for frame in 36000:
			if c.estado!="Ativo":break
			if c.fase=="Documentação" and not testou:
				u.equip[5]=0
				for j in 120:e.passo()
				ok(not c.docs and c.fase=="Documentação" and c.bloqueio.contains("Computador"),"computador")
				u.equip[5]=1
				c.cliente_ok=false
				e.passo()
				ok(not c.docs and c.bloqueio.contains("cliente"),"documento do cliente")
				c.cliente_ok=true
				testou=true
			if c.externo:ok(c.remessa.placa.begins_with("EX-") or c.fase=="Preparação do cliente","propriedade")
			if c.transporte:
				var tr=c.transporte
				etapas[tr.passo]=true
				if tr.passo==5 and tr.saida and not salvo:
					salvo=true
					var anterior=c.carga.size()
					u.equip[12]=0
					for j in 45:e.passo()
					ok(c.carga.size()==anterior and c.bloqueio.contains("Equipamento"),"equipamento removido")
					u.equip[12]=1
					ok(Save.gravar(e,"user://carga53.sav"),"salvamento")
					e=Save.carregar("user://carga53.sav")
					s=e.cia
					c=s.ofertas[id]
					u=e.pat.unidades[0]
					ok(c.transporte==tr,"retomar palete")
			if c.fase=="Em rota":
				ok(c.docs and c.partidas.has(c.etapa) and c.emissor==2,"fiscal e saída")
				for p in c.carga:ok(p.id not in u.volume,"custódia")
			e.passo()
		ok(c.estado=="Concluído" and c.recibos.size()==c.q and s.concluidos==1,"conclusão "+str(t)+" "+c.fase+" "+c.bloqueio)
		if c.q>=6:
			ok(etapas.size()==9 and salvo and c.paletes.size()>=2,"ciclo "+str(t))
			var ids:=[]
			for p in c.paletes:
				ok(p.kg<=1020 and p.altura<=1.66 and p.estado=="Entregue","limites")
				for n in p.ids:ok(n not in ids,"duplicação");ids.append(n)
			ok(ids.size()==c.q and not u.volume,"custódia final")
		print(t," ",c.modelo," ",c.estado," • ",c.q," volumes • ",c.paletes.size()," paletes")
	var e=base(1)
	var u=e.pat.unidades[0]
	for n in 8:u.planta.append({"c":Vector2i(n,3),"k":11})
	ok(not P.caminho(u,Vector2i(1,2),Vector2i(3,4)),"estantes bloqueiam")
	T.alterar(e,0,"cargo",10)
	ok(e.pat.equipe[0].cargo==0,"sem habilitação")
	T.alterar(e,0,"curso",10)
	T.alterar(e,0,"cargo",10)
	ok(e.pat.equipe[0].cargo==10,"mudança de cargo")
	e.cia.adquirir(e,3,false)
	T.alterar(e,0,"transferir",3)
	ok(e.pat.equipe[0].has("viagem") and e.pat.equipe[0].unidade==0,"deslocamento")
	for n in 6000:e.passo()
	ok(e.pat.equipe[0].unidade==3,"transferência")
	print("Turno 053 | falhas ",erros.size())
	quit(int(erros.size()>0))
