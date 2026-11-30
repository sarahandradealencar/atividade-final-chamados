# Validação individual da aprendizagem — rascunho para revisão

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
13. Não se afirma vulnerabilidade encontrada em auditoria: revisão e testes ainda não foram executados.
14. Não se afirma decisão revisada por auditoria ainda não realizada; decisões arquiteturais são registradas no planejamento.
15. Testar como funcionário acessos próprios e alheios, rotas administrativas e alteração de status; confirmar respostas de bloqueio no servidor e repetir como administrador.
