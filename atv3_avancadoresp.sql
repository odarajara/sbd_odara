-- 1. Numeração Cronológica de Compras (ROW_NUMBER)
SELECT 
    c.nome AS cliente, 
    v.dt_venda, 
    v.valor_liquido,
    ROW_NUMBER() OVER (PARTITION BY c.id_cliente ORDER BY v.dt_venda, v.id_venda) AS numero_compra
FROM tb_cliente c
JOIN tb_venda v ON c.id_cliente = v.id_cliente
ORDER BY c.nome, numero_compra;

-- 2. Participação Percentual no Faturamento (Matemática com OVER)
SELECT 
    ven.nome AS vendedor,
    SUM(v.valor_liquido) AS faturamento_vendedor,
    ROUND(
        (SUM(v.valor_liquido) / SUM(SUM(v.valor_liquido)) OVER ()) * 100, 
        2
    ) AS percentual_participacao
FROM tb_vendedor ven
JOIN tb_venda v ON ven.id_vendedor = v.id_vendedor
WHERE v.status = 'FECHADA'
GROUP BY ven.nome
ORDER BY faturamento_vendedor DESC;

-- 3. Ranking Mensal de Vendedores (CTE + DENSE_RANK)
WITH faturamento_mensal_vendedor AS (
    SELECT 
        TRUNC(v.dt_venda, 'MM') AS mes_ref,
        ven.nome AS vendedor,
        SUM(v.valor_liquido) AS receita_mensal
    FROM tb_venda v
    JOIN tb_vendedor ven ON v.id_vendedor = ven.id_vendedor
    WHERE v.status = 'FECHADA'
    GROUP BY TRUNC(v.dt_venda, 'MM'), ven.nome
)
SELECT 
    mes_ref,
    vendedor,
    receita_mensal,
    DENSE_RANK() OVER (PARTITION BY mes_ref ORDER BY receita_mensal DESC) AS posicao_ranking
FROM faturamento_mensal_vendedor
ORDER BY mes_ref, posicao_ranking;

-- 4. Termômetro de Vendas (Comparação Analítica)
SELECT 
    id_venda,
    valor_liquido,
    ROUND(valor_liquido - AVG(valor_liquido) OVER (), 2) AS diferenca_para_media
FROM tb_venda
ORDER BY id_venda;

-- 5. Os 3 Produtos Mais Vendidos (CTE + Ranking)
WITH total_vendas_produto AS (
    SELECT 
        p.nome AS produto,
        SUM(i.quantidade) AS qtd_total_vendida
    FROM tb_produto p
    JOIN tb_venda_item i ON p.id_produto = i.id_produto
    GROUP BY p.nome
),
ranking_produtos AS (
    SELECT 
        produto,
        qtd_total_vendida,
        DENSE_RANK() OVER (ORDER BY qtd_total_vendida DESC) AS posicao
    FROM total_vendas_produto
)
SELECT 
    posicao,
    produto,
    qtd_total_vendida
FROM ranking_produtos
WHERE posicao <= 3
ORDER BY posicao;