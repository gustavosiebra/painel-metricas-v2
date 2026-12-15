# Documentação do painel

Objetivo: permitir **entender, manter e recriar** o painel sem depender de memória de conversa. Estado verificado em 16/12/2026.

| Documento | Responde a |
|---|---|
| [01-arquitetura.md](01-arquitetura.md) | Como o sistema é montado; telas, serviços, onde cada regra mora |
| [02-modelo-de-dados.md](02-modelo-de-dados.md) | Tabelas, relações, views, funções, tipos, convenções |
| [03-regras-e-parametros.md](03-regras-e-parametros.md) | Fórmulas (Wilson, classificação), parâmetros, lógica do Mapa, formato do JSON do Mapa |
| [04-seguranca.md](04-seguranca.md) | Modelo de ameaça, controles, regras ao criar tabela/view/função, teste anônimo, configurações do painel |
| [05-operacao-e-recriacao.md](05-operacao-e-recriacao.md) | Fluxo de trabalho, deploy, banco, backup, recriação do zero, diagnóstico |
| [06-auditoria-2026-12-16.md](06-auditoria-2026-12-16.md) | Achados com severidade, prova e correção proposta |
| [07-roadmap.md](07-roadmap.md) | Melhorias previstas e possíveis, com origem e esforço |
| [regras-de-trabalho.md](regras-de-trabalho.md) | Regras fixas de edição (cache, commit, banco) |
| [runbook-deploy-pages.md](runbook-deploy-pages.md) | O que fazer quando o deploy do Pages trava |

## Leitura sugerida

- Quer **corrigir a segurança agora**: `06` (S1, S2, S5) → `04`.
- Quer **entender uma métrica**: `03`.
- Quer **recriar tudo**: `05` (e resolver D1 antes) → `02`.
- Quer **mudar o Mapa de um concurso**: `03`, seção 7.

## Convenções destes documentos

- "Verificado" = conferido no código ou no banco nesta data; "inferência" = conclusão minha, não observada diretamente.
- Os números (quantidade de tabelas, views, sessões) mudam com o tempo; a data de verificação está em cada arquivo. Ao alterar o esquema ou uma regra, atualizar o documento correspondente **no mesmo commit**.
- Nada aqui contém segredo. A chave pública do Supabase está em `frontend/js/config.js` por desenho.

## Limites conhecidos desta documentação

- Definições completas de 26 das 32 views não foram reproduzidas (apenas finalidade pelo nome e migration de origem). A fonte de verdade é o banco.
- Configurações do painel Supabase (Auth, backups, `max_rows`) não são legíveis por código; ver tabela em `04-seguranca.md`.
- Os arquivos de edital, provas e análises de banca ficam em `Concursos/2027` no computador, fora do repositório.
