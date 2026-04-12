package persistence

import (
	"context"
	"database/sql"
	"errors"

	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/google/uuid"
	"github.com/lib/pq"
)

// PostgresEventStore implements repository.EventStore for PostgreSQL
type PostgresEventStore struct {
	db *sql.DB
}

type queryer interface {
	ExecContext(ctx context.Context, query string, args ...any) (sql.Result, error)
	QueryContext(ctx context.Context, query string, args ...any) (*sql.Rows, error)
	QueryRowContext(ctx context.Context, query string, args ...any) *sql.Row
}

// NewPostgresEventStore creates a new PostgresEventStore
func NewPostgresEventStore(db *sql.DB) *PostgresEventStore {
	return &PostgresEventStore{db: db}
}

// Append adds events to a stream with optimistic concurrency control
func (s *PostgresEventStore) Append(ctx context.Context, streamID uuid.UUID, expectedVersion int, events []event.Envelope) error {
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()

	if err := s.appendWithQueryer(ctx, tx, streamID, expectedVersion, events); err != nil {
		return err
	}

	return tx.Commit()
}

func (s *PostgresEventStore) appendWithQueryer(ctx context.Context, q queryer, streamID uuid.UUID, expectedVersion int, events []event.Envelope) error {
	// 1. Check current version for OCC
	var currentVersion int
	err := q.QueryRowContext(ctx, "SELECT COALESCE(MAX(version), 0) FROM events WHERE stream_id = $1", streamID).Scan(&currentVersion)
	if err != nil {
		return err
	}

	if currentVersion != expectedVersion {
		return repository.ErrConcurrencyConflict
	}

	// 2. Insert events
	for _, e := range events {
		_, err = q.ExecContext(ctx,
			"INSERT INTO events (id, stream_id, version, type, payload, metadata, created_at) VALUES ($1, $2, $3, $4, $5, $6, $7)",
			e.ID, e.StreamID, e.Version, e.Type, e.Payload, e.Metadata, e.CreatedAt,
		)
		if err != nil {
			var pqErr *pq.Error
			if errors.As(err, &pqErr) && pqErr.Code == "23505" { // unique_violation
				return repository.ErrConcurrencyConflict
			}
			return err
		}
	}
	return nil
}

// AppendBatch adds multiple sets of events to different streams in a single transaction
func (s *PostgresEventStore) AppendBatch(ctx context.Context, batch []repository.StreamBatch) error {
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer tx.Rollback()

	for _, b := range batch {
		if err := s.appendWithQueryer(ctx, tx, b.StreamID, b.ExpectedVersion, b.Events); err != nil {
			return err
		}
	}

	return tx.Commit()
}

// Load retrieves all events for a stream
func (s *PostgresEventStore) Load(ctx context.Context, streamID uuid.UUID) ([]event.Envelope, error) {
	return s.LoadFrom(ctx, streamID, 0)
}

// LoadFrom retrieves events for a stream starting from a specific version
func (s *PostgresEventStore) LoadFrom(ctx context.Context, streamID uuid.UUID, fromVersion int) ([]event.Envelope, error) {
	rows, err := s.db.QueryContext(ctx,
		"SELECT id, sequence_id, stream_id, version, type, payload, metadata, created_at FROM events WHERE stream_id = $1 AND version > $2 ORDER BY version ASC",
		streamID, fromVersion,
	)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	return s.scanEvents(rows)
}

// LoadFromSequence retrieves events from all streams starting from a specific sequence_id
func (s *PostgresEventStore) LoadFromSequence(ctx context.Context, fromSequence int64, limit int) ([]event.Envelope, error) {
	rows, err := s.db.QueryContext(ctx,
		"SELECT id, sequence_id, stream_id, version, type, payload, metadata, created_at FROM events WHERE sequence_id > $1 ORDER BY sequence_id ASC LIMIT $2",
		fromSequence, limit,
	)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	return s.scanEvents(rows)
}

func (s *PostgresEventStore) scanEvents(rows *sql.Rows) ([]event.Envelope, error) {
	var events []event.Envelope
	for rows.Next() {
		var e event.Envelope
		var metadata []byte
		err := rows.Scan(&e.ID, &e.SequenceID, &e.StreamID, &e.Version, &e.Type, &e.Payload, &metadata, &e.CreatedAt)
		if err != nil {
			return nil, err
		}
		e.Metadata = metadata
		events = append(events, e)
	}

	if err := rows.Err(); err != nil {
		return nil, err
	}

	return events, nil
}
