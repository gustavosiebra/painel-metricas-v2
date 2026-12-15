# Bibliotecas de terceiros (vendor)

Arquivos copiados para o repositório para o site não depender de CDN (auditoria 16/12/2026, S4).

| Arquivo | Biblioteca | Versão | Licença |
|---|---|---|---|
| `chart.umd.js` | Chart.js | 4.4.4 | MIT |
| `html2canvas.min.js` | html2canvas | 1.4.1 | MIT |
| `supabase-js.2.120.0.esm.js` | @supabase/supabase-js (+ dependências empacotadas) | 2.120.0 | MIT |

## Como regenerar o supabase-js

```
mkdir bundle && cd bundle && npm init -y
npm install @supabase/supabase-js@<versao> esbuild
echo 'export { createClient } from "@supabase/supabase-js";' > entry.js
npx esbuild entry.js --bundle --format=esm --platform=browser --target=es2020 --minify --legal-comments=none --outfile=supabase-js.<versao>.esm.js
```

Copie o resultado para esta pasta, ajuste o import em `frontend/js/supabaseClient.js` e teste login, logout e recuperação de senha antes de publicar. O Supabase publica as versões em https://github.com/supabase/supabase-js/releases.
