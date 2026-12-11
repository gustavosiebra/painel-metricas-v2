-- Maranhão: horas de Edificações não entram em "Horas estudadas fora deste edital" (edital não traz Edificações).
update exam_map_config c set config = jsonb_set(config, '{horas,ignorar}', '["Edificações"]'::jsonb, true)
from exams e where e.id = c.exam_id and e.name ilike '%Maranh%';
