# -*- coding: utf-8 -*-
"""Funcoes comuns usadas pelos quatro algoritmos Python.

Este arquivo guarda tudo que se repete nos algoritmos:
- leitura da base;
- tratamento inicial da base;
- separacao entre atributos X e alvo y;
- preprocessamento;
- divisao treino/teste;
- calculo de metricas;
- salvamento do CSV.

Os arquivos 01, 02, 03 e 04 utilizam essas funcoes para manter o fluxo
de avaliacao padronizado entre os modelos.
"""

# Path monta caminhos de arquivo de forma estruturada.
from pathlib import Path

# time mede o tempo gasto no treinamento do modelo.
import time

# numpy e usado principalmente para representar valores ausentes com np.nan.
import numpy as np

# pandas le CSV, manipula tabelas e salva as metricas em CSV.
import pandas as pd

# Importa as configuracoes do experimento.
from configuracoes import (
    BASE_CSV,
    CLASSE_POSITIVA,
    COLUNA_ALVO,
    COLUNA_ID,
    COLUNAS_REMOVER,
    RANDOM_SEED,
    TAMANHO_TESTE,
)

# Funcao separada que desenha a curva ROC em arquivo PNG.
from graficos import salvar_curva_roc

# ColumnTransformer aplica tratamentos diferentes para colunas numericas e categoricas.
from sklearn.compose import ColumnTransformer

# SimpleImputer preenche valores ausentes antes do modelo treinar.
from sklearn.impute import SimpleImputer

# Metricas usadas para avaliar previsao contra valor real.
from sklearn.metrics import accuracy_score, confusion_matrix, f1_score, precision_score, recall_score, roc_auc_score

# train_test_split separa a base em conjunto de treino e conjunto de teste.
from sklearn.model_selection import train_test_split

# Pipeline junta preprocessamento e modelo em uma sequencia unica.
from sklearn.pipeline import Pipeline

# LabelEncoder transforma classes texto em numeros.
# OneHotEncoder transforma categorias em colunas 0/1.
# StandardScaler padroniza valores numericos.
from sklearn.preprocessing import LabelEncoder, OneHotEncoder, StandardScaler


def carregar_dados():
    """Le a base e separa atributos (X) e alvo (y)."""

    # Le a base ja tratada para o formato usado pelo trabalho.
    # O resultado e um DataFrame, ou seja, uma tabela do pandas.
    base = pd.read_csv(BASE_CSV)

    # A base original de cartao possui alguns codigos indefinidos.
    # Aqui eles sao agrupados ou tratados como ausentes para nao confundir o modelo.
    if "escolaridade" in base.columns:
        # Na base original, valores fora de 1, 2, 3 e 4 sao indefinidos.
        # Agrupamos esses valores como 4, que representa "outros".
        base.loc[~base["escolaridade"].isin([1, 2, 3, 4]), "escolaridade"] = 4
    if "estado_civil" in base.columns:
        # Estado civil fora de 1, 2 e 3 tambem e agrupado como "outros".
        base.loc[~base["estado_civil"].isin([1, 2, 3]), "estado_civil"] = 3
    if "sexo" in base.columns:
        # Sexo so deve ter os codigos esperados 1 e 2.
        # Valores diferentes viram ausentes para serem tratados depois.
        base.loc[~base["sexo"].isin([1, 2]), "sexo"] = np.nan
    if "idade" in base.columns:
        # Idade zero ou negativa nao faz sentido para uma pessoa.
        base.loc[base["idade"] <= 0, "idade"] = np.nan
    if "limite_credito" in base.columns:
        # Limite de credito zero ou negativo tambem nao faz sentido neste contexto.
        base.loc[base["limite_credito"] <= 0, "limite_credito"] = np.nan

    # Remove colunas configuradas manualmente em COLUNAS_REMOVER.
    # A verificacao col in base.columns evita erro caso a coluna nao exista.
    base = base.drop(columns=[col for col in COLUNAS_REMOVER if col in base.columns])

    # A coluna alvo e o ID nao entram como atributos explicativos.
    # O alvo nao entra em X para evitar vazamento da resposta durante o treinamento.
    ignorar = {COLUNA_ALVO}
    if COLUNA_ID:
        ignorar.add(COLUNA_ID)

    # X guarda os atributos usados para prever; y guarda a resposta real.
    # Exemplo de atributos: limite_credito, faturas, pagamentos e status mensal.
    x = base[[col for col in base.columns if col not in ignorar]].copy()

    # LabelEncoder transforma as classes de texto em numeros para o scikit-learn.
    # Exemplo: "nao" pode virar 0 e "sim" pode virar 1.
    encoder = LabelEncoder()
    y = encoder.fit_transform(base[COLUNA_ALVO].astype(str))
    return x, y, encoder


def criar_preprocessador(x):
    """Cria o tratamento automatico das colunas antes do modelo."""

    # Separa colunas numericas e categoricas para tratar cada tipo corretamente.
    numericas = x.select_dtypes(include=["number", "bool"]).columns.tolist()
    categoricas = [col for col in x.columns if col not in numericas]

    # ColumnTransformer permite aplicar um pipeline nas numericas e outro nas categoricas.
    return ColumnTransformer(
        [
            (
                "num",
                Pipeline(
                    [
                        # Numericas ausentes recebem a mediana da coluna.
                        # A mediana e menos sensivel a valores extremos que a media.
                        ("faltantes", SimpleImputer(strategy="median")),
                        # StandardScaler deixa as variaveis em escala parecida.
                        # Essa padronizacao e especialmente relevante para redes neurais.
                        ("escala", StandardScaler()),
                    ]
                ),
                numericas,
            ),
            (
                "cat",
                Pipeline(
                    [
                        # Preenche categorias ausentes com o valor mais frequente.
                        ("faltantes", SimpleImputer(strategy="most_frequent")),
                        # OneHotEncoder transforma categorias em colunas 0/1.
                        ("onehot", OneHotEncoder(handle_unknown="ignore", sparse_output=False)),
                    ]
                ),
                categoricas,
            ),
        ],
        # sparse_threshold=0 retorna uma matriz densa, compativel com todos os modelos usados.
        sparse_threshold=0,
    )


def dividir_treino_teste(x, y):
    """Divide a base em treino e teste."""

    # Stratify mantem proporcao parecida de sim/nao no treino e no teste.
    # Esse cuidado e relevante porque inadimplentes geralmente sao minoria na base.
    stratify = y if pd.Series(y).value_counts().min() >= 2 else None
    return train_test_split(
        x,
        y,
        # TAMANHO_TESTE vem de configuracoes.py.
        test_size=TAMANHO_TESTE,
        # RANDOM_SEED fixa o sorteio da divisao.
        random_state=RANDOM_SEED,
        stratify=stratify,
    )


def calcular_metricas(y_teste, pred, prob, encoder, tempo, nome_modelo, titulo_roc, arquivo_roc):
    """Compara previsoes com respostas reais e monta a tabela de metricas."""

    # Recupera os nomes originais das classes, por exemplo ["nao", "sim"].
    classes = [str(c) for c in encoder.classes_]

    # O trabalho e binario porque a resposta e sim ou nao.
    binario = len(classes) == 2

    if binario:
        # Identifica qual numero representa a classe positiva "sim".
        pos_label = classes.index(CLASSE_POSITIVA) if CLASSE_POSITIVA in classes else 1
        neg_label = 1 - pos_label

        # average="binary" calcula as metricas focando na classe positiva.
        average = "binary"

        # AUC e curva ROC usam probabilidade da classe positiva.
        # y_roc vira 1 quando o exemplo real e inadimplente e 0 caso contrario.
        y_roc = (y_teste == pos_label).astype(int)
        auc = roc_auc_score(y_roc, prob[:, pos_label])
        arquivo_roc = salvar_curva_roc(y_roc, prob[:, pos_label], auc, titulo_roc, arquivo_roc)

        # Matriz de confusao: TN, FP, FN e TP.
        # TN: real nao e previsto nao.
        # FP: real nao e previsto sim.
        # FN: real sim e previsto nao.
        # TP: real sim e previsto sim.
        tn, fp, fn, tp = confusion_matrix(y_teste, pred, labels=[neg_label, pos_label]).ravel()
    else:
        # Trecho de contingencia caso uma base futura tenha mais de duas classes.
        pos_label = 1
        average = "weighted"
        auc = np.nan
        arquivo_roc = ""
        tn = fp = fn = tp = np.nan

    return pd.DataFrame(
        [
            {
                "modelo": nome_modelo,
                "tn": tn,
                "fp": fp,
                "fn": fn,
                "tp": tp,
                "acuracia": accuracy_score(y_teste, pred),  # percentual geral de acertos
                "precisao": precision_score(y_teste, pred, average=average, pos_label=pos_label, zero_division=0),  # acerto entre os previstos como sim
                "revocacao": recall_score(y_teste, pred, average=average, pos_label=pos_label, zero_division=0),  # quanto dos sim reais foi encontrado
                "f1_score": f1_score(y_teste, pred, average=average, pos_label=pos_label, zero_division=0),  # equilibrio entre precisao e revocacao
                "auc_roc": auc,  # capacidade de separar as classes em varios pontos de corte
                "arquivo_roc": arquivo_roc,  # caminho do grafico salvo
                "tempo_segundos": tempo,  # tempo gasto para treinar o modelo
            }
        ]
    )


def executar_modelo(algoritmo, nome_modelo, arquivo_metricas, arquivo_roc, titulo_roc):
    """Executa o fluxo completo de um algoritmo."""

    # Primeiro prepara os dados.
    x, y, encoder = carregar_dados()

    # Depois separa treino e teste.
    x_treino, x_teste, y_treino, y_teste = dividir_treino_teste(x, y)

    # Pipeline junta preprocessamento e algoritmo para evitar repeticao de codigo.
    # O preprocessamento aprende apenas com o treino para evitar vazamento de dados.
    modelo = Pipeline([("prep", criar_preprocessador(x_treino)), ("modelo", algoritmo)])

    # Mede apenas o tempo de treinamento do modelo.
    inicio = time.perf_counter()
    modelo.fit(x_treino, y_treino)
    tempo = time.perf_counter() - inicio

    # Predict gera a classe; predict_proba gera probabilidades para AUC/ROC.
    pred = modelo.predict(x_teste)
    prob = modelo.predict_proba(x_teste)

    # Calcula as metricas comparando y_teste com as previsoes.
    metricas = calcular_metricas(y_teste, pred, prob, encoder, tempo, nome_modelo, titulo_roc, arquivo_roc)

    saida = None
    if arquivo_metricas:
        saida = Path(arquivo_metricas)
        # Cria a pasta de resultados se ela ainda nao existir.
        saida.parent.mkdir(parents=True, exist_ok=True)
        metricas.to_csv(saida, index=False)
        metricas[["tn", "fp", "fn", "tp"]].to_csv(saida.parent / "matriz_confusao.csv", index=False)

        pasta_individuais = saida.parent / "metricas_individuais"
        pasta_individuais.mkdir(parents=True, exist_ok=True)
        for coluna in ["acuracia", "precisao", "revocacao", "f1_score", "auc_roc", "tempo_segundos"]:
            metricas[["modelo", coluna]].to_csv(pasta_individuais / f"{coluna}.csv", index=False)

    # Exibe a tabela no terminal para verificacao imediata dos resultados.
    print(metricas.to_string(index=False))
    if saida:
        print("Arquivo gerado:", saida)

    return metricas
