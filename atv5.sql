Parte 1: Testando a Resiliência (O Princípio de "Falhar Cedo")
Questão 1: Violação de Chave Estrangeira (FK)

INSERT INTO tb_venda (id_venda, id_cliente, id_vendedor, dt_venda, canal, status, valor_liquido)
VALUES (9999, 9999, 1, SYSDATE, 'SITE', 'ABERTA', 150.00);

Erro/Constraint acionada: O Oracle retorna ORA-02291: integrity constraint (WKSP_ODARAWORKSSBD.FK_TB_VENDA_CLIENTE) violated - parent key not found

INSERT INTO tb_venda (id_cliente, id_vendedor, dt_venda, canal, status, valor_liquido)
VALUES (9999, 1, SYSDATE, 'SITE', 'ABERTA', 150.00);

Erro/Constraint acionada: O Oracle retorna ORA-00001: unique constraint (WKSP_ODARAWORKSSBD.PK_TB_VENDA) violated on table WKSP_ODARAWORKSSBD.TB_VENDA columns (ID_VENDA)
ORA-03301: (ORA-00001 details) row with column values (ID_VENDA:1) already exists

Regra comercial garantida: Garante a integridade referencial, impedindo que existam vendas "órfãs" no sistema. Na regra de negócio, 
nenhuma venda pode ser faturada ou registrada sem estar vinculada a um cliente previamente cadastrado e válido na base.

Questão 2: Violação de Domínio (CHECK Constraint)

UPDATE tb_venda
SET status = 'PENDENTE'
WHERE id_venda = 1;

Erro retornado: ORA-02290: check constraint (WKSP_ODARAWORKSSBD.CK_TB_VENDA_STATUS) violated

O banco de dados é a última linha de defesa dos dados corporativos. Se a regra ficar apenas no código da aplicação (front-end ou back-end), 
qualquer carga em lote (ETL), script de manutenção manual, integração externa ou novo microsserviço poderá inserir estados inválidos ("PENDENTE"), 
quebrando relatórios gerenciais e fluxos financeiros.

Questão 3: Impedindo Preços Absurdos

INSERT INTO tb_produto (id_produto, id_categoria, sku, nome, preco_unit, ativo)
VALUES (9999, 1, 'SKU-TESTE-NEG', 'Produto Teste Negativo', -15.00, 'S');

Erro: ORA-02290: check constraint (WKSP_ODARAWORKSSBD.CK_TB_PRODUTO_PRECO) violated

A restrição CHECK definida na criação da tabela (preco_unit > 0 ou preco_unit >= 0) bloqueia valores negativos antes mesmo de gravar em disco, 
evitando prejuízos financeiros e distorções no cálculo de faturamento.

Parte 2: Evoluindo a Modelagem Física (DDL)
Questão 4: Limite de Desconto de Itens (CHECK)

Cenário A — Se tb_venda_item possui a coluna do preço unitário do item (ex: preco_unit ou valor_unit):

ALTER TABLE tb_venda_item
ADD CONSTRAINT ck_venda_item_desconto_max
CHECK (desconto_item <= (preco_unit * 0.50));

Error at line 2/16: ORA-02293: cannot validate (WKSP_ODARAWORKSSBD.CK_VENDA_ITEM_DESCONTO_MAX) - check constraint violated


1. ALTER TABLE tb_venda_item
2. ADD CONSTRAINT ck_venda_item_desconto_max
3. CHECK (desconto_item <= (preco_unit * 0.50));

Cenário B — Caso tb_venda_item tenha apenas desconto_item e id_produto (sem coluna de preço na própria tabela de itens): 
No Oracle, a regra que cruza duas tabelas precisa ser garantida por uma Trigger (BEFORE INSERT OR UPDATE) ou adicionando/validando o preço unitário 
no item. Exemplo equivalente via Trigger caso a tabela não armazene o preço do item:

CREATE OR REPLACE TRIGGER trg_valida_desconto_item
BEFORE INSERT OR UPDATE OF desconto_item, id_produto ON tb_venda_item
FOR EACH ROW
DECLARE
    v_preco_produto tb_produto.preco_unit%TYPE;
BEGIN
    SELECT preco_unit INTO v_preco_produto
    FROM tb_produto
    WHERE id_produto = :NEW.id_produto;

    IF :NEW.desconto_item > (v_preco_produto * 0.50) THEN
        RAISE_APPLICATION_ERROR(-20001, 'O desconto unitário não pode ultrapassar 50% do preço do produto.');
    END IF;
END;
/

Questão 5: Garantia de Unicidade de Contato (UNIQUE)

ALTER TABLE tb_cliente
ADD CONSTRAINT uq_cliente_telefone UNIQUE (telefone);

Na Oracle, valores NULL são permitidos múltiplas vezes em colunas UNIQUE, então clientes sem telefone cadastrado não geram conflito, mas dois clientes não 
poderão ter o mesmo número preenchido).

Parte 3: Comportamento de Exclusão (CASCADE vs. Soft Delete)
Questão 6: Exclusão em Cascata (ON DELETE CASCADE)

-- 1. Verifica os itens filhos antes de deletar (ex: venda 1)
SELECT * FROM tb_venda_item WHERE id_venda = 1;

-- 2. Deleta a venda pai
DELETE FROM tb_venda WHERE id_venda = 1;

-- 3. Confirma que os itens filhos sumiram automaticamente
SELECT * FROM tb_venda_item WHERE id_venda = 1;

-- (Opcional) Desfaz a exclusão para manter os dados originais intactos:
ROLLBACK;

Comportamento: Ao apagar o registro pai em tb_venda, a Oracle localiza automaticamente todos os registros filhos em tb_venda_item vinculados àquele id_venda 
e os remove na mesma transação.

Perigo do uso indiscriminado: Em tabelas transacionais e financeiras, o ON DELETE CASCADE pode causar perda catastrófica e silenciosa de histórico. 
Um comando DELETE mal filtrado na tabela pai (como tb_cliente ou tb_venda) apaga em efeito dominó pedidos, itens vendidos, notas fiscais e registros de 
auditoria, destruindo a rastreabilidade contábil da empresa.

Questão 7: Exclusão Lógica (Soft Delete)

UPDATE tb_vendedor
SET ativo = 'N'
WHERE id_vendedor = 6;

O vendedor desligado realizou vendas no passado que continuam registradas na tabela tb_venda. Se aplicássemos um DELETE físico, o banco bloquearia a operação 
(por causa da FOREIGN KEY) ou, se houvesse CASCADE, apagaria todo o histórico de faturamento gerado por ele.

Com o Soft Delete (ativo = 'N'), o sistema impede que esse vendedor receba novas vendas no aplicativo, mas mantém intactos os relatórios gerenciais, o 
cálculo de comissões passadas e a auditoria fiscal.