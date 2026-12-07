-- 1. Faturamento por Canal de Venda (GROUP BY)
SELECT 
    canal, 
    SUM(valor_liquido) AS faturamento_total
FROM tb_venda
WHERE status = 'FECHADA'
GROUP BY canal
ORDER BY faturamento_total DESC;

-- 2. Ticket Médio por Vendedor
SELECT 
    ven.nome AS vendedor, 
    ROUND(AVG(v.valor_liquido), 2) AS ticket_medio
FROM tb_vendedor ven
JOIN tb_venda v ON ven.id_vendedor = v.id_vendedor
WHERE v.status = 'FECHADA'
GROUP BY ven.nome
ORDER BY ticket_medio DESC;

-- 3. Clientes Inativos Comercialmente (NOT EXISTS)
SELECT 
    c.nome, 
    c.email
FROM tb_cliente c
WHERE NOT EXISTS (
    SELECT 1 
    FROM tb_venda v 
    WHERE v.id_cliente = c.id_cliente
)
ORDER BY c.nome;

-- 4. Vendas Acima da Média (Subquery)
SELECT 
    v.id_venda, 
    c.nome AS cliente, 
    v.valor_liquido
FROM tb_venda v
JOIN tb_cliente c ON v.id_cliente = c.id_cliente
WHERE v.status = 'FECHADA'
  AND v.valor_liquido > (
      SELECT AVG(valor_liquido) 
      FROM tb_venda 
      WHERE status = 'FECHADA'
  )
ORDER BY v.valor_liquido DESC;

-- 5. Classificação de Preço dos Produtos (CASE WHEN)
SELECT 
    nome AS produto, 
    preco_unit,
    CASE 
        WHEN preco_unit < 50 THEN 'BARATO'
        WHEN preco_unit BETWEEN 50 AND 200 THEN 'MÉDIO'
        ELSE 'CARO'
    END AS faixa_preco
FROM tb_produto
ORDER BY preco_unit;