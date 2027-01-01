extends "res://tests/interface4.gd"
const G=preload("res://src/guia5.gd")
const S=preload("res://src/partida.gd")
var vistos:=[]
var j5
var falhas:=0
func medir():
	if j5.op.cia.perfil.is_empty():return
	var n=G.nivel(j5.op)
	if n not in vistos:vistos.append(n)
func abrir(k:String):
	await atualizar(j5)
	medir()
	var h=j5.hud
	if not h.botoes.has(k):
		printerr("FALHA ",h.menu," ",k," ",h.botoes.keys())
		falhas+=1
		quit(1)
		return
	botao(j5,k)
func seguir():
	root.size=Vector2i(1366,768)
	j5=Jogo.new()
	var j=j5
	root.add_child(j)
	j.salvar_ao_sair=false
	j.set_process(false)
	j.cadastro()
	var h=j.hud
	await abrir("capital0")
	await abrir("fundar")
	assert(j.op.saldo==65000)
	await abrir("guia5")
	await abrir("aula+")
	assert(h.aula==1)
	await abrir("aula-")
	await abrir("guia")
	assert(not j.op.cia.tutorial)
	await abrir("guia")
	await abrir("aulaire")
	await abrir("mapamais")
	await abrir("catalogo")
	await abrir("alugar4")
	await abrir("loja")
	await abrir("peca11")
	await atualizar(j)
	var m=j.mapa
	clicar(j,m.position+m.iso(Vector2(62,18))*m.scale)
	await abrir("peca0")
	await atualizar(j)
	clicar(j,m.position+m.iso(Vector2(62,128))*m.scale)
	assert(j.op.pat.unidades[0].equip[0]==1)
	for idx in 3:
		var k=[16,10,17][idx]
		await abrir("peca"+str(k))
		await atualizar(j)
		clicar(j,m.position+m.iso(Vector2(18+44*idx,62))*m.scale)
		assert(j.op.pat.unidades[0].equip[k])
	for item in [9,5,7]:assert(j.op.instalar(0,item))
	await abrir("meta5")
	await abrir("admitir4_0")
	await abrir("admitir4_4")
	await abrir("admitir4_8")
	await abrir("meta5")
	await abrir("avista1")
	await abrir("pref5")
	await abrir("meta5")
	await abrir("ver_CT-00011")
	await abrir("aceitar4")
	assert(j.op.cia.ativos.size()==1)
	var path="user://teste-guia.sav"
	assert(S.gravar(j.op,path))
	j.restaurar(S.carregar(path))
	assert(j.op.cia.guia5.loja and j.op.cia.tutorial)
	var e=j.op
	var fases:=[]
	for n in 24000:
		if e.cia.concluidos:break
		var c=e.cia.atual(e)
		if c.is_empty():break
		if str(c.externo)+c.fase not in fases:
			medir()
			fases.append(str(c.externo)+c.fase)
			if c.fase=="Envio programado":
				await abrir("agenda51")
				await abrir("chegada51_"+c.id)
			await atualizar(j)
			if c.fase=="Carregando":await abrir("meta5")
			if c.fase=="Em rota":
				await abrir("meta5")
				assert(h.menu=="Mapa" and h.seguir)
				await abrir("fechar")
		if (c.fase=="Documentação" and not c.get("solicitado",false)) or c.fase=="Aguardando saída":await abrir("agir")
		e.passo()
	assert(e.cia.concluidos==1 and e.saldo>0)
	await abrir("boletim5")
	assert(h.menu=="Financeiro" and h.fin.aba==2)
	await abrir("finabrir")
	assert(h.filtro==2)
	await abrir("meta5")
	assert(h.menu=="Fiscal")
	await abrir("meta5")
	assert(h.menu=="Imóveis")
	medir()
	await abrir("caixa5")
	await abrir("finaba1")
	for k in 6:await abrir("finf"+str(k))
	await abrir("finlimpar")
	await abrir("finaba3")
	for n in 3:
		await abrir("fingrupo")
		await abrir("finperiodo")
	await abrir("sec0")
	await abrir("baias5")
	for n in 3:await abrir("uso51_73")
	for n in 3:await abrir("manut5_73")
	await abrir("sec0patio")
	await abrir("pronto51")
	await abrir("tarefas51")
	await abrir("sec0")
	await abrir("baias5")
	await abrir("sec0patio")
	await abrir("galpao4")
	for dim in [Vector2i(960,540),Vector2i(2560,1440)]:
		root.size=dim
		await abrir("guia5")
		await abrir("fechar")
		await abrir("caixa5")
		for n in 4:await abrir("finaba"+str(n))
		await abrir("sec0")
		await abrir("baias5")
		await abrir("fechar")
	print("Guia • etapas ",vistos," • saldo ",e.saldo," • ",e.cia.xp," XP")
	for n in 19:
		if n not in vistos:falhas+=1
	print("Guia 05 | falhas ",falhas)
	quit(int(falhas>0))

