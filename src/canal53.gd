extends RefCounted
# Coordenadas da cena do Macuco. A via elevada recobre a água neste intervalo.
const VAO=Vector2(36,24)
const PORTE=[Vector2(12,9),Vector2(23,19),Vector2(49,39)]
const RITMO=[16.0,9.2,5.8]
static func passa(k:int)->bool:return PORTE[k].x<=VAO.x and PORTE[k].y<=VAO.y
static func rota(k:int,t:float)->Vector2:
	if not passa(k):
		# A bacia externa se afasta do cais antes da boca do canal.
		var x:=fposmod(t*RITMO[k]+410,990)-510
		return Vector2(x,-143+8*sin(x/165)-200*smoothstep(-95,480,x))
	# A linha do cais tem y+x/2 ≈ 243. Duas faixas separadas e
	# retorno do ciclo fora das bordas, inclusive para o rastro.
	var x:=940.0-fposmod(t*RITMO[k]+(755 if k==0 else 860),1460 if k==0 else 1679)
	var margem:=136.0+59.0*smoothstep(165,325,-x) if k==0 else 195.0
	var curva:=smoothstep(-115,390,x)
	return Vector2(x,margem-21*curva-x*0.5)
static func tabuleiro(x:float)->float:
	return floorf(348+0.5*x)
static func sob_ponte(p:Vector2)->bool:
	return p.x>=-320 and p.x<6 and p.y>=tabuleiro(p.x) and p.y<tabuleiro(p.x)+159
static func cobrir(no,tex):
	# A textura original contém rua, marcas e guarda-corpo. Copiar o tabuleiro
	# depois do casco mantém a oclusão parcial inclusive durante o zoom.
	for x in range(-320,6,2):
		var y:=tabuleiro(x)
		var r:=Rect2(x,y,2,159)
		no.draw_texture_rect_region(tex,r,Rect2(r.position+Vector2(320,210),r.size))
static func desenhar(no,t:float):
	for k in 3:
		var p:=rota(k,t)
		var frente:=(rota(k,t+0.01)-p).normalized()
		if p.x<-470 or p.x>1370 or p.y<-328:continue
		for j in 20:
			var d:=fposmod(t*11+j*2.9,54)
			var q:=p-frente*(d+18+17*k)+frente.orthogonal()*(-1 if j%2 else 1)*(5+3*k+d*0.19)
			no.draw_rect(Rect2(q.round(),Vector2(3+j%6,1)),Color(0.76,0.99,1,0.67*(1-d/58.0)))
		p.y+=roundf(sin(t*1.7+k))
		if k<2:
			var s:=0.58 if k==0 else 1.0
			# O original aponta para a direita e para baixo. A reflexão horizontal
			# mantém a cabine em pé e alinha a proa ao eixo do canal.
			no.draw_set_transform(p.round(),frente.angle()-2.677945,Vector2(-s,s))
			if k==1:
				no.draw_texture(no.atlas.rebocador,Vector2(-58,-43))
			else:
				# Lancha de serviço com proa em V e cabine baixa.
				var casco:=PackedVector2Array([Vector2(-40,-10),Vector2(-14,-22),Vector2(46,7),Vector2(50,22),Vector2(22,23)])
				no.draw_colored_polygon(casco,Color("#15384b"))
				for j in casco.size():casco[j].y-=6
				no.draw_colored_polygon(casco,Color("#f1eee1"))
				no.draw_colored_polygon(PackedVector2Array([Vector2(-21,-14),Vector2(-5,-22),Vector2(21,-10),Vector2(6,-1)]),Color("#22556c"))
				no.draw_line(Vector2(-24,-18),Vector2(3,-5),Color("#e89b44"),5)
			no.draw_set_transform(Vector2.ZERO)
		else:
			no.draw_set_transform(p.round(),frente.angle())
			no.draw_colored_polygon(PackedVector2Array([Vector2(-96,-10),Vector2(99,-10),Vector2(78,10),Vector2(-82,10)]),Color("#172f43"))
			no.draw_rect(Rect2(-82,6,160,3),Color("#b45637"))
			for a in 5:
				for b in 2:
					var q:=Vector2(-44+a*26,-31+12*b)
					no.draw_rect(Rect2(q,Vector2(25,11)),Color("#dc7944") if (a+b)%2 else Color("#4caaa4"))
					no.draw_rect(Rect2(q,Vector2(25,3)),Color(1,1,1,0.32))
			no.draw_rect(Rect2(-80,-45,31,35),Color("#e8e2c9"))
			no.draw_rect(Rect2(-83,-39,37,6),Color("#385364"))
			no.draw_set_transform(Vector2.ZERO)

