// node tools/importar.mjs recorte.geojson [data/osm]
// Importador offline. Somente formas públicas, classes e nomes de via entram no pacote.
import {readFileSync,writeFileSync,mkdirSync,existsSync} from "node:fs";
import {join} from "node:path";
import {strict as assert} from "node:assert";
const {limites}=JSON.parse(readFileSync("data/baixada.json","utf8"))
function dentro([x,y],pol) {
 let ok=false
 for(let i=1;i<pol.length;i++){
  const [u,v]=pol[i-1],[a,b]=pol[i]
  if ((v>y)!=(b>y) && x<(a-u)*(y-v)/(b-v)+u)ok=!ok
 }
 return ok
}
function converter(f) {
 const p=f.properties||{},g=f.geometry||{}
 if(!["LineString","Polygon"].includes(g.type))return null
 const linha=g.type=="LineString", pts=linha?g.coordinates:g.coordinates[0]
 if(!pts || pts.length<2 || !pts.every(q=>q.length>=2&&Number.isFinite(q[0])&&Number.isFinite(q[1])&&limites.some(pol=>dentro(q,pol))))return null
 let classe=""
 if(linha && ["trunk","motorway","primary","secondary","tertiary","residential","unclassified","service","living_street"].includes(p.highway))
  classe=p.tunnel=="yes"?"tunel":p.bridge=="yes"?"ponte":p.junction=="roundabout"?"rotatoria":"via"
 else if(linha && ["canal","river","stream"].includes(p.waterway))classe="agua"
 else if(!linha && ["industrial","commercial","residential","retail","forest","grass"].includes(p.landuse))classe=p.landuse
 else if(!linha && p.building)classe="edificio"
 else return null
 const via=linha&&classe!="agua"
 const nome=via && typeof p.name=="string" && /^(Rua|Alameda|Av\.?|Avenida|Praça|Rodovia|Travessa|Estrada|Viaduto|Túnel|Ponte|Largo)\s/i.test(p.name)?p.name.slice(0,90):""
 let xy=pts.map(([x,y])=>[Math.round((x+46.36)*101780),Math.round((-y-23.96)*110760)])
 return [classe,nome,xy,p.oneway=="yes"?1:p.oneway=="-1"?-1:0,p.hgv=="no"?1:0,Number.parseInt(p.maxspeed)||0]
}
if(process.argv[2]==="--teste"){
 let obj={properties:{highway:"primary",name:"Rua Exemplo",operator:"REMOVER",owner:"REMOVER",oneway:"yes",hgv:"no",brand:"REMOVER"},geometry:{type:"LineString",coordinates:[[-46.325,-23.955],[-46.324,-23.954]]}}
 let saida=converter(obj)
 assert(saida && saida[1]==="Rua Exemplo" && saida[3]===1 && saida[4]===1 && !JSON.stringify(saida).includes("REMOVER"))
 obj.properties.name="REMOVER";assert.equal(converter(obj)[1],"")
 obj.geometry.coordinates[0]=[0,0];assert.equal(converter(obj),null)
 console.log("Importador | filtros geográficos e privacidade OK")
}else{
 const geo=JSON.parse(readFileSync(process.argv[2],"utf8"))
 assert.equal(geo.type,"FeatureCollection")
 const pasta=process.argv[3]||"data/osm"
 if(existsSync(pasta))throw Error("Escolha uma pasta nova para não misturar recortes.")
 const setores=new Map()
 let n=0
 for(let f of geo.features){
  const obj=converter(f)
  if(!obj)continue
  const [x,y]=obj[2][0],key=Math.floor(x/800)+"_"+Math.floor(y/800)
  if(!setores.has(key))setores.set(key,[])
  setores.get(key).push(obj);n++
 }
 mkdirSync(pasta,{recursive:true})
 for(const [id,v] of setores)writeFileSync(join(pasta,id+".json"),JSON.stringify(v))
 writeFileSync(join(pasta,"indice.json"),JSON.stringify([...setores.keys()]))
 console.log(n,"formas em",setores.size,"setores. © OpenStreetMap contributors | ODbL 1.0")
}
