# Ciência de Dados — Educação Superior no Brasil (Censo 2024)

## 🎯 Tema e Pergunta-Guia

**Tema:** Educação Superior no Brasil — Censo 2024 (INEP/MEC) cruzado com IDH e PIB per capita por UF.

**Pergunta-guia:**  
> *Como a distribuição de Instituições de Ensino Superior (IES) por Unidade da Federação (UF) se relaciona com indicadores socioeconômicos como IDH e PIB per capita?*

---

## 🎬 Vídeo do Pitch (5–7 minutos)

* **Link público (Google Drive — acesso para qualquer pessoa com o link):**  
  👉 **[Assistir ao Vídeo do Pitch — Grupo 2](https://drive.google.com/file/d/12wsxI-3tnzHH_P7F3QI5bKtXWprksO6R/view?usp=drivesdk)**
* **Slides utilizados no pitch:** [docs/pitch_slides.pdf](docs/pitch_slides.pdf) (26 slides em 16:9)
* **Resumo executivo (1 página A4):** [docs/resumo_executivo.pdf](docs/resumo_executivo.pdf)

---

## 👥 Integrantes do Grupo 2

| Nome Completo | Matrícula | Papel Principal no Pitch / Projeto |
|:---|:---:|:---|
| **Ygor Gomes Rocha** | `2312663` | Tema, pergunta-guia, hipótese e fontes de dados |
| **Gustavo Henrique Tavares Borges** | `2311157` | Extração, limpeza INEP, erro do Acre e integrações (`merge`/`concat`/`join`) |
| **João Pedro Barbosa Moreira** | `2312662` | Modelagem relacional SQLite (`projeto.db`), carga, auditoria SQL e visualizações |
| **Igor Augusto Ribeiro de Paula Martins** | `2312171` | Distribuição estadual e regional das IES (`Q1` e `Q2`) |
| **Elton Dourado De Azevedo Filho** | `2310514` | Correlação (`Pearson`), faixas de IDH (`Q3`/`Q4`), limitações e próximos passos |

---

## 💡 Big Idea e Principais Descobertas

> Das **2.561 IES** brasileiras em 2024, **87,6% (2.244)** são privadas e **34,5%** concentram-se apenas em **SP (580)** e **MG (303)**. As **13 UFs com IDH acima da média (0,764)** possuem em média **139,6 IES** e PIB per capita de **R$ 49.376**, frente a **53,3 IES** e **R$ 22.229** nas **14 UFs abaixo da média** (**2,6×** mais instituições). Contudo, a correlação com o total absoluto é moderada (**r = 0,383** com IDH; **r = 0,363** com PIB) porque o volume absoluto segue fortemente a população estadual (ex.: **DF** tem maior IDH `0,850` e maior PIB `R$ 85.791` com **63 IES**, enquanto **BA** tem IDH `0,714` e **145 IES**).

![Painel Executivo Final](figuras/painel_final.png)

---

## 📦 Fontes de Dados Reais e Públicas

| # | Fonte | Publicador | Link Oficial | Referência | Formato |
|:---:|:---|:---|:---|:---:|:---:|
| 1 | **Sinopse Estatística da Educação Superior 2024** *(principal)* | INEP / MEC | [gov.br/inep](https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/sinopses-estatisticas/educacao-superior-graduacao) | 2024 | Excel (`.xlsx` via `.zip`) |
| 2 | **Atlas do Desenvolvimento Humano no Brasil — IDH por UF** | PNUD Brasil / IPEA | [atlasbrasil.org.br/ranking](http://www.atlasbrasil.org.br/ranking) | 2021 | CSV |
| 3 | **PIB per capita dos estados brasileiros (Tabela 5938)** | IBGE (Contas Regionais) | [ibge.gov.br](https://www.ibge.gov.br/estatisticas/economicas/contas-nacionais/9054-contas-regionais-do-brasil.html) · [SIDRA 5938](https://sidra.ibge.gov.br/tabela/5938) | 2022 | JSON (API SIDRA) / CSV |

> **Nota sobre a fonte principal:** O arquivo `.xlsx` descompactado ultrapassa 300 MB e não é versionado no Git (ver `.gitignore`). O notebook `01_extracao_integracao.ipynb` baixa o `.zip` automaticamente do INEP caso não exista em `dados/brutos/`.

---

## 🔄 Arquitetura do Pipeline e Dicionário de Dados

![Diagrama do Fluxo do Pipeline](figuras/diagrama_pipeline.png)

Consulte a documentação completa de tabelas, tipos, chaves, regras `CHECK` e achados de qualidade (como a correção do erro oficial do INEP que rotulava o total do Acre como *"Total Rondônia"*) em **[docs/dicionario_dados.md](docs/dicionario_dados.md)**.

---

## 🗂️ Estrutura do Repositório

```text
cp1_educacao_superior/
├── README.md
├── .gitignore
├── dados/
│   ├── brutos/                                  ← arquivos brutos locais (xlsx ignorado no Git)
│   ├── tratados/                                ← 6 CSVs limpos gerados pelo notebook 01
│   │   ├── uf.csv · ies_uf.csv · idh_uf.csv · pib_uf.csv
│   │   └── indicadores_uf.csv · dataset_integrado.csv
│   └── projeto.db                               ← banco SQLite (48 KB, 5 tabelas, PK/FK/CHECK)
├── notebooks/
│   ├── 01_extracao_integracao.ipynb             ← extração, limpeza, correção INEP e junções
│   ├── 02_etl_sql.ipynb                         ← criação do projeto.db, carga to_sql, consultas Q1–Q8, VIEW final e conferência com Pandas
│   └── 03_eda_visualizacao.ipynb                ← perguntas e hipóteses, EDA, 8 gráficos (6 tipos), Antes/Depois e painel final
├── sql/
│   ├── consultas.sql                            ← 8 consultas SQL comentadas (Q1–Q8)
│   └── view_painel_uf.sql                       ← VIEW final vw_painel_uf (entrada da EDA e da Q8)
├── figuras/                                     ← PNGs gerados pelo notebook 03 + diagrama do pipeline
│   ├── g1_ranking_ufs.png ... g8_distribuicao_ies.png
│   ├── antes_depois.png
│   ├── painel_final.png
│   └── diagrama_pipeline.png
└── docs/
    ├── dicionario_dados.md                      ← dicionário completo de dados + diagrama Mermaid
    ├── perguntas_hipoteses.md                   ← 5 perguntas, hipóteses, status, público-alvo e Big Idea
    ├── resumo_executivo.pdf                     ← resumo executivo (1 página A4)
    └── pitch_slides.pdf                         ← slides do pitch (26 slides 16:9)
```

---

## 🚀 Como Rodar o Projeto

### 1. Instalar dependências
```bash
pip install pandas openpyxl requests lxml seaborn matplotlib nbformat nbclient ipykernel
```

### 2. Executar os notebooks na ordem (`Kernel → Restart & Run All`)
1. `notebooks/01_extracao_integracao.ipynb` → baixa/lê as fontes, corrige os dados e gera os 6 CSVs em `dados/tratados/`.
2. `notebooks/02_etl_sql.ipynb` → cria e popula `dados/projeto.db`, executa as 8 consultas de `sql/consultas.sql`, cria a VIEW `vw_painel_uf` e confere resultados com Pandas.
3. `notebooks/03_eda_visualizacao.ipynb` → lê a VIEW `vw_painel_uf` do `dados/projeto.db`, executa a EDA e gera os 8 gráficos, o exercício *Antes e Depois* e o `painel_final.png` em `figuras/`.

---

## ✅ Checklist da Entrega

- [x] Notebooks concluídos: `01_extracao_integracao.ipynb`, `02_etl_sql.ipynb` e `03_eda_visualizacao.ipynb` (8 gráficos de 6 tipos, Antes e Depois e Painel Final).
- [x] `sql/consultas.sql` com todas as 8 consultas analíticas e de auditoria, e `sql/view_painel_uf.sql` com a VIEW final.
- [x] `dados/projeto.db` versionado e reproduzível pelo notebook `02_etl_sql.ipynb`.
- [x] `docs/dicionario_dados.md` e diagrama do fluxo do pipeline (`figuras/diagrama_pipeline.png` + Mermaid).
- [x] `docs/resumo_executivo.pdf` (1 página A4 com Big Idea, 3 gráficos, recomendações e limitações).
- [x] `docs/pitch_slides.pdf` (26 slides em 16:9).
- [x] Link público do vídeo do pitch no Google Drive incluído neste `README.md`.
- [x] Todos os dados são reais e públicos com links oficiais documentados.
