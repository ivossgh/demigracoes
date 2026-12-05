CREATE TABLE user_accounts (
    -- Identificador interno gerado pelo PostgreSQL no primeiro login online
    id          UUID        PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Chave imutável vinda do campo "sub" do ID token do Google
    google_sub  TEXT        NOT NULL UNIQUE,

    -- Mantido apenas para contato legal/LGPD, nunca como chave de login
    email       TEXT        NOT NULL UNIQUE,

    -- Data/hora de criação da conta
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    -- Data/hora da última atualização cadastral (ex: troca de e-mail no Google)
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Inicia a criação da tabela de preferências e metas do usuário (relação 1:1 com user_accounts)
CREATE TABLE user_settings (
    -- UUID: mesmo tipo do ID do usuário | PRIMARY KEY: chave primária desta tabela (garante 1 registro por usuário)
    user_id             UUID         PRIMARY KEY
                            -- REFERENCES: liga diretamente ao ID de user_accounts | ON DELETE CASCADE: apaga as configurações se a conta for excluída (LGPD)
                            REFERENCES user_accounts(id) ON DELETE CASCADE,

    -- INTEGER: número inteiro para os minutos | NOT NULL: obrigatório | DEFAULT 10: todo novo usuário começa com meta de 10 min/dia
    daily_goal_minutes  INTEGER      NOT NULL DEFAULT 10,

    -- TEXT: texto sem limite fixo para o fuso IANA | NOT NULL: obrigatório | DEFAULT: assume horário de Brasília caso o app não envie
    user_timezone       TEXT         NOT NULL DEFAULT 'America/Sao_Paulo',

    -- NUMERIC(2,1): número decimal exato (máx. 2 dígitos ao todo, 1 casa decimal, ex: 1.5) | DEFAULT 1.0: velocidade normal
    audio_speed         NUMERIC(2,1) NOT NULL DEFAULT 1.0
                            -- CHECK: trava de integridade que bloqueia velocidades menores que 0.5x ou maiores que 2.0x
                            CHECK (audio_speed BETWEEN 0.5 AND 2.0),

    -- TEXT: código do idioma de tradução | NOT NULL: obrigatório | DEFAULT 'pt-BR': padrão em português do Brasil
    translation_locale  TEXT         NOT NULL DEFAULT 'pt-BR',

    -- NULL = usuário nunca escolheu área; app mostra tela de seleção
    -- Preenchido = app abre direto nessa área profissional
    -- UUID: ID da categoria escolhida | NULL: permite ficar vazio antes do onboarding
    preferred_area_id   UUID         NULL,
                            

    -- TIMESTAMPTZ: data/hora com fuso de quando o celular alterou a preferência offline | NULL: nulo até a primeira edição no app
    client_updated_at   TIMESTAMPTZ  NULL,

    -- TIMESTAMPTZ: data/hora com fuso de quando o servidor gravou a alteração (usado no PULL do sync) | DEFAULT NOW(): preenche na criação
    server_updated_at   TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- Grava documentação oficial diretamente nos metadados das colunas dentro do PostgreSQL:
COMMENT ON COLUMN user_settings.preferred_area_id IS 'Área profissional preferida. NULL = nunca selecionou. SET NULL se a área for removida.';
COMMENT ON COLUMN user_settings.user_timezone     IS 'Fuso do usuário para cálculo correto de streak.';

-- Inicia a criação da tabela de preferências e metas do usuário (relação 1:1 com user_accounts)
