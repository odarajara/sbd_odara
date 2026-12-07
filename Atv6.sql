Questão 1: View de Resumo de Vendas (V_VENDAS_RESUMO)

CREATE OR REPLACE VIEW v_vendas_resumo AS
SELECT 
    v.id_venda,
    v.dt_venda,
    v.status,
    v.canal,
    c.nome AS nome_cliente,
    ven.nome AS nome_vendedor,
    v.valor_liquido
FROM tb_venda v
JOIN tb_cliente c ON v.id_cliente = c.id_cliente
JOIN tb_vendedor ven ON v.id_vendedor = ven.id_vendedor;

Oculta a necessidade de escrever JOIN repetitivos sempre que relatórios operacionais precisarem exibir o nome do cliente e do vendedor junto aos dados da 
venda.

Questão 2: View de Cliente Público (V_CLIENTE_PUBLICO)

CREATE OR REPLACE VIEW v_cliente_publico AS
SELECT 
    id_cliente,
    nome,
    email
FROM tb_cliente
WHERE ativo = 'S';

Garante conformidade com a LGPD ao expor à equipe de marketing apenas os dados necessários para campanhas de clientes ativos, bloqueando o acesso às colunas 
sensíveis (cpf e telefone).

