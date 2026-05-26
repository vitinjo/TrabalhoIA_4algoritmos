# Funcoes comuns usadas pelos quatro algoritmos R.
#
# Este arquivo guarda tudo que se repete nos algoritmos:
# - leitura da base;
# - tratamento inicial da base;
# - separacao entre atributos e alvo;
# - divisao treino/teste;
# - calculo de metricas;
# - salvamento do CSV.
#
# Os arquivos 01, 02, 03 e 04 utilizam essas funcoes para manter o fluxo
# de avaliacao padronizado entre os modelos.

# Localiza a pasta deste arquivo mesmo quando ele e chamado por source()
# usando um caminho completo em outro computador.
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

PASTA_SCRIPT_R <- obter_diretorio_script()

# Carrega as configuracoes gerais e a funcao de grafico.
source(file.path(PASTA_SCRIPT_R, "configuracoes.R"), encoding = "UTF-8")
source(file.path(PASTA_SCRIPT_R, "graficos.R"), encoding = "UTF-8")

# Calcula a moda, ou seja, o valor mais frequente de uma coluna.
# Essa funcao e usada para preencher valores ausentes em colunas categoricas.
moda <- function(x) {
  ux <- na.omit(unique(x))
  if (length(ux) == 0) return(NA)
  ux[which.max(tabulate(match(x, ux)))]
}

preparar_dados <- function() {
  # Le a base ja tratada para o formato usado pelo trabalho.
  base <- read.csv(BASE_CSV, stringsAsFactors = FALSE)

  # A base original de cartao possui alguns codigos indefinidos.
  # Aqui eles sao agrupados ou tratados como ausentes para nao confundir o modelo.
  if ("escolaridade" %in% names(base)) {
    # Na base original, valores fora de 1, 2, 3 e 4 sao indefinidos.
    # Agrupamos esses valores como 4, que representa "outros".
    base$escolaridade[!base$escolaridade %in% c(1, 2, 3, 4)] <- 4
  }
  if ("estado_civil" %in% names(base)) {
    # Estado civil fora de 1, 2 e 3 tambem e agrupado como "outros".
    base$estado_civil[!base$estado_civil %in% c(1, 2, 3)] <- 3
  }
  if ("sexo" %in% names(base)) {
    # Sexo so deve ter os codigos esperados 1 e 2.
    # Valores diferentes viram ausentes para serem tratados depois.
    base$sexo[!base$sexo %in% c(1, 2)] <- NA
  }
  if ("idade" %in% names(base)) {
    # Idade zero ou negativa nao faz sentido para uma pessoa.
    base$idade[base$idade <= 0] <- NA
  }
  if ("limite_credito" %in% names(base)) {
    # Limite de credito zero ou negativo tambem nao faz sentido neste contexto.
    base$limite_credito[base$limite_credito <= 0] <- NA
  }

  # Remove colunas configuradas manualmente em COLUNAS_REMOVER.
  base <- base[, setdiff(names(base), COLUNAS_REMOVER), drop = FALSE]

  # A coluna alvo e o ID nao entram como atributos explicativos.
  # O alvo nao entra nos atributos para evitar vazamento da resposta durante o treinamento.
  ignorar <- c(COLUNA_ALVO)
  if (!is.null(COLUNA_ID)) ignorar <- c(ignorar, COLUNA_ID)
  colunas_x <- setdiff(names(base), ignorar)

  # Monta uma tabela final com atributos e alvo.
  # O alvo e renomeado para "classe" porque os modelos R usam essa coluna na formula.
  dados <- base[, c(colunas_x, COLUNA_ALVO)]
  names(dados)[names(dados) == COLUNA_ALVO] <- "classe"
  dados$classe <- factor(as.character(dados$classe))

  # set.seed usa RANDOM_SEED para repetir o mesmo sorteio de treino/teste.
  set.seed(RANDOM_SEED)
  treino_idx <- c()

  # A divisao e feita classe por classe para manter proporcao parecida de sim/nao.
  # Esse cuidado e relevante porque inadimplentes geralmente sao minoria na base.
  for (classe in unique(dados$classe)) {
    idx <- which(dados$classe == classe)
    n_treino <- floor(length(idx) * (1 - TAMANHO_TESTE))
    treino_idx <- c(treino_idx, sample(idx, n_treino))
  }
  teste_idx <- setdiff(seq_len(nrow(dados)), treino_idx)

  # Registros sorteados vao para treino; o restante vai para teste.
  treino <- dados[treino_idx, , drop = FALSE]
  teste <- dados[teste_idx, , drop = FALSE]

  # Cada coluna explicativa precisa estar sem valor ausente antes do modelo treinar.
  for (coluna in colunas_x) {
    if (is.numeric(treino[[coluna]])) {
      # Numericas ausentes recebem mediana calculada no treino.
      med <- median(treino[[coluna]], na.rm = TRUE)
      if (is.na(med)) med <- 0
      treino[[coluna]][is.na(treino[[coluna]])] <- med
      teste[[coluna]][is.na(teste[[coluna]])] <- med

      # A media e o desvio sao calculados so no treino.
      # Depois sao aplicados no treino e no teste para evitar vazamento de dados.
      media <- mean(treino[[coluna]])
      desvio <- sd(treino[[coluna]])
      if (is.na(desvio) || desvio == 0) desvio <- 1
      # Padronizacao coloca numeros em escala parecida.
      treino[[coluna]] <- (treino[[coluna]] - media) / desvio
      teste[[coluna]] <- (teste[[coluna]] - media) / desvio
    } else {
      # Categoricas ausentes recebem a moda e viram factor.
      m <- moda(treino[[coluna]])
      treino[[coluna]][is.na(treino[[coluna]]) | treino[[coluna]] == ""] <- m
      teste[[coluna]][is.na(teste[[coluna]]) | teste[[coluna]] == ""] <- m

      # Os niveis de factor precisam ser iguais no treino e no teste.
      niveis <- unique(c(treino[[coluna]], teste[[coluna]]))
      treino[[coluna]] <- factor(treino[[coluna]], levels = niveis)
      teste[[coluna]] <- factor(teste[[coluna]], levels = niveis)
    }
  }

  list(treino = treino, teste = teste, colunas_x = colunas_x)
}

safe_div <- function(a, b) ifelse(b == 0, 0, a / b)

calcular_metricas <- function(real, previsto, prob_positiva, tempo, nome_modelo, titulo_roc, arquivo_roc) {
  # real: classes verdadeiras do conjunto de teste.
  # previsto: classes previstas pelo modelo.
  # prob_positiva: probabilidade de ser inadimplente, usada para AUC/ROC.

  niveis <- levels(real)
  # Define qual classe sera tratada como positiva nas metricas.
  positivo <- if (CLASSE_POSITIVA %in% niveis) CLASSE_POSITIVA else niveis[length(niveis)]
  negativo <- setdiff(niveis, positivo)[1]

  # Matriz de confusao: TN, FP, FN e TP.
  cm <- table(
    real = factor(real, levels = c(negativo, positivo)),
    previsto = factor(previsto, levels = c(negativo, positivo))
  )

  tn <- cm[negativo, negativo]
  fp <- cm[negativo, positivo]
  fn <- cm[positivo, negativo]
  tp <- cm[positivo, positivo]

  # Precisao: dos previstos como sim, quantos eram sim de verdade.
  precisao <- safe_div(tp, tp + fp)

  # Revocacao: dos sim reais, quantos o modelo conseguiu encontrar.
  revocacao <- safe_div(tp, tp + fn)

  # F1-score resume o equilibrio entre precisao e revocacao.
  f1 <- ifelse(precisao + revocacao == 0, 0, 2 * precisao * revocacao / (precisao + revocacao))

  # A curva ROC e a AUC usam a probabilidade da classe positiva.
  resultado_roc <- salvar_curva_roc(real, prob_positiva, negativo, positivo, titulo_roc, arquivo_roc)

  data.frame(
    modelo = nome_modelo,
    tn = tn,
    fp = fp,
    fn = fn,
    tp = tp,
    acuracia = mean(real == previsto), # percentual geral de acertos
    precisao = precisao,               # acerto entre os previstos como sim
    revocacao = revocacao,             # quanto dos sim reais foi encontrado
    f1_score = f1,                     # equilibrio entre precisao e revocacao
    auc_roc = resultado_roc$auc,        # capacidade de separar as classes
    arquivo_roc = resultado_roc$arquivo_roc, # caminho do grafico salvo
    tempo_segundos = tempo              # tempo gasto para treinar o modelo
  )
}

salvar_metricas <- function(metricas, saida) {
  pasta_modelo <- dirname(saida)

  # Cria a pasta do modelo se ela ainda nao existir.
  dir.create(pasta_modelo, showWarnings = FALSE, recursive = TRUE)

  # Salva a tabela completa do modelo.
  write.csv(metricas, saida, row.names = FALSE)

  # Salva a matriz de confusao separada.
  matriz_confusao <- metricas[, c("tn", "fp", "fn", "tp"), drop = FALSE]
  write.csv(matriz_confusao, file.path(pasta_modelo, "matriz_confusao.csv"), row.names = FALSE)

  # Salva cada metrica em um arquivo proprio.
  pasta_individuais <- file.path(pasta_modelo, "metricas_individuais")
  dir.create(pasta_individuais, showWarnings = FALSE, recursive = TRUE)
  for (coluna in c("acuracia", "precisao", "revocacao", "f1_score", "auc_roc", "tempo_segundos")) {
    write.csv(metricas[, c("modelo", coluna), drop = FALSE], file.path(pasta_individuais, paste0(coluna, ".csv")), row.names = FALSE)
  }

  # Exibe a tabela no console para verificacao imediata dos resultados.
  print(metricas)
  cat("Arquivo gerado:", saida, "\n")
}
