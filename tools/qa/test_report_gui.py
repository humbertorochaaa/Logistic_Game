#!/usr/bin/env python3
"""Teste de regressão da validação gráfica (fixtures sintéticas, não jogo real)."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

REPORT = Path(__file__).with_name("report.py")
SHA, HASH = "a"*40, "b"*64

class SmokeEvidence(unittest.TestCase):
    def test_gui_binding(self):
        with tempfile.TemporaryDirectory() as d:
            root=Path(d); ev=root/"evidence"; ev.mkdir()
            (ev/"identity.json").write_text(json.dumps({"sha":SHA}))
            (ev/"SHA256SUMS-test.txt").write_text(f"{HASH}  LogisticsEmpire_0.6.2.exe\n")
            gui=ev/"win_gui_smoke.json"
            def evaluate(sha, digest, artifacts):
                gui.write_text(json.dumps({"id":"win_gui_smoke","result":"APROVADO","sha":sha,"exe_sha256":digest}))
                for name in ("win_gui_menu.png","win_gui_fullscreen.png","win_gui.log"):
                    f=ev/name
                    if artifacts: f.write_bytes(b"synthetic fixture")
                    elif f.exists(): f.unlink()
                subprocess.run([sys.executable,str(REPORT),"--evidence",str(ev),"--out",str(root/"out"),"--sha",SHA,"--version","0.6.2"],check=True,capture_output=True)
                report=json.loads((root/"out"/"qa.json").read_text(encoding="utf-8"))
                self.assertFalse(report["gate"])
                return next(c["result"] for c in report["cases"] if c["id"]=="win_gui_smoke")
            self.assertEqual(evaluate(SHA,HASH,True),"APROVADO")
            self.assertEqual(evaluate("c"*40,HASH,True),"NÃO EXECUTADO")
            self.assertEqual(evaluate(SHA,"c"*64,True),"NÃO EXECUTADO")
            self.assertEqual(evaluate(SHA,HASH,False),"NÃO EXECUTADO")

if __name__ == "__main__":
    unittest.main()
