extends SceneTree
const Empresa=preload("res://src/empresa.gd")
const Partida=preload("res://src/partida.gd")
var erros:=0

func confere(ok:bool,onde:String):
	if not ok:
		erros+=1
		if erros<8:printerr("Rota: ",onde)

func _initialize():
	var arquivo:=ProjectSettings.globalize_path("res://build/roteiro-teste.sav")
	for cidade in 2:
		for escolha in 3:
			var e:=Empresa.new()
			e.rota=cidade
			e.proxima=cidade
			e.frota.automatico=false
			confere(e.escolher_roteiro(escolha),"seleção")
			var plano:=e.plano()
			confere(plano.km1>0 and plano.km>plano.km1,"distâncias")
			confere(plano.pesado==(cidade==0),"porte de veículo")
			var ultimo:=0
			for seg in plano.via:
				confere(seg[0]==ultimo,"trecho descontínuo")
				ultimo=seg[1]
			confere(ultimo==plano.nos[1],"destino")
			for i in 2800:
				e.passo()
				if e.frota.carga.size()==6 and e.carregador==0:break
			confere(e.emitir() and e.frota.carga.size()==6,"emissão")
			confere(not e.escolher_roteiro(1),"bloqueio com documentos")
			for i in e.frota.carga.size():
				var p:Dictionary=e.frota.carga[i]
				var v:Dictionary=e.produtos.itens[p.id]
				confere(p.parada==(1 if i<3 else 0) and v.ponto==plano.nos[p.parada],"ordem de descarga")
				confere(v.destino.begins_with(plano.ruas[p.parada]),"rua da caixa")
			e.pedir_saida()
			var visitas:={}
			var salvo:=false
			for i in 17000:
				e.passo()
				var f=e.frota
				if f.status=="Em rota" and not salvo and f.km>0.2:
					var pos:Vector2=f.posicao
					confere(Partida.gravar(e,arquivo),"gravação")
					e=Partida.carregar(arquivo)
					confere(e.frota.posicao==pos and e.plano()==plano,"retomar")
					salvo=true
				if f.status=="Entrega":
					var k:int=f.resumo.parada
					visitas[k]=true
					confere(f.posicao.distance_to(e.mapa.nos[plano.nos[k]])<0.05,"descarga fora do endereço")
				if e.lotes>0:break
			confere(visitas.size()==2 and salvo and e.lotes==1,"duas paradas e volta")
			if e.lotes==1:
				var r:Dictionary=e.resultados[0]
				confere(r.total==r.ok+r.falha and absf(r.km-plano.km*2.0)<0.001,"conciliação")
				print(e.CIDADES[cidade]," / ",plano.nome," | ida %.3f km | "%plano.km,r.ok," entregues, ",r.falha," falhas")
	var moto:=Empresa.new()
	moto.frota.comprar(0,0,0)
	moto.frota.ativo=1
	for i in 6000:
		moto.passo()
		if moto.frota.status=="Entrega":
			confere(moto.frota.resumo.parada==1 and moto.frota.carga.size()==1,"moto • parada final")
			break
	confere(moto.frota.status=="Entrega","entrega de um volume")
	print("Roteiros | falhas ",erros)
	quit(1 if erros else 0)
