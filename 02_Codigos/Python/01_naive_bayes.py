# -*- coding: utf-8 -*-
"""Algoritmo 1: Naive Bayes em Python.

Estrutura do arquivo:
- as etapas comuns de preparacao e avaliacao estao em comum.py;
- as configuracoes gerais do experimento estao em configuracoes.py;
- este script define o classificador Naive Bayes e seus arquivos de saida.
"""

# executar_modelo roda o fluxo completo: dados, treino, previsao, metricas e CSV.
from comum import executar_modelo

# PASTA_RESULTADOS centraliza a saida de todos os modelos Python.
from configuracoes import PASTA_RESULTADOS

# GaussianNB e a implementacao de Naive Bayes para variaveis numericas.
from sklearn.naive_bayes import GaussianNB


def main():
    # Naive Bayes e um classificador probabilistico de baixo custo computacional.
    # Ele supoe que os atributos contribuem de forma independente para a classe.
    # Neste trabalho, ele serve como modelo de referencia para comparacao.
    executar_modelo(
        # GaussianNB() cria o classificador Naive Bayes.
        algoritmo=GaussianNB(),
        # Nome registrado no CSV de metricas.
        nome_modelo="Python - Naive Bayes",
        # CSV onde as metricas deste modelo serao salvas.
        arquivo_metricas=PASTA_RESULTADOS / "01_naive_bayes" / "metricas_completas.csv",
        # PNG onde a curva ROC deste modelo sera salva.
        arquivo_roc=PASTA_RESULTADOS / "01_naive_bayes" / "roc.png",
        # Titulo mostrado no grafico ROC.
        titulo_roc="Curva ROC - Python Naive Bayes",
    )


# Esta condicao faz o main() rodar apenas quando executamos este arquivo diretamente.
if __name__ == "__main__":
    main()
