# BOT-VENDAS-PRO

Bot de vendas para Discord com Discord.js, PostgreSQL, licenciamento por usuário, Pix estático por chave própria e Gemini AI.

## Requisitos
- Node.js 20.11+
- Aplicação/bot no Discord Developer Portal com `bot` e `applications.commands`.
- PostgreSQL (Railway recomendado).
- API key Google Gemini (opcional para `/ia-loja`).

## Instalação local
1. `npm install`
2. Copie `.env.example` para `.env` e preencha as variáveis.
3. Crie um banco PostgreSQL e configure `DATABASE_URL`.
4. `npm run db:migrate`
5. `npm run deploy:commands`
6. `npm start`

Se `DISCORD_GUILD_ID` estiver definido, os comandos são publicados apenas nesse servidor (mais rápido para desenvolvimento). Sem ele, são comandos globais e a propagação pode demorar.

## Deploy pelo Android (GitHub + Railway)
1. No Android, crie um repositório GitHub e envie todos os arquivos deste ZIP.
2. No Railway, crie um projeto e adicione PostgreSQL.
3. Adicione um serviço a partir do repositório GitHub.
4. Nas Variables do serviço, configure todas as variáveis do `.env.example`. Use a `DATABASE_URL` fornecida pelo PostgreSQL do Railway.
5. Faça deploy. O processo aplica a migração SQL automaticamente na inicialização.

## Variáveis
- `DISCORD_TOKEN`: token privado do bot.
- `DISCORD_CLIENT_ID`: ID da aplicação.
- `DISCORD_GUILD_ID`: opcional, servidor de teste para registrar comandos.
- `OWNER_DISCORD_ID`: ID Discord do proprietário global.
- `DATABASE_URL`: conexão PostgreSQL.
- `PG_SSL`: `true` somente quando o provedor exigir TLS.
- `GEMINI_API_KEY`: chave Gemini.
- `SUPPORT_SERVER_URL`: convite de suporte.
- `PORT`: reservado para futuras integrações HTTP.

## Comandos (22)
`/resgatar-key`, `/configurar`, `/painel`, `/dono`, `/criar-produto`, `/editar-produto`, `/excluir-produto`, `/listar-produtos`, `/gerenciar-estoque`, `/adicionar-estoque`, `/remover-estoque`, `/vendas`, `/pedidos`, `/clientes`, `/configurar-cargos`, `/configurar-canais`, `/configurar-pagamentos`, `/ia-loja`, `/configurar-ia`, `/estatisticas`, `/historico`, `/configurar-pix`.

O `/dono` só responde ao `OWNER_DISCORD_ID`. A licença é vinculada ao usuário Discord e não ao servidor. O proprietário não recebe bypass de licença para os comandos normais.

## Fluxo de licença
O proprietário usa `/dono` → Gerar keys. Duração aceita: `1m`, `1d`, `2d`, `3d`, `4d`, `5d`, `7d`, `10d`, `15d`, `20d`, `25d`, `30d`, `permanent`. A key é mostrada uma única vez; somente o hash é armazenado. O usuário resgata via `/resgatar-key` ou botão de resgate.

## Pix por chave própria (sem Mercado Pago)
O administrador abre `/configurar-pix` e cadastra tipo de chave, chave, nome do titular e cidade. Ao clicar em pagar no ticket, o bot monta o payload Pix BR Code com o valor exato do pedido, um identificador do pedido, gera o QR Code PNG e exibe o Pix Copia e Cola. A chave é a chave do próprio vendedor; não é necessário token do Mercado Pago.

**Limite importante:** QR Code gerado diretamente a partir de uma chave Pix não fornece confirmação automática de recebimento. O pedido permanece `pending` até o vendedor conferir o extrato/recebimento. Não existe confirmação confiável apenas por imagem ou mensagem do comprador. Para baixa automática é necessário integrar uma API bancária/provedor de pagamentos que ofereça consulta ou webhook.

## Limitações operacionais importantes
- Este pacote usa Pix BR Code estático com chave do vendedor e valor preenchido por pedido; não usa Mercado Pago e não confirma recebimento automaticamente. Cartões não estão implementados.
- O fluxo de entrega automática está preparado para ser ampliado, mas não há painel de cadastro de itens de entrega nem distribuição automática de credenciais neste pacote.
- O painel administrativo oferece operações iniciais, mas não é um construtor visual completo de cada recurso Discord.
- A assinatura do webhook deve ser configurada de acordo com a documentação e o segredo do app no painel Mercado Pago. Teste em ambiente sandbox antes de produção.
- O bot precisa de permissões para criar canais privados, enviar mensagens e ler canais. Não conceda permissões de administrador ao bot se não forem necessárias.
- Nunca publique `.env`, tokens, keys geradas ou dados de clientes no GitHub.

## Segurança e produção
Use HTTPS, restrinja permissões do bot, faça backup PostgreSQL, rotacione credenciais expostas e configure alertas no Railway. Antes de operar com dinheiro real, execute pagamentos de baixo valor em sandbox/ambiente de teste e valide assinatura, conciliação e estorno na sua conta.
