# Dicionário de Dados e Arquitetura do Pipeline

**Projeto:** Educação Superior no Brasil — Censo 2024 (INEP/MEC) × IDH Estadual × PIB per capita  
**Grupo 2 — Integrantes:**
* **Ygor Gomes Rocha** (`2312663`)
* **Gustavo Henrique Tavares Borges** (`2311157`)
* **João Pedro Barbosa Moreira** (`2312662`)
* **Igor Augusto Ribeiro de Paula Martins** (`2312171`)
* **Elton Dourado De Azevedo Filho** (`2310514`)

---

## 1. Diagrama do Fluxo do Pipeline

![Diagrama do Fluxo do Pipeline](../figuras/diagrama_pipeline.png)

```mermaid
flowchart LR
    subgraph Fontes["1. Fontes Oficiais (dados/brutos/)"]
        F1["INEP/MEC · Sinopse 2024<br/>Aba 1.1 Excel (698 municípios)"]
        F2["PNUD/IPEA · Atlas Brasil<br/>IDH Estadual 2021 (CSV)"]
        F3["IBGE · Contas Regionais<br/>PIB per capita 2022 (SIDRA 5938)"]
    end

    subgraph NB1["2. Notebook 01 — Extração e Integração"]
        L1["Limpeza 4 níveis + traços '-'→0<br/>Correção erro Acre/Rondônia<br/>Agregação 698 municípios → 27 UFs"]
        J1["Harmonização sigla_uf<br/>merge 1:1 (indicator=True)<br/>pd.concat + DataFrame.join"]
    end

    subgraph CSVs["3. dados/tratados/ (6 CSVs UTF-8)"]
        T1["uf.csv · ies_uf.csv · idh_uf.csv<br/>pib_uf.csv · indicadores_uf.csv<br/>dataset_integrado.csv"]
    end

    subgraph NB2["4. Notebook 02 — ETL & Auditoria SQL"]
        DB["dados/projeto.db (SQLite · 48 KB)<br/>5 tabelas · PK · FK · CHECK<br/>sql/consultas.sql (Q1–Q8)<br/>VIEW vw_painel_uf"]
    end

    subgraph NB3["5. Notebook 03 — EDA & Entregáveis"]
        EDA["8 Gráficos (6 tipos)<br/>Antes & Depois · Painel Final"]
        DOCS["docs/resumo_executivo.pdf (1 pág.)<br/>docs/pitch_slides.pdf (26 slides)<br/>Vídeo Pitch (Google Drive)"]
    end

    F1 --> L1
    F2 --> J1
    F3 --> J1
    L1 --> J1
    J1 --> T1
    T1 --> DB
    DB --> EDA
    EDA --> DOCS
```

---

## 2. Esquema Relacional do Banco (`dados/projeto.db`)

O banco SQLite `dados/projeto.db` (`48 KB`) é recriado integralmente pelo notebook `notebooks/02_etl_sql.ipynb` com `PRAGMA foreign_keys = ON;`, chaves primárias, chaves estrangeiras e restrições `CHECK`.

### 2.1 Tabela `uf` (Dimensão de Referência · 27 linhas)
| Coluna | Tipo SQL | Tipo Pandas | Restrições | Descrição | Exemplo |
|:---|:---|:---|:---|:---|:---|
| `sigla_uf` | `TEXT` | `string` | `PRIMARY KEY`, `CHECK (length(sigla_uf) = 2)` | Sigla oficial da Unidade da Federação (2 letras maiúsculas IBGE) | `SP`, `AC`, `DF` |
| `nome_uf` | `TEXT` | `string` | `NOT NULL` | Nome completo oficial da UF | `São Paulo`, `Acre` |
| `regiao` | `TEXT` | `string` | `NOT NULL` | Grande Região geográfica do IBGE | `Sudeste`, `Norte` |
| `codigo_ibge` | `INTEGER` | `Int64` | `NOT NULL`, `UNIQUE` | Código numérico oficial de 2 dígitos da UF no IBGE | `35`, `12`, `53` |

### 2.2 Tabela `ies_uf` (Oferta de IES por UF · 27 linhas · Fonte: INEP 2024)
| Coluna | Tipo SQL | Tipo Pandas | Restrições | Descrição | Exemplo |
|:---|:---|:---|:---|:---|:---|
| `sigla_uf` | `TEXT` | `string` | `PRIMARY KEY`, `REFERENCES uf(sigla_uf)` | Chave de junção com `uf` | `SP` |
| `total_ies` | `INTEGER` | `Int64` | `NOT NULL`, `CHECK (total_ies >= 0)` | Quantidade total de IES com sede administrativa na UF (soma dos municípios) | `580` (SP), `9` (RR) |
| `ies_publicas` | `INTEGER` | `Int64` | `NOT NULL`, `CHECK (ies_publicas >= 0)` | IES públicas (federais, estaduais e municipais) | `110` (SP), `2` (AC) |
| `ies_privadas` | `INTEGER` | `Int64` | `NOT NULL`, `CHECK (ies_privadas >= 0)`, `CHECK (ies_publicas + ies_privadas = total_ies)` | IES privadas (com e sem fins lucrativos) | `470` (SP), `6` (RR) |

### 2.3 Tabela `idh_uf` (Desenvolvimento Humano · 27 linhas · Fonte: PNUD/IPEA)
| Coluna | Tipo SQL | Tipo Pandas | Restrições | Descrição | Exemplo |
|:---|:---|:---|:---|:---|:---|
| `sigla_uf` | `TEXT` | `string` | `PRIMARY KEY`, `REFERENCES uf(sigla_uf)` | Chave de junção com `uf` | `DF` |
| `idh` | `REAL` | `float64` | `NOT NULL`, `CHECK (idh BETWEEN 0 AND 1)` | Índice de Desenvolvimento Humano Estadual (escala 0 a 1) | `0.850` (DF), `0.676` (MA) |
| `ano_referencia` | `INTEGER` | `Int64` | `NOT NULL` | Ano de referência da série publicada no Atlas Brasil | `2021` |

### 2.4 Tabela `pib_uf` (Renda Estadual · 27 linhas · Fonte: IBGE Contas Regionais)
| Coluna | Tipo SQL | Tipo Pandas | Restrições | Descrição | Exemplo |
|:---|:---|:---|:---|:---|:---|
| `sigla_uf` | `TEXT` | `string` | `PRIMARY KEY`, `REFERENCES uf(sigla_uf)` | Chave de junção com `uf` | `DF` |
| `pib_percapita` | `REAL` | `float64` | `NOT NULL`, `CHECK (pib_percapita > 0)` | Produto Interno Bruto per capita estadual em Reais (R$) | `85791.0` (DF), `16180.0` (MA) |
| `ano_referencia` | `INTEGER` | `Int64` | `NOT NULL` | Ano de referência da Tabela 5938 do IBGE SIDRA | `2022` |

### 2.5 Tabela `indicadores_uf` (Formato Longo via `pd.concat` · 54 linhas)
| Coluna | Tipo SQL | Tipo Pandas | Restrições | Descrição | Exemplo |
|:---|:---|:---|:---|:---|:---|
| `sigla_uf` | `TEXT` | `string` | `PRIMARY KEY (sigla_uf, indicador)`, `REFERENCES uf(sigla_uf)` | Sigla da UF | `SP` |
| `indicador` | `TEXT` | `string` | `PRIMARY KEY (sigla_uf, indicador)` | Nome normalizado do indicador (`idh` ou `pib_percapita`) | `idh` |
| `valor` | `REAL` | `float64` | `NOT NULL` | Valor numérico do indicador na respectiva unidade | `0.826`, `59979.0` |
| `fonte` | `TEXT` | `string` | `NOT NULL` | Publicador oficial do indicador | `PNUD/IPEA - Atlas Brasil` |
| `ano_referencia` | `INTEGER` | `Int64` | `NOT NULL` | Ano de referência do dado | `2021`, `2022` |

### 2.6 VIEW `vw_painel_uf` (27 linhas · definida em `sql/view_painel_uf.sql`)
Junta `uf`, `ies_uf`, `idh_uf` e `pib_uf` por `sigla_uf`. É a tabela de entrada do notebook 03 (EDA) e da consulta Q8.
| Coluna | Origem | Descrição |
|:---|:---|:---|
| `sigla_uf`, `nome_uf`, `regiao`, `codigo_ibge` | `uf` | Identificação da UF |
| `total_ies`, `ies_publicas`, `ies_privadas` | `ies_uf` | Oferta de IES (INEP 2024) |
| `pct_privadas` | derivada | `100 * ies_privadas / total_ies`, 2 casas decimais |
| `idh` | `idh_uf` | IDH estadual (PNUD/IPEA 2021) |
| `pib_percapita` | `pib_uf` | PIB per capita em R$ (IBGE 2022) |
| `faixa_idh` | derivada | `acima da média` ou `abaixo da média`, em relação à média simples das 27 UFs |

---

## 3. Tabela Consolidada (`dados/tratados/dataset_integrado.csv` · 27 linhas × 8 colunas)

Gerada pelo notebook `01_extracao_integracao.ipynb` após dois merges `1:1` auditados (`indicator=True`, `validate="1:1"`) e enriquecida com `regiao` de `dim_uf`:
* `sigla_uf`, `rotulo_original` (nome da UF vindo da planilha INEP), `total_ies`, `ies_publicas`, `ies_privadas`, `idh`, `pib_percapita`, `regiao`.

---

## 4. Regras de Limpeza, Achados de Qualidade e Auditoria SQL

1. **Erro real detectado no arquivo oficial do INEP (Aba 1.1):** Na tabela de subtotais estaduais (`total_uf`), a linha de total do **Acre (`10 IES`)** estava rotulada como **"Total Rondônia"**, fazendo Rondônia aparecer duplicada (`31` e `10`) e o Acre desaparecer. A auditoria via `LEFT JOIN` invertido (`dim_uf` à esquerda) identificou a falha; por isso, `ies_uf` foi reconstruída a partir dos **698 municípios-sede** e validada pelo prefixo de 2 dígitos do código IBGE, fechando exatamente em **2.561 IES = Total Brasil**.
2. **Cabeçalhos mesclados e traços estatísticos:** A aba 1.1 possui cabeçalho mesclado em 4 níveis (verificado via `assert`) e utiliza `"-"` para zero; todos os traços foram convertidos para `0` antes da conversão para `Int64`.
3. **Resiliência da API SIDRA (IBGE):** A Tabela 5938 é consultada via API REST oficial (`servicodados.ibge.gov.br`), com fallback local embutido caso a API retorne HTTP 500/instabilidade, garantindo reprodutibilidade integral.
4. **Auditoria pós-carga no SQLite (`sql/consultas.sql`):**
   * **Q5 (Nulos):** `0` valores nulos em todas as colunas críticas.
   * **Q6 (Duplicidades):** `0` chaves duplicadas em qualquer tabela.
   * **Q7 (Chaves sem par):** `0` UFs faltantes (`27/27` completas nas 3 fontes).
