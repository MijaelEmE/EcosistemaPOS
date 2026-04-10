package repository

import (
	"context"
	"fmt"

	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/google/uuid"
)

// EventStore defines the persistence contract for event streams
type EventStore interface {
	// Append adds events to a stream.
	// expectedVersion is used for Optimistic Concurrency Control.
	Append(ctx context.Context, streamID uuid.UUID, expectedVersion int, events []event.Envelope) error

	// Load retrieves all events for a stream
	Load(ctx context.Context, streamID uuid.UUID) ([]event.Envelope, error)

	// LoadFrom retrieves events for a stream starting from a specific version
	LoadFrom(ctx context.Context, streamID uuid.UUID, fromVersion int) ([]event.Envelope, error)

	// LoadFromSequence retrieves events from all streams starting from a specific sequence_id
	LoadFromSequence(ctx context.Context, fromSequence int64, limit int) ([]event.Envelope, error)

	// AppendBatch adds multiple sets of events to different streams in a single transaction
	AppendBatch(ctx context.Context, batch []StreamBatch) error
}

// StreamBatch represents a batch of events for a specific stream
type StreamBatch struct {
	StreamID        uuid.UUID
	ExpectedVersion int
	Events          []event.Envelope
}

// ErrConcurrencyConflict is returned when an optimistic concurrency check fails
var ErrConcurrencyConflict = fmt.Errorf("concurrency conflict: stream version mismatch")
