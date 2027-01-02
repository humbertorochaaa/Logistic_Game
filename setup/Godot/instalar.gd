extends Control
## Instalador por usuário. Nenhuma alteração em jogos salvos ou em arquivos de terceiros.
const JOGO="LogisticsEmpire.exe"
const NOME="LogisticsEmpire-0.6.2-teste.4"
const OURO=Color("#ffc04d")
const VERDE=Color("#6ee4c0")
const BRANCO=Color("#f2f5ed")
var pasta:String
var mensagem:Label
var instalar:Button
var fechar:Button
var atalho:CheckBox
var terminou:=false
var extrato:Dictionary

func texto(t:String,x:int,y:int,l:int,h:int,tam:int,cor:Color)->Label:
	var label=Label.new()
	label.position=Vector2(x,y)
	label.size=Vector2(l,h)
	label.text=t
	label.add_theme_font_size_override("font_size",tam)
	label.add_theme_color_override("font_color",cor)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(label)
	return label

func botao(t:String,x:int,w:int,destaque:bool)->Button:
	var b=Button.new()
	b.text=t
	b.position=Vector2(x,364)
	b.size=Vector2(w,54)
	b.add_theme_font_size_override("font_size",18)
	for estado in ["normal","hover","pressed","disabled"]:
		var estilo=StyleBoxFlat.new()
		estilo.bg_color=OURO if destaque else Color("#294d62")
		if estado=="hover":estilo.bg_color=estilo.bg_color.lightened(0.14)
		if estado=="disabled":estilo.bg_color=estilo.bg_color.darkened(0.2)
		estilo.set_corner_radius_all(8)
		b.add_theme_stylebox_override(estado,estilo)
	if destaque:
		for chave in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:b.add_theme_color_override(chave,Color("#102839"))
	add_child(b)
	return b

func _ready():
	extrato=JSON.parse_string(FileAccess.get_file_as_string("res://resumo.txt"))
	if "--verificar" in OS.get_cmdline_user_args():
		var raiz=OS.get_user_data_dir().path_join("teste_%d"%Time.get_ticks_usec())
		pasta=raiz.path_join(NOME)
		var erro=extrair()
		if erro=="":erro=extrair()
		if erro=="":
			for nome in extrato:
				if FileAccess.get_sha256(pasta.path_join(nome))!=extrato[nome]:erro="Falha na conferência "+nome
		if erro=="":
			print("Instalador OK | ",extrato.size()," arquivos | duas extrações | ",FileAccess.get_sha256(pasta.path_join(JOGO)))
			for nome in extrato:DirAccess.remove_absolute(pasta.path_join(nome))
			for dir in [pasta.path_join("docs"),pasta,raiz]:DirAccess.remove_absolute(dir)
		else:printerr(erro)
		get_tree().quit(0 if erro=="" else 1)
		return
	var base=OS.get_environment("LOCALAPPDATA")
	pasta=base.path_join("Programs").path_join(NOME)
	var icone=TextureRect.new()
	icone.texture=preload("res://icone.png")
	icone.position=Vector2(32,31)
	add_child(icone)
	texto("LOGISTICS EMPIRE",116,30,555,38,26,BRANCO)
	texto("BAIXADA SANTISTA     /     0.6.2 TESTE 4     /     WINDOWS x64",117,69,564,28,14,VERDE)
	texto("Instalar para este usuário",37,126,644,44,27,BRANCO)
	texto(pasta,38,179,646,65,16,Color("#b4cbd4"))
	atalho=CheckBox.new()
	atalho.position=Vector2(34,242)
	atalho.text="Criar atalho Logistics Empire 0.6.2 Teste 4 na área de trabalho"
	add_child(atalho)
	mensagem=texto("Inclui o jogo e os manuais. A instalação mantém as partidas salvas e a versão anterior.",38,292,640,68,16,VERDE)
	fechar=botao("Fechar",36,183,false)
	fechar.pressed.connect(func():get_tree().quit())
	instalar=botao("Instalar",357,327,true)
	instalar.pressed.connect(executar)
	if base.is_empty() or not pasta.is_absolute_path():
		mensagem.text="A pasta local do Windows não está disponível."
		instalar.disabled=true

func extrair()->String:
	if not pasta.is_absolute_path() or pasta.get_file()!=NOME:return "Destino inválido."
	var zip=ZIPReader.new()
	if zip.open("res://pacote.bin")!=OK:return "Não foi possível ler o pacote."
	if extrato.is_empty() or not extrato.has(JOGO):return "Pacote incompleto."
	for nome in extrato:
		if nome!=JOGO and not (nome.begins_with("docs/") and nome.get_extension()=="md" and nome.get_base_dir()=="docs"):return "Conteúdo desconhecido."
		if nome.contains("..") or nome.contains("\\") or nome.contains(":"):return "Nome inválido."
		var alvo:String=pasta.path_join(nome)
		if FileAccess.file_exists(alvo) and FileAccess.get_sha256(alvo)!=extrato[nome]:return "Há uma cópia diferente de "+nome+" no destino. Mova essa cópia para outra pasta antes de instalar."
	if DirAccess.make_dir_recursive_absolute(pasta.path_join("docs"))!=OK:return "Sem acesso à pasta de instalação."
	for nome in extrato:
		var alvo:String=pasta.path_join(nome)
		if FileAccess.file_exists(alvo):continue
		var tmp=alvo+".novo-"+str(Time.get_ticks_usec())
		var arq=FileAccess.open(tmp,FileAccess.WRITE)
		if arq==null:return "Não foi possível escrever "+nome
		arq.store_buffer(zip.read_file(nome))
		arq.close()
		if FileAccess.get_sha256(tmp)!=extrato[nome]:
			DirAccess.remove_absolute(tmp)
			return "Falha na verificação de "+nome
		if DirAccess.rename_absolute(tmp,alvo)!=OK:return "Feche o jogo e confira as permissões da pasta."
	zip.close()
	return ""

func executar():
	if terminou:
		if OS.create_process(pasta.path_join(JOGO),[])>0:get_tree().quit()
		else:mensagem.text="Abra o jogo pela pasta indicada acima."
		return
	instalar.disabled=true
	fechar.disabled=true
	mensagem.text="Copiando arquivos e conferindo a integridade…"
	await get_tree().process_frame
	await get_tree().process_frame
	var msg=extrair()
	fechar.disabled=false
	instalar.disabled=false
	if msg!="":
		mensagem.text=msg
		return
	terminou=true
	mensagem.text="Versão 0.6.2 teste 4 instalada. Use Abrir jogo para entrar no menu de carreira."
	if atalho.button_pressed:
		var script="""$ErrorActionPreference='Stop'
$base=Join-Path $env:LOCALAPPDATA 'Programs\\LogisticsEmpire-0.6.2-teste.4'
$link=Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'Logistics Empire 0.6.2 Teste 4.lnk'
if (!(Test-Path -LiteralPath $link)) {
 $shell=New-Object -ComObject WScript.Shell
 $lnk=$shell.CreateShortcut($link)
 $lnk.TargetPath=Join-Path $base 'LogisticsEmpire.exe'
 $lnk.WorkingDirectory=$base
 $lnk.Save()
}"""
		if OS.execute("powershell.exe",["-NoProfile","-NonInteractive","-WindowStyle","Hidden","-Command",script])!=0:mensagem.text="Jogo instalado. O Windows não criou o atalho."
	atalho.disabled=true
	instalar.text="Abrir jogo 0.6.2"

