# Segurança

Modelo de ameaça, controles existentes e regras para não reintroduzir falhas. Achados e provas de 16/12/2026: `06-auditoria-2026-12-16.md`.

## Modelo de ameaça

| Ativo | Quem não deve acessar | Ameaça realista |
|---|---|---|
| Dados de estudo pessoais (sessões, erros, cobertura) | Qualquer pessoa sem login; outros usuários | Leitura via API REST com a chave pública (ocorria em 10 views; corrigido em 16/12/2026: S1) |
| Conta do usuário | Terceiros | Senha fraca ou vazada; cadastro aberto |
| Integridade do banco | Anônimos | Escrita por privilégio excessivo se a RLS falhar (S2) |
| Disponibilidade do site | — | CDN externo fora do ar (ocorreu em 16/12/2026: S4) |
| Segredos | Repositório público (inferência) | `service_role` vazada: **não há** no repositório |

Premissas: a chave `sb_publishable_…` e a URL do projeto são **públicas** (estão no site). Nada depende do sigilo delas.

## Camadas de defesa (esperadas x reais)

1. **RLS por `user_id`** em todas as 24 tabelas — real e verificada (teste `anon`: 0 linhas nas tabelas pessoais).
2. **Views com `security_invoker = true`** — real nas 32 views desde 16/12/2026 (antes, 10 falhavam: S1).
3. **Privilégios mínimos (`GRANT`)** — `anon` sem acesso a nada em `public`; `authenticated` sem `TRUNCATE`/`TRIGGER`/`REFERENCES` (corrigido em 16/12/2026). A RLS continua sendo a barreira principal.
4. **Autenticação** — Supabase Auth, e-mail + senha; confirmação por e-mail (conforme texto da tela; configuração não verificada); proteção contra senha vazada desligada (S6).
5. **Proteção de `is_admin`** — real: trigger `protect_is_admin` impede autopromoção.
6. **Funções** — de cálculo com `search_path` vazio; `SECURITY DEFINER` com `search_path = public`, exceto `rls_auto_enable` (`pg_catalog`). `anon` sem `EXECUTE`; `admin_list_users` e `is_admin` seguem executáveis por `authenticated` (necessário; o corpo de `admin_list_users` filtra por `is_admin()`).
7. **Navegador** — escape de HTML único em `utils/html.js` (escapa aspas, seguro em atributos); CSP via `<meta>` (script-src 'self'; connect-src só o Supabase), aplicada em 16/12/2026.
8. **Cadeia de suprimentos** — Chart.js, html2canvas e supabase-js locais em `frontend/vendor/` com versão fixa (supabase-js desde 16/12/2026); ações do GitHub por tag.

## Regras obrigatórias para mudanças

### Ao criar view em `public`
```sql
create or replace view public.v_nome with (security_invoker = true) as ...;
revoke all on public.v_nome from anon;
```
Depois de criar, rodar o teste abaixo.

### Ao criar tabela em `public`
```sql
alter table public.nova enable row level security;           -- rls_auto_enable já tenta, não confiar
create policy nova_own on public.nova for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
revoke all on public.nova from anon;
```
Pessoal: política única por dono. Catálogo: SELECT para globais + próprios; escrita só própria (ou global se `is_admin()`).

### Ao criar função
- Padrão: `SECURITY INVOKER` e `set search_path = ''` (como as funções de cálculo).
- `SECURITY DEFINER` só com motivo registrado, `set search_path`, e `revoke execute … from anon, public`.

### Teste de regressão anônimo (rodar após toda migration de banco)
```sql
-- Em transação; só leitura. Esperado: 0 linhas em tudo.
set local role anon;
select 'study_sessions', count(*) from study_sessions
union all select 'v_caderno_de_erros', count(*) from v_caderno_de_erros
union all select 'v_edital_cobertura', count(*) from v_edital_cobertura
union all select 'v_tec_questoes', count(*) from v_tec_questoes;
-- Acrescentar qualquer view nova. "permission denied" também é resultado aceitável.
```
Teste complementar: listar views sem invoker.
```sql
select c.relname from pg_class c
where c.relnamespace = 'public'::regnamespace and c.relkind = 'v'
  and not coalesce(c.reloptions @> array['security_invoker=true'], false);
-- Esperado: nenhuma linha.
```

### Nunca
- Colocar `service_role`, senha de banco ou token no repositório ou no frontend.
- Gravar dados de terceiros ou laudos pessoais em tabela legível por `anon`.
- Desligar RLS "só para testar" em produção.
- Aplicar SQL de segurança sem arquivo de migration correspondente.

## Configurações do painel Supabase (não versionadas)

Não consigo ler estas configurações pelo código; precisam de conferência manual no painel:

| Onde | O que conferir | Valor desejado |
|---|---|---|
| Authentication → Providers → Email | Confirmar e-mail; "Allow new users to sign up" | Confirmação ligada; cadastro desligado se uso for só seu |
| Authentication → Policies | Leaked password protection; comprimento mínimo | Ligado; ≥ 10 (o app aceita 6: `minlength="6"`) |
| Authentication → URL Configuration | Site URL e redirects | Só `https://gustavosiebra.github.io/painel-metricas-v2/` |
| Project Settings → API | `max_rows`; Exposed schemas | Conhecer o limite (D2); expor só `public` |
| Database → Backups | Plano e retenção | Conhecer a retenção real; ver roadmap |

## Resposta a incidente (resumo)

1. Suspeita de vazamento de dados: aplicar as correções S1/S2 e rodar o teste anônimo; consultar `Logs → API` do Supabase para ver acessos anônimos às views.
2. Suspeita de conta comprometida: trocar senha, revogar sessões (Authentication → Users), checar `profiles.is_admin`.
3. Suspeita de chave sensível exposta: **a `service_role` é a única que importa**; se aparecer no histórico do git, girá-la em Project Settings → API e tratar o histórico como comprometido.
4. Site fora do ar por CDN: ver `runbook-deploy-pages.md` e a correção S4.
