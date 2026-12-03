# Ciência de Dados — CP1: Extração e Integração de Fontes (Semana 16)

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
│   └── brutos/                         ← arquivos originais (não processados)
│       ├── sinopse_educacao_superior_2024.xlsx   (baixar no INEP — ver link acima)
│       ├── idh_uf_atlas_brasil.csv
│       └── pib_percapita_uf_ibge.csv
└── notebooks/
    └── 01_extracao_integracao.ipynb    ← notebook do CP1
```

---

## 🚀 Como Executar

```bash
pip install pandas openpyxl requests lxml
jupyter notebook notebooks/01_extracao_integracao.ipynb
```

Clique em **Kernel → Restart & Run All** para reproduzir o pipeline completo do início ao fim.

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
