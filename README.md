# Sistema Seguro de Chamados (MVP)

Aplicação didática em PHP 8.1+ e MySQL 8 para abertura e acompanhamento de chamados. Cadastro público cria somente funcionários. Administradores precisam ser inicializados por script. O projeto foi produzido com apoio de IA e requer validação humana antes de uso.

## Executar com Docker
1. Instale/inicie Docker Desktop.
2. Copie `.env.example` para `.env` e altere a senha de desenvolvimento.
3. Rode `docker compose up --build`.
4. Para dados fictícios, em outro terminal: `docker compose exec app php database/seed.php` (rode uma vez em banco descartável).
5. Acesse http://127.0.0.1:8000.

Também é possível executar com PHP 8.1+, extensões PDO MySQL, MySQL 8, e servidor embutido. Configure `DB_DSN`, `DB_USER` e `DB_PASSWORD`, importe `database/schema.sql`, rode o seed uma vez e execute `php -S 127.0.0.1:8000 -t public`.
Em produção, use HTTPS, segredos fortes, backup e configuração de sessão/cookies adequada. O seed é somente para banco descartável.
