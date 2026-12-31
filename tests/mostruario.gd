extends "res://tests/build5.gd"
## Exporta quadros isolados do renderizador com as mercadorias da simulação.
## A duração foi normalizada para permitir comparar as trajetórias lado a lado.
var imagens:={}
func textura(nome:String)->Image:
	if not imagens.has(nome):
		var t:Image=load("res://art/"+nome+".png").get_image()
		t.convert(Image.FORMAT_RGBA8)
		imagens[nome]=t
	return imagens[nome]
func compor(camadas:Array,tipo:int,saida:Image,origem:Vector2i):
	var cel:=Image.create(320,200,false,Image.FORMAT_RGBA8)
	cel.fill(Color("244358"))
	var base:=Vector2i(199,78)
	if tipo==0:base=Vector2i(164,95)
	for a in camadas:
		var i:=textura(a[0])
		var r:Rect2i=Rect2i(a[3]) if a[3].has_area() else Rect2i(Vector2i.ZERO,i.get_size())
		var f:=i.get_region(r)
		if a[2]!=1:
			var dim:=Vector2i((Vector2(r.size)*a[2]).round())
			f.resize(dim.x,dim.y,Image.INTERPOLATE_NEAREST)
		if a[4]<1:
			var b=f.get_data()
			for n in range(3,b.size(),4):b[n]=int(b[n]*a[4])
			f=Image.create_from_data(f.get_width(),f.get_height(),false,Image.FORMAT_RGBA8,b)
		cel.blend_rect(f,Rect2i(Vector2i.ZERO,f.get_size()),base+Vector2i(a[1]))
	if tipo==0:cel=cel.get_region(Rect2i(86,49,160,100));cel.resize(320,200,Image.INTERPOLATE_NEAREST)
	saida.blit_rect(cel,Rect2i(0,0,320,200),origem)
func _initialize():
	var pasta:=ProjectSettings.globalize_path("res://build/quadros")
	DirAccess.make_dir_recursive_absolute(pasta)
	for modo in [0,3]:
		var ambientes:=[]
		for tipo in 7:
			var e=novo()
			unidade(e,0,tipo,1,int(tipo>0))
			var c=e.cia.ofertas[pedido(e,1 if tipo==0 else 4,modo)]
			for i in 18000:
				if c.fase==("Carregando" if modo==0 else "Descarregando"):break
				e.passo()
			assert(c.fase in ["Carregando","Descarregando"])
			ambientes.append([e,c,0])
		for frame in 96:
			var cel:=Image.create(1344,560,false,Image.FORMAT_RGBA8)
			cel.fill(Color("#0b2131"))
			for t in 7:
				var info=ambientes[t]
				var e=info[0]
				var c=info[1]
				var meta:int=floori(P.segundos(e,c)*minf(1,frame/87.0)*(1 if t==0 else 4)*60.0)
				if frame>=88:meta+=5
				for q in range(info[2],meta):e.passo()
				info[2]=meta
				compor(amostra.desenhar(e,c),t,cel,Vector2i(8+336*(t%4),84+250*floori(t/4.0)))
			cel.blit_rect(textura("icone"),Rect2i(0,0,64,64),Vector2i(18,4))
			var nome:="frame%03d.png"%(frame+int(modo==3)*96)
			assert(cel.save_png(pasta.path_join(nome))==OK)
	print("Quadros gerados")
	quit()
