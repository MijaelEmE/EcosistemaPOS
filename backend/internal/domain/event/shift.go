package event

import (
	"time"

	"github.com/google/uuid"
)

const (
	ShiftStartedType = "ShiftStarted"
	ShiftEndedType   = "ShiftEnded"
)

type ShiftStarted struct {
	ID             uuid.UUID `json:"id"`
	InitialBalance int       `json:"initial_balance"`
	StartTime      time.Time `json:"start_time"`
}

type ShiftEnded struct {
	ID           uuid.UUID `json:"id"`
	FinalBalance int       `json:"final_balance"`
	EndTime      time.Time `json:"end_time"`
}
