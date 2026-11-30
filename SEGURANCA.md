# Segurança

- RS01: `password_hash`/`password_verify`; hash no banco, nunca senha em claro.
- RS02/08: sessão obrigatória nas rotas privadas, cookie HttpOnly/SameSite, regeneração ao autenticar e invalidação no logout. HTTPS deve ser habilitado em produção.
- RS03/06: autorização no servidor; consultas de funcionário restringem `user_id`; edição somente quando status pendente; status reservado ao administrador.
- RS04: PDO com prepared statements nativos e parâmetros.
- RS05: conteúdo variável passa por `htmlspecialchars` com UTF-8.
- RS07: token aleatório sincronizado, validado em mudanças por POST.
- RS09: validação server-side de email, comprimento, enum e campos obrigatórios.
- RS10: registro público grava papel constante `funcionario`; seed administrativo separado.

Limitações conhecidas a revisar antes de produção: ausência de limitação de tentativas, expiração por inatividade, logging de auditoria e testes automatizados; ainda é necessário verificar headers, HTTPS e políticas de implantação. `seed.php` é apenas para ambiente descartável.
