package repository

import (
	"context"
)

// CheckpointRepository defines the persistence for projection checkpoints
type CheckpointRepository interface {
	GetLastSequenceID(ctx context.Context, workerName string) (int64, error)
	UpdateLastSequenceID(ctx context.Context, workerName string, lastSequenceID int64) error
}
