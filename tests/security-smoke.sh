#!/usr/bin/env bash
set -euo pipefail
base="${BASE_URL:-http://127.0.0.1:8000}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
suffix="$(date +%s)-$$"
fail(){ echo "FAIL: $1" >&2; exit 1; }
expect(){ [[ "$1" == "$2" ]] || fail "$3 (expected $2 got $1)"; }
status(){ curl -s -o "$tmp/body" -w '%{http_code}' "$@"; }
csrf_for(){ curl -s -c "$1" "$base/?page=login" -o "$2"; python3 - "$2" <<'PY'
import re,sys
s=open(sys.argv[1]).read(); print(re.search(r'name="csrf" value="([^"]+)"',s).group(1))
PY
}
# Unauthenticated access must redirect.
expect "$(status "$base/")" 302 unauthenticated_redirect
# Invalid login must fail, valid login works.
csrf_for "$tmp/c1" "$tmp/login" >/dev/null
c1="$(python3 - "$tmp/login" <<'PY'
import re,sys
print(re.search(r'name="csrf" value="([^"]+)"',open(sys.argv[1]).read()).group(1))
PY
)"
expect "$(curl -s -b "$tmp/c1" -c "$tmp/c1" -o "$tmp/body" -w '%{http_code}' --data-urlencode "csrf=$c1" --data-urlencode 'email=carlos@example.test' --data-urlencode 'senha=wrong-password' "$base/?action=login")" 401 invalid_login
expect "$(curl -s -b "$tmp/c1" -c "$tmp/c1" -o /dev/null -w '%{http_code}' --data-urlencode "csrf=$c1" --data-urlencode 'email=carlos@example.test' --data-urlencode 'senha=Trocar123!Carlos' "$base/?action=login")" 302 valid_login
# Logged-in employee sees only own fixtures.
curl -s -b "$tmp/c1" "$base/" -o "$tmp/carlos"
grep -q 'Impressora indisponível' "$tmp/carlos" || fail employee_own_ticket
! grep -q 'Falha de conexão' "$tmp/carlos" || fail idor_list_leak
# CSRF, role escalation, injection and valid creation.
c2="$(python3 - "$tmp/carlos" <<'PY'
import re,sys
print(re.search(r'name="csrf" value="([^"]+)"',open(sys.argv[1]).read()).group(1))
PY
)"
expect "$(curl -s -b "$tmp/c1" -o /dev/null -w '%{http_code}' -d 'csrf=bad&titulo=x&descricao=y&categoria=software&prioridade=baixa' "$base/?action=create")" 400 csrf_rejected
expect "$(curl -s -b "$tmp/c1" -o /dev/null -w '%{http_code}' --data-urlencode "csrf=$c2" -d 'id=1&status=resolvido' "$base/?action=status")" 403 employee_cannot_change_status
csrf_for "$tmp/c3" "$tmp/reg" >/dev/null
c3="$(python3 - "$tmp/reg" <<'PY'
import re,sys
print(re.search(r'name="csrf" value="([^"]+)"',open(sys.argv[1]).read()).group(1))
PY
)"
expect "$(curl -s -b "$tmp/c3" -c "$tmp/c3" -o /dev/null -w '%{http_code}' --data-urlencode "csrf=$c3" --data-urlencode 'nome=Escala Teste' --data-urlencode "email=escala-$suffix@example.test" --data-urlencode 'senha=Valida123!Teste' --data-urlencode 'confirmacao=Valida123!Teste' --data-urlencode 'perfil=administrador' "$base/?action=register")" 302 role_post_ignored
# Account must exist only as employee.
role="$(docker compose exec -T db mysql -uroot -plocal_only_change_me chamados -Nse "SELECT perfil FROM users WHERE email='escala-$suffix@example.test'")"
expect "$role" funcionario role_is_employee
# SQL injection-looking login input is data and cannot authenticate.
expect "$(curl -s -b "$tmp/c3" -o /dev/null -w '%{http_code}' --data-urlencode "csrf=$c3" --data-urlencode "email=' OR 1=1 --" --data-urlencode 'senha=x' "$base/?action=login")" 401 sqli_login
# XSS payload is escaped after creating via employee session.
curl -s -b "$tmp/c1" --data-urlencode "csrf=$c2" --data-urlencode 'titulo=Teste XSS' --data-urlencode 'descricao=<script>alert(1)</script>' --data-urlencode 'categoria=software' --data-urlencode 'prioridade=baixa' -o /dev/null -w '%{http_code}' "$base/?action=create" | grep -q '^302$' || fail xss_fixture_create
curl -s -b "$tmp/c1" "$base/" -o "$tmp/xss"
grep -q '&lt;script&gt;alert(1)&lt;/script&gt;' "$tmp/xss" || fail xss_output_escape
# Owner can edit a pending ticket; another employee cannot edit it.
expect "$(curl -s -b "$tmp/c1" -o /dev/null -w '%{http_code}' --data-urlencode "csrf=$c2" -d 'id=1' --data-urlencode 'titulo=Teste editado' --data-urlencode 'descricao=Descrição editada' --data-urlencode 'categoria=hardware' --data-urlencode 'prioridade=media' "$base/?action=edit")" 302 owner_edit
curl -s -b "$tmp/c1" "$base/" -o "$tmp/edited"
grep -q 'Teste editado' "$tmp/edited" || fail edit_visible
expect "$(curl -s -b "$tmp/c1" -o /dev/null -w '%{http_code}' --data-urlencode "csrf=$c2" -d 'id=2' --data-urlencode 'titulo=Edição indevida' --data-urlencode 'descricao=x' --data-urlencode 'categoria=rede' --data-urlencode 'prioridade=baixa' "$base/?action=edit")" 403 idor_edit
# Restore fixture title before administrator checks.
curl -s -b "$tmp/c1" --data-urlencode "csrf=$c2" -d 'id=1' --data-urlencode 'titulo=Impressora indisponível' --data-urlencode 'descricao=Impressora do setor não responde.' --data-urlencode 'categoria=hardware' --data-urlencode 'prioridade=alta' -o /dev/null "$base/?action=edit"
# Employee must not delete another user's ticket and cannot alter its status.
expect "$(curl -s -b "$tmp/c1" -o /dev/null -w '%{http_code}' --data-urlencode "csrf=$c2" -d 'id=2' "$base/?action=delete")" 403 idor_delete
# Logout ends session; next private request redirects.
curl -s -b "$tmp/c1" -c "$tmp/c1" "$base/" -o "$tmp/panel"
cx="$(python3 - "$tmp/panel" <<'PY'
import re,sys
print(re.search(r'name="csrf" value="([^"]+)"',open(sys.argv[1]).read()).group(1))
PY
)"
logout_code="$(curl -s -b "$tmp/c1" -c "$tmp/c1" -o "$tmp/logout" -w '%{http_code}' --data-urlencode "csrf=$cx" "$base/?action=logout")"
[[ "$logout_code" == 302 ]] || { cat "$tmp/logout"; fail "logout_redirect (expected 302 got $logout_code)"; }
expect "$(curl -s -b "$tmp/c1" -o /dev/null -w '%{http_code}' "$base/")" 302 session_ended
# Administrator sees every ticket and can change status.
csrf_for "$tmp/admin" "$tmp/admin-login" >/dev/null
ca="$(python3 - "$tmp/admin-login" <<'PY'
import re,sys
print(re.search(r'name="csrf" value="([^"]+)"',open(sys.argv[1]).read()).group(1))
PY
)"
expect "$(curl -s -b "$tmp/admin" -c "$tmp/admin" -o /dev/null -w '%{http_code}' --data-urlencode "csrf=$ca" --data-urlencode 'email=roberto.admin@example.test' --data-urlencode 'senha=Trocar123!Admin' "$base/?action=login")" 302 admin_login
curl -s -b "$tmp/admin" "$base/" -o "$tmp/admin-panel"
grep -q 'Falha de conexão' "$tmp/admin-panel" || fail admin_sees_all
ca2="$(python3 - "$tmp/admin-panel" <<'PY'
import re,sys
print(re.search(r'name="csrf" value="([^"]+)"',open(sys.argv[1]).read()).group(1))
PY
)"
expect "$(curl -s -b "$tmp/admin" -o /dev/null -w '%{http_code}' --data-urlencode "csrf=$ca2" -d 'id=1&status=em_atendimento&resposta=Teste' "$base/?action=status")" 302 admin_status
admin_status="$(docker compose exec -T db mysql -uroot -plocal_only_change_me chamados -Nse 'SELECT status FROM tickets WHERE id=1')"
expect "$admin_status" em_atendimento admin_status_saved
curl -s -b "$tmp/admin" --data-urlencode "csrf=$ca2" -d 'id=1&status=pendente&resposta=' -o /dev/null "$base/?action=status"
# Password storage must be hashed.
php_hash="$(docker compose exec -T db mysql -uroot -plocal_only_change_me chamados -Nse "SELECT password_hash FROM users WHERE email='carlos@example.test'")"
[[ "$php_hash" != 'Trocar123!Carlos' && "$php_hash" == \$2* ]] || fail password_hash
printf 'PASS: login, ownership, CSRF, role escalation, SQLi, XSS, editing, admin status, logout, password hash\n'
