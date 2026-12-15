// concursoService — concurso ativo (seletor global, 10/12/2026) e dados do Mapa ao vivo.
//
// O concurso ativo vive em localStorage (só preferência de leitura: não altera
// nenhum dado). "" = Todos. O seletor global filtra as telas por DISCIPLINAS DO
// EDITAL (exam_topics); não filtra sessões por exam_id, porque pouquíssimas
// sessões carregam essa marcação e o estudo de uma disciplina vale para todos
// os concursos que a cobram.

import { supabase } from "../supabaseClient.js";
import { fetchAll } from "../utils/fetchAll.js";

const CHAVE = "painel.concursoAtivo";
export const SEM_DISC = "__sem_disciplina__";

export function getConcursoAtivo() {
  try {
    return localStorage.getItem(CHAVE) || "";
  } catch {
    return "";
  }
}

export function setConcursoAtivo(id) {
  try {
    if (id) localStorage.setItem(CHAVE, id);
    else localStorage.removeItem(CHAVE);
  } catch {
    /* storage indisponível: o seletor só não persiste */
  }
}

// Concursos ativos que têm edital carregado primeiro; os demais ativos depois.
export async function listConcursosAtivos() {
  const [exams, topics] = await Promise.all([
    supabase.from("exams").select("id, name, exam_date, board_id, status, exam_boards(name)").eq("status", "ativo").order("exam_date", { ascending: true, nullsFirst: false }),
    fetchAll(() => supabase.from("exam_topics").select("id, exam_id").order("id")),
  ]);
  if (exams.error) throw exams.error;
  const comEdital = new Set((topics.data || []).map((t) => t.exam_id));
  return (exams.data || [])
    .map((e) => ({ id: e.id, name: e.name, examDate: e.exam_date, boardId: e.board_id, boardName: e.exam_boards?.name || null, temEdital: comEdital.has(e.id) }))
    .filter((e) => e.temEdital)
    // Concursos já realizados não aparecem (pedido do usuário, 10/12/2026).
    .filter((e) => !e.examDate || e.examDate >= new Date().toISOString().slice(0, 10));
}

// Nomes das disciplinas do painel presentes no edital do concurso.
export async function getDisciplinasDoConcurso(examId) {
  if (!examId) return null;
  const { data, error } = await supabase.from("exam_topics").select("disciplines(name)").eq("exam_id", examId).not("discipline_id", "is", null);
  if (error) throw error;
  return new Set((data || []).map((r) => r.disciplines?.name).filter(Boolean));
}

// Tudo que o Mapa precisa, já agregado por disciplina.
export async function getMapaConcurso(examId) {
  const [exam, topics, diag, sessoes, cfg, links] = await Promise.all([
    supabase.from("exams").select("id, name, exam_date, board_id, exam_boards(name)").eq("id", examId).single(),
    supabase.from("exam_topics").select("id, position, name, grupo, tec_count, notes, discipline_id, disciplines(name)").eq("exam_id", examId).order("position"),
    supabase.from("v_diagnostico_disciplina").select("disciplina_nome, questoes_total, acertos_total, wilson_pct, classificacao"),
    fetchAll(() =>
      supabase
        .from("study_sessions")
        .select("id, discipline_id, board_id, exam_id, question_set_id, duration_minutes, study_type, disciplines(name), session_results(questions_total, correct_total), study_session_boards(board_id)")
        .eq("status", "ativo")
        .order("id")
    ),
    supabase.from("exam_map_config").select("config").eq("exam_id", examId).maybeSingle(),
    fetchAll(() => supabase.from("exam_topic_question_sets").select("topic_id, question_set_id").order("id")),
  ]);
  for (const r of [exam, topics, diag, sessoes, cfg, links]) if (r.error) throw r.error;

  const boardId = exam.data.board_id;
  // Decisão de 16/12/2026 (auditoria D3): ACERTO usa só os tipos das views SQL (v_diagnostico_*).
  // caderno_erros é revisão de questões já erradas: entra no VOLUME (já pratiquei, questões feitas),
  // mas não no % de acerto, que ficaria inflado por reencontro.
  const TIPOS_ACERTO = new Set(["questao", "simulado", "prova_oficial", "discursiva"]);
  const MEDIVEL = new Set([...TIPOS_ACERTO, "caderno_erros"]);
  const porDisc = new Map();
  const get = (nome) => {
    if (!porDisc.has(nome)) porDisc.set(nome, { horasTotal: 0, horasConcurso: 0, qBancaUnica: 0, acBancaUnica: 0, qMulti: 0, qConcurso: 0, acConcurso: 0 });
    return porDisc.get(nome);
  };
  for (const s of sessoes.data || []) {
    const nome = s.disciplines?.name || SEM_DISC;
    const d = get(nome);
    const h = Number(s.duration_minutes || 0) / 60;
    d.horasTotal += h;
    if (s.exam_id === examId) d.horasConcurso += h;
    // Questões feitas em sessões marcadas com ESTE concurso (qualquer banca): "estudo feito para este concurso".
    if (s.exam_id === examId && TIPOS_ACERTO.has(s.study_type)) {
      const rc = Array.isArray(s.session_results) ? s.session_results[0] : s.session_results;
      if (rc) {
        d.qConcurso += Number(rc.questions_total || 0);
        d.acConcurso += Number(rc.correct_total || 0);
      }
    }
    if (!MEDIVEL.has(s.study_type) || !boardId) continue;
    const res = Array.isArray(s.session_results) ? s.session_results[0] : s.session_results;
    if (!res) continue;
    const bancas = new Set([s.board_id, ...(s.study_session_boards || []).map((b) => b.board_id)].filter(Boolean));
    if (!bancas.has(boardId)) continue;
    if (bancas.size === 1) {
      if (TIPOS_ACERTO.has(s.study_type)) {
        d.qBancaUnica += Number(res.questions_total || 0);
        d.acBancaUnica += Number(res.correct_total || 0);
      }
    } else {
      d.qMulti += Number(res.questions_total || 0);
    }
  }
  const diagPorNome = new Map((diag.data || []).map((r) => [r.disciplina_nome, r]));

  // Nível por item do edital: sessões de questões cujo caderno (question_set) está vinculado ao tópico
  // (exam_topic_question_sets). Todas as bancas; sessões sem caderno vinculado não entram.
  const posPorTopico = new Map((topics.data || []).map((t) => [t.id, t.position]));
  const setsPorPos = new Map();
  for (const l of links.data || []) {
    const pos = posPorTopico.get(l.topic_id);
    if (pos == null) continue;
    if (!setsPorPos.has(pos)) setsPorPos.set(pos, new Set());
    setsPorPos.get(pos).add(l.question_set_id);
  }
  const porTopico = new Map();
  for (const [pos, sets] of setsPorPos) {
    // q = volume (todas as sessões com questões, inclui caderno_erros); qa/ac = base do % de acerto (sem caderno_erros).
    let q = 0, qa = 0, ac = 0, nSess = 0;
    for (const s of sessoes.data || []) {
      if (!s.question_set_id || !sets.has(s.question_set_id)) continue;
      const res = Array.isArray(s.session_results) ? s.session_results[0] : s.session_results;
      if (!res || !Number(res.questions_total)) continue;
      q += Number(res.questions_total);
      if (TIPOS_ACERTO.has(s.study_type)) {
        qa += Number(res.questions_total);
        ac += Number(res.correct_total || 0);
      }
      nSess += 1;
    }
    porTopico.set(pos, { q, qa, ac, nSess, nCadernos: sets.size });
  }
  return {
    porTopico,
    config: cfg.data?.config || null,
    exam: { id: exam.data.id, name: exam.data.name, examDate: exam.data.exam_date, boardName: exam.data.exam_boards?.name || null },
    topicos: (topics.data || []).map((t) => ({
      id: t.id,
      name: t.name,
      grupo: t.grupo || "Sem grupo",
      tec: t.tec_count,
      disciplina: t.disciplines?.name || null,
      notes: t.notes,
    })),
    diagPorNome,
    porDisc,
  };
}
