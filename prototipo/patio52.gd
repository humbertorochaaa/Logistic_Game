extends "res://src/jogo.gd"
## Prévia isolada. Usa uma carreira temporária e não grava o progresso pessoal.
const Placa=preload("res://prototipo/placa.gd")
func _ready():
	hud.atlas.free()
	hud.free()
	hud=Placa.new()
	entrada="Piloto"
	super()
	salvar_ao_sair=false
	var s=op.cia
	s.iniciar(op,{"fantasia":"Rota do Cais","nome":"Rota do Cais Logística","cor":0,"logo":1,"cidade":"Santos","dono":"Alex","codigo":"ST-01"},65000)
	s.adquirir(op,0,false)
	for item in [[11,0,0],[16,3,0],[10,0,2],[17,4,3],[0,2,5],[2,5,1]]:
		op.instalar(0,item[0],Vector2i(item[1],item[2]))
	s.contratar(op,0,0)
	s.contratar(op,0,4)
	s.contratar(op,0,8)
	for k in [9,5,7]:op.instalar(0,k)
	s.comprar_veiculo(op,0,1)
	s.automatico=true
	s.Ordem.aceitar(s,op,"CT-00011")
	for passo in 18000:
		if op.frota.status=="Carregando" and op.frota.carga.size()>=3:break
		op.passo()
	s.automatico=false
	hud.menu=""
	hud.pausado=false
	hud.sincronizar()
	mapa.reiniciar_camera()
	get_window().title="Logistics Empire • Laboratório de interface"

func _input(e:InputEvent):
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE and hud.menu=="":
		get_tree().change_scene_to_file("res://inicio.tscn")
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F2:
		hud.acao("trocar52")
		return
	super(e)

func comando(c:String):
	if c=="inicio":get_tree().change_scene_to_file("res://inicio.tscn");return
	if c in ["salvar","carregar","nova4","manual4"]:
		op.avisar("Prévia isolada. Esc no galpão retorna ao início.")
		return
	super(c)
