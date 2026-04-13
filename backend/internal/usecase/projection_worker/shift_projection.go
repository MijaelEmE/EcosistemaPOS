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

type ShiftProjectionWorker struct {
	eventStore      repository.EventStore
	shiftRepo       repository.ShiftRepository
	checkpointRepo  repository.CheckpointRepository
	workerName      string
	pollingInterval time.Duration
	batchSize       int
}

func NewShiftProjectionWorker(
	eventStore repository.EventStore,
	shiftRepo repository.ShiftRepository,
	checkpointRepo repository.CheckpointRepository,
) *ShiftProjectionWorker {
	return &ShiftProjectionWorker{
		eventStore:      eventStore,
		shiftRepo:       shiftRepo,
		checkpointRepo:  checkpointRepo,
		workerName:      "shift_projection",
		pollingInterval: 1 * time.Second,
		batchSize:       100,
	}
}

func (w *ShiftProjectionWorker) Start(ctx context.Context) {
	ticker := time.NewTicker(w.pollingInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
			if err := w.processBatch(ctx); err != nil {
				log.Printf("Error processing shift batch: %v", err)
			}
		}
	}
}

func (w *ShiftProjectionWorker) processBatch(ctx context.Context) error {
	lastSequence, err := w.checkpointRepo.GetLastSequenceID(ctx, w.workerName)
	if err != nil {
		return fmt.Errorf("getting checkpoint: %w", err)
	}

	events, err := w.eventStore.LoadFromSequence(ctx, lastSequence, w.batchSize)
	if err != nil {
		return fmt.Errorf("loading events from sequence: %w", err)
	}

	if len(events) == 0 {
		return nil
	}

	var lastProcessedSequence int64
	for _, e := range events {
		if err := w.processEvent(ctx, e); err != nil {
			return fmt.Errorf("processing shift event %s: %w", e.ID, err)
		}
		lastProcessedSequence = e.SequenceID
	}

	if lastProcessedSequence > lastSequence {
		if err := w.checkpointRepo.UpdateLastSequenceID(ctx, w.workerName, lastProcessedSequence); err != nil {
			return fmt.Errorf("updating checkpoint: %w", err)
		}
	}

	return nil
}

func (w *ShiftProjectionWorker) processEvent(ctx context.Context, e event.Envelope) error {
	switch e.Type {
	case event.ShiftStartedType:
		var s event.ShiftStarted
		if err := json.Unmarshal(e.Payload, &s); err != nil {
			return err
		}
		return w.shiftRepo.Upsert(ctx, &repository.ShiftReadModel{
			ID:             s.ID,
			Status:         "OPEN",
			InitialBalance: s.InitialBalance,
			StartTime:      s.StartTime,
		})

	case event.ShiftEndedType:
		var s event.ShiftEnded
		if err := json.Unmarshal(e.Payload, &s); err != nil {
			return err
		}
		// Load current shift to preserve start time and initial balance
		existing, err := w.shiftRepo.GetByID(ctx, s.ID)
		if err != nil {
			return err
		}
		if existing == nil {
			return fmt.Errorf("shift %s not found for ending", s.ID)
		}

		existing.Status = "CLOSED"
		existing.FinalBalance = &s.FinalBalance
		existing.EndTime = &s.EndTime
		return w.shiftRepo.Upsert(ctx, existing)

	default:
		return nil
	}
}
