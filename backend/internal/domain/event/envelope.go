package event

import (
	"encoding/json"
	"time"

	"github.com/google/uuid"
)

// Envelope represents a versioned event in a stream
type Envelope struct {
	ID         uuid.UUID       `json:"id"`
	SequenceID int64           `json:"sequence_id"`
	StreamID   uuid.UUID       `json:"stream_id"`
	Version    int             `json:"version"`
	Type       string          `json:"type"`
	Payload    json.RawMessage `json:"payload"`
	Metadata   json.RawMessage `json:"metadata,omitempty"`
	CreatedAt  time.Time       `json:"created_at"`
}
