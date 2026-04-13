package command

import (
	"github.com/google/uuid"
)

type StartShift struct {
	ID             uuid.UUID `json:"id"`
	InitialBalance int       `json:"initial_balance"`
}

type EndShift struct {
	ID           uuid.UUID `json:"id"`
	FinalBalance int       `json:"final_balance"`
}
