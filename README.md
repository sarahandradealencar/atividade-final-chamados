# Sistema Seguro de Chamados (MVP)

Aplicação didática em PHP 8.1+ e MySQL 8 para abertura e acompanhamento de chamados. Cadastro público cria somente funcionários. Administradores precisam ser inicializados por script. O projeto foi produzido com apoio de IA e requer validação humana antes de uso.

## Executar com Docker
1. Instale e inicie Docker Desktop.
2. Copie `.env.example` para `.env` e substitua as senhas de exemplo.
3. Rode `docker compose up --build -d`.
4. Em um banco descartável, carregue os dados fictícios uma vez: `docker compose exec app php database/seed.php`.
5. Acesse http://127.0.0.1:8000.

O seed cria Roberto (administrador), Carlos e Mariana (funcionários). As senhas padrão do seed servem somente para a demonstração local e podem ser alteradas pelas variáveis `SEED_ADMIN_PASSWORD`, `SEED_CARLOS_PASSWORD` e `SEED_MARIANA_PASSWORD` no `.env`. Nunca use essas credenciais em uma instalação real.

## Verificação

Com os serviços ativos, execute `bash tests/security-smoke.sh`. O roteiro cobre autenticação, escopo por usuário, papéis, CSRF, SQL injection, XSS, edição, fluxo administrativo e logout. Consulte `TESTES.md` para os resultados observados e `SEGURANCA.md` para as limitações.

Também é possível executar com PHP 8.1+, extensões PDO MySQL, MySQL 8, e servidor embutido. Configure `DB_DSN`, `DB_USER` e `DB_PASSWORD`, importe `database/schema.sql`, rode o seed uma vez e execute `php -S 127.0.0.1:8000 -t public`.
Em produção, use HTTPS, segredos fortes, backup e configuração de sessão/cookies adequada. O seed é somente para banco descartável.
