# -*- coding: utf-8 -*-
"""Executa todos os modelos Python do projeto em sequencia."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path


PASTA_SCRIPT = Path(__file__).resolve().parent
SCRIPTS = [
    "01_naive_bayes.py",
    "02_arvore_decisao.py",
    "03_random_forest.py",
    "04_redes_neurais.py",
]


def main() -> int:
    for script in SCRIPTS:
        print("\n===============================================")
        print(f"Executando: {script}")
        print("===============================================")
        subprocess.run([sys.executable, str(PASTA_SCRIPT / script)], cwd=PASTA_SCRIPT, check=True)

    print("\nTodos os modelos Python foram executados.")
    print("Resultados em: 04_Resultados/Python")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
