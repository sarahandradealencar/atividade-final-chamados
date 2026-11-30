# Testes e validação

Executados em ambiente local Docker (PHP 8.3.36/MySQL 8.4). A tabela abaixo separa os casos verificados dos ainda pendentes.

| # | Caso | Esperado | Resultado |
|---|---|---|---|
|1|Abrir rota privada sem sessão|Redirecionar para login|Aprovado (302)|
|2|Login válido com usuário de seed|Abrir sessão|Aprovado (302)|
|3|Inspecionar hashes|Sem senha em texto puro|Aprovado (hash verificado no banco)|
|4|ID de chamado alheio|Sem leitura/edição|Pendente|
|5|Enviar perfil administrador no cadastro|Conta permanece funcionário|Pendente|
|6|Funcionário acessar ação administrativa|403|Pendente|
|7|Funcionário alterar status|403|Aprovado (403)|
|8|Entrada SQL maliciosa|Tratada como dado|Pendente|
|9|Descrição HTML/JS|Escapada na página|Aprovado (HTML escapado)|
|10|POST sem/CSRF inválido|400|Aprovado (400 observado na tentativa sem token válido)|
|11|Editar/excluir alheio ou não pendente|Negado|Pendente|
|12|Logout e reabrir painel|Exigir login|Pendente|

Também foi confirmada a resposta HTTP 200 para a tela de login, e o banco contém três usuários e três chamados fictícios. Login inválido, CSRF em todas as ações, edição/exclusão por propriedade, cadastro com papel adulterado e logout precisam de testes adicionais.
