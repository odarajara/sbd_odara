-- 1. Jornada de Compras do Cliente
SELECT 
    c.nome AS cliente,
    v.dt_venda,
    v.valor_liquido,
    ROW_NUMBER() OVER (
        PARTITION BY c.id_cliente 
        ORDER BY v.dt_venda ASC, v.id_venda ASC
    ) AS numero_compra
FROM tb_cliente c
JOIN tb_venda v ON c.id_cliente = v.id_cliente
WHERE v.status = 'FECHADA'
ORDER BY c.nome, numero_compra;

-- 2. Ranking Mensal de Vendedores
WITH faturamento_mensal AS (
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
    DENSE_RANK() OVER (
        PARTITION BY mes_ref 
        ORDER BY receita_mensal DESC
    ) AS posicao_ranking
FROM faturamento_mensal
ORDER BY mes_ref, posicao_ranking;

-- 3. Os 2 Produtos Mais Vendidos por Categoria
WITH vendas_por_produto AS (
    SELECT 
        cat.nome AS categoria,
        p.nome AS produto,
        SUM(i.quantidade) AS qtd_total_vendida
    FROM tb_produto p
    JOIN tb_categoria cat ON p.id_categoria = cat.id_categoria
    JOIN tb_venda_item i ON p.id_produto = i.id_produto
    JOIN tb_venda v ON i.id_venda = v.id_venda
    WHERE v.status = 'FECHADA'
    GROUP BY cat.nome, p.nome
),
ranking_categoria AS (
    SELECT 
        categoria,
        produto,
        qtd_total_vendida,
        DENSE_RANK() OVER (
            PARTITION BY categoria 
            ORDER BY qtd_total_vendida DESC
        ) AS posicao
    FROM vendas_por_produto
)
SELECT 
    categoria,
    posicao,
    produto,
    qtd_total_vendida
FROM ranking_categoria
WHERE posicao <= 2
ORDER BY categoria, posicao;

-- 4. Participação no Faturamento (Market Share Interno)
WITH receita_vendedor AS (
    SELECT 
        ven.nome AS vendedor,
        SUM(v.valor_liquido) AS receita
    FROM tb_vendedor ven
    JOIN tb_venda v ON ven.id_vendedor = v.id_vendedor
    WHERE v.status = 'FECHADA'
    GROUP BY ven.nome
)
SELECT 
    vendedor,
    receita,
    ROUND((receita / SUM(receita) OVER ()) * 100, 2) AS participacao_percentual
FROM receita_vendedor
ORDER BY receita DESC;

-- 5. Termômetro de Vendas (Acima ou Abaixo da Média?)
SELECT 
    id_venda,
    valor_liquido,
    ROUND(AVG(valor_liquido) OVER (), 2) AS media_geral,
    ROUND(valor_liquido - AVG(valor_liquido) OVER (), 2) AS diferenca_media
FROM tb_venda
WHERE status = 'FECHADA'
ORDER BY id_venda;