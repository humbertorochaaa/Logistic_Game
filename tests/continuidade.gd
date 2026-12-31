extends SceneTree
const Partida=preload("res://src/partida.gd")
const Empresa=preload("res://src/empresa.gd")
var erros:=0
func check(ok:bool,texto:String):
	if not ok:
		if erros<8:printerr(texto)
		erros+=1

func _initialize():
	for nome in ["base020.sav","base020-b.sav"]:
		var caminho:=ProjectSettings.globalize_path("res://build/"+nome)
		if not FileAccess.file_exists(caminho):continue
		var b:=Partida.carregar(caminho)
		check(b!=null,"Leitura de "+nome)
		if not b:continue
		print(nome," | ",b.frota.status," | viagens ",b.lotes," | ",b.caixa.mes_id)
		var anterior:=b.lotes
		for i in 22000:b.passo()
		check(b.lotes>anterior,"Prosseguir com versão antiga")
		check(b.caixa.fechados.size()<=1,"Fechamento duplicado")
		print("Prosseguiu ",b.lotes-anterior," viagens até ",b.caixa.data())
	var e:=Empresa.new()
	var p:=ProjectSettings.globalize_path("res://build/continuidade.sav")
	e.adquirir(1,false)
	e.instalar(1,1)
	e.transferir(1)
	e.instalar(0,6)
	e.equipe_acao(9,false)
	e.melhorar()
	var proximo:=0
	var incidentes:=0
	var inicio:=Time.get_ticks_msec()
	var comprado:=false
	var substituicao:=-1
	for i in 1020000:
		e.passo()
		if i%60!=0:continue
		var c=e.caixa
		if e.frota.status=="Indisponível" and e.frota.carro().roubado:
			var novo:int=e.frota.carros.size()
			e.comprar_veiculo(4,true)
			var ok:=e.escalar(novo)
			check(ok,"substituição por veículo financiado")
			if not ok:break
			substituicao=e.lotes
			print("Veículo substituído em ",c.data()," | após a viagem ",e.lotes)
		if not comprado and c.saldo>=e.mapa.cd[1].compra+16000 and c.debitos()==0:
			var antes:int=c.saldo
			e.adquirir(1,true)
			comprado=e.pat.unidades[1].propria
			check(comprado and antes-c.saldo==e.mapa.cd[1].compra,"compra com receitas")
			e.instalar(1,8)
			check(e.pat.unidades[1].equip[8]==1,"ampliação do imóvel comprado")
			print("Reinvestimento em ST-02 em ",c.data()," | depois da obra ",c.saldo)
		if e.lotes>proximo:
			proximo=e.lotes
			e.proxima=e.lotes%2
			if e.resultados[0].evento!="Sem ocorrência":incidentes+=1
		check(e.saldo==c.mes.abertura+c.mes.entrada-c.mes.saida,"Extrato")
		check(e.na_base==e.produtos.base.size(),"Inconsistência na doca")
		if i>0 and i%72000==0:
			check(Partida.gravar(e,p),"gravação da campanha")
			var retorno:=Partida.carregar(p)
			if retorno==null:
				erros+=1
				break
			check(Partida.dados(retorno)==Partida.dados(e),"retomada da campanha")
			e=retorno
	for r in e.caixa.fechados:
		check(r.final==r.abertura+r.entrada-r.saida,"Saldo no fechamento")
	check(e.caixa.fechados.size()==5,"Calendário de fechamento")
	check(comprado,"Faltou caixa para reinvestir")
	check(e.lotes>=120,"Campanha parou")
	if substituicao>=0:check(e.lotes>substituicao,"retomada do frete com substituto")
	print("Última operação ",e.frota.status," | ",e.frota.ultima.evento," | motorista ",e.motorista_ok()," | veículo ",not e.frota.carro().roubado," | automático ",e.frota.automatico," | viagens mais recentes ",e.resultados[0].viagem)
	print("Data ",e.caixa.data()," | viagens ",e.lotes," | ocorrências ",incidentes," | fechamentos ",e.caixa.fechados.size()," | caixa ",e.saldo," | bytes ",var_to_bytes(Partida.dados(e)).size()," | ms ",Time.get_ticks_msec()-inicio)
	print("Continuidade | falhas ",erros)
	quit(1 if erros else 0)
