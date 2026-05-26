# Executa todos os modelos R do projeto em sequencia.
# Pode ser chamado por Rscript, pelo RStudio ou pelo arquivo RODAR_MODELOS_R.bat.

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
setwd(PASTA_SCRIPT_R)

scripts <- c(
  "01_naive_bayes.R",
  "02_arvore_decisao.R",
  "03_random_forest.R",
  "04_redes_neurais.R"
)

for (script in scripts) {
  cat("\n===============================================\n")
  cat("Executando:", script, "\n")
  cat("===============================================\n")
  source(file.path(PASTA_SCRIPT_R, script), encoding = "UTF-8")
}

cat("\nTodos os modelos R foram executados.\n")
cat("Resultados em: 04_Resultados/R\n")
