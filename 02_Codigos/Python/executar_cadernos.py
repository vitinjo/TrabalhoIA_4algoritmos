# -*- coding: utf-8 -*-
"""Executa todos os cadernos do projeto na ordem correta.

Este e o caminho principal de execucao automatica:
1. limpeza dos dados;
2. modelos Python;
3. modelos R.

Os scripts dos modelos continuam existindo como apoio, mas este arquivo executa
o trabalho pelos notebooks, como pedido para a entrega.
"""

from __future__ import annotations

from pathlib import Path

import nbformat
from nbclient import NotebookClient


RAIZ_PROJETO = Path(__file__).resolve().parents[2]
NOTEBOOKS = [
    {
        "path": RAIZ_PROJETO / "01_Cadernos" / "01_Limpeza" / "limpeza_dos_dados.ipynb",
        "kernel": "python3",
    },
    {
        "path": RAIZ_PROJETO / "01_Cadernos" / "02_Python" / "trabalho_credito_default_python.ipynb",
        "kernel": "python3",
    },
    {
        "path": RAIZ_PROJETO / "01_Cadernos" / "03_R" / "trabalho_credito_default_R.ipynb",
        "kernel": "r-ciencia-dados-malvezzi",
    },
]


def executar_notebook(caminho: Path, kernel: str) -> None:
    print("\n===============================================")
    print(f"Executando caderno: {caminho.relative_to(RAIZ_PROJETO)}")
    print(f"Kernel: {kernel}")
    print("===============================================")

    nb = nbformat.read(caminho, as_version=4)
    nb.metadata.setdefault("kernelspec", {})
    nb.metadata["kernelspec"]["name"] = kernel

    client = NotebookClient(
        nb,
        timeout=1800,
        kernel_name=kernel,
        resources={"metadata": {"path": str(caminho.parent)}},
    )
    client.execute()
    nbformat.write(nb, caminho)


def main() -> int:
    for item in NOTEBOOKS:
        caminho = item["path"]
        if not caminho.exists():
            raise FileNotFoundError(f"Caderno nao encontrado: {caminho}")
        executar_notebook(caminho, item["kernel"])

    print("\nTodos os cadernos foram executados com sucesso.")
    print("Resultados em: 04_Resultados")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
