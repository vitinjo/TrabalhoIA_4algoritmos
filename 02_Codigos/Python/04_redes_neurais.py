# -*- coding: utf-8 -*-
"""Algoritmo 4: Redes Neurais em Python.

Este modelo usa MLP, uma rede neural multicamadas com uma camada oculta.
A rede ajusta pesos durante varias iteracoes para aprender padroes da base.
"""

# warnings permite esconder avisos que nao impedem a execucao.
import warnings

# executar_modelo roda o fluxo completo: dados, treino, previsao, metricas e CSV.
from comum import executar_modelo

# RANDOM_SEED fixa a inicializacao dos pesos da rede.
# PASTA_RESULTADOS centraliza a saida de todos os modelos Python.
from configuracoes import PASTA_RESULTADOS, RANDOM_SEED

# ConvergenceWarning pode ocorrer quando a rede atinge o limite de iteracoes.
from sklearn.exceptions import ConvergenceWarning

# MLPClassifier e a rede neural do scikit-learn.
from sklearn.neural_network import MLPClassifier


def main():
    # Suprime avisos de convergencia que nao interrompem a execucao do modelo.
    warnings.filterwarnings("ignore", category=ConvergenceWarning)

    executar_modelo(
        algoritmo=MLPClassifier(
            # Define uma camada oculta com 8 neuronios.
            hidden_layer_sizes=(8,),
            # ReLU e uma funcao de ativacao comum em redes neurais.
            activation="relu",
            # max_iter limita quantas tentativas de ajuste dos pesos a rede pode fazer.
            max_iter=500,
            # Seed para deixar a inicializacao dos pesos mais reproduzivel.
            random_state=RANDOM_SEED,
        ),
        nome_modelo="Python - Redes Neurais",
        arquivo_metricas=PASTA_RESULTADOS / "04_redes_neurais" / "metricas_completas.csv",
        arquivo_roc=PASTA_RESULTADOS / "04_redes_neurais" / "roc.png",
        titulo_roc="Curva ROC - Python Redes Neurais",
    )


# Esta condicao faz o main() rodar apenas quando executamos este arquivo diretamente.
if __name__ == "__main__":
    main()
