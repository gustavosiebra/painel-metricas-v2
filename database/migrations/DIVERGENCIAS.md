# Divergências entre arquivos e banco (16/12/2026)

Comparação por linhas de SQL (sem comentários) entre cada arquivo deste diretório e o registro de mesmo nome em `supabase_migrations.schema_migrations`. Origem: auditoria `docs/06-auditoria-2026-12-16.md`, item D1. **O banco é a fonte de verdade do que foi registrado.** Este arquivo não é lido por nenhuma ferramenta.

## 1. Arquivo substituído pelo aplicado

O arquivo não continha o que foi aplicado (0–17% das linhas em comum). O conteúdo anterior está no histórico do git. As cópias idênticas em `_registrado_no_banco/` podem ser apagadas (o ambiente de trabalho não conseguiu removê-las).

| Arquivo | Versão registrada |
|---|---|
| `0125_corrige_gabarito_caderno_210.sql` | 20261116180707 |
| `0127_gabaritos_caderno_pendentes_e_reclassificacao_pessoal.sql` | 20261116224539 |

## 2. Arquivo mantido; cópia do registrado em `_registrado_no_banco/`

Nestes casos o arquivo do repositório é **maior** que o registrado e contém quase todas as linhas do registrado. Provável causa (inferência): parte do SQL foi executada à parte, sem registro, ou o arquivo foi editado depois. Substituir pelo registrado perderia conteúdo, por isso o arquivo ficou como está.

| Arquivo (repositório) | Tam. arquivo | Tam. registrado | Linhas do registrado presentes no arquivo | Observação |
|---|---|---|---|---|
| `0095_carrega_480_questoes_simulados.sql` | 28.387 B | 3.771 B | 82% | **Carga de dados**: o registrado é só uma parte; o resto (≈ 24 KB) não consta em `schema_migrations` |
| `0040_desempenho_relativo.sql` | 7.673 B | 3.511 B | 75% | |
| `0041_desempenho_relativo_separa_reencontro.sql` | 5.215 B | 3.151 B | 76% | |
| `0094_corrige_dupla_contagem_edital_cobertura.sql` | 8.288 B | 4.284 B | 98% | |
| `0114_simulado_sensei_01.sql` | 14.056 B | 7.806 B | 90% | |
| `0115_corrige_origem_sensei_nas_views.sql` | 6.014 B | 4.721 B | 76% | Contém também parte do SQL que o registrado não tem |
| `0116_sensei_01_vinculo_concurso_banca_e_data.sql` | 4.604 B | 2.005 B | 77% | |
| `0117_sensei_01_exam_attempt.sql` | 3.772 B | 1.850 B | 89% | |
| `20261210178000_comparativo_banca_inclui_multibanca.sql` | 1.408 B | 1.239 B | 59% | O repositório tem uma versão posterior (`comparativo_banca_multibanca_unica_linha`, versão 20261211001243, não exportada como arquivo próprio) |
| `20261211200000_ma_topico_lgpd_ia_separados.sql` | 2.759 B | 2.352 B | 92% | |
| `20261212140000_mapas_padrao_maranhao.sql` | 6.625 B | 1.846 B | 100% | O registrado é um subconjunto; o resto do arquivo foi aplicado por outro caminho (as migrations `20261215…` e `20261216…` ajustaram o Mapa depois) |

## 3. Arquivos do repositório sem registro equivalente no banco

Não encontrei registro com conteúdo parecido. Podem ter sido aplicados por `execute_sql` sem registro, ou nunca aplicados. **Não verifiquei o estado do banco para cada um.**

| Arquivo | Efeito esperado (pelo nome) |
|---|---|
| `20261210172000_vinculo_disciplinas_e_inativa_curitiba.sql` | O registrado `vinculo_disciplinas_maranhao_boa_viagem_e_inativa_curitiba` (exportado) é a versão aplicada |
| `20261210176000_vinculo_topicos_cadernos_boa_viagem.sql` | Vínculos tópico ↔ caderno de Boa Viagem (o banco tem 736 vínculos no total) |
| `20261210177000_vinculo_topicos_cadernos_maranhao.sql` | Idem, Maranhão |
| `20261210182000_mapa_maranhao_ignora_horas_edificacoes.sql` | Ajuste do Mapa do Maranhão |
| `20261212090000_mapa_ma_card_horas_estudo.sql` | Card de horas, depois removido (`mapas_remove_cards_nivel_horas`) |
| `20261212120000_mapa_ma_pendencias_atualizadas.sql` | Texto de pendências do Mapa |

Para decidir cada um: comparar o efeito esperado com o estado atual das tabelas (`exam_topic_question_sets`, `exam_map_config`) e, se já estiver refletido, anotar o arquivo como "aplicado sem registro".

## 4. Regra daqui em diante

Aplicar migration só a partir do arquivo e renomear o arquivo para a versão que o banco registrar (ver `README.md`). Dados em lotes grandes: um arquivo por lote, cada um aplicado por inteiro.

## Atualização 16/12/2026: os 6 arquivos sem registro correspondente

Conferidos pelo efeito no banco (não pelo texto). Todos aplicados em 10-12/12/2026, sob outros nomes ou já superados:

| Arquivo | Evidência no banco |
|---|---|
| `vinculo_disciplinas_e_inativa_curitiba` | Boa Viagem 4 disciplinas (igual ao arquivo), Curitiba `inativo`; Maranhão tem 8 (o arquivo previa 9; Edificações saiu depois, em `maranhao_sem_edificacoes`) |
| `vinculo_topicos_cadernos_boa_viagem` | 142 vínculos em 48 tópicos (igual ao arquivo) |
| `vinculo_topicos_cadernos_maranhao` | 116 vínculos em 45 tópicos (arquivo: 105 em 44; ampliado por `ma_vinculos_cadernos_itens`) |
| `mapa_maranhao_ignora_horas_edificacoes` | `config.horas.ignorar = ["Edificações"]` presente |
| `mapa_ma_card_horas_estudo` | Card "Horas de estudo" não existe mais (removido por `mapas_remove_cards_nivel_horas`) |
| `mapa_ma_pendencias_atualizadas` | `config.pend[0]` começa com "Retificação lida" (aplicada) |

Os arquivos ficam como histórico. Seus números de versão não coincidem com os do banco.
