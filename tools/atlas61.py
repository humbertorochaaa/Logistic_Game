"""Compila camadas da Baixada sem dependência de rede durante o jogo."""
from collections import Counter, defaultdict
from pathlib import Path
from math import hypot, floor, pi, radians, asinh, tan
import gzip, hashlib, io, json, re, zipfile
import numpy as np
from PIL import Image, ImageDraw
import osmium, shapefile, shapely, pyproj
from shapely.geometry import shape, box, Polygon, LineString
from shapely.ops import transform
from scipy.sparse import csr_matrix, csgraph
from scipy.spatial import cKDTree
from fontes61 import out

dest=Path("data/atlas61")
dest.mkdir(exist_ok=True)
def read(name):
    return json.loads(Path("data/"+name+".json").read_text(encoding="utf8"))
def save(key,data):
    raw=json.dumps(data,ensure_ascii=False,separators=(",",":")).encode()
    (dest/(key+".bin")).write_bytes(gzip.compress(raw,compresslevel=4,mtime=0))
def xy(lon,lat):
    return (round((lon+46.36)*101780),round((-lat-23.96)*110760))
def gps(x,y):
    return (x/101780-46.36,-y/110760-23.96)
cities=read("limites")
borders=[shapely.union_all([Polygon(r).buffer(0) for r in t["poligonos"]]) for t in cities]
region=shapely.union_all(borders)
# A janela extra liga a planície aos acessos rodoviários do planalto.
clip=region.buffer(.004).union(box(-46.63,-23.89,-46.36,-23.66))
shapely.prepare(clip)
X,Y,W,H,S=-80000,-37000,2020,1530,70
bounds=box(*gps(X,Y+H*S),*gps(X+W*S,Y))
meta={"x":X,"y":Y,"w":W,"h":H,"passo":S,"fontes":{}}
for f in sorted(out.iterdir()):
    if f.suffix in (".pbf",".zip",".kmz"):
        meta["fontes"][f.name]=hashlib.sha256(f.read_bytes()).hexdigest()
def terrain():
    m=np.zeros((7*256,10*256),np.int16)
    for i in range(10):
        for j in range(7):
            rgb=np.array(Image.open(out/f"{755+i}_{1162+j}.png").convert("RGB"),dtype=np.int32)
            m[j*256:(j+1)*256,i*256:(i+1)*256]=rgb[:,:,0]*256+rgb[:,:,1]-32768
    u=[int((((gps(X+(i+.5)*S,0)[0]+180)/360)*2048-755)*256) for i in range(W)]
    v=[int(((1-asinh(tan(radians(gps(0,Y+(i+.5)*S)[1])))/pi)*1024-1162)*256) for i in range(H)]
    v=[min(m.shape[0]-1,t) for t in v]
    assert 0<=min(u)<=max(u)<m.shape[1] and 0<=min(v)<=max(v)<m.shape[0]
    z=m[np.ix_(v,u)].clip(0,2000).astype("<i2")
    print("Cotas antes do filtro",np.percentile(z,[0,25,50,80,95,99,99.99,100]),"pixels altos",(z>1800).sum())
    from scipy.ndimage import median_filter
    z=median_filter(z,size=3)
    z[1420:]=0 # margem oceânica reservada ao ZEEC marinho
    z[z>1800]=0
    assert 800<z.max()<=1800 and np.percentile(z,90)>400
    (dest/"cotas.bin").write_bytes(gzip.compress(z.tobytes(),mtime=0))
    dy,dx=np.gradient(z.astype(float))
    shade=(1+(dy+dx)*.009).clip(.60,1.28)
    colors=np.array([[46,92,96],[57,112,101],[56,125,90],[91,135,82],[153,150,97],[186,164,122],[224,207,175]])
    relief=np.stack([np.interp(z,[0,15,90,350,650,850,1200],c)*shade for c in colors.T],axis=2)
    rgba=np.dstack([relief,np.where(z>2,225,0)]).clip(0,255).astype("uint8")
    Image.fromarray(rgba).save(dest/"serra.bin","PNG")
    print("Relevo",z.shape,z.max())
    return z
z=terrain()
def elevation(pt):
    x,y=pt
    return int(z[max(0,min(H-1,(y-Y)//S)),max(0,min(W-1,(x-X)//S))])

zones={}
def draw_layer(key,rows):
    labels=[]
    # Conserva a geometria vetorial de todos os polígonos, inclusive sobreposições.
    paths=[]
    for name,g in rows:
        if not g.intersects(bounds):continue
        g=(g if key=="zee" else g.intersection(bounds)).simplify(.00012)
        def rings(g):
            if g.is_empty:return
            if g.geom_type=="Polygon":
                yield [[xy(*c[:2]) for c in r.coords] for r in [g.exterior,*g.interiors]]
            elif hasattr(g,"geoms"):
                for sub in g.geoms:yield from rings(sub)
        for poly in rings(g):paths.append([name,poly])
    paths.sort(key=lambda p:-Polygon(p[1][0]).area)
    save(key+"_vetores",paths)
    layer=Image.new("L",(W,H))
    for name,poly in paths:
        if name not in labels:labels.append(name)
        p=[ [((x-X)//S,(y-Y)//S) for x,y in ring] for ring in poly]
        if len(p[0])<3:continue
        mask=Image.new("1",(W,H))
        d=ImageDraw.Draw(mask)
        d.polygon(p[0],fill=1)
        for r in p[1:]:
            if len(r)>2:d.polygon(r,fill=0)
        layer.paste(labels.index(name)+1,mask=mask)
    assert 0<len(labels)<255
    zones[key]=labels
    print(key,len(paths),len(labels),labels[:60])
    (dest/(key+".bin")).write_bytes(gzip.compress(layer.tobytes(),mtime=0))
def shapes(p):
    with zipfile.ZipFile(p) as archive:
        for f in archive.namelist():
            if not f.lower().endswith(".shp") or "__MACOSX" in f:continue
            files={Path(n).suffix.lower():n for n in archive.namelist() if n[:-4]==f[:-4]}
            if ".dbf" not in files:continue
            raw=archive.read(files[".dbf"])
            try:raw.decode("utf8");encoding="utf8"
            except UnicodeDecodeError:encoding="latin1"
            if p.name=="cnuc.zip":encoding="utf8"
            with shapefile.Reader(shp=io.BytesIO(archive.read(f)),dbf=io.BytesIO(raw),encoding=encoding) as r:
                if r.shapeType not in (5,15,25,3,13,23):continue
                crs=pyproj.CRS.from_wkt(archive.read(files[".prj"]).decode("latin1")) if ".prj" in files else pyproj.CRS.from_epsg(4326)
                proj=pyproj.Transformer.from_crs(crs,4326,always_xy=True)
                back=pyproj.Transformer.from_crs(4326,crs,always_xy=True)
                for row in r.iterShapeRecords(bbox=None if p.name=="zee.zip" else back.transform_bounds(*bounds.bounds)):
                    if row.shape.shapeType==0:continue
                    obj=transform(proj.transform,shape(row.shape.__geo_interface__))
                    if r.shapeType in (3,13,23):
                        # O decreto representa a faixa entremarés por linhas. Conserve a linha e rasterize com um pixel.
                        if p.name=="zee.zip":
                            for line in getattr(obj,"geoms",[obj]):
                                tides.append([str(row.record[0]),[xy(*c[:2]) for c in line.coords]])
                        obj=obj.buffer(.00033)
                    else:obj=obj.buffer(0)
                    if p.name=="zee.zip" or obj.intersects(bounds):
                        yield {k.lower():str(v).strip() for k,v in row.record.as_dict().items()},obj

draw_layer("uc",[(d["nome_uc"],obj) for d,obj in shapes(out/"cnuc.zip") if obj.intersects(region)])
def zee_fields(d):
    for k in ["zona","zoneamento","zonas","sigla","nome","classe","legenda","cd_zona","zona_zee","zona_zeec"]:
        if d.get(k):return d[k] if d[k]!="a" else "Classe não identificada"
    for v in d.values():
        if re.match(r"^Z[1-5]",v,re.I):return v
    raise ValueError(d)
tides=[]
registros=list(shapes(out/"zee.zip"))
save("entremares",tides)
print("Entremarés",len(tides))
print("ZEEC",len(registros),registros[0][0])
draw_layer("zee",[(zee_fields(d),g) for d,g in registros])

# Cadastro de trechos, com identificadores OSM para distinguir viadutos de cruzamentos.
speeds=dict(motorway=90,trunk=75,primary=55,secondary=45,tertiary=40,residential=30,
            unclassified=30,living_street=15,service=16,road=25)
nodes={}
coords=[]
edges={}
tiles=defaultdict(list)
main=[]
names={}
count=Counter()
def vertex(n):
    if n.ref not in nodes:
        nodes[n.ref]=len(coords)
        coords.append(xy(n.lon,n.lat))
    return nodes[n.ref]
def edge(a,b,d,speed,hgv,title,rank,ferry=0):
    # Vias locais têm custo de manobra. Um embarque inclui a aproximação à rampa.
    t=d*3.6/speed+(1 if rank>=3 else 0)+(105 if ferry else 0)
    if (a,b) not in edges or edges[a,b][0]>t:edges[a,b]=(t,d,speed,hgv,title,rank,ferry)
def sector(pts):
    xs,ys=zip(*pts)
    for i in range(min(xs)//2000,max(xs)//2000+1):
        for j in range(min(ys)//2000,max(ys)//2000+1):
            yield f"{i}_{j}"
class Roads(osmium.SimpleHandler):
    def way(self,w):
        tag=w.tags
        hw=tag.get("highway","")
        base=hw.removesuffix("_link")
        if base not in speeds or len(w.nodes)<2:return
        if tag.get("motor_vehicle",tag.get("vehicle",tag.get("access",""))) in ("no","private","agricultural","forestry"):return
        if tag.get("service") in ("driveway","parking_aisle","drive-through","emergency_access"):return
        ns=[n for n in w.nodes if n.location.valid()]
        if len(ns)!=len(w.nodes):return
        mid=ns[len(ns)//2]
        if not shapely.contains_xy(clip,mid.lon,mid.lat) and not any(shapely.contains_xy(clip,n.lon,n.lat) for n in ns[::5]):return
        title=tag.get("name",tag.get("ref",""))[:100]
        rank=0 if base in ("motorway","trunk") else 1 if base in ("primary","secondary") else 2 if base=="tertiary" else 3
        hgv=int(tag.get("hgv") in ("no","private") or tag.get("goods")=="no")
        raw=tag.get("maxspeed","")
        speed=int(raw) if raw.isdigit() and 5<=int(raw)<=130 else (32 if hw.endswith("_link") else speeds[base])
        one=tag.get("oneway","yes" if hw=="motorway" or tag.get("junction")=="roundabout" else "no")
        dr=1 if one in ("1","yes","true") else -1 if one=="-1" else 0
        ids=[vertex(n) for n in ns]
        pts=[coords[i] for i in ids]
        for a,b in zip(ids,ids[1:]):
            d=max(1,hypot(coords[a][0]-coords[b][0],coords[a][1]-coords[b][1]))
            if dr>=0:edge(a,b,d,speed,hgv,title,rank)
            if dr<=0:edge(b,a,d,speed,hgv,title,rank)
        typ=1 if tag.get("bridge","no")!="no" else 2 if tag.get("tunnel","no")!="no" else 0
        count[base]+=1
        if title:names.setdefault((title,pts[len(pts)//2][0]//3000,pts[len(pts)//2][1]//3000),pts[len(pts)//2])
        for i in range(0,len(pts)-1,45):
            seg=pts[i:i+46]
            item=[title,rank,dr,hgv,int(raw) if raw.isdigit() and len(raw)<4 else 0,typ,seg,w.id]
            for k in sector(seg):tiles[k].append(item)
        if rank==0:
            main.append([title,rank,dr,hgv,0,typ,list(LineString(pts).simplify(35).coords),w.id])
Roads().apply_file(str(out/"rm.osm.pbf"),locations=True,idx="flex_mem")
print("Malha",len(coords),len(edges),len(names),count)
assert len(coords)>15000 and len(tiles)>50
for k,v in tiles.items():save("t"+k,v)
save("troncos",main)
save("ruas",sorted([[k[0],*p] for k,p in names.items()]))
meta.update(setores=sorted(tiles),classes=dict(count),nomes=len(set(k[0] for k in names)),nos=len(coords),arcos=len(edges))
def graph(heavy,land=False):
    data=[(a,b,t[0]) for (a,b),t in edges.items() if (not heavy or not t[3]) and not (land and t[6])]
    i,j,v=zip(*data)
    return csr_matrix((v,(i,j)),shape=(len(coords),len(coords)))

# Três perfis. Para cargas altas a opção marítima só inclui Santos.
anchors=list(dict.fromkeys(xy(*p) for name,points,*_ in read("baixada")["vias"]+read("regiao")["vias"] for p in points))
meta["origens"]=anchors
terminals=[(-46.2942,-23.98630),(-46.28932,-23.98822),(-46.14295,-23.86081),(-46.1397,-23.8541)]
loc=np.array(coords)
def snap(mat,points):
    n,component=csgraph.connected_components(mat,directed=True,connection="strong")
    idx=np.flatnonzero(component==np.bincount(component).argmax())
    distances,indices=cKDTree(loc[idx]).query(points)
    return idx[indices].tolist(),np.round(distances).astype(int).tolist()
land=graph(True)
ports,delta=snap(land,[xy(*c) for c in terminals])
# Se a pista da rampa for de mão única, procurar o acesso rodoviário alcançável da margem correta.
for i,idx in enumerate([7,8],2):
    origin=xy(*read("regiao")["vias"][idx][1][-1])
    base=snap(land,[origin])[0][0]
    distances=csgraph.dijkstra(land,indices=base)+csgraph.dijkstra(land.transpose().tocsr(),indices=base)
    gap=np.linalg.norm(loc-np.array(xy(*terminals[i])),axis=1)
    ok=(gap<1600)&(distances<7500 if i==2 else distances<3500)
    assert ok.any(),(i,distances[gap<1600].min())
    ports[i]=int(np.argmin(np.where(ok,gap,np.inf)))
    delta[i]=int(gap[ports[i]])
print("Rampas",[(gps(*coords[i]),d) for i,d in zip(ports,delta)])
assert max(delta)<1600 and len(set(ports))==4
meta["rampas"]=[coords[i] for i in ports]
def ferry(i,code):
    a,b=ports[i:i+2]
    d=hypot(*(loc[a]-loc[b]))
    assert 180<d<1700
    title="Balsa "+("Santos–Guarujá" if i==0 else "Guarujá–Bertioga")
    edge(a,b,d,8,0,title,0,code)
    edge(b,a,d,8,0,title,0,-code)
def path(a,b,prev,origin,target):
    line=[]
    while a!=b:
        u=int(prev[b])
        assert u>=0
        t,d,s,h,name,rank,code=edges[u,b]
        line.append((name,s,rank,code,coords[u],coords[b]))
        b=u
    line.reverse()
    parts=[]
    def add(label,s,r,f,p,q):
        if p==q:return
        if parts and parts[-1][:4]==[label,s,r,f] and len(parts[-1][4])<95:
            parts[-1][4].append(q)
        else:parts.append([label,s,r,f,[p,q]])
    add("Ligação simulada",20,4,0,origin,coords[a])
    last=coords[a]
    for label,s,r,f,p,q in line:
        add(label or "Via sem nome",s,r,f,p,q)
        last=q
    add("Ligação simulada",20,4,0,last,target)
    for p in parts:
        if len(p[4])>2:
            p[4]=[(int(x),int(y)) for x,y in LineString(p[4]).simplify(5,preserve_topology=False).coords]
    return [p for p in parts if p[4][0]!=p[4][-1] or len(p[4])>2]
for profile in ("terra","janela","leve"):
    if profile=="janela":ferry(0,1)
    if profile=="leve":ferry(2,2)
    mat=graph(profile!="leve")
    stops,ds=snap(mat,anchors)
    print(profile,"Maior ligação simulada, m",max(ds))
    meta["conexoes_"+profile]=ds
    uses=Counter()
    for i,a in enumerate(stops):
        _,prev=csgraph.dijkstra(mat,indices=a,return_predecessors=True)
        routes=[]
        for j,b in enumerate(stops):
            p=path(a,b,prev,anchors[i],anchors[j]) if i!=j else []
            assert p or i==j
            routes.append(p)
            uses.update(t[3] for t in p if t[3])
        save(profile+str(i),routes)
    print("Rotas com travessia",uses)
    if profile=="leve":
        assert uses[1]
        # Alternativa voluntária ligando os dois galpões via SP-061. As outras rotas continuam otimizadas.
        dry=graph(False,True)
        gj,bt=[anchors.index(xy(*read("regiao")["vias"][i][1][-1])) for i in (7,8)]
        for i,j,u,v in [(gj,bt,ports[2],ports[3]),(bt,gj,ports[3],ports[2])]:
            a,b=stops[i],stops[j]
            _,p1=csgraph.dijkstra(dry,indices=a,return_predecessors=True)
            _,p2=csgraph.dijkstra(dry,indices=v,return_predecessors=True)
            trip=path(a,u,p1,anchors[i],coords[u])+[[edges[u,v][4],8,0,edges[u,v][6],[coords[u],coords[v]]]]+path(v,b,p2,coords[v],anchors[j])
            assert sum(bool(p[3]) for p in trip)==1
            print("Alternativa de Bertioga",i,j,len(trip),round(sum(LineString(t[-1]).length for t in trip)))
            save("balsa"+str(i)+"_"+str(j),trip)
        meta["alternativa"]=[gj,bt]
    if profile=="janela":assert uses[1] and not uses[2]
    if profile=="terra":assert not uses
meta["zonas"]=zones
(dest/"indice.json").write_text(json.dumps(meta,ensure_ascii=False,indent=1)+"\n",encoding="utf8")
print("Total",len(list(dest.iterdir())),sum(f.stat().st_size for f in dest.iterdir())//1024,"KiB")
