extends RefCounted
const Empresa=preload("res://src/empresa.gd")
const MODULOS=["pat","frota","produtos","fiscal_br","caixa","trafego","cia"]
const AUTO5="user://carreira062.sav"
const MANUAL5="user://manual062.sav"
const AUTO4="user://carreira04.sav"
const MANUAL4="user://manual04.sav"
const AUTO="user://turno02.sav"
const MANUAL="user://manual02.sav"
const FORMATO="LE-SV-02-3"

static func campos(modelo)->Dictionary:
	var estado:={}
	for p in modelo.get_property_list():
		if (p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE)==0 or p.name in ["mapa","aleatorio","regras","posicoes","cfg","substituindo"]:continue
		var v=modelo.get(p.name)
		if typeof(v)!=TYPE_OBJECT:estado[p.name]=v
	return estado

static func dados(e:Empresa)->Dictionary:
	var v:={"formato":FORMATO,"modelo":campos(e),"rng":e.aleatorio.state}
	for k in MODULOS:v[k]=campos(e.get(k))
	return v

static func gravar(e:Empresa,path:String)->bool:
	var alvo:=ProjectSettings.globalize_path(path)
	var bytes:=var_to_bytes(dados(e))
	var arq:=FileAccess.open(alvo+".tmp",FileAccess.WRITE)
	if not arq:return false
	arq.store_buffer(bytes)
	arq.flush()
	var ok:=arq.get_error()==OK and arq.get_length()==bytes.size()
	arq.close()
	if not ok:return false
	if FileAccess.file_exists(alvo):
		if FileAccess.file_exists(alvo+".bak"):DirAccess.remove_absolute(alvo+".bak")
		if DirAccess.rename_absolute(alvo,alvo+".bak")!=OK:return false
	return DirAccess.rename_absolute(alvo+".tmp",alvo)==OK

static func existente(path:String)->String:
	if FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak"):return path
	var anterior61:String={AUTO5:"user://carreira061.sav",MANUAL5:"user://manual061.sav"}.get(path,path)
	if FileAccess.file_exists(anterior61) or FileAccess.file_exists(anterior61+".bak"):return anterior61
	var anterior60:String={AUTO5:"user://carreira060.sav",MANUAL5:"user://manual060.sav"}.get(path,path)
	if FileAccess.file_exists(anterior60) or FileAccess.file_exists(anterior60+".bak"):return anterior60
	var anterior54:String={AUTO5:"user://carreira054.sav",MANUAL5:"user://manual054.sav"}.get(path,path)
	if FileAccess.file_exists(anterior54) or FileAccess.file_exists(anterior54+".bak"):return anterior54
	var anterior53:String={AUTO5:"user://carreira053.sav",MANUAL5:"user://manual053.sav"}.get(path,path)
	if FileAccess.file_exists(anterior53) or FileAccess.file_exists(anterior53+".bak"):return anterior53
	var anterior:String={AUTO5:"user://carreira052.sav",MANUAL5:"user://manual052.sav"}.get(path,path)
	if FileAccess.file_exists(anterior) or FileAccess.file_exists(anterior+".bak"):return anterior
	var recente:String={AUTO5:"user://carreira051.sav",MANUAL5:"user://manual051.sav"}.get(path,path)
	if FileAccess.file_exists(recente) or FileAccess.file_exists(recente+".bak"):return recente
	var antes:String={AUTO5:"user://carreira05.sav",MANUAL5:"user://manual05.sav"}.get(path,path)
	if FileAccess.file_exists(antes) or FileAccess.file_exists(antes+".bak"):return antes
	return {AUTO5:AUTO4,MANUAL5:MANUAL4}.get(path,path)

static func disponivel(path:String)->bool:
	var alvo:=existente(path)
	return FileAccess.file_exists(alvo) or FileAccess.file_exists(alvo+".bak")

static func carregar(path:String)->Empresa:
	path=existente(path)
	for nome in [path,path+".bak"]:
		if not FileAccess.file_exists(nome):continue
		var arq:=FileAccess.open(nome,FileAccess.READ)
		if arq==null or arq.get_length()>64000000:continue
		var estado=bytes_to_var(arq.get_buffer(arq.get_length()))
		arq.close()
		if not estado is Dictionary or estado.get("formato")!=FORMATO:continue
		var e:=Empresa.new()
		var ok:=true
		for k in ["modelo"]+MODULOS:
			if k=="cia" and not estado.has(k):continue
			var alvo=e if k=="modelo" else e.get(k)
			if not estado.has(k) or not estado[k] is Dictionary:ok=false;break
			for p in campos(alvo):
				if not estado[k].has(p):
					# Partidas da série 0.2.0 não têm uma fila de pedidos da doca.
					if k=="cia" and p in ["boletins","guia5","regional"]:continue
					if k=="caixa" and p in ["contexto","relogio"]:continue
					if k=="modelo" and p in ["pedir_recusa","pedir_emissao","setores_entrega","unidade"]:continue
					ok=false
					break
				var valor=estado[k][p]
				if p=="linha":e.linha.assign(valor)
				else:alvo.set(p,valor)
		if not ok or not estado.has("rng"):continue
		e.aleatorio.state=estado.rng
		for i in e.pat.unidades:e.Planta.migrar(e.pat.unidades[i],i)
		if not e.pat.unidades.has(e.unidade):e.unidade=0 if e.cia.perfil.is_empty() else -1
		if not e.cia.perfil.is_empty():
			for i in e.pat.unidades:
				var u=e.pat.unidades[i]
				while u.equip.size()<e.cia.cfg.itens.size():u.equip.append(0)
				e.cia.Estrutura.migrar(u,i)
			if not estado.cia.has("regional"):e.cia.automatico=true
			if not e.cia.perfil.get("ensaio61",false):e.cia.P62.imoveis(e.mapa)
			e.cia.P62.migrar(e)
			e.cia.regionalizar(e)
			for id in e.cia.ativos:
				var c=e.cia.ofertas[id]
				if not estado.cia.has("regional"):
					c.legado60=true
					for id_volume in c.ids:
						if id_volume in e.produtos.itens:
							var v=e.produtos.itens[id_volume]
							v.merge({"unidade":c.outra if v.local=="Transferido" else c.unidade,"andar":0})
				if c.has("recibos"):continue
				# Não há como certificar o percurso antigo. Reprogramar uma única vez sem novo débito.
				for numero in c.docs:
					for d in e.fiscal_br.docs:
						if d.numero==numero:d.estado="Substituído na migração"
				for item in c.ids:
					e.pat.unidades[c.unidade].volume.erase(item)
					if c.outra>=0:e.pat.unidades[c.outra].volume.erase(item)
					if item in e.produtos.itens:e.produtos.mover(item,"Devolvida na migração",e.tempo)
				c.merge({"ids":[],"docs":[],"carga":[],"entrada":0,"entregue":0,"etapa":0,"rodado":0.0,"mao_id":-1,"t":0.0,"km":0.0,"motorista":-1,"fase":"Regularização","externo":false,"dest_baia":-1,"remessa":{},"bloqueio":"Regularize a unidade","recibos":{}},true)
				e.cia.Patio.liberar(c)
				if not c.arm:c.motorista=e.cia.Patio.empregado(e,c.unidade,4,"motorista")
				e.cia.historico.append(c.id+" • Recebimento reprogramado sem nova cobrança após migração")
		if not e.cia.valida(e):continue
		if not e.cia.perfil.is_empty():
			for c in e.cia.ofertas.values():
				if c.has("dias62") and c.modo==1:c.titulo="Só armazenagem"
			e.cia.Mercado.guarda_local(e.cia,e)
			e.cia.vitrine(e)
		if e.saldo!=e.caixa.saldo or e.na_base!=e.produtos.base.size():continue
		# Reconstruir as referências compartilhadas com o manifesto em curso.
		for i in e.fiscal_br.pendentes.size():
			for doc in e.fiscal_br.docs:
				if doc.numero==e.fiscal_br.pendentes[i].numero:e.fiscal_br.pendentes[i]=doc;break
		return e
	return null

