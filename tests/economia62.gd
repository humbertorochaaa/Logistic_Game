extends SceneTree
const Empresa=preload("res://src/empresa.gd")
func _initialize():
	var e=Empresa.new()
	var s=e.cia
	s.iniciar(e,{"cidade":"Santos"},10500)
	s.adquirir(e,14,false)
	for a in [[0,3,5],[22,0,0],[12,6,2],[16,1,2],[17,5,3]]:e.instalar(14,a[0],Vector2i(a[1],a[2]))
	s.contratar(e,14,0)
	var inicial=e.saldo
	var u=e.pat.unidades[14]
	var c={}
	var testou:=false
	for j in 120*60*35:
		if not s.ativos and j%60==0:
			for v in s.ofertas.values():
				if v.estado!="Oferta" or v.modo!=1 or v.nivel!=1:continue
				if not testou:
					u.volume=range(16)
					if s.Ordem.aceitar(s,e,v.id):quit(1);return
					u.volume=[]
					testou=true
				if s.Ordem.aceitar(s,e,v.id):c=v;break
		if c and c.fase=="Documentação":s.Ordem.emitir(s,e,c)
		e.passo()
	print("Guarda • 35 dias • caixa ",inicial," → ",e.saldo," • ",s.concluidos," concluídos • ",s.falhas," falhas • nível ",s.nivel," • dívida ",e.caixa.debitos())
	if e.saldo<=inicial or e.caixa.debitos() or s.falhas or not s.valida(e) or s.nivel<6:quit(1);return
	print("Economia 062 | falhas 0")
	quit()
