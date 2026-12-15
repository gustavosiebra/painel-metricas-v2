// Tendência de acerto por disciplina (aba Histórico, visão geral).
//
// Regra: compara o acerto dos 2 últimos meses (mês atual + anterior) com o dos 2 meses anteriores a eles,
// com os acertos/questões SOMADOS (não média de percentuais).
//  - Cada janela precisa de pelo menos MIN_N_JANELA questões; senão "insuficiente".
//  - Diferença só conta se for distinguível de ruído: teste z de duas proporções com z >= Z_TENDENCIA
//    (mesmo z=1,2816 do Wilson de 90% usado no resto do painel). Abaixo disso, "estável".
// Não há limite arbitrário em pontos percentuais: com poucas questões, uma diferença grande ainda sai "estável".

export const Z_TENDENCIA = 1.2816;
export const MIN_N_JANELA = 30;

function chaveMes(ano, mesZeroBase) {
  const d = new Date(Date.UTC(ano, mesZeroBase, 1));
  return `${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, "0")}`;
}

// Chaves "AAAA-MM" dos últimos `n` meses terminando em `hoje`, do mais antigo ao mais recente.
export function ultimosMeses(n, hoje = new Date()) {
  const out = [];
  for (let i = n - 1; i >= 0; i--) out.push(chaveMes(hoje.getFullYear(), hoje.getMonth() - i));
  return out;
}

function somar(porMes, chaves) {
  let q = 0;
  let a = 0;
  for (const k of chaves) {
    const m = porMes.get(k);
    if (m) {
      q += m.q;
      a += m.a;
    }
  }
  return { q, a, pct: q > 0 ? (100 * a) / q : null };
}

// meses: [{ mes: "AAAA-MM-DD", questoes_total, acertos_total }] de uma disciplina (ou do total).
export function calcularTendencia(meses, hoje = new Date()) {
  const porMes = new Map();
  for (const m of meses) {
    const k = String(m.mes).slice(0, 7);
    const atual = porMes.get(k) || { q: 0, a: 0 };
    atual.q += Number(m.questoes_total) || 0;
    atual.a += Number(m.acertos_total) || 0;
    porMes.set(k, atual);
  }
  const [m3, m2, m1, m0] = ultimosMeses(4, hoje);
  const recente = somar(porMes, [m1, m0]);
  const anterior = somar(porMes, [m3, m2]);

  if (recente.q < MIN_N_JANELA || anterior.q < MIN_N_JANELA) {
    return { direcao: "insuficiente", recente, anterior, delta: null, z: null };
  }
  const delta = recente.pct - anterior.pct;
  const p = (recente.a + anterior.a) / (recente.q + anterior.q);
  const se = Math.sqrt(p * (1 - p) * (1 / recente.q + 1 / anterior.q));
  const z = se > 0 ? delta / 100 / se : 0;
  let direcao = "estavel";
  if (z >= Z_TENDENCIA) direcao = "alta";
  else if (z <= -Z_TENDENCIA) direcao = "queda";
  return { direcao, recente, anterior, delta, z };
}
