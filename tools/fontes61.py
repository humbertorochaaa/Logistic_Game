"""Prepara os recortes públicos da Baixada, fora do diretório exportado."""
from pathlib import Path
import subprocess, re, math, io, zipfile, hashlib
from urllib.parse import urljoin, urlparse
from concurrent.futures import ThreadPoolExecutor
import requests
from bs4 import BeautifulSoup
from PIL import Image
import shapefile

out=Path("build/fontes61")
out.mkdir(parents=True,exist_ok=True)
def baixar(url,p):
    if p.exists(): return
    print(p.name, url,flush=True)
    subprocess.run(["curl","-fsSL","--max-time","360","--retry","2","--proto","=https",url,"-o",str(p)+".tmp"],check=True)
    Path(str(p)+".tmp").rename(p)

def vias():
    if (out/"rm.osm.pbf").exists(): return
    pre="https://download.geofabrik.de/south-america/brazil/"
    baixar(pre+"sudeste-latest.osm.pbf",out.parent/"sudeste.osm.pbf")
    subprocess.run(["osmium","extract","-b","-47.14,-24.51,-45.77,-23.62","-s","complete_ways",str(out.parent/"sudeste.osm.pbf"),"-o",str(out/"rm.osm.pbf")],check=True)
    subprocess.run(["osmium","fileinfo",str(out/"rm.osm.pbf")],check=True)

def raster():
    for x in range(755,765):
        for y in range(1162,1169):
            p=out/f"{x}_{y}.png"
            baixar(f"https://s3.amazonaws.com/elevation-tiles-prod/terrarium/11/{x}/{y}.png",p)
            assert Image.open(p).size==(256,256)

def inspecionar(p):
    with zipfile.ZipFile(p) as z:
        for f in z.namelist():
            if not f.lower().endswith(".shp"): continue
            arq={Path(k).suffix.lower():k for k in z.namelist() if k[:-4]==f[:-4]}
            with shapefile.Reader(shp=io.BytesIO(z.read(f)),dbf=io.BytesIO(z.read(arq[".dbf"])),encoding="latin1") as r:
                print(p.name,f,len(r),r.bbox,[str(t[0]) for t in r.fields],str(r.record(0))[:300],flush=True)
                if ".prj" in arq: print(z.read(arq[".prj"])[:350])

def cnuc():
    p=out/"cnuc.zip"
    baixar("https://dados.mma.gov.br/dataset/44b6dc8a-dc82-4a84-8d95-1b0da7c85dac/resource/6ba9a557-87e8-4882-acb7-b3e0f0ea192d/download/shp_cnuc_2025_08.zip",p)
    inspecionar(p)

def zee():
    url="https://semil.sp.gov.br/sma/gerco/"
    page=requests.get(url,timeout=40)
    print("SEMIL",page.status_code)
    for a in BeautifulSoup(page.content,"html.parser").find_all("a",href=True):
        href=urljoin(url,a["href"]).replace("http://","https://")
        title=a.get_text(strip=True)
        if re.search("shape|kmz|zip|zeec-bs",title+href,re.I):
            print(title,href,flush=True)
            if urlparse(href).hostname=="semil.sp.gov.br" and "shapefile" in title.lower() and "bs" in title.lower():
                p=out/"zee.zip"
                baixar(href,p)
                inspecionar(p)
if __name__=="__main__":
    with ThreadPoolExecutor(4) as ex:
        tasks=[ex.submit(f) for f in (vias,cnuc,zee,raster)]
        for t in tasks:
            try:t.result()
            except Exception as err:print("FONTE PENDENTE",repr(err),flush=True)
    assert (out/"rm.osm.pbf").exists()
