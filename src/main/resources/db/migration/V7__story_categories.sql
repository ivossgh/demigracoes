-- V7__story_categories.sql
-- Criada depois de V6 (índices) para não renumerar as migrations existentes

-- Inicia a criação da tabela hierárquica de categorias e áreas profissionais das histórias
CREATE TABLE story_categories (
    -- UUID: identificador único universal | PRIMARY KEY: chave primária | DEFAULT gen_random_uuid(): gerado automaticamente pelo PostgreSQL no seed
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),

    -- TEXT: espaço de texto sem limite fixo para o nome da categoria | NOT NULL: obrigatório | UNIQUE: impede categorias com nomes duplicados
    name            TEXT        NOT NULL UNIQUE,

    -- UUID: guarda o ID da categoria-pai (autorrelacionamento) | NULL: quando vazio, indica que é uma categoria raiz (ex: Pessoal, Profissional)
    parent_id       UUID        NULL
                        -- REFERENCES: aponta para o id desta própria tabela | ON DELETE RESTRICT: impede apagar uma categoria-pai que ainda tenha subcategorias filhas
                        REFERENCES story_categories(id) ON DELETE RESTRICT,

    -- INTEGER: número inteiro para controlar a posição na tela do app (ex: 1, 2, 3...) | NOT NULL: obrigatório | DEFAULT 0: padrão inicial
    display_order   INTEGER     NOT NULL DEFAULT 0,

    -- BOOLEAN: verdadeiro ou falso para exibir ou esconder a categoria no app | NOT NULL: obrigatório | DEFAULT TRUE: nasce visível por padrão
    active          BOOLEAN     NOT NULL DEFAULT TRUE
);

-- Cria as FKs agora que story_categories já existe no banco
ALTER TABLE user_settings
    ADD CONSTRAINT fk_user_settings_preferred_area
    FOREIGN KEY (preferred_area_id) REFERENCES story_categories(id) ON DELETE SET NULL;

ALTER TABLE stories
    ADD CONSTRAINT fk_stories_category
    FOREIGN KEY (category_id) REFERENCES story_categories(id) ON DELETE RESTRICT;
-- Grava documentação oficial diretamente nos metadados das colunas dentro do PostgreSQL:
COMMENT ON COLUMN story_categories.parent_id     IS 'NULL = raiz (Pessoal, Profissional). Preenchido = área filha (TI, Medicina).';
COMMENT ON COLUMN story_categories.active        IS 'FALSE oculta a categoria no app sem deletar.';
COMMENT ON COLUMN story_categories.display_order IS 'Ordem de exibição na tela de categorias.';