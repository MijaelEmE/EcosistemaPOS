CREATE TABLE IF NOT EXISTS events (
    id UUID PRIMARY KEY,
    stream_id UUID NOT NULL,
    version INT NOT NULL,
    type VARCHAR(100) NOT NULL,
    payload JSONB NOT NULL,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (stream_id, version)
);

CREATE INDEX IF NOT EXISTS idx_events_stream_id ON events(stream_id);
