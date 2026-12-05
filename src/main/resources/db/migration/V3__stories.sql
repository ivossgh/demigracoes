-- Inicia a criação da tabela "stories" no banco de dados
CREATE TABLE stories (
    -- UUID: tipo de identificador único universal | PRIMARY KEY: chave primária da tabela | DEFAULT gen_random_uuid(): o próprio PostgreSQL gera o ID automaticamente
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- TEXT: define um espaço de texto sem limite fixo para o título | NOT NULL: campo obrigatório (não aceita nulo)
    title           TEXT        NOT NULL,
    
    -- TEXT: espaço de texto para o nível de inglês | NOT NULL: campo obrigatório
    level           TEXT        NOT NULL
                        -- CHECK: trava de segurança que impede salvar qualquer texto diferente dessas 6 siglas oficiais
                        CHECK (level IN ('A1','A2','B1','B2','C1','C2')),
                        
    -- JSONB: guarda o array de palavras/traduções em formato JSON binário rápido | NOT NULL: campo obrigatório
    content         JSONB       NOT NULL,
    
    -- TEXT: espaço de texto para o link (URL) do áudio no CDN | NULL: campo opcional (pode ficar vazio enquanto não há áudio)
    audio_url       TEXT        NULL,
    
    -- TEXT: espaço de texto para o nome do autor | NULL: campo opcional
    author          TEXT        NULL,
    
    -- UUID: guarda o ID da categoria à qual a história pertence | NOT NULL: toda história precisa ter uma categoria
    category_id     UUID        NOT NULL,
                        
                        
    -- BOOLEAN: guarda verdadeiro ou falso | NOT NULL: obrigatório | DEFAULT FALSE: toda história nasce como "rascunho" (invisível) por padrão
    published       BOOLEAN     NOT NULL DEFAULT FALSE,
    
    -- TIMESTAMPTZ: guarda data e hora com fuso horário | DEFAULT NOW(): preenche automaticamente com o momento exato da criação
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    
    -- TIMESTAMPTZ: guarda data e hora com fuso horário da última alteração | DEFAULT NOW(): inicia com a data de criação
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Os comandos abaixo salvam descrições oficiais dentro dos metadados do próprio PostgreSQL (visíveis no DBeaver/pgAdmin):
COMMENT ON COLUMN stories.category_id IS 'FK para story_categories. Pessoal (raiz) ou área profissional (TI, Medicina...).';
COMMENT ON COLUMN stories.content     IS 'Array JSONB de tokens: [{index, word, translation, is_phrase}]. Gerado pelo seed.';
COMMENT ON COLUMN stories.audio_url   IS 'URL do áudio no CDN (ElevenLabs). Nunca servido pela API.';
COMMENT ON COLUMN stories.published   IS 'FALSE = rascunho invisível no app.';