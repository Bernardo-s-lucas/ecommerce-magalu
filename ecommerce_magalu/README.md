# Banco de Dados — E-commerce inspirado na Magazine Luiza

## Descrição

Esse projeto tem como base o site da Magazine Luiza que é uma grande empresa de ecomemerce brasileira.

O banco de dados contem as tabelas: clientes, endereços, produtos, categorias, pedidos, pagamentos e avaliações.
## Autores

- Bernardo Silva
- Bruno dos Santos
- Matheus da Silva

## Tecnologias utilizadas

- MySQL 8.0
- MySQL Workbench
- GitHub

## Modelo de dados

### Entidades principais

- **clientes:** guarda os dados básicos de quem utiliza a loja.
- **enderecos:** armazena os endereços cadastrados pelos clientes.
- **categorias:** organiza os produtos por tipo.
- **produtos:** reúne as informações dos produtos disponíveis na loja.
- **pedidos:** registra as compras feitas pelos clientes.
- **itens_pedido:** informa quais produtos fazem parte de cada pedido, com quantidade e preço da compra.
- **pagamentos:** registra a forma e a situação do pagamento de cada pedido.
- **avaliacoes:** guarda as notas e os comentários feitos pelos clientes sobre os produtos.

### Relacionamentos

- **clientes → enderecos:** um cliente pode cadastrar vários endereços (1:N).
- **categorias → produtos:** uma categoria pode ter vários produtos (1:N).
- **clientes → pedidos:** um cliente pode fazer vários pedidos (1:N).
- **enderecos → pedidos:** um endereço pode ser utilizado em vários pedidos (1:N).
- **pedidos → itens_pedido:** um pedido pode ter vários itens (1:N).
- **produtos → itens_pedido:** um produto pode aparecer em vários itens de pedido (1:N).
- **pedidos → produtos:** o relacionamento é muitos para muitos (N:M), resolvido pela tabela `itens_pedido`.
- **pedidos → pagamentos:** cada pedido possui um registro de pagamento (1:1).
- **clientes → avaliacoes:** um cliente pode fazer várias avaliações (1:N).
- **produtos → avaliacoes:** um produto pode receber várias avaliações (1:N).

## Decisões de design

As tabelas foram separadas para evitar repetir informações e facilitar a manutenção dos dados. Por exemplo, os dados de cada produto ficam em `produtos`, enquanto os produtos comprados em cada pedido são registrados em `itens_pedido`.

As chaves estrangeiras ajudam a manter os relacionamentos entre as tabelas. Também foram utilizadas regras como `NOT NULL`, `UNIQUE`, `DEFAULT` e `CHECK` para evitar alguns dados inválidos. Índices foram criados em campos que podem aparecer com frequência em pesquisas.

O campo `senha_hash` representa o armazenamento de uma senha protegida. Em uma aplicação real, o hash deve ser gerado por uma biblioteca apropriada, usando um algoritmo próprio para senhas, como bcrypt ou Argon2. Os valores de exemplo do arquivo SQL são apenas ilustrativos.

## Como executar

1. Abra o MySQL Workbench.
2. Abra o arquivo `database/schema.sql`.
3. Execute o script completo.
4. Atualize a área de schemas e selecione `ecommerce_magalu`.
5. Confira as tabelas, os registros, as consultas e a view criada.

## Estrutura do repositório

```text
ecommerce-magalu/
├── README.md
├── diagrama/
│   └── diagrama-er.mmd
└── database/
    └── schema.sql
```