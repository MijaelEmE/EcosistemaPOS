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

// SaleHandler handles commands related to sales
type SaleHandler struct {
	eventStore repository.EventStore
}

// NewSaleHandler creates a new SaleHandler
func NewSaleHandler(eventStore repository.EventStore) *SaleHandler {
	return &SaleHandler{eventStore: eventStore}
}

// HandleCreateSale processes the CreateSale command
func (h *SaleHandler) HandleCreateSale(ctx context.Context, cmd command.CreateSale) error {
	if cmd.SaleID == uuid.Nil {
		return fmt.Errorf("sale_id is required")
	}

	// Prepare event payload
	saleCreated := event.SaleCreated{
		SaleID:     cmd.SaleID,
		ShiftID:    cmd.ShiftID,
		CustomerID: cmd.CustomerID,
		TotalCents: cmd.TotalCents,
		Items:      make([]event.SaleItem, 0, len(cmd.Items)),
		Payments:   make([]event.Payment, 0, len(cmd.Payments)),
	}

	for _, item := range cmd.Items {
		saleCreated.Items = append(saleCreated.Items, event.SaleItem{
			ProductID:  item.ProductID,
			Quantity:   item.Quantity,
			PriceCents: item.PriceCents,
		})
	}

	for _, p := range cmd.Payments {
		saleCreated.Payments = append(saleCreated.Payments, event.Payment{
			Method:      p.Method,
			AmountCents: p.AmountCents,
			Reference:   p.Reference,
		})
	}

	payload, err := json.Marshal(saleCreated)
	if err != nil {
		return fmt.Errorf("failed to marshal event: %w", err)
	}

	// Wrap in envelope
	envelope := event.Envelope{
		ID:        uuid.New(),
		StreamID:  cmd.SaleID,
		Version:   1, // Initial version
		Type:      event.SaleCreatedType,
		Payload:   payload,
		CreatedAt: time.Now(),
	}

	// Append to store with expected version 0 (new stream)
	if err := h.eventStore.Append(ctx, cmd.SaleID, 0, []event.Envelope{envelope}); err != nil {
		return fmt.Errorf("failed to append event: %w", err)
	}

	return nil
}
