extends SceneTree
## Cenário limitado: repetição de aceite recusado, duas vagas, ciclos de guarda,
## integridade por amostragem e recarga no meio da operação. Não altera o jogo.
const Empresa=preload("res://src/empresa.gd")
const Save=preload("res://src/partida.gd")
const A=preload("res://src/armazenagem.gd")
var falhas:=0
func check(condicao:bool, mensagem:String):
	if not condicao:
		falhas+=1
		printerr("FALHA QA ",mensagem)
func _initialize():
	var ciclos:=clampi(int(OS.get_environment("QA_CYCLES")) if OS.has_environment("QA_CYCLES") else 3,1,10)
	var max_passos:=clampi(int(OS.get_environment("QA_STEPS")) if OS.has_environment("QA_STEPS") else 120000,1000,200000)
	var repeticoes:=clampi(int(OS.get_environment("QA_REPEATS")) if OS.has_environment("QA_REPEATS") else 50,1,500)
	var inicio:=Time.get_ticks_msec()
	var e=Empresa.new()
	e.aleatorio.seed=6205
	var s=e.cia
	s.iniciar(e,{"cidade":"Santos","fantasia":"QA Resistência"},10500)
	check(s.adquirir(e,14,false),"alugar")
	for a in [[0,3,5],[16,1,2],[17,5,3],[22,0,0],[22,1,0],[12,6,2]]:
		check(e.instalar(14,a[0],Vector2i(a[1],a[2])),"instalar "+str(a))
	s.contratar(e,14,0)
	if falhas:quit(1);return
	var concluidos:=0
	for ciclo in ciclos:
		var ofertas=s.ofertas.values().filter(func(v):return s.Mercado.diaria(v) and s.Mercado.analisar(s,e,v).faltas.is_empty())
		if ofertas.size()<2:check(false,"menos de duas ofertas no ciclo "+str(ciclo));break
		var primeiro:String=ofertas[0].id
		var segundo:String=ofertas[1].id
		check(s.Ordem.aceitar(s,e,primeiro),"primeiro aceite")
		check(s.Ordem.aceitar(s,e,segundo),"segundo aceite")
		var saldo=e.saldo
		for j in repeticoes:check(not s.Ordem.aceitar(s,e,primeiro),"aceite repetido")
		check(e.saldo==saldo and s.ativos.size()==2,"recusa sem débito ou duplicação")
		var u=e.pat.unidades[14]
		check(A.capacidade(e,14).reservadas==2 and not u.volume,"duas reservas antes de receber")
		var recarregou:=false
		for passo in max_passos:
			if not s.ativos:break
			for id in s.ativos.duplicate():
				var c=s.ofertas[id]
				if c.fase=="Documentação":s.Ordem.emitir(s,e,c)
			if not recarregou and s.ofertas[primeiro].transporte:
				check(Save.gravar(e,"user://qa_resistencia.sav"),"gravar durante operação")
				var novo=Save.carregar("user://qa_resistencia.sav")
				if not novo:check(false,"recarga durante operação");break
				e=novo;s=e.cia;u=e.pat.unidades[14];recarregou=true
			if passo%120==0:
				var vistos:={}
				for id in u.volume:
					check(not vistos.has(id),"volume duplicado")
					vistos[id]=true
				var d=A.capacidade(e,14)
				check(d.reservadas+d.ocupadas<=d.fisica and d.fisica==2,"capacidade física")
				check(e.saldo==e.caixa.saldo,"saldo conciliado")
				for vaga in A.vagas(u):check(vaga.nivel==0,"piso em nível único")
			if falhas:break
			e.passo()
		check(recarregou and not s.ativos,"limite de passos e recarga")
		for id in [primeiro,segundo]:
			var c=s.ofertas[id]
			check(c.estado=="Concluído" and c.recibos.size()==c.q,"contrato "+id)
		concluidos+=2
		check(s.concluidos==concluidos and s.valida(e) and not u.volume,"conciliação e vagas liberadas")
		if falhas:break
		# Permitir renovação de ofertas e abertura de turno sem ultrapassar o orçamento.
		for j in 7200:e.passo()
	print("QA Resistência | ciclos ",ciclos," | concluídos ",s.concluidos," | duração ms ",Time.get_ticks_msec()-inicio," | memória estática bytes ",OS.get_static_memory_usage()," | falhas ",falhas)
	quit(int(falhas>0))
