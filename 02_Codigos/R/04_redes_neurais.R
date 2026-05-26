# Algoritmo 4: Redes Neurais em R.
#
# Este modelo usa uma rede neural multicamadas do pacote nnet.
# A rede ajusta pesos durante varias iteracoes para aprender padroes da base.

# Pacotes usados neste script:
# nnet fornece a rede neural.
# pROC calcula AUC e curva ROC.
obter_diretorio_script <- function() {
  args_execucao <- commandArgs(trailingOnly = FALSE)
  arquivo_execucao <- grep("^--file=", args_execucao, value = TRUE)
  if (length(arquivo_execucao) > 0) {
    return(dirname(normalizePath(sub("^--file=", "", arquivo_execucao[1]), winslash = "/", mustWork = TRUE))) # nolint
  }

  frames <- sys.frames()
  arquivos_source <- vapply(frames, function(frame) {
    if (!is.null(frame$ofile)) frame$ofile else NA_character_
  }, character(1))
  arquivos_source <- arquivos_source[!is.na(arquivos_source)]
  if (length(arquivos_source) > 0) {
    return(dirname(normalizePath(arquivos_source[length(arquivos_source)], winslash = "/", mustWork = TRUE))) # nolint
  }

  getwd()
}
setwd(obter_diretorio_script())

pacotes <- c("nnet", "pROC")

# Verifica se algum pacote necessario nao esta instalado.
faltantes <- pacotes[!pacotes %in% rownames(installed.packages())]
if (length(faltantes) > 0) {
  stop(paste("Instale os pacotes ausentes:", paste(faltantes, collapse = ", ")))
}

# Carrega os pacotes sem mostrar mensagens longas no console.
suppressPackageStartupMessages({
  library(nnet)
  library(pROC)
})

# Carrega funcoes comuns: preparar_dados, calcular_metricas e salvar_metricas.
source("comum.R")

# Le, limpa, divide e padroniza a base.
dados <- preparar_dados()

# RANDOM_SEED deixa a inicializacao da rede mais reproduzivel.
set.seed(RANDOM_SEED)

# Marca o tempo inicial para medir o treinamento.
inicio <- proc.time()

# Rede neural com 8 neuronios ocultos; maxit=500 limita as iteracoes de treino.
# size=8 define a quantidade de neuronios na camada oculta.
# decay=0.001 e uma regularizacao pequena para reduzir overfitting.
# trace=FALSE evita imprimir detalhes de cada iteracao no console.
modelo <- nnet::nnet(classe ~ ., data = dados$treino, size = 8, decay = 0.001, maxit = 500, trace = FALSE)

# Calcula quanto tempo o treinamento levou.
tempo <- as.numeric((proc.time() - inicio)["elapsed"])

# Gera a classe prevista para cada registro do teste.
pred <- predict(modelo, newdata = dados$teste[, dados$colunas_x, drop = FALSE], type = "class")

# Gera probabilidades para calcular AUC e curva ROC.
prob <- predict(modelo, newdata = dados$teste[, dados$colunas_x, drop = FALSE], type = "raw")

# A rede do nnet pode devolver probabilidade em matriz ou vetor.
# Este bloco padroniza para obter a probabilidade da classe positiva "sim".
prob_pos <- if (is.matrix(prob) && ncol(prob) > 1 && CLASSE_POSITIVA %in% colnames(prob)) {
  prob[, CLASSE_POSITIVA]
} else {
  niveis <- levels(dados$teste$classe)
  prob_segunda_classe <- as.numeric(prob)
  if (length(niveis) == 2 && CLASSE_POSITIVA == niveis[1]) {
    1 - prob_segunda_classe
  } else {
    prob_segunda_classe
  }
}

# Calcula metricas comparando classe real com classe prevista.
metricas <- calcular_metricas(
  dados$teste$classe,
  pred,
  prob_pos,
  tempo,
  "R - Redes Neurais",
  "Curva ROC - R Redes Neurais",
  file.path(PASTA_RESULTADOS, "04_redes_neurais", "roc.png")
)

# Salva as metricas em CSV.
salvar_metricas(metricas, file.path(PASTA_RESULTADOS, "04_redes_neurais", "metricas_completas.csv"))
