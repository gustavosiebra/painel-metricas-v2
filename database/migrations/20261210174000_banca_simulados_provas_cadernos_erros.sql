-- Simulados, provas oficiais e cadernos de erros sem banca: herdam a banca do concurso da sessão (12 sessões, 674 questões).
-- Os 2 cadernos de erros de "TCE 2026" (exame sem banca) ficam com Vunesp (banca do TCE SP). Aplicada via MCP em 10/12/2026.
update study_sessions s set board_id = e.board_id
from exams e
where e.id = s.exam_id and s.user_id='b0d56062-0a37-48de-ae34-5aa79be0aa2a' and s.status='ativo' and s.board_id is null
  and s.study_type in ('simulado','prova_oficial','caderno_erros') and e.board_id is not null
  and not exists (select 1 from study_session_boards b where b.session_id = s.id);
update study_sessions set board_id = (select id from exam_boards where name='Vunesp' order by created_at limit 1)
where id in ('8c5de32b-7a14-4dac-8c22-660780599f4a','4353d580-14bf-4992-895b-6d7ed9087247') and board_id is null;
insert into study_session_boards (user_id, session_id, board_id)
select s.user_id, s.id, s.board_id from study_sessions s
where s.user_id='b0d56062-0a37-48de-ae34-5aa79be0aa2a' and s.status='ativo' and s.board_id is not null
  and s.study_type in ('simulado','prova_oficial','caderno_erros')
  and not exists (select 1 from study_session_boards b where b.session_id = s.id);
