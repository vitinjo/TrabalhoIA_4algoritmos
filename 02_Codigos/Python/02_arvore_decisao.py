# -*- coding: utf-8 -*-
"""Algoritmo 2: Arvore de Decisao em Python.

A arvore de decisao cria uma sequencia de regras de separacao dos dados.
Essas regras tornam o modelo mais interpretavel que modelos baseados em ensemble
ou redes neurais.
"""

# executar_modelo roda o fluxo completo: dados, treino, previsao, metricas e CSV.
from comum import executar_modelo

# RANDOM_SEED fixa a aleatoriedade do algoritmo.
# PASTA_RESULTADOS centraliza a saida de todos os modelos Python.
from configuracoes import PASTA_RESULTADOS, RANDOM_SEED

# DecisionTreeClassifier e o classificador de arvore do scikit-learn.
from sklearn.tree import DecisionTreeClassifier


def main():
    # Arvore de decisao cria regras explicitas de classificacao.
    # RANDOM_SEED deixa a arvore reproduzivel e min_samples_split evita divisoes muito pequenas.
    executar_modelo(
        algoritmo=DecisionTreeClassifier(
            # random_state recebe a seed para repetir o mesmo resultado em novas execucoes.
            random_state=RANDOM_SEED,
            # min_samples_split=20 exige pelo menos 20 registros para dividir um no da arvore.
            # Isso reduz regras excessivamente especificas e ajuda a controlar overfitting.
            min_samples_split=20,
        ),
        nome_modelo="Python - Arvore de Decisao",
        arquivo_metricas=PASTA_RESULTADOS / "02_arvore_decisao" / "metricas_completas.csv",
        arquivo_roc=PASTA_RESULTADOS / "02_arvore_decisao" / "roc.png",
        titulo_roc="Curva ROC - Python Arvore de Decisao",
    )


# Esta condicao faz o main() rodar apenas quando executamos este arquivo diretamente.
if __name__ == "__main__":
    main()
