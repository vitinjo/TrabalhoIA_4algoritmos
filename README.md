# Trabalho de Ciencia de Dados - Inadimplencia de Credito

Projeto enxuto para estudo de classificacao de inadimplencia usando a base
Default of Credit Card Clients, da UCI Machine Learning Repository.

O material principal esta nos cadernos Jupyter e nas bases CSV, em uma estrutura
simples para abrir, executar e revisar.

Fonte oficial: <https://archive.ics.uci.edu/dataset/350/default+of+credit+card+clients>  
DOI: <https://doi.org/10.24432/C55S3H>

## Estrutura

```text
trabalho_credito_default_portatil/
+-- 01_Cadernos/
|   +-- 01_Limpeza/limpeza_dos_dados.ipynb
|   +-- 02_Python/trabalho_credito_default_python.ipynb
|   +-- 03_R/trabalho_credito_default_R.ipynb
+-- 02_Codigos/
|   +-- Python/
|   +-- R/
+-- 03_Dados/
|   +-- default_credit_card_clients.csv
|   +-- base_limpa_credito.csv
|   +-- referencias_base_credito.txt
+-- 04_Resultados/
|   +-- Limpeza/
|   +-- Python/
|   +-- R/
|   +-- 00_comparativo_todos/
+-- README.md
```

A pasta `02_Codigos` foi mantida porque os cadernos importam essas rotinas de
apoio para carregar dados, treinar modelos e calcular metricas.

## Configuracao Do Experimento

Os parametros principais ficam centralizados em:

```text
02_Codigos/Python/configuracoes.py
02_Codigos/R/configuracoes.R
```

Valores usados neste projeto:

- `RANDOM_SEED = 1` no Python e `RANDOM_SEED <- 1` no R;
- `TAMANHO_TESTE = 0.25` no Python e `TAMANHO_TESTE <- 0.25` no R;
- divisao dos dados: 75% para treino e 25% para teste;
- coluna alvo: `inadimplente`;
- classe positiva: `sim`.

Modelos comparados:

- Naive Bayes;
- Arvore de Decisao;
- Random Forest;
- Redes Neurais.

## Bases

- `03_Dados/default_credit_card_clients.csv`: base principal, mantida como
  entrada original/pura do projeto.
- `03_Dados/base_limpa_credito.csv`: base limpa completa, com os mesmos 30.000
  registros e 24 colunas, sem a coluna `id`.
- `03_Dados/referencias_base_credito.txt`: fonte e descricao resumida da base.

Na base limpa:

- a coluna `id` foi removida, pois identifica o cliente e nao deve ser usada
  como atributo explicativo;
- escolaridade fora dos codigos 1, 2, 3 e 4 foi agrupada em 4;
- estado civil fora dos codigos 1, 2 e 3 foi agrupado em 3;
- sexo fora dos codigos 1 e 2 foi tratado como ausente;
- idade menor ou igual a zero foi tratada como ausente;
- limite de credito menor ou igual a zero foi tratado como ausente.

## Cadernos

Execute os cadernos nesta ordem:

```text
01_Cadernos/01_Limpeza/limpeza_dos_dados.ipynb
01_Cadernos/02_Python/trabalho_credito_default_python.ipynb
01_Cadernos/03_R/trabalho_credito_default_R.ipynb
```

O caderno de limpeza documenta a preparacao dos dados. Os cadernos de Python e
R comparam modelos de classificacao para prever a variavel `inadimplente`.

## Explicacao Detalhada Dos Codigos

Esta secao explica o papel de cada caderno e de cada arquivo de codigo do
projeto. A ideia e mostrar nao apenas "o que roda", mas tambem "por que existe"
cada parte.

### Fluxo Geral

O fluxo do trabalho e:

1. carregar a base de cartao de credito;
2. limpar codigos inconsistentes;
3. separar atributos explicativos e variavel alvo;
4. dividir a base em treino e teste;
5. treinar quatro modelos de classificacao;
6. calcular metricas;
7. salvar os resultados em pastas separadas;
8. comparar os modelos.

As duas linguagens, Python e R, seguem a mesma logica para que a comparacao seja
mais justa.

### Caderno `01_Cadernos/01_Limpeza/limpeza_dos_dados.ipynb`

Este caderno mostra a preparacao inicial da base.

O que ele faz:

- localiza automaticamente a pasta principal do projeto;
- importa as configuracoes e funcoes comuns do Python;
- le a base `03_Dados/default_credit_card_clients.csv`;
- aplica as regras de limpeza usadas no trabalho;
- salva a base limpa em `03_Dados/base_limpa_credito.csv`;
- gera arquivos auxiliares em `04_Resultados/Limpeza/`.

Regras de limpeza aplicadas:

- valores invalidos de `escolaridade` sao agrupados como 4, que representa
  "outros";
- valores invalidos de `estado_civil` sao agrupados como 3, que representa
  "outros";
- valores invalidos de `sexo` viram ausentes;
- `idade` menor ou igual a zero vira ausente;
- `limite_credito` menor ou igual a zero vira ausente.

Esse caderno e importante porque documenta para o professor como a base foi
preparada antes da modelagem.

### Caderno `01_Cadernos/02_Python/trabalho_credito_default_python.ipynb`

Este caderno executa e apresenta a modelagem em Python.

O que ele faz:

- localiza a raiz do projeto;
- entra na pasta `02_Codigos/Python`;
- importa as configuracoes do experimento;
- executa os quatro scripts Python de modelagem;
- le as metricas geradas por cada script;
- organiza os resultados em pastas separadas por modelo;
- gera o comparativo geral dos modelos Python.

Os modelos rodados nesse caderno sao:

- Naive Bayes;
- Arvore de Decisao;
- Random Forest;
- Redes Neurais.

### Caderno `01_Cadernos/03_R/trabalho_credito_default_R.ipynb`

Este caderno executa e apresenta a modelagem em R.

O que ele faz:

- localiza a raiz do projeto;
- entra na pasta `02_Codigos/R`;
- carrega `configuracoes.R` e `comum.R`;
- executa os quatro scripts R de modelagem;
- le as metricas de cada modelo;
- organiza os resultados em pastas separadas por modelo;
- gera o comparativo geral dos modelos R.

Ele tem a mesma finalidade do caderno Python, mas usando bibliotecas e sintaxe
da linguagem R.

## Explicacao Dos Arquivos Python

### `02_Codigos/Python/configuracoes.py`

Este arquivo centraliza os parametros do experimento em Python. Ele evita que o
mesmo valor precise ser repetido em varios scripts.

Principais variaveis:

- `RAIZ_PROJETO`: identifica a pasta principal do projeto;
- `BASE_CSV`: aponta para `03_Dados/default_credit_card_clients.csv`;
- `PASTA_RESULTADOS`: aponta para `04_Resultados/Python`;
- `COLUNA_ALVO`: define a coluna que sera prevista, neste caso
  `inadimplente`;
- `COLUNA_ID`: define a coluna `id`, que nao entra no treinamento;
- `CLASSE_POSITIVA`: define `sim` como a classe positiva;
- `COLUNAS_REMOVER`: lista opcional para remover colunas extras;
- `RANDOM_SEED`: valor 1, usado para repetir os sorteios e resultados;
- `TAMANHO_TESTE`: valor 0.25, ou seja, 25% teste e 75% treino.

Se o professor perguntar onde muda a divisao treino/teste, e neste arquivo.

### `02_Codigos/Python/comum.py`

Este e o arquivo principal de apoio em Python. Ele guarda as funcoes usadas por
todos os modelos, evitando repeticao de codigo.

#### Funcao `carregar_dados()`

Responsavel por ler e preparar a base antes da divisao treino/teste.

O que ela faz:

- le o CSV definido em `BASE_CSV`;
- corrige codigos invalidos de escolaridade, estado civil, sexo, idade e limite
  de credito;
- remove colunas indicadas em `COLUNAS_REMOVER`, se houver;
- separa os atributos explicativos, chamados de `X`;
- separa a variavel alvo, chamada de `y`;
- remove `id` e `inadimplente` dos atributos para evitar vazamento da resposta;
- transforma as classes `sim` e `nao` em numeros com `LabelEncoder`.

Essa etapa garante que o modelo nao treine usando a propria resposta como
entrada.

#### Funcao `criar_preprocessador(x)`

Responsavel por preparar os atributos antes do treinamento.

O que ela faz:

- identifica colunas numericas;
- identifica colunas categoricas;
- para colunas numericas, preenche valores ausentes com a mediana;
- para colunas numericas, aplica `StandardScaler` para padronizar escala;
- para colunas categoricas, preenche ausentes com o valor mais frequente;
- para colunas categoricas, aplica `OneHotEncoder`;
- usa `ColumnTransformer` para juntar os tratamentos em um unico objeto.

Essa funcao e importante porque modelos como redes neurais funcionam melhor com
variaveis numericas padronizadas.

#### Funcao `dividir_treino_teste(x, y)`

Responsavel por separar a base em treino e teste.

O que ela faz:

- usa `train_test_split`;
- aplica `test_size=TAMANHO_TESTE`;
- usa `random_state=RANDOM_SEED`;
- usa `stratify=y` quando possivel.

O `stratify` mantem proporcao parecida de inadimplentes e nao inadimplentes no
treino e no teste. Isso e importante porque a classe `sim` costuma ser menor.

#### Funcao `calcular_metricas(...)`

Responsavel por comparar previsoes com valores reais.

Metricas calculadas:

- `tn`: verdadeiros negativos;
- `fp`: falsos positivos;
- `fn`: falsos negativos;
- `tp`: verdadeiros positivos;
- `acuracia`: percentual geral de acertos;
- `precisao`: entre os previstos como inadimplentes, quantos eram de fato
  inadimplentes;
- `revocacao`: entre os inadimplentes reais, quantos o modelo encontrou;
- `f1_score`: equilibrio entre precisao e revocacao;
- `auc_roc`: capacidade de separacao das classes;
- `tempo_segundos`: tempo de treinamento.

Tambem chama a funcao de grafico para salvar a curva ROC.

#### Funcao `executar_modelo(...)`

Responsavel por executar o fluxo completo de um modelo.

Ordem das etapas:

1. carrega os dados;
2. divide treino e teste;
3. monta um `Pipeline` com preprocessamento e algoritmo;
4. treina o modelo;
5. gera previsoes;
6. gera probabilidades;
7. calcula metricas;
8. salva os resultados.

Arquivos salvos por essa funcao:

- `metricas_completas.csv`;
- `matriz_confusao.csv`;
- `roc.png`;
- arquivos dentro de `metricas_individuais/`.

### `02_Codigos/Python/graficos.py`

Este arquivo cuida apenas da curva ROC dos modelos Python.

Funcoes principais:

- `caminho_relativo_projeto(caminho)`: transforma caminhos absolutos em caminhos
  relativos ao projeto, deixando os CSVs mais limpos;
- `salvar_curva_roc(...)`: calcula os pontos da curva ROC e salva o grafico em
  PNG.

A curva ROC mostra a relacao entre taxa de falsos positivos e taxa de
verdadeiros positivos. A AUC resume essa curva em um unico numero.

### `02_Codigos/Python/01_naive_bayes.py`

Executa o algoritmo Naive Bayes em Python.

O que o script faz:

- importa `GaussianNB`;
- chama `executar_modelo()`;
- define o nome do modelo como `Python - Naive Bayes`;
- salva os resultados em `04_Resultados/Python/01_naive_bayes/`.

Caracteristica do modelo:

- e simples e rapido;
- usa probabilidades;
- serve como modelo de referencia para comparacao.

### `02_Codigos/Python/02_arvore_decisao.py`

Executa Arvore de Decisao em Python.

O que o script faz:

- importa `DecisionTreeClassifier`;
- usa `random_state=RANDOM_SEED`;
- usa `min_samples_split=20`;
- chama `executar_modelo()`;
- salva os resultados em `04_Resultados/Python/02_arvore_decisao/`.

Caracteristica do modelo:

- cria regras de decisao;
- e mais interpretavel;
- pode sofrer overfitting, por isso foi usado `min_samples_split=20`.

### `02_Codigos/Python/03_random_forest.py`

Executa Random Forest em Python.

O que o script faz:

- importa `RandomForestClassifier`;
- usa `n_estimators=200`, ou seja, 200 arvores;
- usa `random_state=RANDOM_SEED`;
- usa `n_jobs=-1` para aproveitar os nucleos do computador;
- chama `executar_modelo()`;
- salva os resultados em `04_Resultados/Python/03_random_forest/`.

Caracteristica do modelo:

- combina varias arvores;
- costuma ser mais estavel que uma arvore unica;
- reduz a variancia do modelo.

### `02_Codigos/Python/04_redes_neurais.py`

Executa Redes Neurais em Python.

O que o script faz:

- importa `MLPClassifier`;
- usa uma camada oculta com 8 neuronios;
- usa ativacao `relu`;
- usa `max_iter=500`;
- usa `random_state=RANDOM_SEED`;
- ignora avisos de convergencia que nao interrompem a execucao;
- chama `executar_modelo()`;
- salva os resultados em `04_Resultados/Python/04_redes_neurais/`.

Caracteristica do modelo:

- aprende padroes por ajuste de pesos;
- depende bastante de escala dos dados;
- por isso o preprocessamento com `StandardScaler` e relevante.

### `02_Codigos/Python/requirements.txt`

Lista as bibliotecas Python necessarias para executar o projeto.

Bibliotecas principais:

- `pandas`: leitura e manipulacao de tabelas;
- `numpy`: operacoes numericas e valores ausentes;
- `matplotlib`: graficos;
- `scikit-learn`: modelos, metricas, pipeline e preprocessamento;
- `notebook` e `jupyterlab`: abertura dos cadernos;
- `ipykernel`, `jupyter_client` e `nbformat`: suporte aos notebooks.

## Explicacao Dos Arquivos R

### `02_Codigos/R/configuracoes.R`

Este arquivo centraliza os parametros do experimento em R.

Principais objetos:

- `encontrar_raiz_projeto()`: procura automaticamente a pasta principal do
  projeto;
- `RAIZ_PROJETO`: guarda a pasta raiz encontrada;
- `BASE_CSV`: aponta para a base principal;
- `PASTA_RESULTADOS`: aponta para `04_Resultados/R`;
- `COLUNA_ALVO`: define `inadimplente`;
- `COLUNA_ID`: define `id`;
- `CLASSE_POSITIVA`: define `sim`;
- `COLUNAS_REMOVER`: vetor opcional para retirar colunas;
- `RANDOM_SEED`: valor 1;
- `TAMANHO_TESTE`: valor 0.25.

Ele cumpre a mesma funcao do `configuracoes.py`, mas para os scripts R.

### `02_Codigos/R/comum.R`

Este e o principal arquivo de apoio da parte R. Ele evita que cada modelo tenha
que repetir as mesmas etapas.

#### Funcao `moda(x)`

Calcula o valor mais frequente de uma coluna.

Uso no projeto:

- preencher valores ausentes em colunas categoricas;
- garantir que o treino e o teste nao tenham campos vazios nessas colunas.

#### Funcao `preparar_dados()`

Responsavel por ler, limpar e dividir a base em R.

O que ela faz:

- le a base definida em `BASE_CSV`;
- corrige codigos invalidos de escolaridade, estado civil, sexo, idade e limite
  de credito;
- remove colunas configuradas em `COLUNAS_REMOVER`;
- remove `id` dos atributos explicativos;
- renomeia a coluna alvo para `classe`, facilitando o uso das formulas em R;
- transforma a classe em `factor`;
- divide a base em treino e teste respeitando as classes;
- preenche valores ausentes;
- padroniza colunas numericas usando media e desvio do treino.

Essa funcao prepara os dados para todos os modelos R.

#### Funcao `safe_div(a, b)`

Faz divisao protegida.

Uso no projeto:

- evita erro quando o denominador e zero;
- se o denominador for zero, retorna 0.

Isso e util em metricas como precisao e revocacao.

#### Funcao `calcular_metricas(...)`

Calcula as metricas dos modelos R.

Metricas calculadas:

- matriz de confusao;
- `tn`, `fp`, `fn`, `tp`;
- acuracia;
- precisao;
- revocacao;
- F1-score;
- AUC ROC;
- tempo de treinamento.

Tambem chama `salvar_curva_roc()` para criar o grafico ROC.

#### Funcao `salvar_metricas(metricas, saida)`

Salva os resultados R em arquivos.

Arquivos gerados:

- `metricas_completas.csv`;
- `matriz_confusao.csv`;
- arquivos individuais de metricas em `metricas_individuais/`.

Tambem imprime no console a tabela final de metricas.

### `02_Codigos/R/graficos.R`

Responsavel por gerar a curva ROC em R.

Funcao principal:

- `salvar_curva_roc(...)`: usa o pacote `pROC` para calcular ROC e AUC, desenha
  a curva e salva em PNG.

O arquivo tambem converte o caminho do grafico para um caminho relativo dentro
do projeto, deixando os resultados mais organizados.

### `02_Codigos/R/01_naive_bayes.R`

Executa Naive Bayes em R.

O que o script faz:

- verifica se os pacotes `e1071` e `pROC` estao instalados;
- carrega `comum.R`;
- prepara os dados;
- treina `e1071::naiveBayes`;
- gera previsoes de classe;
- gera probabilidades;
- calcula as metricas;
- salva os resultados em `04_Resultados/R/01_naive_bayes/`.

### `02_Codigos/R/02_arvore_decisao.R`

Executa Arvore de Decisao em R.

O que o script faz:

- verifica se os pacotes `rpart` e `pROC` estao instalados;
- carrega `comum.R`;
- prepara os dados;
- usa `set.seed(RANDOM_SEED)`;
- treina `rpart::rpart`;
- usa `method="class"` porque o problema e classificacao;
- usa `minsplit=20`;
- calcula metricas;
- salva os resultados em `04_Resultados/R/02_arvore_decisao/`.

### `02_Codigos/R/03_random_forest.R`

Executa Random Forest em R.

O que o script faz:

- verifica se os pacotes `randomForest` e `pROC` estao instalados;
- carrega `comum.R`;
- prepara os dados;
- usa `set.seed(RANDOM_SEED)`;
- treina `randomForest::randomForest`;
- usa `ntree=200`;
- gera classe prevista e probabilidades;
- calcula metricas;
- salva os resultados em `04_Resultados/R/03_random_forest/`.

### `02_Codigos/R/04_redes_neurais.R`

Executa Redes Neurais em R.

O que o script faz:

- verifica se os pacotes `nnet` e `pROC` estao instalados;
- carrega `comum.R`;
- prepara os dados;
- usa `set.seed(RANDOM_SEED)`;
- treina `nnet::nnet`;
- usa `size=8`, ou seja, 8 neuronios na camada oculta;
- usa `decay=0.001` como regularizacao;
- usa `maxit=500` como limite de iteracoes;
- ajusta o formato das probabilidades retornadas pelo modelo;
- calcula metricas;
- salva os resultados em `04_Resultados/R/04_redes_neurais/`.

## Como Explicar As Metricas

- `Acuracia`: percentual total de acertos.
- `Precisao`: entre os clientes previstos como inadimplentes, quantos eram
  realmente inadimplentes.
- `Revocacao`: entre os inadimplentes reais, quantos o modelo conseguiu
  encontrar.
- `F1-score`: equilibrio entre precisao e revocacao.
- `AUC ROC`: capacidade de separar as classes em varios pontos de corte.
- `TN`: real nao inadimplente e previsto como nao inadimplente.
- `FP`: real nao inadimplente, mas previsto como inadimplente.
- `FN`: real inadimplente, mas previsto como nao inadimplente.
- `TP`: real inadimplente e previsto como inadimplente.

## Resultados

Os resultados ficam organizados na pasta `04_Resultados`. Cada modelo tem sua
propria pasta, com metricas, matriz de confusao e graficos.

```text
04_Resultados/Limpeza/
|   +-- resumo_limpeza.csv
|   +-- amostra_base_original.csv
|   +-- amostra_base_limpa.csv
+-- Python/
|   +-- 00_comparativo_geral/
|   +-- 01_naive_bayes/
|   +-- 02_arvore_decisao/
|   +-- 03_random_forest/
|   +-- 04_redes_neurais/
+-- R/
|   +-- 00_comparativo_geral/
|   +-- 01_naive_bayes/
|   +-- 02_arvore_decisao/
|   +-- 03_random_forest/
|   +-- 04_redes_neurais/
+-- 00_comparativo_todos/
```

Dentro de cada pasta de modelo ficam:

- `metricas_completas.csv`;
- `matriz_confusao.csv`;
- `roc.png`;
- `metricas_individuais/`, com um CSV para cada metrica.

Os comparativos gerais ficam em:

- `04_Resultados/Python/00_comparativo_geral/`;
- `04_Resultados/R/00_comparativo_geral/`;
- `04_Resultados/00_comparativo_todos/`.

## Como Abrir

Instale as bibliotecas Python:

```cmd
python -m pip install -r 02_Codigos\Python\requirements.txt
```

Depois abra o Jupyter na pasta do projeto:

```cmd
python -m notebook
```

Para o caderno R, instale o R e os pacotes usados no projeto:

```r
install.packages(c("e1071", "pROC", "randomForest", "rpart", "nnet", "IRkernel", "IRdisplay"))
IRkernel::installspec(name = "r-ciencia-dados-malvezzi", displayname = "R - Ciencia de Dados Malvezzi")
```

## Como Rodar

### Jeito Mais Facil No Windows

Os cadernos/notebooks devem ser abertos e executados manualmente, na ordem:

```text
01_Cadernos\01_Limpeza\limpeza_dos_dados.ipynb
01_Cadernos\02_Python\trabalho_credito_default_python.ipynb
01_Cadernos\03_R\trabalho_credito_default_R.ipynb
```

Antes de rodar manualmente, use este arquivo da raiz do projeto apenas para
preparar o ambiente:

```cmd
PREPARAR_AMBIENTE.bat
```

Esse arquivo:

- procura o Python automaticamente;
- instala/verifica os pacotes Python necessarios;
- procura o `Rscript.exe` automaticamente;
- instala/verifica os pacotes R necessarios;
- registra o kernel do R para os cadernos.

Ele nao executa modelos e nao executa notebooks. Se preferir, basta dar duplo
clique em `PREPARAR_AMBIENTE.bat`.

### Alternativa Pelo Terminal

```cmd
python 02_Codigos\Python\executar_todos.py
Rscript 02_Codigos\R\executar_todos.R
```

Use esses comandos apenas se quiser rodar os modelos manualmente pelo terminal,
depois que o ambiente estiver preparado.

### Observacao Para Rodar Em Outro Computador

Se for executar pelo console do R com `source()`, prefira usar barra normal `/`
ou duas barras invertidas `\\` no caminho:

```r
source("C:/Users/Gustavo/OneDrive - Sitelbra/Documentos/TrabalhoIA_versao/02_Codigos/R/01_naive_bayes.R")
```

Os scripts R foram ajustados para localizar `configuracoes.R`, `comum.R` e
`graficos.R` pela pasta do proprio arquivo, mesmo quando forem chamados por
caminho completo em outro computador.

## Observacao

Se os cadernos ou scripts forem executados novamente, os arquivos em
`04_Resultados` serao atualizados.

O projeto nao possui arquivos HTML, PDF ou PPTX. O material foi mantido em
cadernos, codigos, bases CSV, resultados e README.
