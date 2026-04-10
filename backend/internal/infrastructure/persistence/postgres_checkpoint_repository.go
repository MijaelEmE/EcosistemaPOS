package persistence

import (
	"context"
	"database/sql"
	"fmt"
)

// PostgresCheckpointRepository implements repository.CheckpointRepository for PostgreSQL
type PostgresCheckpointRepository struct {
	db *sql.DB
}

// NewPostgresCheckpointRepository creates a new PostgresCheckpointRepository
func NewPostgresCheckpointRepository(db *sql.DB) *PostgresCheckpointRepository {
	return &PostgresCheckpointRepository{db: db}
}

// GetLastSequenceID retrieves the last processed sequence ID for a worker
func (r *PostgresCheckpointRepository) GetLastSequenceID(ctx context.Context, workerName string) (int64, error) {
	var lastID int64
	err := r.db.QueryRowContext(ctx,
		"SELECT last_sequence_id FROM projection_checkpoints WHERE worker_name = $1",
		workerName,
	).Scan(&lastID)

	if err == sql.ErrNoRows {
		return 0, nil
	}
	if err != nil {
		return 0, fmt.Errorf("getting last sequence id: %w", err)
	}
	return lastID, nil
}

// UpdateLastSequenceID updates the last processed sequence ID for a worker
func (r *PostgresCheckpointRepository) UpdateLastSequenceID(ctx context.Context, workerName string, lastSequenceID int64) error {
	_, err := r.db.ExecContext(ctx,
		`INSERT INTO projection_checkpoints (worker_name, last_sequence_id)
		 VALUES ($1, $2)
		 ON CONFLICT (worker_name) DO UPDATE SET
			last_sequence_id = EXCLUDED.last_sequence_id`,
		workerName, lastSequenceID,
	)
	if err != nil {
		return fmt.Errorf("updating last sequence id: %w", err)
	}
	return nil
}
