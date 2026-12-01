# Respostas e registro de revisão técnica

1. Autenticação confirma quem é o usuário; autorização decide o que ele pode fazer.
2. Senha em claro pode ser lida após vazamento do banco; armazenamos derivação lenta e salgada.
3. Hashing é unidirecional para verificação; criptografia é reversível com chave.
4. Após login, o servidor guarda o ID e papel na sessão associada ao cookie da sessão.
5. Neste MVP, as checagens estão no `public/index.php`, com helpers `require_auth`/`require_admin` em `src/bootstrap.php`.
6. Porque uma requisição pode ser feita diretamente, sem usar a interface; o servidor precisa autorizar cada ação.
7. A operação deve falhar: as consultas filtram pelo usuário proprietário (IDOR).
8. Prepared statements separam SQL dos valores, impedindo que entrada altere a estrutura da consulta.
9. O CSRF token prova que a requisição de alteração veio de formulário da sessão autenticada.
10. Cadastro fixa o perfil como `funcionario`; papel administrativo só existe no seed restrito.
11. O cliente pode ser manipulado ou contornado; validação decisiva precisa ocorrer no servidor.
12. O logout limpa dados, expira cookie e destrói a sessão.
13. Na revisão do protótipo, foram encontrados dois defeitos funcionais: o endpoint permitia editar chamados pendentes, mas a tela não mostrava o formulário; e o logout passava os parâmetros do cookie no formato errado, causando erro ao encerrar a sessão. A tela de edição foi incluída e o logout passou a expirar o cookie com as opções corretas. Os testes automatizados verificam edição e logout.
14. A decisão de manter o MVP sem framework foi mantida para reduzir dependências e deixar explícitos os fluxos de autenticação e autorização, mas a revisão mudou a estratégia de validação: foi adicionado um roteiro automatizado de fumaça que cobre funcionário, administrador, CSRF, IDOR, SQL injection, XSS e logout. O MVP ainda não é adequado para produção; veja as limitações em `SEGURANCA.md`.
15. `bash tests/security-smoke.sh` verifica acessos próprios e alheios, rotas administrativas, alteração de status, CSRF e encerramento de sessão. O resultado detalhado está em `TESTES.md`.

Este registro descreve as alterações e verificações executadas no projeto. A estudante deve revisar as respostas e confirmar que consegue explicar os conceitos e decisões antes da apresentação individual.
