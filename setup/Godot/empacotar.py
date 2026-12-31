"""Prepara somente o conteúdo do instalador. Executar depois da exportação do jogo."""
import hashlib
import json
import sys
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

dest = Path(__file__).resolve().parent
root = dest.parents[1]
game = Path(sys.argv[1]).resolve()
assert game.name == "LogisticsEmpire.exe" and game.is_file()
assets = {game.name: game}
assets.update({"docs/" + p.name: p for p in sorted((root / "docs").glob("*.md"))})
with ZipFile(dest / "pacote.bin", "w", compression=ZIP_DEFLATED, compresslevel=6) as out:
    for key, item in assets.items():
        out.write(item, key)
(dest / "resumo.txt").write_text(json.dumps({k: hashlib.sha256(p.read_bytes()).hexdigest() for k, p in assets.items()}), encoding="utf8")

