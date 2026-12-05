-- V5__daily_activity_logs_and_journal_entries.sql

-- Inicia a criação da tabela imutável (append-only) que registra os dias em que o aluno bateu a meta diária
CREATE TABLE daily_activity_logs (
    -- UUID: identificador único | PRIMARY KEY: chave primária (sem DEFAULT, pois o UUID é gerado no celular offline)
    id              UUID        PRIMARY KEY,

    -- UUID: ID do aluno | NOT NULL: obrigatório | REFERENCES: liga com user_accounts | ON DELETE CASCADE: apaga o histórico se a conta for excluída (LGPD)
    user_id         UUID        NOT NULL REFERENCES user_accounts(id) ON DELETE CASCADE,

    -- DATE: data pura (YYYY-MM-DD) no calendário local do usuário em que a meta foi batida | NOT NULL: campo obrigatório
    activity_date   DATE        NOT NULL,

    -- TIMESTAMPTZ: data/hora exata com fuso de quando o servidor recebeu o registro (também guia o PULL do sync) | DEFAULT NOW(): preenche na gravação
    logged_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    -- CONSTRAINT UNIQUE: trava de integridade que impede registrar duas vezes o mesmo dia para o mesmo usuário
    CONSTRAINT uq_activity_user_date UNIQUE (user_id, activity_date)
);

-- Grava documentação oficial diretamente nos metadados da tabela e da coluna dentro do PostgreSQL:
COMMENT ON TABLE  daily_activity_logs               IS 'Append-only. Streak calculado a partir desses logs, nunca como contador.';
COMMENT ON COLUMN daily_activity_logs.activity_date IS 'Data no fuso do usuário via user_timezone — não é NOW()::DATE em UTC.';

-- Continuação de V5__daily_activity_logs_and_journal_entries.sql

-- Inicia a criação da tabela que armazena os textos do diário em inglês do usuário (estrutura pronta para a Fase 3)
CREATE TABLE journal_entries (
    -- UUID: identificador único | PRIMARY KEY: chave primária (sem DEFAULT, pois o UUID é gerado no celular offline)
    id                  UUID        PRIMARY KEY,

    -- UUID: ID do autor | NOT NULL: obrigatório | REFERENCES: liga com user_accounts | ON DELETE CASCADE: apaga o diário se a conta for excluída (LGPD)
    user_id             UUID        NOT NULL REFERENCES user_accounts(id) ON DELETE CASCADE,

    -- TEXT: espaço de texto sem limite fixo para o conteúdo escrito pelo aluno | NOT NULL: campo obrigatório
    body                TEXT        NOT NULL,

    -- DATE: data pura (YYYY-MM-DD) do calendário local do aluno à qual a entrada pertence | NOT NULL: campo obrigatório
    entry_date          DATE        NOT NULL,

    -- JSONB: armazena o retorno estruturado da correção por IA em formato JSON binário | NULL: nasce vazio no MVP (usado a partir da Fase 3)
    ai_feedback         JSONB       NULL,

    -- TIMESTAMPTZ: data/hora com fuso de quando o celular criou ou editou o texto offline | NULL: vazio até a primeira edição no app
    client_updated_at   TIMESTAMPTZ NULL,

    -- TIMESTAMPTZ: data/hora com fuso de quando o servidor gravou a alteração (guia o PULL do sync) | DEFAULT NOW(): preenche na gravação
    server_updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    -- BOOLEAN: exclusão lógica (soft delete) para sincronizar remoção de entradas entre dispositivos | DEFAULT FALSE: nasce ativo
    is_deleted          BOOLEAN     NOT NULL DEFAULT FALSE
);

-- Grava documentação oficial diretamente nos metadados da coluna dentro do PostgreSQL, definindo o contrato esperado pelo Java:
COMMENT ON COLUMN journal_entries.ai_feedback IS 'Schema mínimo: {"corrections":[],"overall_score":null,"summary":null}. Mapear para AiFeedback com @JdbcTypeCode(SqlTypes.JSON).';