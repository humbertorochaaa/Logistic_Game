extends SceneTree
## Desenho original em pixels, no sistema de coordenadas dos veículos de 0.4.1.
var img:Image
const INK="142e41"
func p(x,y,z)->Vector2i:
	return Vector2i(roundi(80+2*(x-y)),roundi(80+x+y-z))
func linha(a:Vector2i,b:Vector2i,cor:String,larg:=1):
	var d:=maxi(absi(a.x-b.x),absi(a.y-b.y))
	for i in range(d+1):
		var v:=Vector2i(Vector2(a).lerp(Vector2(b),i/float(maxi(d,1))).round())
		img.fill_rect(Rect2i(v,Vector2i.ONE*larg),Color(cor))
func face(a,b,c,d,cor:String):
	var pts:=PackedVector2Array([a,b,c,d])
	for x in range(mini(a.x,mini(b.x,mini(c.x,d.x))),maxi(a.x,maxi(b.x,maxi(c.x,d.x)))+1):
		for y in range(mini(a.y,mini(b.y,mini(c.y,d.y))),maxi(a.y,maxi(b.y,maxi(c.y,d.y)))+1):
			if Geometry2D.is_point_in_polygon(Vector2(x,y),pts):img.set_pixel(x,y,Color(cor))
	for l in [[a,b],[b,c],[c,d],[d,a]]:linha(l[0],l[1],INK)
func bau(t:float):
	face(p(-5,0,4),p(5,0,4),p(5,8,4),p(-5,8,4),"284053")
	face(p(-5,0,4),p(-5,8,4),p(-5,8,14),p(-5,0,14),"a54c24")
	face(p(-5,0,4),p(5,0,4),p(5,0,14),p(-5,0,14),"c86929")
	var u:=t*PI*0.55
	var x:=5.0-10*cos(u)
	var z:=14+10*sin(u)
	face(p(-5,8,4),p(5,8,4),p(5,8,14),p(-5,8,14),"ec632a")
	face(p(5,8,4),p(5,0,4),p(5,0,14),p(5,8,14),"ffa726")
	linha(p(5,1,9),p(5,7,9),"ffefbc",2)
	face(p(-5,0,14),p(-5,8,14),p(x,8,z),p(x,0,z),"ffd35b" if t<0.8 else "e39430")
	linha(p(x,1,z),p(x,7,z),"ffeda5")
	linha(p(x,3,z),p(x,5,z),INK,2)
func abertura(t:float,tipo:int):
	var u:=t*1.5
	if tipo==1:
		var y:float=-25*sin(u)
		var z:float=39-37*cos(u)
		face(p(-11,0,39),p(11,0,39),p(11,y,z),p(-11,y,z),"ddd8c9")
		for x in [-11,11]:linha(p(x,0,22),p(x,y,z),"5e7b87",2)
	elif tipo==2:
		for lado in [-1,1]:
			var x:float=lado*(11-11*cos(1.25*u))
			var y:float=-11*sin(1.25*u)
			face(p(11*lado,0,1),p(x,y,1),p(x,y,39),p(11*lado,0,39),"9fb6c1")
			linha(p(x,y,3),p(x,y,37),"ffb035",2)
	elif tipo==3 or tipo==5 or tipo==6:
		var z:=1.0-10.0*(1-t)
		var a:=12 if tipo==3 else 16
		face(p(-10,0,1),p(10,0,1),p(10,-a,z),p(-10,-a,z),"536b77")
		for j in range(1,a,3):
			var h:float=lerpf(1,z,float(j)/a)
			linha(p(-9,-j,h),p(9,-j,h),"91a7a8")
		for x in [-10,10]:linha(p(x,0,2),p(x,-a,z+1),"ffba30",2)
	elif tipo==4:
		var z:float=12*t-11
		for x in [-10,10]:
			linha(p(x,0,0),p(x,-10,z-1),"203849",3)
			linha(p(x,0,-11),p(x,-10,z+1),"d78528",2)
		face(p(-11,0,z),p(11,0,z),p(11,-15,z),p(-11,-15,z),"83989e")
		linha(p(-11,-15,z),p(11,-15,z),"ffbe32",3)
		for x in range(-9,11,4):linha(p(x,-15,z),p(x+1,-15,z),INK,2)
func _initialize():
	var atlas=Image.create(160*17,160*7,false,Image.FORMAT_RGBA8)
	for k in 7:
		for f in 17:
			img=Image.create(160,160,false,Image.FORMAT_RGBA8)
			if k==0:bau(f/16.0)
			else:abertura(f/16.0,k)
			atlas.blit_rect(img,Rect2i(0,0,160,160),Vector2i(160*f,160*k))
	assert(atlas.save_png("res://art/mecanismos5.png")==OK)
	img=Image.create(160,160,false,Image.FORMAT_RGBA8)
	for x in [-4,4]:
		linha(p(x,-9,0),p(x,7,0),INK,5)
		linha(p(x,-9,2),p(x,7,2),"ffac26",3)
		img.fill_rect(Rect2i(p(x,-10,0),Vector2i(6,6)),Color(INK))
	face(p(-6,-6,2),p(6,-6,2),p(6,-10,5),p(-6,-10,5),"f39622")
	linha(p(0,-9,4),p(0,-16,20),INK,3)
	linha(p(-5,-16,20),p(5,-16,20),INK,3)
	assert(img.save_png("res://art/carrinho5.png")==OK)
	quit()
