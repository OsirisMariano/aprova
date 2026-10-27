PRAGMA foreign_keys = ON;

-- 1. Tabela Tenants (Empresas / Clientes SaaS)
CREATE TABLE IF NOT EXISTS tenants (
    id TEXT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_digest VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'trial')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tabela Tenant Settings (Configurações e Integrações 1:1)
CREATE TABLE IF NOT EXISTS tenant_settings (
    id TEXT PRIMARY KEY,
    tenant_id TEXT NOT NULL UNIQUE,
    telegram_chat_id VARCHAR(50),
    telegram_verification_code VARCHAR(10),
    auto_ai_response INTEGER NOT NULL DEFAULT 1 CHECK (auto_ai_response IN (0, 1)),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 3. Tabela Outlets (Unidades / Locais Físicos)
CREATE TABLE IF NOT EXISTS outlets (
    id TEXT PRIMARY KEY,
    tenant_id TEXT NOT NULL,
    name VARCHAR(150) NOT NULL,
    slug VARCHAR(100) NOT NULL UNIQUE,
    google_place_url TEXT NOT NULL,
    logo_url TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 4. Tabela Reviews (Avaliações Coletadas)
CREATE TABLE IF NOT EXISTS reviews (
    id TEXT PRIMARY KEY,
    outlet_id TEXT NOT NULL,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    action_taken VARCHAR(20) NOT NULL CHECK (action_taken IN ('redirected_google', 'internal_feedback')),
    comment TEXT,
    customer_name VARCHAR(100),
    customer_contact VARCHAR(100),
    status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'replied', 'archived')),
    ip_address VARCHAR(45),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (outlet_id) REFERENCES outlets(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 5. Tabela AI Suggestions (Sugestões de Resposta Geradas por IA)
CREATE TABLE IF NOT EXISTS ai_suggestions (
    id TEXT PRIMARY KEY,
    review_id TEXT NOT NULL UNIQUE,
    suggested_text TEXT NOT NULL,
    sentiment_detected VARCHAR(30),
    tokens_used INTEGER NOT NULL DEFAULT 0 CHECK (tokens_used >= 0),
    model_used VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (review_id) REFERENCES reviews(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 6. Tabela Accesses (Acessos / Escaneamentos do QR Code)
-- Serve exclusivamente para a métrica de escaneamentos do dashboard.
-- O rate limit anti-spam (1 envio por IP a cada 15 minutos) é consultado na tabela `reviews`
-- (ip_address + created_at + outlet_id), e não nesta tabela.
CREATE TABLE IF NOT EXISTS accesses (
    id TEXT PRIMARY KEY,
    outlet_id TEXT NOT NULL,
    ip_address VARCHAR(45),
    user_agent VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (outlet_id) REFERENCES outlets(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- Índices para otimização de consultas comuns
CREATE INDEX IF NOT EXISTS idx_outlets_tenant_id ON outlets(tenant_id);
CREATE INDEX IF NOT EXISTS idx_accesses_outlet_id ON accesses(outlet_id);
CREATE INDEX IF NOT EXISTS idx_accesses_created_at ON accesses(created_at);
CREATE INDEX IF NOT EXISTS idx_accesses_ip_created ON accesses(ip_address, created_at);
CREATE INDEX IF NOT EXISTS idx_reviews_outlet_id ON reviews(outlet_id);
CREATE INDEX IF NOT EXISTS idx_reviews_rating ON reviews(rating);
CREATE INDEX IF NOT EXISTS idx_reviews_status ON reviews(status);
CREATE INDEX IF NOT EXISTS idx_reviews_created_at ON reviews(created_at);
CREATE INDEX IF NOT EXISTS idx_ai_suggestions_review_id ON ai_suggestions(review_id);
