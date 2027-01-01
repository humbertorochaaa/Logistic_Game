extends RefCounted
const Planta=preload("res://src/planta.gd")
const CAMPOS=["motorista","aux","operador","conferente","estoquista","fiscal_id","paleteiro","dest_aux"]
const ROTULOS=["Condução","Movimentação","Elevação","Conferência","Estoque","Documentação","Paleteira","Recebimento na filial"]
static func apto(a,k:int)->bool:
	if not a.vivo or a.afastado or not a.get("habilitado",true):return false
	if a.cargo==k:return true
	if k==8:return false
	return k in a.get("qualificacoes",[0,1,2,12] if a.cargo==0 else ([4,11] if a.cargo==4 else [a.cargo]))
static func ocupado(e,j:int)->Dictionary:
	for chave in e.cia.ativos:
		var c=e.cia.ofertas[chave]
		if c.get("paleteiro",-1)==j:
			return {"id":chave,"funcao":"Movimentação","fase":c.fase,"equip":c.maquina}
		for n in CAMPOS.size():
			if c.get(CAMPOS[n],-1)==j:return {"id":chave,"funcao":ROTULOS[n],"fase":c.fase,"equip":c.get("maquina","") if CAMPOS[n]=="paleteiro" else ("PC" if CAMPOS[n]=="fiscal_id" else "")}
	return {}
static func escolher(e,i:int,k:int)->int:
	var melhor:=-1
	var pontos:=-1
	for j in e.pat.equipe.size():
		var a=e.pat.equipe[j]
		if a.unidade!=i or not apto(a,k) or ocupado(e,j):continue
		var p:int=a.get("prioridade",1)*10+int(a.cargo==k)*5+a.nivel
		if p>pontos:pontos=p;melhor=j
	return melhor
static func conta(e,j:int):
	if j<0:return
	var a=e.pat.equipe[j]
	a.tarefas=a.get("tarefas",0)+1
	a.xp+=1
static func alterar(e,j:int,acao:String,k:int):
	if j<0 or j>=e.pat.equipe.size():return
	var a=e.pat.equipe[j]
	if ocupado(e,j):e.avisar("Conclua a tarefa de "+a.nome+" antes de alterar a escala.");return
	if not a.has("qualificacoes"):a.qualificacoes=[a.cargo]
	match acao:
		"prioridade":a.prioridade=(a.get("prioridade",1)+1)%3
		"escala":a.habilitado=not a.get("habilitado",true)
		"transferir":
			if k not in e.pat.unidades or k==a.unidade or not e.cia.livre(e.pat.unidades[a.unidade]):return
			a.unidade=k
		"curso":
			if k in a.qualificacoes or k<0 or k>=e.pat.CARGOS.size() or not e.despesas("Formação • "+a.nome,450):return
			a.qualificacoes.append(k)
			a.curso+=1
		"cargo":
			if k not in a.qualificacoes or not e.cia.livre(e.pat.unidades[a.unidade]):return
			a.cargo=k
			a.salario=maxi(a.salario,e.pat.SALARIOS[k])
		"promover":
			if a.get("promocoes",0)>=4:return
			a.promocoes=a.get("promocoes",0)+1
			a.salario=roundi(a.salario*1.1)
			a.nivel=mini(5,a.nivel+1)
			a.curso+=1
	e.avisar("Escala atualizada • "+a.nome+" • "+e.pat.CARGOS[a.cargo])
static func fiscal(e,i:int)->String:
	var u=e.pat.unidades[i]
	if not u.equip[9]:return "Instale mesa e cadeira na Loja"
	if not u.equip[5]:return "Computador administrativo indisponível"
	if not u.equip[7]:return "Instale o sistema fiscal"
	if not e.cia.pessoal(e,i,8):return "Contrate um assistente fiscal"
	if not e.cia.perfil.get("nome","").strip_edges() or not e.cia.perfil.get("codigo","").strip_edges():return "Complete o cadastro da empresa"
	return ""
static func alvo(u,k:int,indice:=0)->Vector2:
	for p in u.planta:
		if p.k==k:
			if indice==0:return Planta.centro(k,p.c)
			indice-=1
	return Vector2(45,80)
static func processar(e,c,dt:float)->bool:
	var u=e.pat.unidades[c.unidade]
	var erro:=fiscal(e,c.unidade)
	if not c.get("cliente_ok",true):erro="Documentação do cliente pendente"
	if e.caixa.dividas.any(func(d):return d.fiscal):erro="Regularize a dívida tributária"
	if erro:
		c.bloqueio=erro
		c.fiscal_id=-1
		c.trabalho=0.0
		return false
	if c.get("fiscal_id",-1)>=0:
		var a=e.pat.equipe[c.fiscal_id]
		if not apto(a,8) or a.unidade!=c.unidade or c.pc>=mini(u.equip[9],u.equip[5]):
			c.fiscal_id=-1
			c.trabalho=0.0
	if c.get("fiscal_id",-1)<0:
		var j:=escolher(e,c.unidade,8)
		if j<0:
			c.bloqueio="Fiscal ocupado • "+c.fiscal+" na fila"
			return false
		var postos:=mini(u.equip[9],u.equip[5])
		var livre:=-1
		for n in postos:
			if not e.cia.ativos.any(func(id):
				var outro=e.cia.ofertas[id]
				return outro.unidade==c.unidade and outro.get("fiscal_id",-1)>=0 and outro.get("pc",-1)==n):
				livre=n
				break
		if livre<0:c.bloqueio="Aguardando computador disponível";return false
		c.pc=livre
		c.fiscal_id=j
		c.trabalho=0.0
		c.duracao=1.25+(1.8*c.fiscal.split(" + ").size()+0.045*c.q)/(1.0+0.09*e.pat.equipe[j].nivel+0.1*e.cia.pessoal(e,c.unidade,7))
	c.trabalho+=dt
	if c.trabalho<c.duracao:return false
	c.emissor=c.fiscal_id
	conta(e,c.fiscal_id)
	c.fiscal_id=-1
	return true

