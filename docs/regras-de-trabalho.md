# Regras de trabalho do painel

Regras fixas para quem alterar o frontend. Registradas a pedido do Gustavo para não se perderem.

## 1. Cache no celular: NÃO escrever `?v=` à mão

O deploy (`.github/workflows/deploy-pages.yml` + `scripts/inject-cache-version.mjs`)
já acrescenta `?v=<sha do commit>` em `<link>`, `<script>` e nos imports dos
módulos JS da cópia publicada. O código-fonte no git nunca leva `?v=`. Em
10/12/2026 escrevi `?v=` à mão por engano (revertido): não repetir.

Se o celular mostrar versão antiga com o site já publicado (conferir o arquivo no
site publicado, não só no git), o que está em cache é o `index.html` ou o app
instalado na tela inicial. Teste em aba anônima; se estiver certo lá, limpe os
dados do site no Safari ou remova e recoloque o ícone da tela inicial.

## 2. Commit

Toda entrega que altera arquivos do repositório termina com o comando de commit
pronto. Formato que funciona no PowerShell, no cmd e no Git Bash: caminho com
barras normais (`/`) entre aspas, um comando por linha, mensagem sem acento.
No Git Bash, barras invertidas em `cd C:\Users\...` são consumidas e dão erro.

```
cd "C:/Users/gusta/Dropbox/github/painel-metricas-v2"
git add frontend database/migrations changelog/CHANGELOG.md docs
git commit -m "painel: descricao curta sem acento"
git push origin main
```

Não incluir `database/_migrations_export_20261020.csv` (só formato).

## 3. Banco

Não gravar no banco sem o Gustavo pedir ou enviar resultados. Consultas devem
filtrar `user_id` e `status = 'ativo'`: o banco tem outros usuários e dados
sintéticos (`metadata.synthetic_test_data = true`).
