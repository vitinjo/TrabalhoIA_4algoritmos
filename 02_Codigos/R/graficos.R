# Funcoes separadas para gerar graficos dos modelos.
#
# Os algoritmos calculam probabilidades e metricas.
# Este arquivo apenas transforma esses dados em imagem PNG da curva ROC.

salvar_curva_roc <- function(real, prob_positiva, negativo, positivo, titulo, arquivo_roc) {
  # Garante que a pasta relatorios exista antes de salvar o PNG.
  dir.create(dirname(arquivo_roc), showWarnings = FALSE, recursive = TRUE)

  # pROC::roc calcula a curva ROC usando a classe negativa e a positiva.
  roc_obj <- pROC::roc(real, prob_positiva, levels = c(negativo, positivo), direction = "<", quiet = TRUE)

  # AUC resume numericamente a curva ROC.
  auc <- as.numeric(pROC::auc(roc_obj))

  # Abre um arquivo PNG onde o grafico sera desenhado.
  png(arquivo_roc, width = 900, height = 650)

  # Desenha a curva principal do modelo.
  plot(roc_obj, main = titulo, col = "#2563EB", lwd = 2)

  # Linha pontilhada: referencia de classificacao aleatoria.
  abline(a = 0, b = 1, lty = 2, col = "gray")

  # Mostra a AUC na legenda.
  legend("bottomright", legend = paste0("AUC = ", round(auc, 3)), bty = "n")

  # Fecha o arquivo PNG e salva a imagem.
  dev.off()

  arquivo_normalizado <- normalizePath(arquivo_roc, winslash = "/", mustWork = FALSE)
  raiz_normalizada <- normalizePath(RAIZ_PROJETO, winslash = "/", mustWork = TRUE)
  prefixo_raiz <- paste0(raiz_normalizada, "/")

  arquivo_exibicao <- if (startsWith(arquivo_normalizado, prefixo_raiz)) {
    substring(arquivo_normalizado, nchar(prefixo_raiz) + 1)
  } else {
    arquivo_roc
  }

  list(arquivo_roc = arquivo_exibicao, auc = auc)
}
