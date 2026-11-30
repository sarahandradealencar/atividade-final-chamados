# Planejamento

## MVP / backlog priorizado
1. Esquema relacional e integridade (pré-requisito).
2. Cadastro e autenticação: email único, senha derivada, sessão regenerada.
3. Autorização no servidor por papel; painel com escopo por usuário.
4. Abertura, leitura e exclusão de chamados; edição restrita a pendentes do próprio funcionário.
5. Fluxo administrativo de status e resposta.
6. Verificação manual das regras de segurança e documentação.

## Arquitetura e decisões
Aplicação PHP pequena com front controller `public/index.php`, helpers em `src/bootstrap.php` e persistência MySQL via PDO. Relação users 1:N tickets; IDs BIGINT unsigned, e-mail único, enums para domínios fechados e chaves estrangeiras com cascade. Senhas só em `password_hash`. Cadastro público força perfil funcionário. Toda operação de mudança usa POST e token CSRF. Para caber no escopo do MVP, telas simples sem framework e sem dependências externas.

## Critérios de aceitação
Cadastro não eleva privilégios; login/logout mantém sessão correta; funcionário só vê e altera próprios chamados pendentes; administrador vê todos e controla status/resposta; painel reflete contagens no escopo do perfil; campos e saída são validados/escapados; SQL é parametrizado.
