// Leitura paginada (auditoria 16/12/2026, D2).
//
// O PostgREST do Supabase devolve no máximo 1.000 linhas por requisição (limite padrão do
// projeto) e NÃO avisa quando corta: a tela só mostra menos linhas. Em 16/12/2026 isso já
// acontecia com v_prioridade_caderno (1.596 linhas) e question_sets (1.621 visíveis).
//
// Uso: o argumento é uma FUNÇÃO que monta a consulta (cada página precisa de um builder novo)
// e ela deve terminar com .order(...) por uma coluna ÚNICA (ou um conjunto único de colunas):
// sem ordem estável, páginas podem repetir ou pular linhas.
//
//   const { data, error } = await fetchAll(() =>
//     supabase.from("study_sessions").select("id, occurred_at").eq("status", "ativo").order("id"));
//
// Devolve o mesmo formato { data, error } do supabase-js, então o resto do código não muda.
const PAGINA = 1000;
const TETO = 100000; // trava de segurança contra laço infinito

export async function fetchAll(montar) {
  const linhas = [];
  for (let de = 0; de < TETO; de += PAGINA) {
    const { data, error } = await montar().range(de, de + PAGINA - 1);
    if (error) return { data: null, error };
    const bloco = data || [];
    linhas.push(...bloco);
    if (bloco.length < PAGINA) break;
  }
  return { data: linhas, error: null };
}
