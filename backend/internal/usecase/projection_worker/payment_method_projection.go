package projection_worker

import (
	"context"
	"encoding/json"
	"fmt"
	"log"
	"time"

	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/ecosistema-pos/backend/internal/domain/model"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
)

// PaymentMethodProjectionWorker handles updating the payment method read model from events
type PaymentMethodProjectionWorker struct {
	eventStore      repository.EventStore
	paymentRepo     repository.PaymentMethodRepository
	checkpointRepo  repository.CheckpointRepository
	workerName      string
	pollingInterval time.Duration
	batchSize       int
}

// NewPaymentMethodProjectionWorker creates a new PaymentMethodProjectionWorker
func NewPaymentMethodProjectionWorker(
	eventStore repository.EventStore,
	paymentRepo repository.PaymentMethodRepository,
	checkpointRepo repository.CheckpointRepository,
) *PaymentMethodProjectionWorker {
	return &PaymentMethodProjectionWorker{
		eventStore:      eventStore,
		paymentRepo:     paymentRepo,
		checkpointRepo:  checkpointRepo,
		workerName:      "payment_method_projection",
		pollingInterval: 1 * time.Second,
		batchSize:       100,
	}
}

// Start begins the projection worker loop
func (w *PaymentMethodProjectionWorker) Start(ctx context.Context) {
	ticker := time.NewTicker(w.pollingInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
			if err := w.processBatch(ctx); err != nil {
				log.Printf("Error processing batch: %v", err)
			}
		}
	}
}

func (w *PaymentMethodProjectionWorker) processBatch(ctx context.Context) error {
	// 1. Get last checkpoint
	lastSequence, err := w.checkpointRepo.GetLastSequenceID(ctx, w.workerName)
	if err != nil {
		return fmt.Errorf("getting checkpoint: %w", err)
	}

	// 2. Fetch new events
	events, err := w.eventStore.LoadFromSequence(ctx, lastSequence, w.batchSize)
	if err != nil {
		return fmt.Errorf("loading events from sequence: %w", err)
	}

	if len(events) == 0 {
		return nil
	}

	// 3. Process each event
	var lastProcessedSequence int64
	for _, e := range events {
		if err := w.processEvent(ctx, e); err != nil {
			return fmt.Errorf("processing event %s (sequence %d): %w", e.ID, e.SequenceID, err)
		}
		lastProcessedSequence = e.SequenceID
	}

	// 4. Update checkpoint
	if lastProcessedSequence > lastSequence {
		if err := w.checkpointRepo.UpdateLastSequenceID(ctx, w.workerName, lastProcessedSequence); err != nil {
			return fmt.Errorf("updating checkpoint: %w", err)
		}
	}

	return nil
}

func (w *PaymentMethodProjectionWorker) processEvent(ctx context.Context, e event.Envelope) error {
	switch e.Type {
	case event.PaymentMethodCreatedType:
		var payload event.PaymentMethodCreated
		if err := json.Unmarshal(e.Payload, &payload); err != nil {
			return fmt.Errorf("unmarshaling PaymentMethodCreated: %w", err)
		}
		pm, err := model.NewPaymentMethod(payload.ID, payload.Name, payload.Icon, payload.IsDefault)
		if err != nil {
			return fmt.Errorf("creating payment method model: %w", err)
		}
		return w.paymentRepo.Upsert(ctx, pm)

	case event.PaymentMethodUpdatedType:
		var payload event.PaymentMethodUpdated
		if err := json.Unmarshal(e.Payload, &payload); err != nil {
			return fmt.Errorf("unmarshaling PaymentMethodUpdated: %w", err)
		}
		pm, err := model.NewPaymentMethod(payload.ID, payload.Name, payload.Icon, payload.IsDefault)
		if err != nil {
			return fmt.Errorf("creating payment method model: %w", err)
		}
		return w.paymentRepo.Upsert(ctx, pm)

	case event.PaymentMethodDeletedType:
		// Delete not supported in current repo interface, but we could add it if needed.
		// For now, we'll just ignore it or mark as inactive if the model supports it.
		return nil

	default:
		// Not a payment method event we care about
		return nil
	}
}
