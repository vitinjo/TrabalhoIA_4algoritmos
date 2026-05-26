# -*- coding: utf-8 -*-
"""Funcoes separadas para gerar graficos dos modelos.

Os algoritmos calculam probabilidades e metricas.
Este arquivo apenas transforma esses dados em imagem PNG da curva ROC.
"""

from pathlib import Path

import matplotlib

# Agg permite salvar grafico em arquivo mesmo sem abrir janela na tela.
matplotlib.use("Agg")
import matplotlib.pyplot as plt

# roc_curve calcula os pontos da curva ROC: falso positivo x verdadeiro positivo.
from sklearn.metrics import roc_curve

from configuracoes import RAIZ_PROJETO


def caminho_relativo_projeto(caminho):
    """Mostra caminhos relativos quando o arquivo esta dentro do projeto."""

    caminho = Path(caminho)
    try:
        return str(caminho.resolve().relative_to(RAIZ_PROJETO))
    except ValueError:
        return str(caminho)


def salvar_curva_roc(y_binario, prob_positiva, auc, titulo, arquivo_roc):
    """Salva a curva ROC do modelo em um arquivo PNG."""

    # Garante que a pasta relatorios exista antes de salvar o PNG.
    Path(arquivo_roc).parent.mkdir(parents=True, exist_ok=True)

    # fpr = taxa de falsos positivos.
    # tpr = taxa de verdadeiros positivos.
    fpr, tpr, _ = roc_curve(y_binario, prob_positiva, pos_label=1)

    # Cria uma figura com dimensao adequada para relatorio e apresentacao.
    plt.figure(figsize=(6, 4))

    # Linha principal: desempenho do modelo.
    plt.plot(fpr, tpr, label=f"AUC = {auc:.3f}")

    # Linha pontilhada: referencia de classificacao aleatoria.
    plt.plot([0, 1], [0, 1], linestyle="--", color="gray")

    plt.title(titulo)
    plt.xlabel("Taxa de falsos positivos")
    plt.ylabel("Taxa de verdadeiros positivos")
    plt.legend(loc="lower right")
    plt.tight_layout()

    # dpi=160 gera imagem com boa definicao e tamanho moderado.
    plt.savefig(arquivo_roc, dpi=160)

    # Fecha a figura para liberar memoria.
    plt.close()

    return caminho_relativo_projeto(arquivo_roc)
