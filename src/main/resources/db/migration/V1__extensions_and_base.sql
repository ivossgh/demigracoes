-- V1__extensions_and_base.sql

-- UUID gerado pelo banco (usado como fallback; frontend gera o próprio)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Comentário de contexto para o time (ou para você no futuro)
COMMENT ON SCHEMA public IS 'DailyInglish — schema principal. Migrations gerenciadas pelo Flyway.';