# Testes e validação

Validação executada localmente em Docker com PHP 8.3.36 e MySQL 8.4. Rode `bash tests/security-smoke.sh` com os serviços iniciados. O script cria uma conta descartável e restaura o chamado de seed alterado nos testes.

| Caso | Resultado observado |
|---|---|
|Painel sem sessão|302 para login|
|Login inválido/válido|401 / 302|
|Funcionário consulta chamados|Vê os próprios; o chamado alheio não aparece|
|Cadastro tentando escolher papel administrador|302; conta criada como `funcionario`|
|Ação de status por funcionário|403|
|CSRF inválido ao abrir chamado|400|
|Tentativa de SQL injection no login|401, sem autenticação|
|Descrição com script|Texto escapado como HTML|
|Edição do próprio chamado pendente|302 e conteúdo atualizado|
|Edição/exclusão de chamado alheio|403|
|Painel do administrador|Exibe chamados de ambas as contas de seed|
|Mudança de status pelo administrador|302; status conferido no banco e fixture restaurada|
|Logout e nova visita ao painel|302 para login|
|Senha armazenada|Hash `$2y$`, sem senha em texto puro|

O teste automatiza rotas HTTP e consulta o banco local. Não substitui revisão humana, avaliação de acessibilidade/usabilidade, nem revisão de segurança para produção. Limitações e itens não cobertos estão em `SEGURANCA.md`.
