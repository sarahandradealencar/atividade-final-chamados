<?php
declare(strict_types=1);
const CATEGORIES=['hardware','software','rede','outros']; const PRIORITIES=['baixa','media','alta']; const STATUSES=['pendente','em_atendimento','resolvido'];
function db():PDO { static $p; if(!$p){$p=new PDO(getenv('DB_DSN')?:'mysql:host=127.0.0.1;dbname=chamados;charset=utf8mb4',getenv('DB_USER')?:'root',getenv('DB_PASSWORD')?:'', [PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC,PDO::ATTR_EMULATE_PREPARES=>false]);} return $p; }
function e(?string $s):string{return htmlspecialchars($s??'',ENT_QUOTES|ENT_SUBSTITUTE,'UTF-8');}
function start_session():void{if(session_status()===PHP_SESSION_ACTIVE)return;session_set_cookie_params(['httponly'=>true,'secure'=>!empty($_SERVER['HTTPS']),'samesite'=>'Lax']);session_start();}
function user():?array{start_session();return $_SESSION['user']??null;}
function require_auth():array{$u=user();if(!$u){header('Location: /?page=login');exit;}return $u;}
function require_admin():array{$u=require_auth();if($u['perfil']!=='administrador'){http_response_code(403);exit('Acesso negado');}return $u;}
function csrf():string{start_session();return $_SESSION['csrf']??=bin2hex(random_bytes(32));}
function check_csrf():void{start_session();if(!hash_equals($_SESSION['csrf']??'',$_POST['csrf']??'')){http_response_code(400);exit('Token CSRF inválido');}}
function page(string $title,string $body):void{$u=user();?><!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title><?=e($title)?></title><style>body{font:16px system-ui;max-width:960px;margin:2rem auto;padding:0 1rem;color:#172033}nav{display:flex;gap:1rem}input,textarea,select,button{font:inherit;padding:.6rem;margin:.25rem 0}label{display:block;margin-top:.7rem}table{border-collapse:collapse;width:100%}td,th{border-bottom:1px solid #ddd;padding:.6rem;text-align:left}.cards{display:flex;gap:1rem}.card{padding:1rem;background:#eef3fb}</style><nav><a href="/">Chamados</a><?php if($u):?><span><?=e($u['nome'])?> · <?=e($u['perfil'])?></span><form method="post" action="/?action=logout"><input type="hidden" name="csrf" value="<?=e(csrf())?>"><button>Sair</button></form><?php else:?><a href="/?page=login">Entrar</a><a href="/?page=register">Cadastrar</a><?php endif?></nav><h1><?=e($title)?></h1><?=$body?></html><?php }
