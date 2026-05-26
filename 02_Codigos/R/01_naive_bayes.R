# Algoritmo 1: Naive Bayes em R.
#
# Estrutura do arquivo:
# - as etapas comuns de preparacao e avaliacao estao em comum.R;
# - as configuracoes gerais do experimento estao em configuracoes.R;
# - este script define o classificador Naive Bayes e seus arquivos de saida.

# Pacotes usados neste script:
# e1071 fornece o algoritmo Naive Bayes.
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

pacotes <- c("e1071", "pROC")

# Verifica se algum pacote necessario nao esta instalado.
faltantes <- pacotes[!pacotes %in% rownames(installed.packages())]
if (length(faltantes) > 0) {
  stop(paste("Instale os pacotes ausentes:", paste(faltantes, collapse = ", ")))
}

# Carrega os pacotes sem mostrar mensagens longas no console.
suppressPackageStartupMessages({
  library(e1071)
  library(pROC)
})

# Carrega funcoes comuns: preparar_dados, calcular_metricas e salvar_metricas.
source("comum.R")

# Le, limpa, divide e padroniza a base.
dados <- preparar_dados()

# Marca o tempo inicial para medir o treinamento.
inicio <- proc.time()

# Naive Bayes e um classificador probabilistico de baixo custo computacional.
# A formula classe ~ . significa: usar todas as outras colunas para prever classe.
modelo <- e1071::naiveBayes(classe ~ ., data = dados$treino)

# Calcula quanto tempo o treinamento levou.
tempo <- as.numeric((proc.time() - inicio)["elapsed"])

# Gera a classe prevista para cada registro do teste.
pred <- predict(modelo, newdata = dados$teste[, dados$colunas_x, drop = FALSE], type = "class")

# Probabilidades sao usadas para AUC e curva ROC.
prob <- predict(modelo, newdata = dados$teste[, dados$colunas_x, drop = FALSE], type = "raw")

# Seleciona a probabilidade da classe positiva "sim".
prob_pos <- if (CLASSE_POSITIVA %in% colnames(prob)) prob[, CLASSE_POSITIVA] else prob[, ncol(prob)]

# Calcula metricas comparando classe real com classe prevista.
metricas <- calcular_metricas(
  dados$teste$classe,
  pred,
  prob_pos,
  tempo,
  "R - Naive Bayes",
  "Curva ROC - R Naive Bayes",
  file.path(PASTA_RESULTADOS, "01_naive_bayes", "roc.png")
)

# Salva as metricas em CSV.
salvar_metricas(metricas, file.path(PASTA_RESULTADOS, "01_naive_bayes", "metricas_completas.csv"))
