# -*- coding: utf-8 -*-
"""Executa os notebooks Python principais do projeto.

Este script e chamado por RODAR_MODELOS_PYTHON.bat.
Ele executa os notebooks na ordem correta e salva as saidas dentro dos proprios
arquivos .ipynb.
"""

from __future__ import annotations

from pathlib import Path

import nbformat
from nbclient import NotebookClient


RAIZ_PROJETO = Path(__file__).resolve().parents[2]
NOTEBOOKS = [
    RAIZ_PROJETO / "01_Cadernos" / "01_Limpeza" / "limpeza_dos_dados.ipynb",
    RAIZ_PROJETO / "01_Cadernos" / "02_Python" / "trabalho_credito_default_python.ipynb",
]


def executar_notebook(caminho: Path) -> None:
    print("\n===============================================")
    print(f"Executando notebook: {caminho.relative_to(RAIZ_PROJETO)}")
    print("===============================================")

    nb = nbformat.read(caminho, as_version=4)
    client = NotebookClient(
        nb,
        timeout=1200,
        kernel_name="python3",
        resources={"metadata": {"path": str(caminho.parent)}},
    )
    client.execute()
    nbformat.write(nb, caminho)


def main() -> int:
    for notebook in NOTEBOOKS:
        if not notebook.exists():
            raise FileNotFoundError(f"Notebook nao encontrado: {notebook}")
        executar_notebook(notebook)

    print("\nNotebooks Python executados com sucesso.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
