extends SceneTree
const M=preload("res://src/manobra.gd")
func contorno(p,t:int)->PackedVector2Array:
	var a=p.traseira
	var f=M.V.FORMA[t]
	var b=a+p.frente*(26.0 if t==0 else (f[1]+f[3]))
	var lado=p.frente.orthogonal()*(5.0 if t==0 else M.V.FORMA[t][0]*0.5)
	return PackedVector2Array([a+lado,b+lado,b-lado,a-lado])
func _initialize():
	var conflitos:=0
	var amostras:=0
	for t in 13:
		var antes_t=conflitos
		for x in [29,73,117,161,205]:
			for fase in ["Aproximação","Fechando"]:
				var tempo:float=M.VOLTA if fase=="Aproximação" else M.PARTIDA+M.PORTA
				var antes:=Vector2.ZERO
				for n in 361:
					var pose=M.patio(t,fase,n*tempo/360.0,x)
					var area:=contorno(pose,t)
					amostras+=1
					if n>0 and pose.traseira.distance_to(antes)>6:conflitos+=1
					antes=pose.traseira
					if n==(360 if fase=="Aproximação" else 0) and antes.distance_to(Vector2(x,142))>0.01:conflitos+=1
					for pt in area:
						if pt.y<139 or pt.y>297 or (pt.y<222 and (pt.x<0 or pt.x>234)):
							if conflitos<3:printerr("Fora do piso ",pt," tipo ",t," baia ",x)
							conflitos+=1
					for adj in [x-44,x+44]:
						if adj<20 or adj>205:continue
						var outra:=contorno(M.patio(6,"Carregando",0,adj),6)
						if Geometry2D.intersect_polygons(area,outra).size():
							if conflitos<3:printerr("Conflito com doca vizinha ",area," ",outra)
							conflitos+=1
		if conflitos>antes_t:print("veículo ",t," ",conflitos-antes_t)
	print("Pátio ",amostras," amostras | falhas ",conflitos)
	quit(int(conflitos>0))
