// eventosService — cronograma de eventos dos concursos (tabela exam_events).
// Datas vêm dos editais (migration 20261210180000) ou do botão "Minha data".

import { supabase } from "../supabaseClient.js";

export async function listEventos() {
  const { data, error } = await supabase
    .from("exam_events")
    .select("id, exam_id, event_date, event_date_end, tipo, title, status, source, exams(name)")
    .order("event_date", { ascending: true });
  if (error) throw error;
  return (data || []).map((e) => ({
    id: e.id,
    examId: e.exam_id,
    examName: e.exams?.name || null,
    date: e.event_date,
    dateEnd: e.event_date_end,
    tipo: e.tipo,
    title: e.title,
    status: e.status,
    source: e.source,
  }));
}

export async function criarEvento({ date, title }) {
  const { data: u } = await supabase.auth.getUser();
  const { error } = await supabase
    .from("exam_events")
    .insert({ user_id: u?.user?.id, event_date: date, title, tipo: "minha", source: "Cadastro manual" });
  if (error) throw error;
}

export async function setStatusEvento(id, status) {
  const { error } = await supabase.from("exam_events").update({ status }).eq("id", id);
  if (error) throw error;
}
