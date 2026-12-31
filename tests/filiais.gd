extends SceneTree
const Empresa=preload("res://src/empresa.gd")
const Save=preload("res://src/partida.gd")
const Movimento=preload("res://src/manobra.gd")
var falhas:=0

func validar(ok:bool,qual:String):
	if not ok:
		falhas+=1
		if falhas<8:printerr(qual)

func pista():
	for tipo in 7:
		var tam:=Movimento.escala(tipo)
		var prev:=Movimento.DOCA
		for j in 481:
			var p:=Movimento.amostra(tipo,j)
			validar(p.traseira.distance_to(prev)<1.1,"salto no eixo")
			prev=p.traseira
			if j>162:
				validar(absf(p.traseira.y-260)<0.001 and p.frente.x>0.999,"faixa e sentido")
			for z in [0,20,42,62,79]:
				for lado in [-1,1]:
					var v:Vector2=p.traseira+(p.frente*z+p.frente.orthogonal()*lado*13)*tam
					validar(v.y<298 and not Rect2(99,181,80,27).has_point(v),"jardim ou meio-fio")
		var ultimo:float=-999
		for t in 121:
			var p:=Movimento.calcular(tipo,"Estacionando de volta",t/60.0)
			validar(p.traseira.x>=ultimo and absf(p.traseira.y-260)<0.001,"chegada de frente")
			ultimo=p.traseira.x
		var fim:=Movimento.calcular(tipo,"Estacionando de volta",Movimento.VOLTA)
		validar(fim.traseira.distance_to(Movimento.DOCA)<0.001,"ré até a doca")
	var f:=Empresa.Frota.new()
	for a in ["Estacionando","Em rota","Estacionando de volta","Retorno"]:
		f.trocar(a)
		validar(not f.ver_interior(),"carroceria fechada")
	for a in ["Abrindo","Carregando","Descarregando"]:
		f.trocar(a)
		validar(f.ver_interior(),"lateral automática")
	f.trocar("Fechando")
	f.relogio=Movimento.PORTA+0.001
	validar(not f.ver_interior(),"fechado ao sair")

func unidades():
	var e:=Empresa.new()
	var p:=e.pat
	var antes:=e.saldo
	e.adquirir(2,true)
	validar(e.saldo==antes and not e.visitar(2),"saldo insuficiente")
	e.adquirir(1,false)
	validar(e.visitar(1),"aluguel")
	var u:Dictionary=p.unidades[1]
	validar(u.planta.is_empty() and u.equip.count(0)==9 and u.volume.is_empty(),"entrega vazia")
	antes=e.saldo
	e.transferir(1)
	validar(e.saldo==antes and p.envios.is_empty(),"estoque precisa de porta-paletes")
	validar(not e.instalar(1,0,Vector2i(1,1)) and e.saldo==antes,"doca fora da frente")
	validar(e.instalar(1,1,Vector2i(2,1)) and e.saldo==antes-950,"compra")
	antes=e.saldo
	validar(not e.instalar(1,4,Vector2i(3,1)) and not e.instalar(1,1,Vector2i(7,3)) and e.saldo==antes,"colisão e borda")
	validar(e.reposicionar(0,Vector2i(2,0)) and e.saldo==antes,"mudança grátis")
	e.transferir(1)
	e.vender_cd(1)
	validar(p.unidades.has(1),"venda com carga em trânsito")
	for j in 1300:e.passo()
	validar(u.volume.size()==6,"lote real")
	e.caixa.movimentar("Teste",400000)
	e.saldo=e.caixa.saldo
	e.adquirir(1,true)
	validar(u.propria and u.planta.size()==1 and u.volume.size()==6,"compra de imóvel alugado")
	e.adquirir(2,true)
	validar(p.unidades[2].propria and p.unidades[2].planta.is_empty(),"compra vazia")
	e.adquirir(3,false)
	e.proxima_unidade(-1)
	validar(e.unidade==0,"anterior")
	e.proxima_unidade(-1)
	validar(e.unidade==3,"ciclo")
	e.vender_cd(3)
	validar(e.unidade==0 and not e.visitar(3),"devolução")
	e.visitar(2)
	for k in 8:validar(e.instalar(2,k),"instalação "+str(k))
	var nome:=ProjectSettings.globalize_path("res://build/filial-teste.sav")
	validar(Save.gravar(e,nome),"gravação")
	var b:=Save.carregar(nome)
	validar(b!=null and b.unidade==2 and b.pat.unidades==p.unidades,"restauração das plantas")
	var legado:=Save.dados(e).duplicate(true)
	legado.modelo.erase("unidade")
	legado.frota.interior=2
	for un in legado.pat.unidades.values():un.erase("planta")
	var arq:=FileAccess.open(nome,FileAccess.WRITE)
	arq.store_buffer(var_to_bytes(legado))
	arq.close()
	b=Save.carregar(nome)
	validar(b!=null and b.unidade==0 and b.saldo==e.saldo and b.pat.unidades[2].planta.size()==8,"migração 0.2.1")
	print("Filiais e manobras | falhas ",falhas)

func _initialize():
	pista()
	unidades()
	quit(1 if falhas else 0)
