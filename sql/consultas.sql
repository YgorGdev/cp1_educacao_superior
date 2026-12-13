-- =====================================================================
-- CP2/CP3 - Consultas SQL sobre o banco dados/projeto.db (SQLite)
-- Tema: Educação Superior no Brasil - Censo 2024
--
-- Tabelas:
--   uf             (sigla_uf PK, nome_uf, regiao, codigo_ibge)
--   ies_uf         (sigla_uf PK/FK, total_ies, ies_publicas, ies_privadas)  fonte: INEP 2024
--   idh_uf         (sigla_uf PK/FK, idh, ano_referencia)     fonte: PNUD/IPEA
--   pib_uf         (sigla_uf PK/FK, pib_percapita, ano_ref.) fonte: IBGE
--   indicadores_uf (sigla_uf, indicador, valor, fonte, ano)  formato longo
--   vw_painel_uf   (VIEW final, 1 linha por UF)  definida em sql/view_painel_uf.sql;
--                  a Q8 depende dela (o notebook 02 cria a VIEW antes de rodar a Q8)
--
-- Cada consulta começa com um marcador "-- [Qn]". O notebook
-- 02_etl_sql.ipynb lê este arquivo e executa as consultas pelo marcador.
-- =====================================================================


-- [Q1] Ranking das UFs por número de IES
-- Pergunta: quais estados concentram mais instituições de ensino superior
-- e qual a participação de cada um no total do país?
-- JOIN entre ies_uf e uf para trazer nome e região.
SELECT
    u.sigla_uf,
    u.nome_uf,
    u.regiao,
    i.total_ies,
    ROUND(100.0 * i.total_ies / (SELECT SUM(total_ies) FROM ies_uf), 2) AS pct_do_brasil
FROM ies_uf AS i
JOIN uf AS u ON u.sigla_uf = i.sigla_uf
ORDER BY i.total_ies DESC;


-- [Q2] Distribuição das IES por região
-- Pergunta: como as IES se distribuem entre as cinco regiões?
-- Agrega por região: total, média por UF, quantidade de UFs e % de IES privadas.
SELECT
    u.regiao,
    COUNT(*)                     AS qtd_ufs,
    SUM(i.total_ies)             AS total_ies,
    ROUND(AVG(i.total_ies), 1)   AS media_ies_por_uf,
    MAX(i.total_ies)             AS max_ies_em_uma_uf,
    ROUND(100.0 * SUM(i.ies_privadas) / SUM(i.total_ies), 1) AS pct_privadas
FROM ies_uf AS i
JOIN uf AS u ON u.sigla_uf = i.sigla_uf
GROUP BY u.regiao
ORDER BY total_ies DESC;


-- [Q3] JOIN entre 3 tabelas: IES x IDH x PIB per capita
-- Pergunta: os estados com IDH acima da média nacional (média simples das UFs)
-- também têm mais IES e PIB per capita mais alto?
-- Junta ies_uf, idh_uf e pib_uf (mais uf para o nome) pela chave sigla_uf.
SELECT
    u.sigla_uf,
    u.regiao,
    i.total_ies,
    h.idh,
    p.pib_percapita,
    CASE WHEN h.idh >= (SELECT AVG(idh) FROM idh_uf)
         THEN 'acima da média' ELSE 'abaixo da média' END AS faixa_idh
FROM ies_uf AS i
JOIN idh_uf AS h ON h.sigla_uf = i.sigla_uf
JOIN pib_uf AS p ON p.sigla_uf = i.sigla_uf
JOIN uf     AS u ON u.sigla_uf = i.sigla_uf
ORDER BY h.idh DESC;


-- [Q4] Comparação entre as faixas de IDH
-- Pergunta: em média, UFs com IDH acima da média têm mais IES do que as demais?
-- Usa o mesmo critério da Q3, agregado por faixa.
SELECT
    CASE WHEN h.idh >= (SELECT AVG(idh) FROM idh_uf)
         THEN 'acima da média' ELSE 'abaixo da média' END AS faixa_idh,
    COUNT(*)                         AS qtd_ufs,
    ROUND(AVG(i.total_ies), 1)       AS media_ies,
    ROUND(AVG(p.pib_percapita), 0)   AS media_pib_percapita
FROM ies_uf AS i
JOIN idh_uf AS h ON h.sigla_uf = i.sigla_uf
JOIN pib_uf AS p ON p.sigla_uf = i.sigla_uf
GROUP BY faixa_idh;


-- [Q5] Qualidade de dados: valores nulos
-- Pergunta: alguma coluna usada na análise tem valor ausente?
-- Conta nulos por coluna em cada tabela (esperado: 0 em todas).
SELECT 'uf' AS tabela, 'nome_uf' AS coluna, SUM(nome_uf IS NULL) AS nulos FROM uf
UNION ALL SELECT 'uf',         'regiao',        SUM(regiao IS NULL)        FROM uf
UNION ALL SELECT 'ies_uf',     'total_ies',     SUM(total_ies IS NULL)     FROM ies_uf
UNION ALL SELECT 'idh_uf',     'idh',           SUM(idh IS NULL)           FROM idh_uf
UNION ALL SELECT 'pib_uf',     'pib_percapita', SUM(pib_percapita IS NULL) FROM pib_uf
UNION ALL SELECT 'indicadores_uf', 'valor',     SUM(valor IS NULL)         FROM indicadores_uf;


-- [Q6] Qualidade de dados: chaves duplicadas
-- Pergunta: alguma UF aparece mais de uma vez onde deveria ser única?
-- Lista as chaves repetidas (esperado: nenhuma linha).
SELECT 'ies_uf' AS tabela, sigla_uf, COUNT(*) AS ocorrencias
FROM ies_uf GROUP BY sigla_uf HAVING COUNT(*) > 1
UNION ALL
SELECT 'idh_uf', sigla_uf, COUNT(*) FROM idh_uf GROUP BY sigla_uf HAVING COUNT(*) > 1
UNION ALL
SELECT 'pib_uf', sigla_uf, COUNT(*) FROM pib_uf GROUP BY sigla_uf HAVING COUNT(*) > 1
UNION ALL
SELECT 'indicadores_uf', sigla_uf || ' / ' || indicador, COUNT(*)
FROM indicadores_uf GROUP BY sigla_uf, indicador HAVING COUNT(*) > 1;


-- [Q7] Qualidade de dados: chaves sem par entre as tabelas
-- Pergunta: existe UF da tabela de referência que falta em alguma das fontes?
-- LEFT JOIN a partir de uf: se a fonte não tiver a UF, a coluna vem NULL.
-- Esperado: nenhuma linha (todas as 27 UFs presentes nas 3 fontes).
SELECT
    u.sigla_uf,
    CASE WHEN i.sigla_uf IS NULL THEN 'falta' ELSE 'ok' END AS em_ies_uf,
    CASE WHEN h.sigla_uf IS NULL THEN 'falta' ELSE 'ok' END AS em_idh_uf,
    CASE WHEN p.sigla_uf IS NULL THEN 'falta' ELSE 'ok' END AS em_pib_uf
FROM uf AS u
LEFT JOIN ies_uf AS i ON i.sigla_uf = u.sigla_uf
LEFT JOIN idh_uf AS h ON h.sigla_uf = u.sigla_uf
LEFT JOIN pib_uf AS p ON p.sigla_uf = u.sigla_uf
WHERE i.sigla_uf IS NULL OR h.sigla_uf IS NULL OR p.sigla_uf IS NULL;


-- [Q8] Posição de cada UF no ranking de IDH x no ranking de IES (VIEW + função de janela)
-- Pergunta: quais UFs ocupam posições muito diferentes nos dois rankings?
-- Usa a VIEW vw_painel_uf e RANK() OVER. diferenca_posicao = rank_idh - rank_ies:
-- positivo = a UF tem mais IES do que o IDH sugeriria; negativo = menos.
SELECT
    sigla_uf,
    regiao,
    idh,
    total_ies,
    RANK() OVER (ORDER BY idh DESC)       AS rank_idh,
    RANK() OVER (ORDER BY total_ies DESC) AS rank_ies,
    RANK() OVER (ORDER BY idh DESC) - RANK() OVER (ORDER BY total_ies DESC) AS diferenca_posicao
FROM vw_painel_uf
ORDER BY ABS(diferenca_posicao) DESC, sigla_uf;
