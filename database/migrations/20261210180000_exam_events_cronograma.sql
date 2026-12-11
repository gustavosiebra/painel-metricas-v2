-- Cronograma de eventos por concurso (calendário "Datas importantes" do Dashboard).
-- Fontes: Anexo VII do Edital FCC 01/2026 (Maranhão) e Edital CETREDE 001/2026 +
-- Aditivo 01 de 07/12/2026 (Boa Viagem, prova 17/01/2027). Datas "previstas" nos
-- editais ("cronograma sujeito a alterações").
create table if not exists public.exam_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  exam_id uuid references public.exams(id) on delete cascade,
  event_date date not null,
  event_date_end date,
  tipo text not null default 'outro',
  title text not null,
  status text not null default 'pendente' check (status in ('pendente','feito','ignorado')),
  source text,
  created_at timestamptz not null default now()
);
create index if not exists exam_events_user_date_idx on public.exam_events(user_id, event_date);
alter table public.exam_events enable row level security;
drop policy if exists exam_events_own on public.exam_events;
create policy exam_events_own on public.exam_events for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Maranhão (FCC) — Anexo VII
insert into public.exam_events (user_id, exam_id, event_date, event_date_end, tipo, title, source)
select e.user_id, e.id, v.d::date, v.f::date, v.tipo, v.title, 'Edital FCC 01/2026, Anexo VII (datas previstas)'
from public.exams e
cross join (values
 ('2026-12-14','2026-12-16','isencao','Isenção da taxa: solicitação'),
 ('2026-12-14','2027-01-29','inscricao','Inscrições abertas'),
 ('2027-01-18',null,'isencao','Resultado dos pedidos de isenção'),
 ('2027-01-19','2027-01-20','recurso','Recurso do resultado da isenção'),
 ('2027-01-26',null,'isencao','Resultado da isenção após recursos'),
 ('2027-01-29',null,'inscricao','Último dia de inscrição'),
 ('2027-02-01',null,'pagamento','Último dia para pagar a inscrição (DARE)'),
 ('2027-02-16',null,'outro','Vagas reservadas e condições especiais deferidas'),
 ('2027-02-17','2027-02-18','recurso','Recurso: vagas reservadas e condições especiais'),
 ('2027-02-23',null,'outro','Resultado após recursos: vagas reservadas'),
 ('2027-03-04',null,'convocacao','Edital de convocação para as provas'),
 ('2027-04-04',null,'prova','PROVA objetiva e discursiva'),
 ('2027-04-05',null,'gabarito','Gabarito e questões (a partir das 17h)'),
 ('2027-04-06','2027-04-07','recurso','Recurso contra gabarito e questões'),
 ('2027-06-04',null,'resultado','Resultado preliminar (objetiva e discursiva)'),
 ('2027-06-07','2027-06-08','recurso','Vista das folhas e recurso do resultado preliminar'),
 ('2027-07-08',null,'resultado','Resultado definitivo (objetiva e discursiva)'),
 ('2027-07-13','2027-07-16','titulos','Apresentação de títulos'),
 ('2027-08-13',null,'titulos','Resultado preliminar dos títulos'),
 ('2027-08-16','2027-08-17','recurso','Recurso do resultado dos títulos'),
 ('2027-09-10',null,'titulos','Resultado definitivo dos títulos'),
 ('2027-09-17','2027-09-20','heteroidentificacao','Comissão de heteroidentificação'),
 ('2027-09-28',null,'heteroidentificacao','Resultado preliminar da heteroidentificação'),
 ('2027-09-29','2027-09-30','recurso','Recurso da heteroidentificação'),
 ('2027-11-03',null,'resultado','Resultado final')
) as v(d,f,tipo,title)
where e.status = 'ativo' and e.name ilike '%Maranh%'
  and not exists (select 1 from public.exam_events x where x.exam_id = e.id);

-- Boa Viagem (CETREDE) — prova e convocação conforme Aditivo 01 / quadro consolidado
insert into public.exam_events (user_id, exam_id, event_date, event_date_end, tipo, title, source)
select e.user_id, e.id, v.d::date, null, v.tipo, v.title, v.src
from public.exams e
cross join (values
 ('2026-12-10','inscricao','Homologação das inscrições','Edital CETREDE 001/2026, item 1.1'),
 ('2027-01-14','convocacao','Edital de convocação (local e horário)','COMPARATIVO_CONCURSOS_2027.md (edital base: "a partir de 07/01/2027"; conferir no site da CETREDE)'),
 ('2027-01-17','prova','PROVA objetiva e discursiva','Aditivo 01 de 07/12/2026 (edital base trazia 10/01)')
) as v(d,tipo,title,src)
where e.status = 'ativo' and e.name ilike '%Boa Viagem%'
  and not exists (select 1 from public.exam_events x where x.exam_id = e.id);
