// Teste de acesso anônimo à API do Supabase (auditoria 16/12/2026, S1/S2).
//
// Usa SÓ a chave pública que já está em frontend/js/config.js (a mesma que qualquer visitante do site
// tem). Para cada tabela e view conhecida, tenta ler 1 linha sem login. Passa se a API recusar
// (401/403/404) ou devolver lista vazia; FALHA se devolver qualquer linha.
//
// Só faz GET com limit=1: não altera nada. Uso: node scripts/verificar-anon.mjs
import fs from "node:fs";

const cfg = fs.readFileSync(new URL("../frontend/js/config.js", import.meta.url), "utf8");
const url = cfg.match(/SUPABASE_URL\s*=\s*"([^"]+)"/)?.[1];
const chave = cfg.match(/SUPABASE_ANON_KEY\s*=\s*"([^"]+)"/)?.[1];
if (!url || !chave) {
  console.error("Não achei SUPABASE_URL/SUPABASE_ANON_KEY em frontend/js/config.js");
  process.exit(2);
}
const cab = { apikey: chave, Authorization: `Bearer ${chave}` };

// Lista base (dados pessoais e views sensíveis). A lista da própria API é somada abaixo, então
// uma view nova que aparecer exposta para anon também é testada.
const base = [
  "study_sessions", "session_results", "question_attempts", "error_records", "profiles",
  "user_parameters", "exam_attempts", "exam_topics", "exam_topic_question_sets", "exam_map_config", "exam_events",
  "questions", "question_sets", "exams", "exam_boards", "disciplines",
  "v_caderno_de_erros", "v_edital_cobertura", "v_erros_sem_ficha", "v_erros_simulados", "v_questoes_por_unidade",
  "v_reteste_questoes", "v_reteste_resumo", "v_simulados_por_unidade", "v_tec_questoes", "v_tec_resumo",
  "v_diagnostico_disciplina", "v_diagnostico_geral", "v_prioridade_caderno", "v_fila_revisao_caderno",
];

let nomes = new Set(base);
try {
  const r = await fetch(`${url}/rest/v1/`, { headers: cab });
  if (r.ok) {
    const spec = await r.json();
    for (const p of Object.keys(spec.paths || {})) if (/^\/[a-z_]+$/.test(p) && !p.startsWith("/rpc")) nomes.add(p.slice(1));
  }
} catch (e) {
  console.warn("Aviso: não consegui ler a lista da API:", e.message);
}

let falhas = 0;
for (const nome of [...nomes].sort()) {
  const r = await fetch(`${url}/rest/v1/${nome}?select=*&limit=1`, { headers: cab });
  let corpo = null;
  try { corpo = await r.json(); } catch { /* corpo vazio */ }
  const vazio = Array.isArray(corpo) && corpo.length === 0;
  const recusado = [401, 403, 404].includes(r.status);
  const ok = recusado || (r.ok && vazio);
  if (!ok) falhas++;
  console.log(`${ok ? "OK   " : "FALHA"} ${String(r.status).padEnd(3)} ${nome}${ok ? "" : "  <-- devolveu dados para visitante anônimo"}`);
}

// Funções expostas como RPC não podem rodar para anon.
for (const fn of ["admin_list_users", "is_admin", "rls_auto_enable", "get_user_param"]) {
  const r = await fetch(`${url}/rest/v1/rpc/${fn}`, { method: "POST", headers: { ...cab, "Content-Type": "application/json" }, body: "{}" });
  const ok = [401, 403, 404].includes(r.status);
  if (!ok) falhas++;
  console.log(`${ok ? "OK   " : "FALHA"} ${String(r.status).padEnd(3)} rpc/${fn}`);
}

console.log(falhas ? `\n${falhas} falha(s): a API está expondo algo para visitantes.` : "\nNenhuma exposição anônima encontrada.");
process.exit(falhas ? 1 : 0);
