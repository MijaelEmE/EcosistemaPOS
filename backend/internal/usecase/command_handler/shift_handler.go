package command_handler

import (
	"context"
	"encoding/json"
	"fmt"
	"time"

	"github.com/ecosistema-pos/backend/internal/domain/command"
	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/google/uuid"
)

type ShiftHandler struct {
	eventStore repository.EventStore
	shiftRepo  repository.ShiftRepository
}

func NewShiftHandler(eventStore repository.EventStore, shiftRepo repository.ShiftRepository) *ShiftHandler {
	return &ShiftHandler{
		eventStore: eventStore,
		shiftRepo:  shiftRepo,
	}
}

func (h *ShiftHandler) HandleStartShift(ctx context.Context, cmd command.StartShift) error {
	if cmd.ID == uuid.Nil {
		return fmt.Errorf("shift id is required")
	}

	// Check if there is an active shift
	active, err := h.shiftRepo.GetActiveShift(ctx)
	if err != nil {
		return fmt.Errorf("failed to check for active shift: %w", err)
	}
	if active != nil {
		return fmt.Errorf("a shift is already open (id: %s)", active.ID)
	}

	// Prepare event
	shiftStarted := event.ShiftStarted{
		ID:             cmd.ID,
		InitialBalance: cmd.InitialBalance,
		StartTime:      time.Now(),
	}

	payload, err := json.Marshal(shiftStarted)
	if err != nil {
		return fmt.Errorf("failed to marshal event: %w", err)
	}

	envelope := event.Envelope{
		ID:        uuid.New(),
		StreamID:  cmd.ID,
		Version:   1,
		Type:      event.ShiftStartedType,
		Payload:   payload,
		CreatedAt: time.Now(),
	}

	if err := h.eventStore.Append(ctx, cmd.ID, 0, []event.Envelope{envelope}); err != nil {
		return fmt.Errorf("failed to append event: %w", err)
	}

	return nil
}

func (h *ShiftHandler) HandleEndShift(ctx context.Context, cmd command.EndShift) error {
	if cmd.ID == uuid.Nil {
		return fmt.Errorf("shift id is required")
	}

	// Verify shift exists and is open
	shift, err := h.shiftRepo.GetByID(ctx, cmd.ID)
	if err != nil {
		return fmt.Errorf("failed to retrieve shift: %w", err)
	}
	if shift == nil {
		return fmt.Errorf("shift not found: %s", cmd.ID)
	}
	if shift.Status != "OPEN" {
		return fmt.Errorf("shift is already closed")
	}

	// Calculate final balance: initial_balance + sum of all sales in this shift
	totalSales, err := h.shiftRepo.GetTotalSalesByShiftID(ctx, cmd.ID)
	if err != nil {
		return fmt.Errorf("failed to calculate total sales: %w", err)
	}
	finalBalance := shift.InitialBalance + totalSales

	// Prepare event
	shiftEnded := event.ShiftEnded{
		ID:           cmd.ID,
		FinalBalance: finalBalance,
		EndTime:      time.Now(),
	}

	payload, err := json.Marshal(shiftEnded)
	if err != nil {
		return fmt.Errorf("failed to marshal event: %w", err)
	}

	// Load stream to get current version
	events, err := h.eventStore.Load(ctx, cmd.ID)
	if err != nil {
		return fmt.Errorf("failed to load event stream: %w", err)
	}
	if len(events) == 0 {
		return fmt.Errorf("event stream for shift %s not found", cmd.ID)
	}
	currentVersion := events[len(events)-1].Version

	envelope := event.Envelope{
		ID:        uuid.New(),
		StreamID:  cmd.ID,
		Version:   currentVersion + 1,
		Type:      event.ShiftEndedType,
		Payload:   payload,
		CreatedAt: time.Now(),
	}

	if err := h.eventStore.Append(ctx, cmd.ID, currentVersion, []event.Envelope{envelope}); err != nil {
		return fmt.Errorf("failed to append event: %w", err)
	}

	return nil
}
