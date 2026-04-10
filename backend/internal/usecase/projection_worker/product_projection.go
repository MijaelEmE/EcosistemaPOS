package projection_worker

import (
	"context"
	"encoding/json"
	"fmt"
	"log"
	"time"

	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
)

// ProductProjectionWorker handles updating the product read model from events
type ProductProjectionWorker struct {
	eventStore      repository.EventStore
	productRepo     repository.ProductRepository
	checkpointRepo  repository.CheckpointRepository
	workerName      string
	pollingInterval time.Duration
	batchSize       int
}

// NewProductProjectionWorker creates a new ProductProjectionWorker
func NewProductProjectionWorker(
	eventStore repository.EventStore,
	productRepo repository.ProductRepository,
	checkpointRepo repository.CheckpointRepository,
) *ProductProjectionWorker {
	return &ProductProjectionWorker{
		eventStore:      eventStore,
		productRepo:     productRepo,
		checkpointRepo:  checkpointRepo,
		workerName:      "product_projection",
		pollingInterval: 1 * time.Second,
		batchSize:       100,
	}
}

// Start begins the projection worker loop
func (w *ProductProjectionWorker) Start(ctx context.Context) {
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

func (w *ProductProjectionWorker) processBatch(ctx context.Context) error {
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

func (w *ProductProjectionWorker) processEvent(ctx context.Context, e event.Envelope) error {
	switch e.Type {
	case event.ProductCreatedType:
		var p event.ProductCreated
		if err := json.Unmarshal(e.Payload, &p); err != nil {
			return fmt.Errorf("unmarshaling ProductCreated: %w", err)
		}
		return w.productRepo.Upsert(ctx, &repository.ProductReadModel{
			ID:            p.ID,
			Name:          p.Name,
			SKU:           p.SKU,
			PriceCents:    p.PriceCents,
			Category:      p.Category,
			StockQuantity: p.StockQuantity,
		})

	case event.ProductUpdatedType:
		var p event.ProductUpdated
		if err := json.Unmarshal(e.Payload, &p); err != nil {
			return fmt.Errorf("unmarshaling ProductUpdated: %w", err)
		}
		return w.productRepo.Upsert(ctx, &repository.ProductReadModel{
			ID:            p.ID,
			Name:          p.Name,
			SKU:           p.SKU,
			PriceCents:    p.PriceCents,
			Category:      p.Category,
			StockQuantity: p.StockQuantity,
		})

	default:
		// Not a product event we care about
		return nil
	}
}
