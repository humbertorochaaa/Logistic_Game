extends "res://src/diretoria.gd"
## Somente a vista do pátio é experimental. O restante usa os menus da carreira.
var industrial:=true
const ACO=Color("#173448")
const SOL=Color("#ffc04e")
const TINTA=Color("#071d2a")
const ICONES=[
	["...##...","..####..",".######.","##.##.##","##.##.##","##....##","..####..","...##..."],
	["#...#...",".#.#....","..#.....","..#..##.",".###.##.","#...#...",".....##.",".....##."],
	["..####..",".######.","##....##","##....##",".######.","..####..","...##...","...##..."],
	[".######.",".##..##.",".######.",".#....#.",".######.",".#....#.",".######.","........"]
]
# Letras desenhadas em grade para o letreiro fixo. Os números usam a fonte da carreira.
const LETRAS=[
	[0,30,17,17,30,16,16,16],
	[2,4,14,17,17,31,17,17],
	[0,31,4,4,4,4,4,4],
	[0,31,4,4,4,4,4,31],
	[0,14,17,17,17,17,17,14]
]
func letreiro(px:float,py:float):
	for n in LETRAS.size():
		for linha in 8:
			for coluna in 5:
				if LETRAS[n][linha] & (16>>coluna):
					draw_rect(Rect2(px+12*n+2*coluna,py+2*linha,2,2),MENTA)

func placa(r:Rect2,cor:Color):
	zonas.append(r)
	var a:=r.position
	var b:=r.end
	var p:=PackedVector2Array([a+Vector2(7,0),Vector2(b.x-7,a.y),Vector2(b.x,a.y+7),b-Vector2(0,7),b-Vector2(7,0),Vector2(a.x+7,b.y),Vector2(a.x,b.y-7),a+Vector2(0,7),a+Vector2(7,0)])
	draw_colored_polygon(p,cor)
	draw_polyline(p,TINTA,4)
	draw_rect(Rect2(a+Vector2(8,2),Vector2(r.size.x-16,2)),BORDA)
	draw_rect(Rect2(a+Vector2(8,r.size.y-5),Vector2(r.size.x-16,3)),TINTA)
	for xx in [a.x+6,b.x-10]:
		draw_rect(Rect2(xx,a.y+8,4,4),NEVE)

func tecla(k:String,t:String,r:Rect2,principal:=false,ico:=-1):
	botoes[k]=r
	var tom:=SOL if principal else MEIO
	placa(r,tom.lightened(0.15) if sobre==k else tom)
	var luz:=TINTA if principal else CLARO
	if ico>=0:
		for j in 8:
			for i in 8:
				if ICONES[ico][j][i]=="#":draw_rect(Rect2(r.position+Vector2(15+2*i,15+2*j),Vector2(2,2)),luz)
		r.position.x+=23;r.size.x-=23
	central(t,r,luz,15)

func _draw():
	if not industrial or menu!="" or not op.cia.perfil:
		super()
		if menu=="":tecla("trocar52","F2   /   Prévia",Rect2(largura-200,107,176,45))
		return
	s=op.cia
	botoes.clear()
	bloqueados52.clear()
	zonas.clear()
	atlas.visible=false
	var a:=roundf((largura-1336)/2)
	var g=op.mapa.cd[op.unidade]
	var c=s.atual(op)
	var r:=Rect2(a,18,363,74)
	placa(r,ACO)
	botoes["sec7"]=r
	simbolo(Vector2(a+15,27),Color(CORES[s.perfil.cor]),s.perfil.logo,s.perfil.fantasia)
	txt(caber52(s.perfil.fantasia.to_upper(),263,20),a+84,52,20)
	txt("TRANSPORTADORA   /   NÍVEL %d"%s.nivel,a+84,75,13,MENTA)
	tecla("unidades",g.id+"   •   "+g.bairro,Rect2(a+376,30,225,47),false,2)
	tecla("trocar52","F2  /  Atual",Rect2(a+612,30,139,47))
	placa(Rect2(a+765,18,200,74),ACO)
	botoes.caixa5=Rect2(a+765,18,200,74)
	txt("SALDO DISPONÍVEL",a+784,46,13,MENTA)
	txt(moedas(op.saldo),a+784,74,21)
	placa(Rect2(a+979,18,357,74),ACO)
	var minuto:=int(op.tempo*12)+480
	txt("%02d:%02d"%[int(minuto/60.0)%24,minuto%60],a+999,61,20)
	for j in 4:
		var k:String=["pausa","1","2","4"][j]
		tecla(k,("▶" if pausado else "II") if not j else k+"×",Rect2(a+1084+j*59,31,54,47),pausado if j==0 else (not pausado and velocidade==int(k)))
	var y0:=altura-116
	placa(Rect2(a,y0,752,94),ACO)
	for j in 6:draw_rect(Rect2(a+18+10*j,y0+13,6,6),SOL)
	letreiro(a+90,y0+9)
	txt("/    "+("PRONTO" if not c else c.fase.to_upper()),a+166,y0+23,14,MENTA)
	var meta:=Guia.meta(self)
	var instrucao:String=meta[0]
	if c and c.fase in ["Carregando","Descarregando"] and not c.bloqueio:
		instrucao="Acompanhe a transferência na baia. Use a roda para zoom."
	txt(caber52(instrucao,522,16),a+18,y0+52,16)
	var dados:=estado51(op.unidade) if not c else "%s   •   %d volumes a bordo   •   Prazo restante %d s"%[c.id,c.carga.size(),maxi(0,ceili(c.inicio+c.prazo-op.tempo))]
	txt(dados,a+18,y0+77,14,NEVE)
	var agir:bool=c and c.fase in ["Documentação","Aguardando saída"]
	tecla("agir" if agir else "proxima52",("Emitir docs." if c.fase=="Documentação" else "Autorizar") if agir else meta[2],Rect2(a+548,y0+24,185,47),true,3)
	tecla("loja","Loja",Rect2(a+765,y0+23,119,47),false,0)
	tecla("vermapa","Mapa",Rect2(a+891,y0+23,124,47),false,2)
	tecla("gestao","Gestão",Rect2(a+1022,y0+23,145,47),false,1)
	tecla("-","−",Rect2(a+1181,y0+23,67,47))
	tecla("+","+",Rect2(a+1256,y0+23,80,47))

func acao(k:String)->void:
	if k=="trocar52":industrial=not industrial;queue_redraw()
	elif k=="proxima52":super(Guia.meta(self)[3])
	else:super(k)
