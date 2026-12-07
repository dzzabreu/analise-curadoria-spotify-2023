# Análise de Desempenho Spotify 2023: Impacto da Curadoria Editorial e Padrões de Sucesso

> **Ficha Técnica — Performance de Curadoria (Spotify 2023)**  
> Diagnóstico analítico desenvolvido para avaliar o retorno da curadoria humana de playlists, identificar sinais precoces multiplataforma e mapear padrões de catálogo para tomada de decisão executiva.

![BigQuery](https://img.shields.io/badge/Google_BigQuery-4285F4?style=flat&logo=googlebigquery&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-003B57?style=flat&logo=postgresql&logoColor=white)
![Looker Studio](https://img.shields.io/badge/Looker_Studio-4285F4?style=flat&logo=google&logoColor=white)
![Google Sheets](https://img.shields.io/badge/Google_Sheets-34A853?style=flat&logo=googlesheets&logoColor=white)

---

## 📑 Sumário

- [1. Objetivo](#-1-objetivo)
- [2. Equipe e Stakeholders](#-2-equipe-e-stakeholders)
- [3. Ferramentas e Tecnologias](#-3-ferramentas-e-tecnologias)
- [4. Contexto e Volume de Dados](#-4-contexto-e-volume-de-dados)
- [5. Processamento e Análises](#-5-processamento-e-análises)
- [6. Resultados e Conclusões](#-6-resultados-e-conclusões)
- [7. Limitações e Próximos Passos](#-7-limitações-e-próximos-passos)
- [8. Estrutura do Repositório](#-8-estrutura-do-repositório)
- [9. Links e Materiais de Interesse](#-9-links-e-materiais-de-interesse)

---

## 🎯 1. Objetivo

### Problema de Negócio
Diante da revisão orçamentária para o próximo trimestre e da variação nos resultados de *streams* entre lançamentos, a diretoria questiona se o investimento no time de curadoria humana de playlists gera retorno real ou se o sucesso das músicas depende apenas de sorte e tendências de mercado.

### Objetivo Principal
Fornecer um diagnóstico baseado em dados para a VP de Produto (**Marina Costa**) apresentar ao comitê executivo, respondendo a três perguntas prioritárias:

1. **Valor da curadoria:** A presença em playlists e rankings (*charts*) do Spotify está associada a um maior volume de *streams*?
2. **Sinais precoces:** O desempenho em plataformas concorrentes (Apple Music, Deezer e Shazam) ajuda o time editorial a priorizar apostas com mais confiança?
3. **Padrões de catálogo e lançamento:** Características da música (gênero, país, número de artistas) e época de lançamento influenciam os resultados e devem orientar a curadoria?

---

## 👥 2. Equipe e Stakeholders

- **Formato:** Desenvolvimento individual.
- **Autora:** **Andrezza Abreu de Magalhães** — Analista de Dados Júnior.
- **Responsabilidades:** Levantamento de requisitos a partir do briefing corporativo, auditoria e limpeza de dados em SQL, modelagem de *views*, exploração estatística e visual, interpretação de negócio e construção do dashboard executivo.
- **Stakeholders do projeto:** Marina Costa (VP de Produto), Bianca Ferraz (Head de Analytics) e Rafael Tenório (Head de Curadoria Editorial).

---

## 🛠️ 3. Ferramentas e Tecnologias

| Ferramenta / Tecnologia | Finalidade no Projeto |
| :--- | :--- |
| **Google Sheets** | Revisão inicial das planilhas e preparação das tabelas antes da carga na nuvem |
| **Google BigQuery (Sandbox)** | Armazenamento dos dados no projeto `analise-spotify-513020` (dataset `spotify`), auditoria de qualidade e consolidação em *views* |
| **SQL** | Identificação e tratamento de nulos, duplicatas, padronização de categorias, tratamento de erros numéricos, junção de tabelas (`LEFT JOIN`) e cálculo de correlação (`CORR`) |
| **Looker Studio** | Exploração visual por meio de tabelas dinâmicas e gráficos, além da criação do dashboard executivo interativo |
| **IA Generativa** | Apoio na estruturação inicial do briefing a partir da troca de e-mails corporativos (Meta 0) |

---

## 📊 4. Contexto e Volume de Dados

- **Origem e natureza dos dados:** Conjunto de dados do catálogo das músicas mais populares no Spotify em **2023**, acompanhado de métricas de presença em plataformas concorrentes (Apple Music, Deezer e Shazam).
- **Período analisado:** Catálogo de desempenho de **2023**, contemplando faixas lançadas originalmente entre **1942 e 2023**.

### Arquitetura das Tabelas e Views

| Base / Camada | Tabelas / Views | Variáveis | Registros |
| :--- | :--- | :---: | :---: |
| **Dados Brutos (Spotify)** | `track_in_spotify_ativa_BR` | 12 | 843 |
| **Dados Brutos (Concorrentes)** | `track_in_competition_ativa_BR` | 6 | 953 |
| **Camada Limpa (Spotify)** | `vw_spotify_limpa` | 12 | 835 |
| **Camada Limpa (Concorrentes)** | `vw_competition_limpa` | 6 | 952 |
| **Base Final Consolidada** | `vw_spotify_unificada` | 17 | 835 |

---

## ⚙️ 5. Processamento e Análises

### 5.1 Limpeza e Transformação dos Dados (BigQuery / SQL)
Todas as regras de limpeza foram consolidadas em duas *views* intermediárias antes do cruzamento final para garantir integridade e evitar distorções nas métricas:

- **Tratamento de nulos explícitos:** Preenchimento de 1 valor nulo em `main_music_genre` e 1 em `main_country` (faixa *Style*, Taylor Swift) com `'Desconhecido'` via `COALESCE`/`CASE WHEN`. Os valores ausentes em `in_spotify_charts` (4 registros) e `in_shazam_charts` (50 registros) foram mantidos como `NULL` para não interferir nos cálculos de ranking.
- **Correção de tipagem e nulos ocultos (`SAFE_CAST`):** Na tabela de concorrentes, foi removido 1 registro com `track_id = "0:00"`, permitindo converter a chave para número inteiro (`INT64`). Na tabela do Spotify, 1 registro corrompido em `in_spotify_playlists` (texto concatenado de atributos de áudio na faixa *Love Grows*, ID `4061483`) foi convertido em `NULL`.
- **Eliminação de duplicatas:** Remoção de 4 cópias 100% idênticas por `track_id` (`SELECT DISTINCT`) e deduplicação de 4 pares de músicas cadastradas duas vezes com IDs diferentes (como versões *Single* e *Álbum*), mantendo apenas a versão principal com maior volume de *streams* e playlists (`QUALIFY ROW_NUMBER()`). A tabela de concorrentes apresentou 0 duplicidades.
- **Padronização de categorias (`CASE WHEN`):** Unificação de 3 siglas de países (`'MX'` → `'Mexico'`, `'PR'` → `'Puerto Rico'` e `'USA'` → `'United States'`), consolidando de 41 para 38 países válidos (+ `'Desconhecido'`). Em gêneros, unificou-se `'Disco pop'` para `'Disco-pop'` e corrigiu-se 2 registros do Nirvana classificados por erro de importação como `'Main genre'` para `'Grunge'`, consolidando de 84 para 82 gêneros válidos (+ `'Desconhecido'`).
- **Tratamento de valores numéricos e *outliers*:** Conversão de 1 valor negativo impossível (`streams = -1` no ID `4061483`) para `NULL`. Os 13 megahits acima de 2,5 bilhões de *streams* (máximo de 3,70 bilhões) foram validados como sucessos reais e mantidos na base. Valores `0` nos rankings (`in_*_charts`) foram tratados como `"Fora dos Charts"`.
- **União das bases (`LEFT JOIN`):** Cruzamento de `vw_spotify_limpa` (esquerda) com `vw_competition_limpa` (direita) via `track_id`, resultando na `vw_spotify_unificada` com **835 linhas**, **100% de correspondência** e zero multiplicação de registros.

### 5.2 Técnicas de Análise e Indicadores Desenvolvidos
- **Indicadores principais (KPIs):** Total de Músicas (`COUNT_DISTINCT(track_id)`), Total de Streams (`SUM`), Média de Streams por Faixa (`AVG`) e Média de Playlists no Spotify (`AVG`), além da dimensão calculada `Status nos Charts` (`Nos Charts` vs. `Fora dos Charts`).
- **Métodos aplicados:** Agrupamento em **tabelas dinâmicas** (por país e por gênero × número de artistas), **gráficos exploratórios** (barras, linhas e dispersão com linha de tendência) no Looker Studio e cálculo do **coeficiente de correlação de Pearson (`CORR()`)** no BigQuery.

---

## 📈 6. Resultados e Conclusões

### 6.1 Panorama Geral do Catálogo (KPIs)

| Indicador | Resultado Consolidado |
| :--- | :---: |
| **Total de Músicas Analisadas** | **835** |
| **Volume Total de Streams** | **447,8 bilhões** |
| **Média de Streams por Faixa** | **536,9 milhões** |
| **Média de Playlists no Spotify** | **5.560** |

![Dashboard Executivo](imagens/dashboard_executivo.jpg)

---

### 6.2 Fatos e Evidências Quantitativas

#### 1. Impacto das Playlists e Charts no Volume de Streams
- **Charts do Spotify:** Músicas presentes nos *charts* atingem média de **662,87 milhões de streams**, contra **372,75 milhões** das que ficam fora — um ganho médio de **+77,8%** (+290,1 milhões por faixa).

![Impacto dos Charts nos Streams](imagens/impacto_charts_streams.png)

- **Correlações estatísticas (`CORR`):**

| Relação Analisada | Coeficiente ($r$) | Força da Relação |
| :--- | :---: | :--- |
| **Playlists Spotify × Streams** | **0,7887** | Forte positiva |
| **Playlists Apple Music × Streams** | **0,7759** | Forte positiva |
| **Playlists Spotify × Playlists Apple Music** | **0,7118** | Forte positiva |
| **Playlists Deezer × Streams** | **0,5992** | Moderada positiva |
| **Charts Shazam × Streams** | **0,0181** | Praticamente nula |

- Visualmente, nos gráficos de dispersão, faixas acima de **15 mil playlists no Spotify** ou acima de **300 playlists na Apple Music** concentram-se de forma consistente nos maiores patamares de audiência (acima de 1 a 3,7 bilhões de *streams*).

| Playlists Spotify × Streams | Playlists Apple Music × Streams |
| :---: | :---: |
| ![Playlists Spotify x Streams](imagens/playlists_spotify_streams.png) | ![Playlists Apple x Streams](imagens/playlists_apple_streams.png) |

---

#### 2. Padrões de País, Gênero, Artistas e Sazonalidade

- **Desempenho por país (Top 5 em volume):**

| País | Qtd. Músicas | Média de Streams | Média de Playlists (Spotify) |
| :--- | :---: | :---: | :---: |
| **United States** | 361 | 561,2 milhões | 6.184 |
| **United Kingdom** | 106 | 824,6 milhões | 10.092 |
| **South Korea** | 65 | 256,4 milhões | 908 |
| **Canada** | 64 | 624,8 milhões | 5.965 |
| **Puerto Rico** | 50 | 558,4 milhões | 3.762 |

- **Gêneros musicais:** O **Pop** lidera com **152 faixas (18,2%)**, seguido por **Heavy metal (94)**, **Reggaeton (74)**, **K-pop (57)** e **R&B (55)**. A soma de subgêneros menores (**Outros**) reúne **307 faixas (36,8%)**.
- **Colaborações:** Predominam lançamentos **solo (533 faixas — 63,8%)**, seguidos por **duplas (208 faixas — 24,9%)**; parcerias com 3 ou mais artistas somam **94 faixas (11,3%)**.
- **Sazonalidade mensal:** Os lançamentos de sucesso apresentam dois picos claros em **Janeiro (118 faixas)** e **Maio (109 faixas)** — totalizando **27,2%** do catálogo —, queda contínua até **Agosto (37 faixas)** e retomada gradual entre Outubro e Dezembro (63 a 73 faixas/mês).

| Top 10 Gêneros Musicais | Sazonalidade de Lançamentos por Mês |
| :---: | :---: |
| ![Top 10 Gêneros](imagens/top_generos_musicais.png) | ![Sazonalidade](imagens/sazonalidade_lancamentos.png) |

---

### 6.3 Interpretações de Negócio

> **Ressalva Metodológica (Correlação ≠ Causalidade):** Embora a relação entre playlists e *streams* seja forte ($r = 0,7887$), correlação não comprova causalidade isolada, pois playlists impulsionam a audiência ao mesmo tempo em que faixas com forte apelo orgânico atraem mais curadores.

- **A curadoria está fortemente ligada à escala:** A correlação positiva forte ($r = 0,7887$) entre playlists e *streams*, somada à superioridade de +77,8% nos *charts* e ao caso do Reino Unido (maior média de playlists e maior média de *streams*), oferece base sólida para sustentar o valor estratégico do time editorial.
- **Playlists concorrentes funcionam como radar antecipado:** O forte alinhamento entre Apple Music ($r = 0,7759$) e Deezer ($r = 0,5992$) com os *streams* no Spotify mostra que o sucesso tende a ser multiplataforma. Já o Shazam ($r = 0,0181$) mede buscas instantâneas do momento, não sendo um bom indicador linear de volume histórico acumulado.
- **Oportunidades no catálogo:** A alta participação de subgêneros (36,8% em "Outros") e o volume expressivo da Coreia do Sul (3º país em número de faixas, mas com média baixa de 908 playlists) apontam espaços relevantes ainda pouco explorados pela curadoria.

---

### 6.4 Recomendações Práticas

1. **Manter o investimento na curadoria com foco em eficiência:** Usar os resultados de correlação ($r = 0,7887$) e impacto em *charts* (+77,8%) para defender o orçamento editorial na revisão trimestral.
2. **Criar um alerta de monitoramento multiplataforma:** Acompanhar faixas que ganhem tração rápida em playlists da Apple Music e da Deezer para antecipar apostas editoriais no Spotify.
3. **Ajustar a estratégia de cobertura e calendário:** Ampliar testes editoriais em faixas da Coreia do Sul (mercado de alto volume e baixa presença atual em playlists), manter cobertura diversificada para subgêneros fora do Pop e planejar reforço editorial para os picos de Janeiro e Maio — além de aproveitar a menor concorrência em Agosto.

---

## 🔍 7. Limitações e Próximos Passos

### Limitações Identificadas
- **Ausência de dados financeiros:** A base não informa o custo ou o investimento editorial alocado por faixa, impedindo o cálculo direto do ROI financeiro.
- **Ausência de histórico diário (série temporal):** Os dados representam um retrato acumulado em 2023, sem evolução dia a dia após o lançamento, o que impede medir a velocidade exata de crescimento nos primeiros dias e comprovar causalidade (o que veio primeiro: a playlist ou os *streams*).
- **Assimetria nas métricas do Shazam:** A base traz apenas rankings (`in_shazam_charts`), sem contagem de playlists para o Shazam.
- **Dificuldades técnicas superadas durante o projeto:** Erros de importação misturando texto e número (como `0:00` e `BPM110...`), duplicatas de versões diferentes da mesma música e valores zerados em *charts* que exigiriam cuidado para não distorcer médias.

### Próximos Passos Sugeridos
- **Evolução da coleta com Engenharia de Dados:** Incorporar histórico diário/semanal de *streams* e data de entrada em cada playlist para realizar testes de impacto antes e depois da curadoria (causalidade).
- **Cruzamento financeiro:** Integrar custos operacionais do time editorial para calcular o retorno financeiro real (ROI) por gênero e mercado.
- **Aprofundamento estatístico:** Incluir a **mediana** de *streams* junto à média nas análises futuras para reduzir a influência dos 13 megahits extremos na leitura da faixa típica.

---

## 📂 8. Estrutura do Repositório

```text
analise-curadoria-spotify-2023/
├── README.md
├── sql/
│   ├── 01_auditoria_qualidade.sql
│   ├── 02_limpeza_e_views.sql
│   └── 03_analise_correlacao.sql
├── imagens/
│   ├── dashboard_executivo.jpg
│   ├── impacto_charts_streams.png
│   ├── playlists_spotify_streams.png
│   ├── playlists_apple_streams.png
│   ├── sazonalidade_lancamentos.png
│   ├── top_generos_musicais.png
│   ├── td1_panorama_pais.png
│   └── td2_genero_artistas.png
└── documentos/
    ├── Dashboard_Executivo.pdf
```

---

## 🔗 9. Links e Materiais de Interesse

- **Tabelas de origem (BigQuery):** [`track_in_spotify_ativa_BR`](https://docs.google.com/spreadsheets/d/1Wv7oF3y8vQvDTiS_p-kFi7fq6aosTdS4_3j4h4XflYo/edit?gid=725452862#gid=725452862) e [`track_in_competition_ativa_BR`](https://docs.google.com/spreadsheets/d/1FFvjNcq81RjRMzqIH0v1vqqCoXRlukF2RsvQ76TsElU/edit?gid=351130337#gid=351130337)
- **Scripts SQL completos:** Pasta [`sql/`](sql/)
- **Dashboard Executivo:** [![Dashboard Executivo](imagens/dashboard_executivo.jpg)](https://datastudio.google.com/embed/reporting/2503abd3-d7b3-432d-96fc-55947af3dd34/page/p_kyujq93z9d)
*Clique na imagem acima para acessar o painel interativo no Looker Studio.*
