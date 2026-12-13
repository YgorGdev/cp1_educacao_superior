# Perguntas Analíticas, Hipóteses e Status

**Projeto:** Educação Superior no Brasil — Censo 2024 (INEP/MEC) cruzado com IDH (PNUD/IPEA) e PIB per capita (IBGE)
**Pergunta-guia:** Como a distribuição de Instituições de Ensino Superior (IES) por UF se relaciona com indicadores socioeconômicos como IDH e PIB per capita?

Todos os números deste documento vêm da execução do `notebooks/03_eda_visualizacao.ipynb` sobre
`dados/tratados/dataset_integrado.csv` (27 UFs, 2.561 IES).

---

## Público-alvo

Gestores de políticas públicas de educação superior — MEC/INEP e secretarias estaduais de educação —
e pesquisadores da área. São leitores que precisam decidir **onde** ampliar a oferta pública e que
já conhecem os totais absolutos, mas raramente os veem confrontados com indicadores socioeconômicos.

## Big Idea

A oferta de ensino superior no Brasil é privada (87,6%) e concentrada: duas UFs reúnem um terço das
instituições do país. A relação com desenvolvimento humano e renda existe, mas é **moderada** — o
que significa que o número absoluto de IES acompanha o tamanho do estado muito mais do que a sua
qualidade de vida.

---

## P1 — Como a oferta de IES se distribui entre as 27 unidades da federação?

**Hipótese:** a oferta é fortemente concentrada em poucas UFs, e não acompanha a divisão territorial.

**Status: CONFIRMADA.** São Paulo (580) e Minas Gerais (303) somam **34,5%** das 2.561 IES do país.
No extremo oposto, Roraima tem 9 instituições e o Acre, 10 — uma diferença de 64× entre a maior e a
menor oferta estadual.

## P2 — A oferta é majoritariamente pública ou privada?

**Hipótese:** há predominância da rede privada.

**Status: CONFIRMADA.** São **2.244 instituições privadas (87,6%)** contra **317 públicas (12,4%)**.
A proporção se mantém em todas as regiões, o que indica um padrão nacional e não um efeito local.

## P3 — Existe desigualdade regional na oferta?

**Hipótese:** o Sudeste concentra a oferta de forma desproporcional ao número de estados.

**Status: CONFIRMADA.** O Sudeste reúne **1.076 IES em 4 UFs** — média de **269,0 por estado** —
enquanto o Norte tem **196 IES em 7 UFs**, média de **28,0**. A média por estado do Sudeste é
**9,6× maior** que a do Norte.

## P4 — UFs com IDH mais alto concentram mais instituições?

**Hipótese:** há correlação forte e positiva entre IDH e total de IES.

**Status: REFUTADA (na intensidade).** A direção positiva se confirma, mas "forte" (|r| ≥ 0,6) não. A correlação de
Pearson entre IDH e total de IES é **r = 0,383** (Spearman: 0,359) — positiva, porém **moderada**.
Agrupando por faixa, as **13 UFs com IDH acima da média nacional (0,764)** têm em média **139,6 IES**
contra **53,3** das **14 UFs abaixo da média** — uma razão de 2,6×. Ou seja: o grupo de cima tem
mais instituições, mas a relação é fraca demais para prever a oferta de um estado a partir do IDH.

## P5 — O PIB per capita explica melhor a oferta do que o IDH?

**Hipótese:** o poder explicativo do PIB per capita é maior que o do IDH.

**Status: INCONCLUSIVA.** A correlação do PIB per capita com o total de IES é **r = 0,363**, ligeiramente
**menor** que a do IDH (0,383), mas a diferença de 0,02 é pequena demais para ser distinguida com 27 UFs. Além disso, IDH e PIB per capita são altamente correlacionados entre
si (**r = 0,891**), de modo que não constituem explicações independentes. O caso do Distrito Federal
ilustra o limite dos dois indicadores: maior IDH (0,850) e maior PIB per capita (R$ 85.791) do país,
e ainda assim apenas 63 IES — menos da metade das 145 da Bahia, cujo IDH é 0,714.

---

## Síntese

| # | Hipótese | Status |
|:--:|:---|:---|
| P1 | Oferta concentrada em poucas UFs | Confirmada |
| P2 | Predominância da rede privada | Confirmada |
| P3 | Sudeste concentra desproporcionalmente | Confirmada |
| P4 | Correlação forte entre IDH e oferta | Refutada (na intensidade) |
| P5 | PIB per capita explica melhor que IDH | Inconclusiva |

**Limitação central:** as três hipóteses confirmadas tratam de distribuição, e as duas que tratam de
causa ficaram sem sustentação forte. A explicação mais provável é que o número absoluto de IES segue
a **população** do estado, variável que não entra neste recorte. Normalizar a oferta por habitante é
o próximo passo natural da análise.
