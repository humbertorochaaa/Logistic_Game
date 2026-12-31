extends SceneTree
const Empresa=preload("res://src/empresa.gd")
const Tela=preload("res://src/painel.gd")
const Partida=preload("res://src/partida.gd")
var erros:=0

func validar(ok:bool, nome:String):
	if not ok:
		erros+=1
		printerr("Falha na revisão: ",nome)

func etapa()->Empresa:
	var e:=Empresa.new()
	for i in 1600:
		e.passo()
		if e.na_doca and e.frota.carga.size()==2:
			return e
	validar(false,"não chegou à terceira caixa")
	return e

func _initialize():
	var h:=Tela.new()
	validar(h.moedas(-282)=="-R$ 282" and h.moedas(-12600)=="-R$ 12.600" and h.moedas(19200)=="R$ 19.200","moeda")
	h.free()
	var e:=etapa()
	e.recusar()
	validar(e.pedir_recusa,"recusa enquanto carrega")
	var p:=ProjectSettings.globalize_path("res://build/revisao-teste.sav")
	validar(Partida.gravar(e,p),"gravação da recusa")
	var b:=Partida.carregar(p)
	if b==null:
		printerr("Não restaurou a partida")
		quit(1)
		return
	for i in 720:b.passo()
	validar(b.recusa==1 and b.voltar.size()==3 and b.lotes==0 and b.caixa.mes.vendas==0,"recusa sem duplicação")
	var antiga:=Partida.dados(etapa())
	antiga.modelo.erase("pedir_emissao")
	antiga.modelo.erase("pedir_recusa")
	antiga.modelo.erase("setores_entrega")
	var s:=FileAccess.open(p+".anterior",FileAccess.WRITE)
	s.store_buffer(var_to_bytes(antiga))
	s.close()
	var anterior:=Partida.carregar(p+".anterior")
	validar(anterior!=null and not anterior.pedir_recusa and not anterior.pedir_emissao and anterior.frota.carga.size()==2,"leitura do formato 0.2.0")
	var manual:=etapa()
	manual.pedir_documentos()
	for i in 360:manual.passo()
	validar(manual.frota.carga.size()==3 and manual.fiscal_br.pendentes.size()==3 and not manual.frota.automatico,"emissão depois da caixa")
	manual.cancelar_documentos()
	validar(manual.fiscal_br.pendentes.is_empty() and manual.produtos.itens[manual.frota.carga[0].id].doc=="","cancelamento")
	manual.pedir_saida()
	for i in 5600:manual.passo()
	validar(manual.lotes==1,"viagem após emissão cancelada")
	var f:=Empresa.Frota.new()
	f.comprar(4,0,0)
	f.comprar(3,0,0)
	f.carros.remove_at(1)
	f.comprar(3,0,0)
	validar(f.carros[1].placa!=f.carros[2].placa,"placa repetida")
	var espera:=Empresa.new()
	espera.pat.equipe[4].afastado=2
	for i in 5400:espera.passo()
	validar(espera.frota.automatico and espera.frota.numero==0 and not espera.motorista_ok(),"bloquear durante a licença")
	for i in 7800:espera.passo()
	validar(espera.frota.numero>=1 and espera.motorista_ok(),"retomar depois da alta")
	var reserva:=Empresa.new()
	reserva.equipe_acao(4,false)
	reserva.pat.equipe[4].afastado=2
	for i in 3300:reserva.passo()
	validar(reserva.frota.motorista!=4 and reserva.frota.numero==1 and reserva.motorista_ok(),"escalar substituto")
	var parada:=Empresa.new()
	parada.frota.automatico=false
	parada.pat.equipe[4].afastado=1
	for i in 5400:parada.passo()
	validar(parada.motorista_ok() and not parada.frota.automatico and parada.frota.numero==0,"preservar modo manual")
	print("Revisao 0.2.1 | falhas ",erros)
	quit(1 if erros else 0)
