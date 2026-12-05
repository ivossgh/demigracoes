-- V4__reading_progress_and_flashcards.sql

-- Inicia a criação da tabela que guarda o progresso de leitura de cada usuário por história
CREATE TABLE reading_progress (
    -- UUID: identificador único | PRIMARY KEY: chave primária (sem DEFAULT, pois o UUID é gerado no celular offline)
    id                  UUID         PRIMARY KEY,

    -- UUID: ID do aluno | NOT NULL: obrigatório | REFERENCES: liga com user_accounts | ON DELETE CASCADE: apaga o progresso se a conta for excluída (LGPD)
    user_id             UUID         NOT NULL REFERENCES user_accounts(id) ON DELETE CASCADE,

    -- UUID: ID da história | NOT NULL: obrigatório | REFERENCES: liga com stories | ON DELETE CASCADE: remove o progresso se a história deixar de existir
    story_id            UUID         NOT NULL REFERENCES stories(id)       ON DELETE CASCADE,

    -- INTEGER: número inteiro da posição da palavra/token lido | NOT NULL: obrigatório | DEFAULT 0: começa no início da história
    last_token_index    INTEGER      NOT NULL DEFAULT 0,

    -- NUMERIC(5,2): decimal exato (até 5 dígitos, 2 casas decimais, ex: 100.00) | DEFAULT 0.00: inicia zerado
    completion_pct      NUMERIC(5,2) NOT NULL DEFAULT 0.00
                            -- CHECK: trava de segurança que impede porcentagens menores que 0 ou maiores que 100
                            CHECK (completion_pct BETWEEN 0 AND 100),

    -- BOOLEAN: verdadeiro ou falso indicando se terminou a leitura | NOT NULL: obrigatório | DEFAULT FALSE: nasce como não concluída
    completed           BOOLEAN      NOT NULL DEFAULT FALSE,

    -- TIMESTAMPTZ: data/hora com fuso de quando a leitura foi concluída pela primeira vez | NULL: vazio enquanto não terminar
    completed_at        TIMESTAMPTZ  NULL,

    -- TIMESTAMPTZ: data/hora com fuso de quando o celular atualizou o progresso offline | NULL: vazio até a primeira atualização
    client_updated_at   TIMESTAMPTZ  NULL,

    -- TIMESTAMPTZ: data/hora com fuso de quando o servidor gravou o registro (usado no PULL do sync) | DEFAULT NOW(): preenche na gravação
    server_updated_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    -- BOOLEAN: marcação de exclusão lógica (soft delete) para propagar limpeza entre dispositivos | DEFAULT FALSE: nasce ativo
    is_deleted          BOOLEAN      NOT NULL DEFAULT FALSE,

    -- CONSTRAINT UNIQUE: garante que cada usuário tenha no máximo 1 registro de progresso para cada história
    CONSTRAINT uq_reading_progress_user_story UNIQUE (user_id, story_id)
);

-- Grava documentação oficial diretamente nos metadados das colunas dentro do PostgreSQL:
COMMENT ON COLUMN reading_progress.id               IS 'UUID gerado no frontend. Permite criação offline.';
COMMENT ON COLUMN reading_progress.last_token_index IS 'Índice do token — independente de resolução ou scroll de tela.';

-- Inicia a criação da tabela que unifica palavras salvas e o estado da repetição espaçada (SRS)
CREATE TABLE flashcards (
    -- UUID: identificador único | PRIMARY KEY: chave primária (sem DEFAULT, pois o UUID é gerado no app offline)
    id                  UUID         PRIMARY KEY,

    -- UUID: ID do aluno | NOT NULL: obrigatório | REFERENCES: liga com user_accounts | ON DELETE CASCADE: apaga os cartões se a conta for excluída (LGPD)
    user_id             UUID         NOT NULL REFERENCES user_accounts(id) ON DELETE CASCADE,

    -- TEXT: texto sem limite fixo para a palavra ou expressão salva | NOT NULL: campo obrigatório
    word_text           TEXT         NOT NULL,

    -- TEXT: texto sem limite fixo para a tradução salva no momento da captura | NOT NULL: campo obrigatório
    translation         TEXT         NOT NULL,

    -- TEXT: frase original onde a palavra foi encontrada | NULL: opcional (permite criar flashcards manuais no futuro sem história)
    context_sentence    TEXT         NULL,

    -- UUID: ID opcional da história de origem | NULL: pode ficar vazio
    source_story_id     UUID         NULL
                            -- REFERENCES: liga com stories | ON DELETE SET NULL: se a história for apagada do catálogo, mantém o flashcard vivo e apenas limpa este vínculo
                            REFERENCES stories(id) ON DELETE SET NULL,

    -- INTEGER: número inteiro de dias para a próxima revisão | NOT NULL: obrigatório | DEFAULT 1: todo cartão novo começa com intervalo de 1 dia
    interval_days       INTEGER      NOT NULL DEFAULT 1,

    -- NUMERIC(4,3): decimal exato (4 dígitos ao todo, 3 após a vírgula, ex: 2.500) | DEFAULT 2.500: fator de facilidade inicial padrão do algoritmo SM-2
    ease_factor         NUMERIC(4,3) NOT NULL DEFAULT 2.500,

    -- INTEGER: contador de revisões bem-sucedidas | NOT NULL: obrigatório | DEFAULT 0: cartão recém-criado começa com zero revisões
    repetitions_count   INTEGER      NOT NULL DEFAULT 0,

    -- DATE: data pura (ano-mês-dia, sem hora) da próxima revisão | NOT NULL: obrigatório | DEFAULT CURRENT_DATE: disponível já no dia da criação
    next_review_at      DATE         NOT NULL,

    -- TIMESTAMPTZ: data e hora exatas com fuso da última vez que o aluno revisou este cartão | NULL: vazio enquanto nunca tiver sido revisado
    last_review_at      TIMESTAMPTZ  NULL,

    -- TIMESTAMPTZ: data/hora com fuso de quando o celular alterou o cartão offline | NULL: vazio até a primeira edição no app
    client_updated_at   TIMESTAMPTZ  NULL,

    -- TIMESTAMPTZ: data/hora com fuso de quando o servidor gravou a alteração (guia o PULL do sync) | DEFAULT NOW(): preenche na gravação
    server_updated_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

    -- BOOLEAN: exclusão lógica (soft delete) para sincronizar remoção de cartões entre dispositivos | DEFAULT FALSE: nasce ativo
    is_deleted          BOOLEAN      NOT NULL DEFAULT FALSE
);

-- Grava documentação oficial diretamente nos metadados das colunas dentro do PostgreSQL:
COMMENT ON COLUMN flashcards.ease_factor        IS 'SM-2: fator de facilidade (padrão 2.5). FSRS: dificuldade equivalente.';
COMMENT ON COLUMN flashcards.repetitions_count  IS 'Merge local-first: prevalece o maior valor, não o timestamp mais recente.';
COMMENT ON COLUMN flashcards.context_sentence   IS 'Texto puro. Desvinculado do story_id — sobrevive a edições no conteúdo.';