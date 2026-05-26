# -*- coding: utf-8 -*-
"""Algoritmo 3: Random Forest em Python.

Random Forest e um metodo de ensemble.
Ele treina varias arvores de decisao e combina as previsoes para reduzir
variancia e melhorar estabilidade em relacao a uma unica arvore.
"""

# executar_modelo roda o fluxo completo: dados, treino, previsao, metricas e CSV.
from comum import executar_modelo

# RANDOM_SEED fixa a aleatoriedade das arvores.
# PASTA_RESULTADOS centraliza a saida de todos os modelos Python.
from configuracoes import PASTA_RESULTADOS, RANDOM_SEED

# RandomForestClassifier e o classificador de floresta do scikit-learn.
from sklearn.ensemble import RandomForestClassifier


def main():
    # Random Forest combina varias arvores para aumentar a estabilidade do resultado.
    # n_estimators=200 significa que o modelo cria 200 arvores.
    executar_modelo(
        algoritmo=RandomForestClassifier(
            # Quantidade de arvores da floresta.
            n_estimators=200,
            # Seed para deixar o resultado reproduzivel.
            random_state=RANDOM_SEED,
            # n_jobs=-1 usa os nucleos disponiveis do computador para acelerar.
            n_jobs=-1,
        ),
        nome_modelo="Python - Random Forest",
        arquivo_metricas=PASTA_RESULTADOS / "03_random_forest" / "metricas_completas.csv",
        arquivo_roc=PASTA_RESULTADOS / "03_random_forest" / "roc.png",
        titulo_roc="Curva ROC - Python Random Forest",
    )


# Esta condicao faz o main() rodar apenas quando executamos este arquivo diretamente.
if __name__ == "__main__":
    main()
