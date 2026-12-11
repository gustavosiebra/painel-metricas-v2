-- Boa Viagem: cronograma retificado (Aditivo 01 de 07/12/2026 + página do concurso, 10/12/2026).
-- Curitiba: Anexo III do Edital Normativo 5/2026 (Retificação 3), eventos a partir da prova.
delete from public.exam_events where exam_id in (select id from public.exams where name ilike '%Boa Viagem%');

insert into public.exam_events (user_id, exam_id, event_date, event_date_end, tipo, title, status, source)
select e.user_id, e.id, v.d::date, v.f::date, v.tipo, v.title, 'pendente', 'CETREDE: Aditivo 01 ao Edital 001/2026 e cronograma da página do concurso (datas previstas)'
from public.exams e
cross join (values
 ('2026-12-17',null,'inscricao','Último dia de inscrição (prorrogado)'),
 ('2026-12-18',null,'pagamento','Último dia para pagar o boleto'),
 ('2026-12-28',null,'inscricao','Homologação das inscrições'),
 ('2026-12-29','2026-12-30','recurso','Recurso contra indeferimento da inscrição'),
 ('2027-01-14',null,'convocacao','Edital de convocação (local, horário e sala)'),
 ('2027-01-17',null,'prova','PROVA objetiva e discursiva (nível superior: 08h às 12h)'),
 ('2027-01-20',null,'gabarito','Gabaritos preliminares'),
 ('2027-01-21','2027-01-22','recurso','Recurso contra gabaritos preliminares'),
 ('2027-02-02',null,'gabarito','Gabaritos oficiais/definitivos'),
 ('2027-02-04',null,'resultado','Resultado das provas objetivas (NFPO)'),
 ('2027-02-15',null,'resultado','Resultado da prova discursiva (NP3)'),
 ('2027-02-22',null,'titulos','Edital da prova de títulos'),
 ('2027-02-23','2027-02-24','titulos','Entrega de títulos'),
 ('2027-03-08',null,'titulos','Resultado da prova de títulos'),
 ('2027-03-09','2027-03-10','recurso','Recurso contra resultado de títulos'),
 ('2027-03-18',null,'resultado','Resultado do concurso (preliminar)')
) as v(d,f,tipo,title)
where e.status = 'ativo' and e.name ilike '%Boa Viagem%';

insert into public.exam_events (user_id, exam_id, event_date, event_date_end, tipo, title, status, source)
select e.user_id, e.id, v.d::date, v.f::date, v.tipo, v.title,
       case when coalesce(v.f, v.d)::date < date '2026-12-10' then 'feito' else 'pendente' end,
       'Edital Normativo 5/2026 PMC, Anexo III (Retificação 3); projeção sujeita a alterações'
from public.exams e
cross join (values
 ('2026-12-06',null,'prova','Prova objetiva'),
 ('2026-12-07',null,'gabarito','Gabarito preliminar e caderno de questões'),
 ('2026-12-08','2026-12-09','recurso','Recurso contra gabarito preliminar'),
 ('2027-01-06',null,'gabarito','Parecer dos recursos contra o gabarito'),
 ('2027-01-06',null,'resultado','Resultado preliminar da prova objetiva e folhas de respostas'),
 ('2027-01-07','2027-01-08','recurso','Recurso contra resultado preliminar'),
 ('2027-01-14',null,'resultado','Resultado definitivo da prova objetiva'),
 ('2027-01-14',null,'heteroidentificacao','Convocação: heteroidentificação, PcD e prova de títulos'),
 ('2027-01-15','2027-01-19','titulos','Upload dos títulos'),
 ('2027-01-23','2027-01-24','heteroidentificacao','Heteroidentificação online'),
 ('2027-02-04',null,'resultado','Preliminares: heteroidentificação, PcD e títulos'),
 ('2027-02-05','2027-02-08','recurso','Recurso contra resultados preliminares'),
 ('2027-02-16',null,'resultado','Resultados definitivos e classificação final'),
 ('2027-02-17','2027-02-18','recurso','Recurso contra classificação final'),
 ('2027-02-25',null,'resultado','Homologação do resultado final')
) as v(d,f,tipo,title)
where e.name ilike '%Curitiba%' and not exists (select 1 from public.exam_events x where x.exam_id = e.id);
