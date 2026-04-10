package sync_handler

import (
	"context"
	"fmt"
	"sort"

	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/google/uuid"
)

// PushHandler handles incoming event synchronization from clients
type PushHandler struct {
	eventStore repository.EventStore
}

// NewPushHandler creates a new PushHandler
func NewPushHandler(eventStore repository.EventStore) *PushHandler {
	return &PushHandler{eventStore: eventStore}
}

// HandlePush processes a batch of events from a client
func (h *PushHandler) HandlePush(ctx context.Context, events []event.Envelope) error {
	if len(events) == 0 {
		return nil
	}

	// Group events by stream
	streams := make(map[uuid.UUID][]event.Envelope)
	for _, e := range events {
		streams[e.StreamID] = append(streams[e.StreamID], e)
	}

	// Create batches
	var batches []repository.StreamBatch
	for streamID, streamEvents := range streams {
		// Sort events by version to ensure correct order
		sort.Slice(streamEvents, func(i, j int) bool {
			return streamEvents[i].Version < streamEvents[j].Version
		})

		// The expected version is the version before the first event in this batch
		expectedVersion := streamEvents[0].Version - 1

		batches = append(batches, repository.StreamBatch{
			StreamID:        streamID,
			ExpectedVersion: expectedVersion,
			Events:          streamEvents,
		})
	}

	// Execute batch append in a single transaction
	if err := h.eventStore.AppendBatch(ctx, batches); err != nil {
		return fmt.Errorf("sync push failed: %w", err)
	}

	return nil
}
