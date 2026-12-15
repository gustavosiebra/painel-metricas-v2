# Operação, manutenção e recriação do zero

Como alterar, publicar, recuperar e reconstruir o painel. **Aviso:** a seção de recriação só funciona por completo depois de resolver D1 (migrations faltantes no repositório). Até lá, o único registro completo do esquema é o próprio banco.

## 1. Fluxo de trabalho padrão

1. Alterar arquivos do repositório (frontend, migrations, docs, changelog).
2. Alteração de banco: escrever a migration em `database/migrations/AAAAMMDDHHMMSS_nome.sql`, **aplicar a partir do arquivo** (MCP `apply_migration` ou `supabase db push`) e conferir com `SELECT`.
3. Verificar JavaScript: `node --check arquivo.js` (cópia para `.mjs` se necessário). Não deixar `?v=` no código.
4. Registrar no topo de `changelog/CHANGELOG.md` (data, o que mudou, nome da migration).
5. Commit e push para `main` (comando padrão abaixo). O push em `frontend/**` publica o site.
6. Abrir o site, recarregar com Ctrl+Shift+R, conferir a tela alterada; no celular, aba anônima se parecer em cache.

Comando de commit (PowerShell, cmd e Git Bash; barras normais, mensagem sem acento):

```
cd "C:/Users/gusta/Dropbox/github/painel-metricas-v2"
git add frontend database/migrations changelog/CHANGELOG.md docs
git commit -m "painel: descricao curta sem acento"
git push origin main
```

Nunca adicionar `database/_migrations_export_20261020.csv` (apenas referência de formato).

## 2. Publicação (GitHub Pages)

`push` em `main` com mudanças em `frontend/**`, `scripts/inject-cache-version.mjs` ou no workflow dispara `deploy-pages.yml`:

1. **build**: checkout → configura Pages → Node 24 → `node scripts/inject-cache-version.mjs <sha>` (acrescenta `?v=<sha>` em tags e imports, só na cópia) → empacota `frontend/`.
2. **deploy**: diagnóstico do Pages (não bloqueia) → `actions/deploy-pages`.

URL: `https://gustavosiebra.github.io/painel-metricas-v2/`. Deploy preso em `deployment_queued`: seguir `runbook-deploy-pages.md` (`scripts/destravar-pages.sh --cancelar`).

**Alterações só de banco não disparam deploy** (e não precisam).

## 3. Banco: operações comuns

| Tarefa | Como |
|---|---|
| Ver migrations aplicadas | `list_migrations` (MCP) ou `select * from supabase_migrations.schema_migrations order by version` |
| Aplicar migration | MCP `apply_migration` com o conteúdo do arquivo (cria registro com carimbo próprio) |
| Rodar consulta | MCP `execute_sql`. Vários comandos viram **uma transação**: um erro desfaz tudo; só o último resultado volta |
| Testar como visitante | `set local role anon; …` dentro da mesma chamada (ver `04-seguranca.md`) |
| Conferir segurança | MCP `get_advisors` (security e performance), a cada mudança de esquema |
| Criar usuário | Authentication → Users (painel) ou cadastro no app; o trigger cria o `profiles` |
| Tornar alguém admin | `update public.profiles set is_admin = true where id = '…'` como `postgres` (o trigger bloqueia pelo app) |

IDs fixos úteis: projeto `acejxzfrrlhhnxlzromf`; seu usuário `b0d56062-0a37-48de-ae34-5aa79be0aa2a`.

## 4. Backup e restauração

Não verifiquei o plano do projeto nem a retenção de backup (item "Database → Backups" em `04-seguranca.md`). Recomendação independente do plano: exportar periodicamente os **dados** (`pg_dump --data-only` do esquema `public` ou CSV por tabela) para fora do Supabase, e guardar junto o esquema (`pg_dump --schema-only`). Sem isso, a recriação depende de reaplicar migrations e recarregar dados à mão (cadernos, edital, sessões).

## 5. Recriar o ambiente do zero

Pré-requisito: resolver D1 (exportar as migrations ausentes) **ou** restaurar um dump do esquema.

1. **Supabase**: criar projeto (região us-east-2 era a original); anotar URL e chave publishable (Project Settings → API).
2. **Esquema**: aplicar, em ordem de carimbo (`supabase_migrations.schema_migrations`, não de nome de arquivo), todas as migrations de `database/migrations/`. Pontos de atenção:
   - 0000–0034 (jul/2026) criam tipos, tabelas-base, RLS e views iniciais; os arquivos `NNNN_` e `AAAAMMDDHHMMSS_` convivem (`database/migrations/README.md`).
   - `0040`–`0042` e `0136` têm nome repetido: a ordem vale pelo carimbo.
   - Migrations de **carga** (simulados, cadernos, edital, laudos) misturam esquema e dados; a recriação "limpa" pode pular as de dado pessoal.
   - Depois de aplicar tudo: rodar as consultas de verificação de `04-seguranca.md` (views sem invoker deve dar 0 linhas).
3. **Auth**: conferir a tabela de configurações de `04-seguranca.md`; criar o usuário; confirmar que o trigger criou o `profiles`.
4. **Dados mestres**: bancas e disciplinas globais (`user_id` nulo) vêm de migrations; concursos, editais e cadernos pessoais vêm das migrations de carga ou de reimportação.
5. **Frontend**: editar `frontend/js/config.js` com a nova URL e chave; no GitHub, Settings → Pages → Source: GitHub Actions; fazer push em `main`.
6. **Verificação final**: login, abrir Dashboard, Edital, Mapa; teste `anon` com 0 linhas; `get_advisors`.

## 6. Convenções

- **Migrations**: formato `AAAAMMDDHHMMSS_nome_em_snake_case.sql`; uma finalidade por arquivo; cabeçalho com data, motivo e como reverter; `create or replace`/`if not exists` quando possível; nunca editar migration já aplicada (criar outra).
- **Frontend**: um arquivo por tela em `pages/`; acesso a dados só em `services/`; escapar todo texto de banco com `escapeHtml`; sem `localStorage` para dado de negócio.
- **Nomes de tela e coluna**: curtos, diretos, em linguagem simples (decisão de produto de 15–16/12/2026: ver changelog); explicações longas vão para "Fontes e observações" do Mapa.
- **Dados reais x teste**: filtrar sempre por `user_id`; dado sintético tem `metadata.synthetic_test_data = true`.
- **Changelog**: entrada nova no topo, formato `- AAAA-MM-DD: o que mudou (arquivo/migration)`.

## 7. Diagnóstico de problemas comuns

| Sintoma | Causa provável | O que fazer |
|---|---|---|
| Tela em branco, console com 404 em `esm.sh/@supabase/…` | CDN do supabase-js falhou | Recarregar; correção definitiva S4 |
| Site mostra versão antiga no celular | Cache do `index.html` ou do app instalado | Aba anônima; limpar dados do site; remover e recolocar o ícone |
| Deploy preso em `deployment_queued` | Publicação travada na fila do Pages | `runbook-deploy-pages.md` |
| Números do Mapa menores que o esperado | Limite de 1.000 linhas (D2) ou cadernos sem vínculo | Paginação; conferir `exam_topic_question_sets` |
| Mapa de um concurso novo vazio | Falta linha em `exam_map_config` ou `pos` não casa com `exam_topics` | Seção 7.3 de `03-regras-e-parametros.md` |
| `permission denied for view …` como `anon` | Esperado (privilégio negado) | Nenhuma ação |
