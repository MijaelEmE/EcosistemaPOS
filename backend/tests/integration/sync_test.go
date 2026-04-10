package integration

import (
	"context"
	"database/sql"
	"os"
	"testing"
	"time"

	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/ecosistema-pos/backend/internal/infrastructure/persistence"
	"github.com/ecosistema-pos/backend/internal/usecase/sync_handler"
	"github.com/google/uuid"
	_ "github.com/lib/pq"
	"github.com/stretchr/testify/assert"
)

func TestSyncFlow(t *testing.T) {
	dbURL := os.Getenv("DATABASE_URL")
	if dbURL == "" {
		// Default to docker-compose settings if not provided
		dbURL = "postgres://user:password@localhost:5432/ecosistema_pos?sslmode=disable"
	}

	db, err := sql.Open("postgres", dbURL)
	if err != nil {
		t.Skipf("Skipping integration test: cannot connect to DB: %v", err)
		return
	}
	defer db.Close()

	// Check connection
	if err := db.Ping(); err != nil {
		t.Skipf("Skipping integration test: DB ping failed: %v", err)
		return
	}

	// Clean up table for test (caution: only use on test DB)
	_, _ = db.Exec("DELETE FROM events")

	store := persistence.NewPostgresEventStore(db)
	handler := sync_handler.NewPushHandler(store)
	ctx := context.Background()

	streamID := uuid.New()

	t.Run("Push initial events", func(t *testing.T) {
		events := []event.Envelope{
			{
				ID:        uuid.New(),
				StreamID:  streamID,
				Version:   1,
				Type:      "SaleCreated",
				Payload:   []byte(`{"items": []}`),
				CreatedAt: time.Now(),
			},
			{
				ID:        uuid.New(),
				StreamID:  streamID,
				Version:   2,
				Type:      "ItemAdded",
				Payload:   []byte(`{"product_id": "p1"}`),
				CreatedAt: time.Now(),
			},
		}

		err := handler.HandlePush(ctx, events)
		assert.NoError(t, err)

		// Verify in DB
		loaded, err := store.Load(ctx, streamID)
		assert.NoError(t, err)
		assert.Len(t, loaded, 2)
		assert.Equal(t, 1, loaded[0].Version)
		assert.Equal(t, 2, loaded[1].Version)
	})

	t.Run("Push conflicting events", func(t *testing.T) {
		// Try to push version 2 again (already exists)
		// The handler expects expectedVersion = events[0].Version - 1
		// If we push version 2, expectedVersion will be 1.
		// Current version in DB is 2. So 1 != 2 -> Conflict.
		conflictingEvents := []event.Envelope{
			{
				ID:        uuid.New(),
				StreamID:  streamID,
				Version:   2,
				Type:      "ItemAdded",
				Payload:   []byte(`{"product_id": "conflict"}`),
				CreatedAt: time.Now(),
			},
		}

		err := handler.HandlePush(ctx, conflictingEvents)
		assert.Error(t, err)
		// Check if it's a concurrency conflict (directly or wrapped)
		assert.Contains(t, err.Error(), "concurrency conflict")
	})

	t.Run("Push next version", func(t *testing.T) {
		nextEvents := []event.Envelope{
			{
				ID:        uuid.New(),
				StreamID:  streamID,
				Version:   3,
				Type:      "SaleCompleted",
				Payload:   []byte(`{}`),
				CreatedAt: time.Now(),
			},
		}

		err := handler.HandlePush(ctx, nextEvents)
		assert.NoError(t, err)

		loaded, err := store.Load(ctx, streamID)
		assert.NoError(t, err)
		assert.Len(t, loaded, 3)
		assert.Equal(t, 3, loaded[2].Version)
	})
}
