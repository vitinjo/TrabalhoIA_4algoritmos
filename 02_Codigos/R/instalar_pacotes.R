# Instala apenas os pacotes necessarios para rodar os scripts R do projeto.
# Este arquivo e chamado automaticamente por RODAR_MODELOS_R.bat.

options(repos = c(CRAN = "https://cloud.r-project.org"))

pacotes <- c("e1071", "pROC", "randomForest", "rpart", "nnet", "IRkernel", "IRdisplay")
instalados <- rownames(installed.packages())
faltantes <- setdiff(pacotes, instalados)

if (length(faltantes) > 0) {
  cat("Pacotes ausentes:", paste(faltantes, collapse = ", "), "\n")
  install.packages(faltantes, dependencies = TRUE)
} else {
  cat("Todos os pacotes R necessarios ja estao instalados.\n")
}

faltantes_depois <- setdiff(pacotes, rownames(installed.packages()))
if (length(faltantes_depois) > 0) {
  stop(paste("Nao foi possivel instalar:", paste(faltantes_depois, collapse = ", ")))
}

IRkernel::installspec(
  name = "r-ciencia-dados-malvezzi",
  displayname = "R - Ciencia de Dados Malvezzi",
  user = TRUE
)

cat("Pacotes R e kernel do R prontos para uso.\n")
