"""Seleciona referências de via para lotes de jogo. Não lê pessoas, proprietário ou marca."""
import gzip,json,osmium,math
from pathlib import Path
from shapely.geometry import Point,Polygon
from shapely import union_all
from scipy.spatial import cKDTree
from collections import defaultdict
d=Path("data/atlas61")
meta=json.loads((d/"indice.json").read_bytes())
def read(p):return json.loads(gzip.decompress((d/(p+".bin")).read_bytes()))
def xy(x,y):return (round((x+46.36)*101780),round((-y-23.96)*110760))
def gps(pt):return [round(pt[0]/101780-46.36,6),round(-pt[1]/110760-23.96,6)]
def dist(a,b):return math.dist(a,b)
def polys(k):return [(n,Polygon(p[0],p[1:]).buffer(0)) for n,p in read(k+"_vetores")]
uc=union_all([p for _,p in polys("uc")])
urban=union_all([p for n,p in polys("zee") if n in ["Z4","Z5","Z5E","Z5EP","Z4E"]])
cities={a["codigo"]:union_all([Polygon([xy(*p) for p in r]).buffer(0) for r in a["poligonos"]]) for a in json.loads(Path("data/limites.json").read_bytes())}
points=[]
class Areas(osmium.SimpleHandler):
    def way(self,w):
        cat=w.tags.get("building","")
        if cat not in ("industrial","commercial","warehouse","retail","supermarket"):
            cat=w.tags.get("landuse","")
            if cat not in ("industrial","commercial","retail"):return
        if not w.is_closed() or len(w.nodes)<4 or any(not n.location.valid() for n in w.nodes):return
        geom=Polygon([xy(n.lon,n.lat) for n in w.nodes]).buffer(0)
        if geom.area<100:return
        center=geom.representative_point()
        points.append(((int(center.x),int(center.y)),cat,w.id))
Areas().apply_file("build/fontes61/rm.osm.pbf",locations=True,idx="flex_mem")
references=cKDTree([p[0] for p in points])
print("Áreas de uso compatível",len(points))
# Acesso por rua pública, com conexões dirigidas de chegada e saída.
roads={}
to=set()
fr=set()
for key in meta["setores"]:
    for title,rank,one,hgv,v,typ,line,wid in read("t"+key):
        if typ or rank<1 or hgv:continue
        for a,b in zip(line,line[1:]):
            a,b=tuple(a),tuple(b)
            if one>=0:fr.add(a);to.add(b)
            if one<=0:fr.add(b);to.add(a)
            if title.startswith(("Rua ","Avenida ","Praça ","Estrada ","Alameda ","Travessa ")):
                for p in (a,b):roads[p]=(title,wid)
sites=[]
anchors=meta["origens"]
reg=json.loads(Path("data/regiao.json").read_bytes())
for city,(name,code,_) in enumerate(reg["municipios"]):
    border=cities[int(code)] if int(code) in cities else cities[str(code)]
    bases=[(j,a) for j,a in enumerate(anchors) if border.contains(Point(a))]
    assert bases,name
    opts=[]
    for p,(road,wid) in roads.items():
        if p not in fr or p not in to or not border.contains(Point(p)):continue
        gap,k=references.query(p)
        if gap>350:continue
        center,typ,ref=points[k]
        if not border.contains(Point(center)):continue
        j,a=min(bases,key=lambda item:dist(item[1],p))
        if dist(a,p)<10:continue
        opts.append((gap+dist(a,p)*.12,p,road,wid,ref,typ,j,round(gap),center))
    chosen=[]
    for _,p,road,wid,ref,typ,j,gap,center in sorted(opts):
        if any(road==x[0] or dist(p,x[1])<125 for x in chosen):continue
        area=Point(p).buffer(18)
        if not urban.contains(area) or uc.intersects(area) or uc.contains(Point(center)):continue
        chosen.append((road,p))
        sites.append(dict(cidade=city,via=road,osm=wid,uso=typ,ref=ref,distancia=gap,ancora=j,gps=gps(p),p=p))
        if len(chosen)==3:break
    print(name,chosen)
    assert chosen,name
assert len(sites)>=18
Path("data/imoveis62.json").write_text(json.dumps(sites,ensure_ascii=False,indent=1)+"\n",encoding="utf8")
