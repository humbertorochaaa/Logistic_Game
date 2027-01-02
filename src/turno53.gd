extends RefCounted
const Planta=preload("res://src/planta.gd")
const CAMPOS=["motorista","aux","operador","conferente","estoquista","fiscal_id","paleteiro","dest_aux","financeiro_id"]
const ROTULOS=["Condução","Movimentação","Elevação","Conferência","Estoque","Documentação","Paleteira","Recebimento na filial","Validação financeira"]
static func apto(a,k:int)->bool:
	if a.has("viagem") or not a.vivo or a.afastado or not a.get("habilitado",true):return false
	if a.cargo==k:return true
	if k in [8,13]:return false
	return k in a.get("qualificacoes",[0,1,2,12] if a.cargo==0 else ([4,11] if a.cargo==4 else [a.cargo]))
static func ocupado(e,j:int)->Dictionary:
	for r in e.cia.retiradas:
		if r.has("servico") and r.servico.paleteiro==j:return {"id":r.ct,"funcao":"Movimentação","fase":"Retirada local","equip":r.servico.maquina}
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
		if k in [8,13] and (a.jornada<=0 or (a.has("turno") and posmod(hora(e)-a.turno,24)>=a.jornada)):continue
		if (k not in [8,13] and (a.get("andar",0)!=0 or a.has("subida"))) or a.unidade!=i or not apto(a,k) or ocupado(e,j):continue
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
	if a.has("viagem") or a.has("subida"):return
	if ocupado(e,j):e.avisar("Conclua a tarefa de "+a.nome+" antes de alterar a escala.");return
	if not a.has("qualificacoes"):a.qualificacoes=[a.cargo]
	match acao:
		"prioridade":a.prioridade=(a.get("prioridade",1)+1)%3
		"escala":a.habilitado=not a.get("habilitado",true)
		"transferir":
			if k not in e.pat.unidades or k==a.unidade or not e.cia.livre(e.pat.unidades[a.unidade]):return
			var r=e.cia.Estrutura.trajeto(e,a.unidade,k)
			if not r:return
			a.viagem=r
		"curso":
			if k in a.qualificacoes or k<0 or k>=e.pat.CARGOS.size() or not e.despesas("Formação • "+a.nome,450):return
			a.qualificacoes.append(k)
			a.curso+=1
		"cargo":
			if k not in a.qualificacoes or not e.cia.livre(e.pat.unidades[a.unidade]):return
			if a.get("andar",0):deslocar(e,a,0);e.avisar("Aguarde o retorno ao térreo");return
			a.cargo=k
			a.salario=maxi(a.salario,e.pat.SALARIOS[k])
		"promover":
			if a.get("promocoes",0)>=4:return
			a.promocoes=a.get("promocoes",0)+1
			a.salario=roundi(a.salario*1.1)
			a.nivel=mini(5,a.nivel+1)
			a.curso+=1
	e.avisar("Escala atualizada • "+a.nome+" • "+e.pat.CARGOS[a.cargo])

static func manual(e,i:int)->bool:
	return e.pat.unidades[i].get("manual",not e.cia.automatico)

static func central(e,i:int,k:int)->int:
	var j:int=e.pat.unidades[i].get("central",i)
	if j in e.pat.unidades and e.cia.pessoal(e,j,k)>0:return j
	return i

static func tem_financeiro(e,i:int)->bool:
	var j:=central(e,i,13)
	return e.pat.equipe.any(func(a):return a.cargo==13 and a.unidade==j and a.vivo and not a.has("viagem"))

static func hora(e)->int:
	return posmod(floori(e.tempo*0.2)+8,24)

static func condicoes(e,c,exigir:bool)->String:
	if c.unidade not in e.pat.unidades:return "Unidade indisponível"
	var u=e.pat.unidades[c.unidade]
	if u.get("suspensa",false):return "Expedição suspensa • retome em Automação"
	var janela:int=u.get("janela",0)
	if janela>0 and (hora(e)<[0,6,8,18][janela] or hora(e)>=[24,18,17,24][janela]):return "Fora da janela de saída • ajuste em Automação"
	if (c.valor<=0 and c.modo!=6) or c.pg<0 or c.custo<0 or c.get("financeiro_bloqueado",false):return "Revise valor, custos e prazo comercial"
	if c.get("antecipado",false) and c.get("adiantamento",0)<c.valor:return "Aguarde o adiantamento do cliente"
	if exigir and not manual(e,c.unidade) and tem_financeiro(e,c.unidade) and c.get("financeiro_ok",-1)!=c.etapa:return "Aguarde a validação financeira"
	if c.get("financeiro_ok",-1)==c.etapa:
		var r=c.pareceres[c.etapa]
		if r.valor!=c.valor or r.prazo!=c.pg or r.custo!=c.custo:return "Divergência comercial • confira o contrato"
	return ""

static func pessoal_fiscal(e,i)->bool:return e.cia.pessoal(e,central(e,i,8),8)>0

static func fiscal(e,i:int,papel:=false)->String:
	var j:=central(e,i,8)
	var u=e.pat.unidades[j]
	if not (papel and manual(e,i) and not pessoal_fiscal(e,i)) and (not u.equip[5] or not u.planta.any(func(p):return p.k==5 and p.get("estado",100)>0)):return "Computador indisponível • instale uma estação"
	if not e.cia.pessoal(e,j,8) and not manual(e,i) and not tem_financeiro(e,i):return "Contrate um assistente fiscal ou selecione o modo manual"
	if not e.cia.perfil.get("nome","").strip_edges() or not e.cia.perfil.get("codigo","").strip_edges():return "Complete o cadastro da empresa"
	return ""

static func alvo(u,k:int,indice:=0)->Vector2:
	for p in u.planta:
		if p.k==k:
			if indice==0:return Planta.centro(k,p.c,p.get('r',0))
			indice-=1
	return Vector2(45,80)

static func deslocar(e,a,destino:int)->bool:
	if a.has("subida"):return false
	var atual:int=a.get("andar",0)
	if atual==destino:return true
	var elevador:bool=e.pat.unidades[a.unidade].get("elevador",false)
	a.subida={"inicio":e.tempo,"para":destino,"fim":e.tempo+absi(atual-destino)*(1.6 if elevador else 4.2)}
	return false

static func registrar(e,c,j:int):
	if not c.has("pareceres"):c.pareceres={}
	c.financeiro_ok=c.etapa
	c.analista=j
	c.pareceres[c.etapa]={"hora":e.tempo,"analista":j,"valor":c.valor,"prazo":c.pg,"custo":c.custo,"provisao":c.trib,"combustivel":c.comb}
	c.financeiro_id=-1

static func liberar(c):
	c.fiscal_id=-1
	c.financeiro_id=-1
	c.trabalho=0.0
	c.diretor=false
	c.posto=-1

static func processar(e,c,dt:float,k:=8)->bool:
	var i:=central(e,c.unidade,k)
	var u=e.pat.unidades[i]
	var campo:="fiscal_id" if k==8 else "financeiro_id"
	var erro:=fiscal(e,c.unidade,c.get("fisico",false) and c.arm) if k==8 else condicoes(e,c,false)
	if not c.get("cliente_ok",true):erro="Documentação do cliente pendente"
	if e.caixa.dividas.any(func(d):return d.fiscal):erro="Regularize a dívida tributária"
	if c.has("nota_cliente") and (c.nota_cliente.get("volumes",-1)!=c.q or not c.nota_cliente.get("numero","")):erro="Nota do cliente divergente"
	if erro:
		c.bloqueio=erro
		liberar(c)
		return false
	var pcs:Array=u.planta.filter(func(p):return p.k==5)
	var j:int=c.get(campo,-1)
	var dono:bool=k==8 and not e.cia.pessoal(e,i,8) and (manual(e,c.unidade) or tem_financeiro(e,c.unidade))
	if j>=0:
		var a=e.pat.equipe[j]
		if c.get("posto",i)!=i or not apto(a,k) or a.unidade!=i or c.pc>=mini(u.equip[5],pcs.size()) or pcs[c.pc].get("estado",100)<=0:
			liberar(c)
			j=-1
	if j<0 and not (dono and c.get("diretor",false)):
		j=escolher(e,i,k)
		if j<0 and not dono:
			c.bloqueio="Fiscal ocupado • "+c.fiscal+" na fila" if k==8 else "Financeiro ocupado ou fora da escala"
			return false
		var livre:=0 if dono and c.get("fisico",false) and c.arm and not pcs else -1
		for n in mini(u.equip[5],pcs.size()):
			if pcs[n].get("estado",100)<=0:continue
			if not e.cia.ativos.any(func(id):
				var outro=e.cia.ofertas[id]
				return outro.id!=c.id and outro.get("posto",outro.unidade)==i and outro.get("pc",-1)==n and (outro.get("fiscal_id",-1)>=0 or outro.get("financeiro_id",-1)>=0 or outro.get("diretor",false))):
				livre=n
				break
		if livre<0:c.bloqueio="Aguardando computador funcional • instale outra estação";return false
		c.pc=livre
		c.posto=i
		c[campo]=j
		c.diretor=dono
		c.trabalho=0.0
		var carga:float=(1.8*c.fiscal.split(" + ").size()+0.045*c.q) if k==8 else (1.4+0.025*c.q+0.6*int(c.pg>0))
		var ritmo:=0.7
		if j>=0:
			var a=e.pat.equipe[j]
			ritmo=(1.0+0.09*a.nivel+0.1*e.cia.pessoal(e,i,7)+0.12*u.equip[7])*clampf(a.jornada/8.0,0.1,1.5)
		c.duracao=1.25+carga/ritmo
	if j>=0:
		var a=e.pat.equipe[j]
		if not deslocar(e,a,pcs[c.pc].get("andar",0)):
			c.bloqueio=a.nome+" • "+("elevador" if u.get("elevador",false) else "escada")
			return false
		if a.jornada<=0 or (a.has("turno") and posmod(hora(e)-a.turno,24)>=a.jornada):
			c.bloqueio=a.nome+" • fora do turno"
			liberar(c)
			return false
	if j>=0:
		e.pat.equipe[j].assento62={"pc":c.pc,"unidade":i,"desde":e.tempo-c.trabalho,"ultimo":e.tempo}
	c.trabalho+=dt
	c.bloqueio=("Fiscal" if k==8 else "Financeiro")+" • %d%%"%mini(100,int(100*c.trabalho/c.duracao))
	if c.trabalho<c.duracao:return false
	if k==8:c.emissor=j
	else:registrar(e,c,j)
	conta(e,j)
	c.diretor=false
	liberar(c)
	c.bloqueio=""
	return true
