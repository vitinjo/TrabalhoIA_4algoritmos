# Algoritmo 2: Arvore de Decisao em R.
#
# A arvore de decisao cria uma sequencia de regras de separacao dos dados.
# Essas regras tornam o modelo mais interpretavel que modelos baseados em ensemble
# ou redes neurais.

# Pacotes usados neste script:
# rpart fornece a arvore de decisao.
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

pacotes <- c("rpart", "pROC")

# Verifica se algum pacote necessario nao esta instalado.
faltantes <- pacotes[!pacotes %in% rownames(installed.packages())]
if (length(faltantes) > 0) {
  stop(paste("Instale os pacotes ausentes:", paste(faltantes, collapse = ", ")))
}

# Carrega os pacotes sem mostrar mensagens longas no console.
suppressPackageStartupMessages({
  library(rpart)
  library(pROC)
})

# Carrega funcoes comuns: preparar_dados, calcular_metricas e salvar_metricas.
source("comum.R")

# Le, limpa, divide e padroniza a base.
dados <- preparar_dados()

# RANDOM_SEED deixa a arvore reproduzivel.
set.seed(RANDOM_SEED)

# Marca o tempo inicial para medir o treinamento.
inicio <- proc.time()

# Arvore de decisao cria regras explicitas de classificacao.
# O parametro minsplit evita divisoes muito pequenas.
# method="class" indica que o problema e de classificacao.
# minsplit=20 exige pelo menos 20 registros para tentar dividir um no.
modelo <- rpart::rpart(classe ~ ., data = dados$treino, method = "class", control = rpart.control(minsplit = 20))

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
  "R - Arvore de Decisao",
  "Curva ROC - R Arvore de Decisao",
  file.path(PASTA_RESULTADOS, "02_arvore_decisao", "roc.png")
)

# Salva as metricas em CSV.
salvar_metricas(metricas, file.path(PASTA_RESULTADOS, "02_arvore_decisao", "metricas_completas.csv"))
