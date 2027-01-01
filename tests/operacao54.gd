extends "res://tests/turno53.gd"
func _initialize():
	var e=base(3)
	var s=e.cia
	var u=e.pat.unidades[0]
	var v=e.frota.carros[0]
	var total=s.patrimonio(e)
	for nome in V.PROPRIEDADES.slice(1):
		v.propriedade=nome
		ok(s.patrimonio(e)<total and not V.identificado(v),"patrimônio e pintura de terceiros")
		ok(V.contratado(v)==(nome in ["Terceirizado","Alugado"]),"origem do veículo")
	v.propriedade="Próprio"
	s.contratar(e,0,8)
	s.contratar(e,0,13)
	ok(e.instalar(0,19,Vector2i(1,4)),"elétrica")
	ok(e.instalar(0,18,Vector2i(6,4)),"plataforma")
	T.alterar(e,0,"curso",10)
	var c=s.ofertas["CT-00011"]
	c.modo=2
	c.q=37
	c.fragil=true
	c.prazo=1800
	var m=e.frota.MODELOS[3]
	ok(P.limite(c,m)==9 and P.capacidade(c,m,3)==18,"camada única e duas paradas")
	ok(s.Ordem.aceitar(s,e,c.id),"contrato com operador treinado")
	var testados:={}
	for n in 68000:
		if c.estado!="Ativo":break
		if c.fase=="Carregando" and not c.transporte and not testados.has("direto"):
			ok(not P.carregar(e,c,c.paletes[0]),"bloquear embarque sem máquina")
			testados.direto=true
		if c.fase=="Aguardando saída" and not testados.has(c.etapa):
			testados[c.etapa]=true
			ok(c.validacoes.has(c.etapa) and c.emissor==2,"fiscal em cada viagem")
			var p=c.paletes.filter(func(a):return a.viagem==c.etapa)[0]
			p.kg+=1
			ok(not s.Ordem.autorizar(c,e),"tara adulterada")
			p.kg-=1
			c.cliente_ok=false
			ok(not s.Ordem.autorizar(c,e),"cliente pendente após emissão")
			c.cliente_ok=true
			var d=e.fiscal_br.docs.back()
			var tipo=d.tipo
			d.tipo="NF-e do cliente"
			ok(not s.Ordem.autorizar(c,e),"tipo fiscal incorreto")
			d.tipo=tipo
		e.passo()
	ok(c.estado=="Concluído" and c.viagens==3 and testados.size()==4 and c.recibos.size()==37 and c.docs.size()==1,"três viagens, uma liquidação")
	ok(e.fiscal_br.docs[0].nota_cliente.emitente==s.cfg.clientes[c.cliente].nome,"cliente emite sua nota")
	ok(not u.volume and c.paletes.size()==6 and s.valida(e),"sem resíduos")
	for k in [0,1]:
		var entrou:=false
		var saiu:=false
		for n in 900:
			var p=Via.rota(k,n*0.1)
			if Via.sob_ponte(p):entrou=true
			elif entrou and p.x>=-320:saiu=true
		if k==1:ok(entrou and saiu,"rebocador volta a aparecer")
		else:ok(entrou and saiu,"lancha volta a aparecer")
	print("Operação 054 | falhas ",erros.size())
	quit(int(erros.size()>0))
