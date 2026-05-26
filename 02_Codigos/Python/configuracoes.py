# -*- coding: utf-8 -*-
"""Configuracoes usadas pelos quatro algoritmos Python.

Este modulo centraliza as escolhas do experimento.
Alteracoes de base, alvo, seed ou porcentagem de teste devem ser feitas aqui
para manter consistencia entre os algoritmos.
"""

# Path monta caminhos absolutos a partir da posicao deste arquivo.
from pathlib import Path

# Pasta principal do projeto.
RAIZ_PROJETO = Path(__file__).resolve().parents[2]

# Caminho centralizado do arquivo CSV usado no trabalho.
BASE_CSV = RAIZ_PROJETO / "03_Dados" / "default_credit_card_clients.csv"

# Pasta centralizada para salvar os resultados Python.
PASTA_RESULTADOS = RAIZ_PROJETO / "04_Resultados" / "Python"

# Coluna que o modelo tenta prever.
# Nesta base, "inadimplente" possui as classes "sim" e "nao".
COLUNA_ALVO = "inadimplente"

# ID identifica o cliente, mas nao representa comportamento financeiro.
# Por isso ele e removido antes do treinamento.
COLUNA_ID = "id"  # use None se nao houver coluna de ID

# Classe positiva e o evento principal que queremos encontrar.
# Aqui a classe positiva e "sim", ou seja, cliente inadimplente.
CLASSE_POSITIVA = "sim"

# Use esta lista para retirar colunas extras, caso seja necessario.
# Exemplo: COLUNAS_REMOVER = ["sexo", "estado_civil"]
# Neste experimento a lista permanece vazia para manter os atributos relevantes.
COLUNAS_REMOVER = []

# RANDOM_SEED fixa o sorteio da divisao treino/teste e dos modelos aleatorios.
# Assim, ao rodar de novo, os resultados ficam mais parecidos e comparaveis.
RANDOM_SEED = 1

# TAMANHO_TESTE define quanto da base fica separado para avaliacao.
# 0.25 = 25% teste e 75% treino; 0.30 = 30% teste e 70% treino.
TAMANHO_TESTE = 0.25
