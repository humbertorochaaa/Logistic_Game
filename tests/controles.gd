extends SceneTree
const Jogo = preload("res://src/jogo.gd")
var falhas := 0
var jogo:Jogo

func tecla(k: Key) -> void:
	var evento := InputEventKey.new()
	evento.keycode = k
	evento.pressed = true
	jogo._input(evento)

func validar(ok:bool,nome:String) -> void:
	if not ok:
		falhas += 1
		printerr("Erro em ",nome)

func _initialize() -> void:
	iniciar.call_deferred()

func iniciar() -> void:
	jogo = Jogo.new()
	root.add_child(jogo)
	jogo.set_process(false)
	jogo.restaurar(Jogo.Op.new())
	await process_frame
	tecla(KEY_SPACE)
	jogo._process(0.1)
	validar(jogo.op.tempo==0,"pausa")
	tecla(KEY_4)
	jogo._process(0.10)
	validar(absf(jogo.op.tempo-0.4)<0.02,"4×")
	tecla(KEY_G)
	validar(jogo.hud.menu=="Expedição","gestão")
	tecla(KEY_ESCAPE)
	tecla(KEY_F1)
	validar(jogo.hud.menu=="ajuda","ajuda")
	tecla(KEY_ESCAPE)
	tecla(KEY_PLUS)
	validar(jogo.mapa.zoom>1.0,"ampliar")
	var p := jogo.mapa.foco
	jogo.mapa.arrastar(Vector2(100,0))
	validar(jogo.mapa.foco!=p,"arrastar")
	tecla(KEY_HOME)
	validar(jogo.mapa.zoom==1 and jogo.mapa.foco==Vector2(480,270),"home")
	jogo.hud.acao("rota1")
	validar(jogo.op.proxima==1 and jogo.op.rota==0,"troca do lote")
	jogo.hud.acao("motor")
	jogo.hud.acao("reforco")
	validar(jogo.op.turbo and jogo.op.investimento and jogo.op.saldo==18350,"melhorias")
	print("Controles | falhas ",falhas)
	quit(1 if falhas else 0)

