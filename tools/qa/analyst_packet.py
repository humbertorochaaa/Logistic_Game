#!/usr/bin/env python3
"""Preparação determinística independente. Não é uma execução de IA."""
import argparse,json,subprocess
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument("--qa",type=Path,required=True);p.add_argument("--out",type=Path,required=True);p.add_argument("--root",type=Path,default=Path.cwd());a=p.parse_args()
d=json.loads(a.qa.read_text(encoding="utf-8"));a.out.mkdir(parents=True,exist_ok=True)
def git(*args):
    return subprocess.check_output(["git","-C",str(a.root),*args],text=True).strip()
if git("rev-parse","HEAD")!=d["sha"]: raise SystemExit("SHA do código divergente do QA")
files=git("ls-files","src","tests","docs").splitlines()
commits=git("log","-5","--format=%h %s").splitlines()
lines=[f"# Analista sênior — {d['version']} / {d['sha']}","**PENDENTE DE ANÁLISE DE IA/HUMANA.** Este documento é um pacote de evidências gerado automaticamente, não uma análise criativa.",f"QA: {d['status']} — {d['counts']}",f"Tag: {d['tag'] or 'sem tag'}",f"Artefato: {d['identity'].get('artifact','indisponível')}","## Histórico recente",*[f"- {x}" for x in commits],"## Inventário",f"Scripts src: {sum(x.endswith('.gd') and x.startswith('src/') for x in files)}; testes GDScript: {sum(x.endswith('.gd') and x.startswith('tests/') for x in files)}.","## Revisão solicitada","Ler README, docs/Carreira_062.md, docs/Testes_062.md, fontes e relatório QA. Usar agents/analista/AGENT.md e REPORT.md. Confirmar funcionalidades antes de propor ideias. Máximo 10 propostas P0–P3 com evidência, esforço, impacto, dependências, riscos e aceite.","## Backlog deste ciclo","Não gerado: nenhuma integração de IA externa autorizada. O analista é consultivo e não bloqueia o gate."]
(a.out/"analista.md").write_text("\n".join(lines)+"\n",encoding="utf-8")
(a.out/"resumo.md").write_text(f"# Avaliação de build\nSHA: {d['sha']}\nQA: {d['status']} — gate {'liberado' if d['gate'] else 'bloqueado'}\nAnalista: pacote pronto; parecer IA/humano pendente.\nNenhuma publicação ou merge.\n",encoding="utf-8")
