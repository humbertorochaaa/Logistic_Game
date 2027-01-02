#!/usr/bin/env python3
"""Execução rastreável de um caso, sem dependências Python externas."""
import argparse, json, os, platform, re, signal, subprocess, sys, time
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument("--out",type=Path,required=True); p.add_argument("--id",required=True)
p.add_argument("--expect",required=True); p.add_argument("--cwd",type=Path,default=Path.cwd())
p.add_argument("--timeout",type=int,default=120); p.add_argument("command",nargs=argparse.REMAINDER)
a=p.parse_args()
if not re.fullmatch(r"[a-zA-Z0-9_-]+",a.id): p.error("ID inválido")
if not 1<=a.timeout<=600: p.error("timeout entre 1 e 600")
cmd=a.command[1:] if a.command[:1]==["--"] else a.command
if not cmd: p.error("comando obrigatório")
a.out.mkdir(parents=True,exist_ok=True)
log=a.out/(a.id+".log"); start=time.monotonic(); code=None; problem=""
try:
    with log.open("wb") as f:
        proc=subprocess.Popen(cmd,cwd=a.cwd,stdout=f,stderr=subprocess.STDOUT,start_new_session=(os.name=="posix"))
        try:
            code=proc.wait(timeout=a.timeout)
        except subprocess.TimeoutExpired:
            if os.name=="posix":
                os.killpg(proc.pid,signal.SIGKILL)
            else:
                subprocess.run(["taskkill","/F","/T","/PID",str(proc.pid)],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=False)
            proc.wait(timeout=10)
            problem="timeout"
except OSError as exc: problem=f"infraestrutura: {exc}"
contents=log.read_text(encoding="utf-8",errors="replace") if log.exists() else ""
ok=code==0 and re.search(a.expect,contents,re.MULTILINE) is not None and not re.search(r"(?:SCRIPT )?ERROR:|^FALHA(?:\s|$)",contents,re.MULTILINE)
result="APROVADO" if ok else ("NÃO EXECUTADO" if problem.startswith("infraestrutura") else "FALHOU")
row={"id":a.id,"result":result,"returncode":code,"seconds":round(time.monotonic()-start,2),"expected":a.expect,"problem":problem or ("" if ok else "saída, marcador ou log incompatível"),"evidence":log.name,"command":cmd,"platform":platform.platform(),"method":"execução automatizada"}
(a.out/(a.id+".json")).write_text(json.dumps(row,ensure_ascii=False,indent=2),encoding="utf-8")
# Preserve structured evidence even when the Windows console is not UTF-8.
if hasattr(sys.stdout,"reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8",errors="replace")
print(contents,end="")
print(f"{a.id}: {result}")
raise SystemExit(0 if ok else 1)
