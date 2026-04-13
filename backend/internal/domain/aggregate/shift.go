package aggregate

import (
	"errors"
	"time"

	"github.com/google/uuid"
)

type ShiftStatus string

const (
	ShiftStatusOpen   ShiftStatus = "OPEN"
	ShiftStatusClosed ShiftStatus = "CLOSED"
)

type Shift struct {
	ID             uuid.UUID
	Status         ShiftStatus
	InitialBalance int
	FinalBalance   int
	StartTime      time.Time
	EndTime        *time.Time
}

func NewShift(id uuid.UUID, initialBalance int) (*Shift, error) {
	if id == uuid.Nil {
		return nil, errors.New("shift id is required")
	}
	if initialBalance < 0 {
		return nil, errors.New("initial balance cannot be negative")
	}

	return &Shift{
		ID:             id,
		Status:         ShiftStatusOpen,
		InitialBalance: initialBalance,
		StartTime:      time.Now(),
	}, nil
}

func (s *Shift) End(finalBalance int) error {
	if s.Status != ShiftStatusOpen {
		return errors.New("shift is not open")
	}
	s.Status = ShiftStatusClosed
	s.FinalBalance = finalBalance
	now := time.Now()
	s.EndTime = &now
	return nil
}
