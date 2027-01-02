#!/usr/bin/env python3
"""Consolida evidência sem gerar aprovações fictícias."""
import argparse, json, os, platform, re, hashlib
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument("--evidence",type=Path,required=True); p.add_argument("--out",type=Path,required=True)
p.add_argument("--sha",required=True); p.add_argument("--version",required=True)
p.add_argument("--tag",default=""); p.add_argument("--build-status",default="unknown")
p.add_argument("--windows-status",default="unknown"); p.add_argument("--previous",type=Path)
a=p.parse_args(); a.out.mkdir(parents=True,exist_ok=True)
required=["origem62","import","capturas62","primeira62","inicio","armazenagem","lotes","legado62","carreira62","economia62","atlas61","modalidades","rede60","cadeia","turno53","operacao54","qa_backup","qa_resistencia","export_game","export_setup","pack_game","pack_setup","win_game","win_setup","win_gui_smoke"]
found={}
for f in a.evidence.rglob("*.json"):
    try:
        row=json.loads(f.read_text(encoding="utf-8-sig"))
        if row.get("id") in required and row.get("result") in ["APROVADO","FALHOU","NÃO EXECUTADO"]: found[row["id"]]=row
    except (ValueError,OSError,AttributeError): continue
# O smoke gráfico deve corresponder à revisão e ao portátil realmente exportado.
gui=found.get("win_gui_smoke")
if gui:
    portable=set()
    for f in a.evidence.rglob("SHA256SUMS-*.txt"):
        for line in f.read_text(errors="replace").splitlines():
            m=re.fullmatch(r"([0-9a-f]{64})\s+\*?LogisticsEmpire_[^/\\]+\.exe",line)
            if m and "_Setup_" not in line: portable.add(m.group(1))
    if gui.get("sha")!=a.sha or gui.get("exe_sha256") not in portable:
        found.pop("win_gui_smoke")
    elif gui["result"]=="APROVADO":
        for name in ("win_gui_menu.png","win_gui_fullscreen.png","win_gui.log"):
            if not any(f.is_file() and f.stat().st_size>0 for f in a.evidence.rglob(name)):
                found.pop("win_gui_smoke")
                break
rows=[found.get(i,{"id":i,"result":"NÃO EXECUTADO","problem":"evidência de execução ausente","method":"não executado"}) for i in required]
# Windows GUI manual é essencial para promoção; o CI não atesta experiência interativa.
rows.append({"id":"win_gui_manual","result":"NÃO EXECUTADO","method":"não executado","problem":"jogo Windows interativo, resoluções, mouse/teclado, FPS e instalação manual exigem runner autorizado ou revisão humana vinculada ao artefato"})
failed=[r for r in rows if r["result"]=="FALHOU"]
missing=[r for r in rows if r["result"]=="NÃO EXECUTADO"]
status="REPROVADO" if failed else ("INCONCLUSIVO" if missing or a.build_status!="success" or a.windows_status!="success" else "APROVADO")
identity={}
for f in a.evidence.rglob("identity.json"):
    try: identity=json.loads(f.read_text(encoding="utf-8-sig")); break
    except (ValueError,OSError): pass
if identity.get("sha")!=a.sha:
    status="INCONCLUSIVO" if not failed else status
    identity={"sha":a.sha,"version":a.version,"tag":a.tag,"artifact":"identidade não comprovada"}
hashes=[]
for f in a.evidence.rglob("SHA256SUMS-*.txt"):
    hashes.extend(line for line in f.read_text(errors="replace").splitlines() if ".exe" in line)
comparison="Sem relatório anterior comparável disponível."
if a.previous and a.previous.is_file():
    prev=json.loads(a.previous.read_text(encoding="utf-8"))
    prev_rows={r["id"]:r["result"] for r in prev.get("cases",[])}
    changes=[f"{r['id']}: {prev_rows.get(r['id'],'novo')} → {r['result']}" for r in rows if prev_rows.get(r["id"])!=r["result"]]
    comparison=f"Comparação com {prev.get('sha')} ({prev.get('status')}): "+("; ".join(changes) or "sem alteração de resultado nos casos comuns")
data={"sha":a.sha,"version":identity.get("version",a.version),"tag":identity.get("tag",a.tag),"identity":identity,"artifact_hashes":hashes,"status":status,"gate":status=="APROVADO","build":a.build_status,"windows":a.windows_status,"cases":rows,"counts":{"approved":sum(r["result"]=="APROVADO" for r in rows),"failed":len(failed),"not_executed":len(missing)},"comparison":comparison}
(a.out/"qa.json").write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding="utf-8")
lines=[f"# QA — {data['version']} / {a.sha}",f"**{status} — promoção {'permitida pelo QA' if data['gate'] else 'bloqueada pelo QA'}**",f"Tag: {data['tag'] or 'sem tag no commit'}; build: {a.build_status}; Windows: {a.windows_status}",f"Artefato: {identity.get('artifact','não disponível')}",*[f"- {h}" for h in hashes],f"Contagem: {data['counts']}; tempos por caso (s), não FPS.","","| Caso | Resultado | Método | s | Evidência / pendência |","|---|---|---|---:|---|"]
for r in rows:
    lines.append(f"| {r['id']} | {r['result']} | {r.get('method','execução automatizada')} | {r.get('seconds','—')} | {r.get('evidence','')} {r.get('problem','')} |")
lines+=["","## Comparação",comparison,"","## Triagem","Falhas de suíte exigem reprodução e classificação humana/QA; não são automaticamente bugs comprovados nem ideias de melhoria.","Testes interativos Windows, stress multi-filial e FPS/RSS permanecem pendentes salvo evidência específica. Não declarar sessão jogável.","## Critério de aceite","Todas as verificações essenciais precisam de evidência no SHA/artefato correspondente. Falha/ausência bloqueia promoção. Nenhuma release é publicada."]
(a.out/"qa.md").write_text("\n".join(lines)+"\n",encoding="utf-8")
print(status)
if os.environ.get("GITHUB_OUTPUT"):
    with open(os.environ["GITHUB_OUTPUT"],"a",encoding="utf-8") as f:f.write(f"resultado={status}\n")
