// Cobertura do edital por ITENS (extraído de mapaPage.js em 16/12/2026 para poder ser testado).
//
// Cada item do edital (cfg.secoes[].grupos[].itens[]) vem com `pos` (= exam_topics.position), `n`
// (peso: incidência na banca) e, opcionalmente, `lvl` (nível fixo informado à mão).
// `porTopico` é o Map pos -> { q, qa, ac, nSess, nCadernos } montado por concursoService.getMapaConcurso:
//   q  = questões feitas nos cadernos vinculados (volume, inclui caderno_erros)
//   qa/ac = base do % de acerto (sem caderno_erros).
//
// Definições:
//   t = itens já praticados (q >= 1)        a = itens com prática boa (q >= 30)
//   W* = os mesmos somados pelo peso `n`    semVinc = itens sem caderno vinculado e sem `lvl`
//   Itens sem `pos` e sem `lvl` (ex.: "Sem classificação") não são itens do edital e ficam de fora.
export const LIMITE_PRATICA_BOA = 30;

const vazio = () => ({ N: 0, t: 0, a: 0, W: 0, Wt: 0, Wa: 0, semVinc: 0, semPeso: 0 });

export function calcularCobertura(secoes, porTopico) {
  const cob = { e: vazio(), g: vazio() };
  for (const s of secoes || []) {
    const c = cob[s.tipo === "e" ? "e" : "g"];
    for (const g of s.grupos || []) {
      for (const i of g.itens || []) {
        if (i.pos == null && !i.lvl) continue;
        const temLink = i.pos != null && porTopico.has(i.pos);
        const q = i.lvl ? i.lvl.q : temLink ? porTopico.get(i.pos).q : 0;
        const w = i.n || 0;
        c.N++;
        c.W += w;
        if (!i.lvl && !temLink) c.semVinc++;
        if (!w) c.semPeso++;
        if (q > 0) { c.t++; c.Wt += w; }
        if (q >= LIMITE_PRATICA_BOA) { c.a++; c.Wa += w; }
      }
    }
  }
  return cob;
}

export function totalCobertura(cob) {
  const tot = {};
  for (const f of ["N", "t", "a", "semVinc", "semPeso"]) tot[f] = cob.e[f] + cob.g[f];
  return tot;
}
