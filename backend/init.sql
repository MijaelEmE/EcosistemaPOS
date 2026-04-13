CREATE TABLE IF NOT EXISTS events (
    id UUID PRIMARY KEY,
    sequence_id BIGSERIAL UNIQUE,
    stream_id UUID NOT NULL,
    version INT NOT NULL,
    type VARCHAR(100) NOT NULL,
    payload JSONB NOT NULL,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (stream_id, version)
);

CREATE INDEX IF NOT EXISTS idx_events_stream_id ON events(stream_id);
CREATE INDEX IF NOT EXISTS idx_events_sequence_id ON events(sequence_id);
CREATE INDEX IF NOT EXISTS idx_events_shift_id ON events ((payload->>'shift_id')) WHERE type = 'SaleCreated';

CREATE TABLE IF NOT EXISTS products (
    id UUID PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    sku VARCHAR(50) NOT NULL UNIQUE,
    price INTEGER NOT NULL,
    category VARCHAR(100),
    stock_quantity INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS projection_checkpoints (
    worker_name VARCHAR(100) PRIMARY KEY,
    last_sequence_id BIGINT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS shifts (
    id UUID PRIMARY KEY,
    status VARCHAR(20) NOT NULL, -- OPEN, CLOSED
    initial_balance INTEGER NOT NULL,
    final_balance INTEGER,
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
