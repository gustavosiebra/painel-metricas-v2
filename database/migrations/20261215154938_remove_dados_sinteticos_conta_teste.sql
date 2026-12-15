-- Auditoria 16/12/2026 (D5): remove as 2.400 sessoes sinteticas da conta de teste gustavosiebra@hotmail.com.
-- Criterio: user_id da conta de teste E metadata.synthetic_test_data = true. Conta e as 24 sessoes reais/de exemplo ficam.
-- session_results e question_attempts saem por ON DELETE CASCADE. Irreversivel (dados eram gerados).
delete from public.study_sessions
where user_id = 'ab9deffc-4f12-47f3-be38-4a5acd6eb991'
  and metadata->>'synthetic_test_data' = 'true';
