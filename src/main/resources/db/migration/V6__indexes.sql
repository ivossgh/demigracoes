-- V6__indexes.sql

-- ==============================================================================
-- 1. ÍNDICES DE TELAS E REGRAS DE NEGÓCIO
-- ==============================================================================

-- Tela principal: histórias publicadas por nível
-- CREATE INDEX: cria índice parcial | ON stories(level): indexa o nível CEFR | WHERE published = TRUE: ignora rascunhos, mantendo o índice enxuto e rápido
CREATE INDEX idx_stories_level_published
    ON stories(level) WHERE published = TRUE;

-- Progresso do usuário (tela "minhas histórias")
-- CREATE INDEX: cria índice parcial | ON reading_progress(user_id): agrupa leituras por aluno | WHERE is_deleted = FALSE: ignora registros excluídos logicamente
CREATE INDEX idx_reading_progress_user
    ON reading_progress(user_id) WHERE is_deleted = FALSE;

-- SRS: palavras para revisar hoje (roda diariamente)
-- CREATE INDEX: cria índice composto e parcial | ON flashcards(user_id, next_review_at): filtra por aluno e já ordena pela data de revisão | WHERE is_deleted = FALSE: só cartões ativos
CREATE INDEX idx_flashcards_review
    ON flashcards(user_id, next_review_at) WHERE is_deleted = FALSE;

-- Busca de vocabulário do usuário por texto
-- CREATE INDEX: cria índice composto e parcial | ON flashcards(user_id, word_text): acelera busca por palavra dentro do baralho de um aluno específico
CREATE INDEX idx_flashcards_word_text
    ON flashcards(user_id, word_text) WHERE is_deleted = FALSE;

-- Streak: últimos N dias de atividade de um usuário
-- CREATE INDEX: cria índice composto ordenado | ON daily_activity_logs(user_id, activity_date DESC): guarda as datas do mais recente para o mais antigo para calcular o streak sem ordenação extra
CREATE INDEX idx_activity_user_date
    ON daily_activity_logs(user_id, activity_date DESC);

-- Diário: entradas por data
-- CREATE INDEX: cria índice composto ordenado e parcial | ON journal_entries(user_id, entry_date DESC): lista o diário do aluno em ordem reversa | WHERE is_deleted = FALSE: só entradas ativas
CREATE INDEX idx_journal_user_date
    ON journal_entries(user_id, entry_date DESC) WHERE is_deleted = FALSE;

-- ==============================================================================
-- 2. ÍNDICES DE SINCRONIZAÇÃO LOCAL-FIRST (ROTA /api/sync/pull)
-- ==============================================================================

-- Sync Pull (Progresso de leitura): busca apenas o que mudou para aquele usuário desde o último sync (inclui is_deleted = TRUE para propagar remoções)
CREATE INDEX idx_reading_progress_sync
    ON reading_progress(user_id, server_updated_at);

-- Sync Pull (Flashcards): busca cartões criados, revisados ou apagados pelo usuário desde o último sync
CREATE INDEX idx_flashcards_sync
    ON flashcards(user_id, server_updated_at);

-- Sync Pull (Logs de atividade): usa logged_at (equivalente ao server_updated_at nessa tabela append-only) para restaurar o histórico de streak em outro aparelho
CREATE INDEX idx_activity_sync
    ON daily_activity_logs(user_id, logged_at);

-- Sync Pull (Diário): busca entradas criadas, editadas ou apagadas pelo usuário desde o último sync
CREATE INDEX idx_journal_sync
    ON journal_entries(user_id, server_updated_at);