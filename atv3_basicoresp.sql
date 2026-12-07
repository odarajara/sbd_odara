-- 1. Listagem de Clientes Ativos
SELECT 
    nome, 
    email, 
    telefone
FROM tb_cliente
WHERE ativo = 'S'
ORDER BY nome ASC;

-- 2. Filtro de Vendas por Canal ('APP' e 'FECHADA')
SELECT 
    id_venda, 
    dt_venda, 
    valor_liquido
FROM tb_venda
WHERE canal = 'APP' 
  AND status = 'FECHADA'
ORDER BY dt_venda;

-- 3. Catálogo de Produtos e Categorias (JOIN)
SELECT 
    p.nome AS produto, 
    p.sku, 
    c.nome AS categoria
FROM tb_produto p
JOIN tb_categoria c ON p.id_categoria = c.id_categoria
ORDER BY c.nome, p.nome;

-- 4. Contagem de Vendedores
SELECT 
    COUNT(*) AS total_vendedores
FROM tb_vendedor;

-- 5. Produtos Mais Caros (Ativos)
SELECT 
    nome AS produto, 
    preco_unit
FROM tb_produto
WHERE ativo = 'S'
ORDER BY preco_unit DESC;