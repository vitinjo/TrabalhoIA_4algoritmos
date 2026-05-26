# Algoritmo 3: Random Forest em R.
#
# Random Forest e um metodo de ensemble.
# Ele treina varias arvores de decisao e combina as previsoes para reduzir
# variancia e melhorar estabilidade em relacao a uma unica arvore.

# Pacotes usados neste script:
# randomForest fornece o algoritmo Random Forest.
# pROC calcula AUC e curva ROC.
obter_diretorio_script <- function() {
  args_execucao <- commandArgs(trailingOnly = FALSE)
  arquivo_execucao <- grep("^--file=", args_execucao, value = TRUE)
  if (length(arquivo_execucao) > 0) {
    return(dirname(normalizePath(sub("^--file=", "", arquivo_execucao[1]), winslash = "/", mustWork = TRUE)))
  }

  frames <- sys.frames()
  arquivos_source <- vapply(frames, function(frame) {
    if (!is.null(frame$ofile)) frame$ofile else NA_character_
  }, character(1))
  arquivos_source <- arquivos_source[!is.na(arquivos_source)]
  if (length(arquivos_source) > 0) {
    return(dirname(normalizePath(arquivos_source[length(arquivos_source)], winslash = "/", mustWork = TRUE)))
  }

  getwd()
}
setwd(obter_diretorio_script())

pacotes <- c("randomForest", "pROC")

# Verifica se algum pacote necessario nao esta instalado.
faltantes <- pacotes[!pacotes %in% rownames(installed.packages())]
if (length(faltantes) > 0) {
  stop(paste("Instale os pacotes ausentes:", paste(faltantes, collapse = ", ")))
}

# Carrega os pacotes sem mostrar mensagens longas no console.
suppressPackageStartupMessages({
  library(randomForest)
  library(pROC)
})

# Carrega funcoes comuns: preparar_dados, calcular_metricas e salvar_metricas.
source("comum.R")

# Le, limpa, divide e padroniza a base.
dados <- preparar_dados()

# RANDOM_SEED deixa a floresta reproduzivel.
set.seed(RANDOM_SEED)

# Marca o tempo inicial para medir o treinamento.
inicio <- proc.time()

# Random Forest combina varias arvores; ntree=200 cria 200 arvores.
# Cada arvore vota em uma classe, e a floresta escolhe a classe mais votada.
modelo <- randomForest::randomForest(classe ~ ., data = dados$treino, ntree = 200)

# Calcula quanto tempo o treinamento levou.
tempo <- as.numeric((proc.time() - inicio)["elapsed"])

# Gera a classe prevista para cada registro do teste.
pred <- predict(modelo, newdata = dados$teste[, dados$colunas_x, drop = FALSE], type = "class")

# Gera probabilidades para calcular AUC e curva ROC.
prob <- predict(modelo, newdata = dados$teste[, dados$colunas_x, drop = FALSE], type = "prob")

# Seleciona a probabilidade da classe positiva "sim".
prob_pos <- if (CLASSE_POSITIVA %in% colnames(prob)) prob[, CLASSE_POSITIVA] else prob[, ncol(prob)]

# Calcula metricas comparando classe real com classe prevista.
metricas <- calcular_metricas(
  dados$teste$classe,
  pred,
  prob_pos,
  tempo,
  "R - Random Forest",
  "Curva ROC - R Random Forest",
  file.path(PASTA_RESULTADOS, "03_random_forest", "roc.png")
)

# Salva as metricas em CSV.
salvar_metricas(metricas, file.path(PASTA_RESULTADOS, "03_random_forest", "metricas_completas.csv"))
