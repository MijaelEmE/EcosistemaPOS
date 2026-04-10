package persistence

import (
	"context"
	"testing"
	"time"

	"github.com/DATA-DOG/go-sqlmock"
	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/google/uuid"
	"github.com/stretchr/testify/assert"
)

func TestPostgresEventStore_Append_OCC(t *testing.T) {
	db, mock, err := sqlmock.New()
	if err != nil {
		t.Fatalf("an error '%s' was not expected when opening a stub database connection", err)
	}
	defer db.Close()

	store := NewPostgresEventStore(db)
	ctx := context.Background()
	streamID := uuid.New()

	t.Run("Success when versions match", func(t *testing.T) {
		expectedVersion := 5
		events := []event.Envelope{
			{
				ID:        uuid.New(),
				StreamID:  streamID,
				Version:   6,
				Type:      "SaleCreated",
				Payload:   []byte(`{}`),
				Metadata:  []byte(`{}`),
				CreatedAt: time.Now(),
			},
		}

		mock.ExpectBegin()
		mock.ExpectQuery("SELECT COALESCE").
			WithArgs(streamID).
			WillReturnRows(sqlmock.NewRows([]string{"max"}).AddRow(expectedVersion))
		
		mock.ExpectExec("INSERT INTO events").
			WithArgs(events[0].ID, events[0].StreamID, events[0].Version, events[0].Type, events[0].Payload, events[0].Metadata, events[0].CreatedAt).
			WillReturnResult(sqlmock.NewResult(1, 1))
		
		mock.ExpectCommit()

		err := store.Append(ctx, streamID, expectedVersion, events)
		assert.NoError(t, err)
		assert.NoError(t, mock.ExpectationsWereMet())
	})

	t.Run("Failure when versions mismatch", func(t *testing.T) {
		expectedVersion := 5
		currentVersion := 6 // Someone else updated it
		events := []event.Envelope{
			{
				ID:        uuid.New(),
				StreamID:  streamID,
				Version:   7,
				Type:      "SaleCreated",
				Payload:   []byte(`{}`),
				Metadata:  []byte(`{}`),
				CreatedAt: time.Now(),
			},
		}

		mock.ExpectBegin()
		mock.ExpectQuery("SELECT COALESCE").
			WithArgs(streamID).
			WillReturnRows(sqlmock.NewRows([]string{"max"}).AddRow(currentVersion))
		
		mock.ExpectRollback()

		err := store.Append(ctx, streamID, expectedVersion, events)
		assert.ErrorIs(t, err, repository.ErrConcurrencyConflict)
		assert.NoError(t, mock.ExpectationsWereMet())
	})
}
