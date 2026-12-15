// priorityService — leitura de v_prioridade_caderno (Fase 5-B / recorrência
// histórica cruzada com Wilson do caderno). Só leitura — a view já faz todo
// o cálculo no banco (RLS + security_invoker cuidam do escopo por usuário).

import { supabase } from "../supabaseClient.js";
import { fetchAll } from "../utils/fetchAll.js";

export async function listPriority({ disciplineId } = {}) {
  // Paginado: a view tem mais de 1.000 linhas (auditoria D2). Ordem total = rank + id do caderno.
  const montar = () => {
    let query = supabase
      .from("v_prioridade_caderno")
      .select(
        "question_set_id, caderno_nome, discipline_id, disciplina_nome, bancas_consideradas, recorrencia_ajustada, classificacao_recorrencia, classificacao_dispersao, questoes_total, wilson_pct, classificacao_wilson, prioridade_rank, classificacao_prioridade"
      )
      .order("prioridade_rank", { ascending: true })
      .order("question_set_id", { ascending: true });
    if (disciplineId) query = query.eq("discipline_id", disciplineId);
    return query;
  };

  const { data, error } = await fetchAll(montar);
  if (error) throw error;
  return data;
}
