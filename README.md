# Painel de Métricas dos Estudos — V2

Aplicação web pessoal para acompanhar o estudo para concursos públicos: registra sessões e resultados de questões, calcula indicadores por disciplina, caderno e concurso (incluindo o intervalo de Wilson) e mostra prioridades e o Mapa de Estudo de cada edital.

Site: https://gustavosiebra.github.io/painel-metricas-v2/

## Stack

- Banco e autenticação: Supabase (PostgreSQL 17, Auth, RLS)
- Frontend: HTML + CSS + JavaScript puro (módulos ES, sem framework e sem build)
- Gráficos: Chart.js (local, `frontend/vendor/`)
- Hospedagem: GitHub Pages, publicada por GitHub Actions

## Documentação

Tudo está em [`docs/`](docs/README.md): arquitetura, modelo de dados, regras e parâmetros, segurança, operação e recriação, auditoria e roadmap.

## Estrutura

```
database/migrations/   SQL aplicado no Supabase (ver docs/05 e D1 da auditoria)
frontend/              HTML, CSS, JS (pages, services, components, utils, vendor)
docs/                  documentação
scripts/               cache-busting do deploy e utilitário do Pages
changelog/             histórico de mudanças (mais recente no topo)
tests/                 vazio (ver docs/06, C1)
```

## Regras que não se negociam

1. Nunca escrever `?v=` à mão no código (o deploy injeta).
2. Mudança de banco = arquivo de migration versionado, aplicado a partir dele.
3. Toda view nova com `security_invoker = true`; toda tabela nova com RLS (ver `docs/04-seguranca.md`).
4. Não gravar no banco sem pedido do usuário.
5. Nunca commitar `service_role`, senhas ou `.env`.

Detalhes e comando de commit: `docs/regras-de-trabalho.md` e `docs/05-operacao-e-recriacao.md`.
