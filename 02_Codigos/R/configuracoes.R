# Configuracoes usadas pelos quatro algoritmos R.
#
# Este arquivo centraliza as escolhas do experimento.
# Alteracoes de base, alvo, seed ou porcentagem de teste devem ser feitas aqui
# para manter consistencia entre os algoritmos.

# Pasta principal do projeto.
# A raiz e localizada procurando a estrutura do projeto a partir da pasta atual
# ou a partir da pasta do proprio script quando ele e chamado por source().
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

encontrar_raiz_projeto <- function(inicio = obter_diretorio_script()) {
  atual <- normalizePath(inicio, winslash = "/", mustWork = TRUE)

  repeat {
    tem_base <- file.exists(file.path(atual, "03_Dados", "default_credit_card_clients.csv"))
    tem_python <- file.exists(file.path(atual, "02_Codigos", "Python", "01_naive_bayes.py"))
    tem_r <- file.exists(file.path(atual, "02_Codigos", "R", "01_naive_bayes.R"))

    if (tem_base && tem_python && tem_r) {
      return(atual)
    }

    proximo <- dirname(atual)
    if (identical(proximo, atual)) {
      stop("Nao foi possivel localizar a pasta principal do projeto.")
    }
    atual <- proximo
  }
}

RAIZ_PROJETO <- encontrar_raiz_projeto()

# Caminho centralizado do arquivo CSV usado no trabalho.
BASE_CSV <- file.path(RAIZ_PROJETO, "03_Dados", "default_credit_card_clients.csv")

# Pasta centralizada para salvar os resultados R.
PASTA_RESULTADOS <- file.path(RAIZ_PROJETO, "04_Resultados", "R")

# Coluna que o modelo tenta prever.
# Nesta base, "inadimplente" possui as classes "sim" e "nao".
COLUNA_ALVO <- "inadimplente"

# ID identifica o cliente, mas nao representa comportamento financeiro.
# Por isso ele e removido antes do treinamento.
COLUNA_ID <- "id"  # use NULL se nao houver coluna de ID

# Classe positiva e o evento principal que queremos encontrar.
# Aqui a classe positiva e "sim", ou seja, cliente inadimplente.
CLASSE_POSITIVA <- "sim"

# Use este vetor para retirar colunas extras, caso seja necessario.
# Exemplo: COLUNAS_REMOVER <- c("sexo", "estado_civil")
# Neste experimento o vetor permanece vazio para manter os atributos relevantes.
COLUNAS_REMOVER <- c()

# RANDOM_SEED fixa o sorteio da divisao treino/teste e dos modelos aleatorios.
# Assim, ao rodar de novo, os resultados ficam mais parecidos e comparaveis.
RANDOM_SEED <- 1

# TAMANHO_TESTE define quanto da base fica separado para avaliacao.
# 0.25 = 25% teste e 75% treino; 0.30 = 30% teste e 70% treino.
TAMANHO_TESTE <- 0.25
