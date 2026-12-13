-- =====================================================================
-- VIEW final: vw_painel_uf
-- Uma linha por UF (27), com as três fontes já integradas
-- (INEP 2024 x PNUD/IPEA IDH 2021 x IBGE PIB per capita 2022)
-- e os indicadores derivados. É a tabela de entrada da EDA
-- (notebooks/03_eda_visualizacao.ipynb) e da consulta Q8.
-- Criada pelo notebook 02_etl_sql.ipynb, depois da carga das tabelas.
-- =====================================================================
DROP VIEW IF EXISTS vw_painel_uf;

CREATE VIEW vw_painel_uf AS
SELECT
    u.sigla_uf,
    u.nome_uf,
    u.regiao,
    u.codigo_ibge,
    i.total_ies,
    i.ies_publicas,
    i.ies_privadas,
    ROUND(100.0 * i.ies_privadas / i.total_ies, 2) AS pct_privadas,
    h.idh,
    p.pib_percapita,
    CASE WHEN h.idh >= (SELECT AVG(idh) FROM idh_uf)
         THEN 'acima da média' ELSE 'abaixo da média' END AS faixa_idh
FROM uf     AS u
JOIN ies_uf AS i ON i.sigla_uf = u.sigla_uf
JOIN idh_uf AS h ON h.sigla_uf = u.sigla_uf
JOIN pib_uf AS p ON p.sigla_uf = u.sigla_uf;
