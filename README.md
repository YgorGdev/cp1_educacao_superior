# Ciência de Dados — CP1/CP2: Extração, Integração e Banco SQLite (Semanas 16–17)

## 🎯 Tema e Pergunta-Guia

**Tema:** Educação Superior no Brasil — Censo 2024 (INEP/MEC)

**Pergunta-guia:**  
> *Como a oferta de Instituições de Ensino Superior (IES) se distribui pelo Brasil em 2024, e existe correlação entre a densidade de IES por habitante e os indicadores socioeconômicos (IDH e PIB per capita) dos estados?*

A pergunta explora se estados mais ricos concentram mais IES em termos absolutos mas não necessariamente per capita — hipótese que o cruzamento de três fontes independentes permite testar.

---

## 👥 Integrantes do Grupo

| Nome | Matrícula |
|:---|:---:|
| Ygor Gomes Rocha | `2312663` |
| Gustavo Henrique Tavares Borges | `2311157` |
| João Pedro Barbosa Moreira | `2312662` |
| Igor Augusto Ribeiro de Paula Martins | `2312171` |
| Elton Dourado De Azevedo Filho | `2310514` |

---

## 📦 Fontes de Dados

| # | Nome da Fonte | Publicador | Link | Data de Coleta | Formato |
|:---:|:---|:---|:---|:---:|:---:|
| 1 | **Sinopse Estatística da Educação Superior 2024** *(fonte principal)* | INEP / MEC | [gov.br/inep](https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/sinopses-estatisticas/educacao-superior-graduacao) | 2026-12-02 | Excel (.xlsx) dentro de .zip |
| 2 | **Atlas do Desenvolvimento Humano no Brasil — IDH por UF** *(fonte nova 1)* | PNUD Brasil / IPEA | [atlasbrasil.org.br](http://www.atlasbrasil.org.br/ranking) | 2026-12-02 | CSV |
| 3 | **PIB per capita dos estados brasileiros — IBGE** *(fonte nova 2 — publicador diferente)* | IBGE (Contas Regionais) | [ibge.gov.br](https://www.ibge.gov.br/estatisticas/economicas/contas-nacionais/9054-contas-regionais-do-brasil.html) | 2026-12-02 | CSV / API SIDRA |

> **Nota sobre a fonte principal:** O arquivo `.xlsx` da Sinopse ultrapassa 300 MB descompactado e não está versionado no repositório. Baixe-o no link acima e coloque em `dados/brutos/` antes de executar o notebook.

---

## 🗂️ Estrutura do Repositório

```text
cp1_educacao_superior/
├── README.md                           ← este arquivo
├── dados/
│   ├── brutos/                         ← arquivos originais (não processados)
│   │   ├── sinopse_educacao_superior_2024.xlsx   (baixar no INEP — ver link acima)
│   │   ├── idh_uf_atlas_brasil.csv
│   │   └── pib_percapita_uf_ibge.csv
│   ├── tratados/                       ← tabelas limpas geradas pelo notebook 01 (CSV)
│   │   ├── uf.csv · ies_uf.csv · idh_uf.csv · pib_uf.csv
│   │   └── indicadores_uf.csv · dataset_integrado.csv
│   └── projeto.db                      ← banco SQLite gerado pelo notebook 02
├── notebooks/
│   ├── 01_extracao_integracao.ipynb    ← extração, limpeza e junções (CP1 + CP2)
│   └── 02_etl_sql.ipynb                ← carga no SQLite e consultas (CP2, parcial)
└── sql/
    └── consultas.sql                   ← consultas SQL comentadas
```

---

## 🚀 Como Executar

```bash
pip install pandas openpyxl requests lxml
jupyter notebook notebooks/01_extracao_integracao.ipynb
```

Execute **na ordem**, cada um com **Kernel → Restart & Run All**:

1. `01_extracao_integracao.ipynb` → gera os CSVs em `dados/tratados/`
2. `02_etl_sql.ipynb` → cria `dados/projeto.db` e roda as consultas de `sql/consultas.sql`

O `sqlite3` já vem com o Python; não precisa instalar nada além do comando acima.

---

## ✅ Checklist CP1

- [x] README com tema, pergunta-guia, integrantes e fontes
- [x] Fonte principal + 2 fontes novas (publicadores diferentes: INEP, PNUD/IPEA, IBGE)
- [x] Notebook lê e limpa as 3 fontes
- [x] Harmonização da chave de junção (`sigla_uf`)
- [x] Merge com `indicator=True` e `validate="1:1"`
- [x] Contagem de linhas antes/depois e explicação dos sem-correspondência
- [x] Notebook roda sem erro (Kernel → Restart & Run All)
- [ ] Todo integrante com ao menos 1 commit ← **cada colega deve commitar algo após clonar**

## ✅ Checklist CP2

- [x] Notebook 01 com junções `inner` × `left`, `concat` e `join`, todas validadas e explicadas (seção 7)
- [x] Dados tratados salvos em `dados/tratados/` (seção 8 do notebook 01)
- [x] Notebook 02: carga no SQLite com `sqlite3` + `df.to_sql`, tabelas com nomes, tipos, PK e FK definidos
- [x] 7 consultas SQL comentadas, incluindo JOIN de 3 tabelas (Q3) e qualidade de dados: nulos (Q5), duplicidades (Q6) e chaves sem par (Q7)
- [x] `sql/consultas.sql` com todas as consultas
- [x] `dados/projeto.db` versionado (poucos KB, abaixo do limite de 100 MB)
- [x] Os dois notebooks rodam do início ao fim sem erro
