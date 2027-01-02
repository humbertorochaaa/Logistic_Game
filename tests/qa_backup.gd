extends SceneTree
const Save=preload("res://src/partida.gd")
const Empresa=preload("res://src/empresa.gd")
const P="user://qa_backup.sav"
var falhas:=0
func confere(condicao:bool, descricao:String):
	if not condicao:
		falhas+=1
		printerr("FALHA ",descricao)
	else: print("OK ",descricao)
func _initialize():
	var e=Empresa.new()
	var s=e.cia
	s.iniciar(e,{"cidade":"Santos","fantasia":"BACKUP QA"},10500)
	confere(s.adquirir(e,14,false),"alugar depósito no save de teste")
	var saldo1=e.saldo
	var tempo1=e.tempo
	confere(Save.gravar(e,P),"gravação inicial")
	for a in [[0,3,5],[22,0,0],[12,6,2],[16,1,2],[17,5,3]]:
		confere(e.instalar(14,a[0],Vector2i(a[1],a[2])),"instalação "+str(a[0]))
	confere(Save.gravar(e,P),"segunda gravação")
	confere(FileAccess.file_exists(P+".bak"),"backup existe")
	var ultimo=Save.carregar(P)
	confere(ultimo!=null and ultimo.saldo==e.saldo,"save principal íntegro")
	var arq=FileAccess.open(P,FileAccess.WRITE)
	arq.store_buffer(var_to_bytes({"formato":"INVALIDO"}))
	arq.close()
	var backup=Save.carregar(P)
	confere(backup!=null and backup.saldo==saldo1 and backup.tempo==tempo1,"save inválido recupera backup")
	arq=FileAccess.open(P+".bak",FileAccess.WRITE)
	arq.store_buffer(var_to_bytes({"formato":"INVALIDO"}))
	arq.close()
	confere(Save.carregar(P)==null,"ambos inválidos devem falhar sem criar partida")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(P))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(P+".bak"))
	print("QA Backup | falhas ",falhas)
	quit(int(falhas>0))
