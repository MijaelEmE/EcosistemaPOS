package repository

import (
	"context"
	"time"

	"github.com/google/uuid"
)

type ShiftReadModel struct {
	ID             uuid.UUID  `json:"id"`
	Status         string     `json:"status"`
	InitialBalance int        `json:"initial_balance"`
	FinalBalance   *int       `json:"final_balance,omitempty"`
	StartTime      time.Time  `json:"start_time"`
	EndTime        *time.Time `json:"end_time,omitempty"`
}

type ShiftRepository interface {
	GetByID(ctx context.Context, id uuid.UUID) (*ShiftReadModel, error)
	GetActiveShift(ctx context.Context) (*ShiftReadModel, error)
	Upsert(ctx context.Context, shift *ShiftReadModel) error
	GetTotalSalesByShiftID(ctx context.Context, shiftID uuid.UUID) (int, error)
}
