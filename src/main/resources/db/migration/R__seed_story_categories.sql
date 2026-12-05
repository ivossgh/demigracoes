-- R__seed_story_categories.sql
-- Migration repetível (Flyway): popula e mantém atualizada a taxonomia inicial de categorias.

-- ==============================================================================
-- 1. CATEGORIAS RAIZ (parent_id = NULL)
-- ==============================================================================

-- INSERT INTO ... ON CONFLICT: insere a categoria ou atualiza ordem/visibilidade se ela já existir, mantendo o mesmo UUID intacto
INSERT INTO story_categories (name, parent_id, display_order, active)
VALUES
    ('Pessoal',      NULL, 1, TRUE),
    ('Profissional', NULL, 2, TRUE)
ON CONFLICT (name) DO UPDATE
    SET display_order = EXCLUDED.display_order,
        active        = EXCLUDED.active;

-- ==============================================================================
-- 2. ÁREAS PROFISSIONAIS (Filhas de "Profissional")
-- ==============================================================================

-- Usa subconsulta pelo nome da categoria-pai para amarrar o UUID gerado dinamicamente pelo PostgreSQL
INSERT INTO story_categories (name, parent_id, display_order, active)
VALUES
    ('TI',        (SELECT id FROM story_categories WHERE name = 'Profissional'), 1, TRUE),
    ('Medicina',  (SELECT id FROM story_categories WHERE name = 'Profissional'), 2, TRUE),
    ('Direito',   (SELECT id FROM story_categories WHERE name = 'Profissional'), 3, TRUE),
    ('Negócios',  (SELECT id FROM story_categories WHERE name = 'Profissional'), 4, TRUE)
ON CONFLICT (name) DO UPDATE
    SET parent_id     = EXCLUDED.parent_id,
        display_order = EXCLUDED.display_order,
        active        = EXCLUDED.active;