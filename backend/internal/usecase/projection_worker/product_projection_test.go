package projection_worker

import (
	"context"
	"encoding/json"
	"fmt"
	"testing"
	"time"

	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/google/uuid"
)

// MockEventStore manual mock
type MockEventStore struct {
	LoadFromSequenceFunc func(ctx context.Context, fromSequence int64, limit int) ([]event.Envelope, error)
}

func (m *MockEventStore) Append(ctx context.Context, streamID uuid.UUID, expectedVersion int, events []event.Envelope) error {
	return nil
}
func (m *MockEventStore) Load(ctx context.Context, streamID uuid.UUID) ([]event.Envelope, error) {
	return nil, nil
}
func (m *MockEventStore) LoadFrom(ctx context.Context, streamID uuid.UUID, fromVersion int) ([]event.Envelope, error) {
	return nil, nil
}
func (m *MockEventStore) LoadFromSequence(ctx context.Context, fromSequence int64, limit int) ([]event.Envelope, error) {
	if m.LoadFromSequenceFunc != nil {
		return m.LoadFromSequenceFunc(ctx, fromSequence, limit)
	}
	return nil, nil
}
func (m *MockEventStore) AppendBatch(ctx context.Context, batch []repository.StreamBatch) error {
	return nil
}

// MockProductRepository manual mock
type MockProductRepository struct {
	UpsertFunc func(ctx context.Context, product *repository.ProductReadModel) error
}

func (m *MockProductRepository) ExistsBySKU(ctx context.Context, sku string) (bool, error) {
	return false, nil
}
func (m *MockProductRepository) GetByID(ctx context.Context, id uuid.UUID) (*repository.ProductReadModel, error) {
	return nil, nil
}
func (m *MockProductRepository) GetAll(ctx context.Context, since *time.Time) ([]*repository.ProductReadModel, error) {
	return nil, nil
}
func (m *MockProductRepository) Upsert(ctx context.Context, product *repository.ProductReadModel) error {
	if m.UpsertFunc != nil {
		return m.UpsertFunc(ctx, product)
	}
	return nil
}

// MockCheckpointRepository manual mock
type MockCheckpointRepository struct {
	GetLastSequenceIDFunc    func(ctx context.Context, workerName string) (int64, error)
	UpdateLastSequenceIDFunc func(ctx context.Context, workerName string, lastSequenceID int64) error
}

func (m *MockCheckpointRepository) GetLastSequenceID(ctx context.Context, workerName string) (int64, error) {
	if m.GetLastSequenceIDFunc != nil {
		return m.GetLastSequenceIDFunc(ctx, workerName)
	}
	return 0, nil
}
func (m *MockCheckpointRepository) UpdateLastSequenceID(ctx context.Context, workerName string, lastSequenceID int64) error {
	if m.UpdateLastSequenceIDFunc != nil {
		return m.UpdateLastSequenceIDFunc(ctx, workerName, lastSequenceID)
	}
	return nil
}

func TestProductProjectionWorker_ProcessBatch(t *testing.T) {
	ctx := context.Background()
	productID := uuid.New()

	t.Run("Success - Process ProductCreated", func(t *testing.T) {
		pCreated := event.ProductCreated{
			ID:         productID,
			Name:       "Test Product",
			SKU:        "SKU-1",
			PriceCents: 100,
		}
		payload, _ := json.Marshal(pCreated)

		mockStore := &MockEventStore{
			LoadFromSequenceFunc: func(ctx context.Context, fromSequence int64, limit int) ([]event.Envelope, error) {
				return []event.Envelope{
					{
						ID:         uuid.New(),
						SequenceID: 10,
						Type:       event.ProductCreatedType,
						Payload:    payload,
					},
				}, nil
			},
		}

		upsertCalled := false
		mockRepo := &MockProductRepository{
			UpsertFunc: func(ctx context.Context, product *repository.ProductReadModel) error {
				if product.ID != productID || product.SKU != "SKU-1" {
					return fmt.Errorf("wrong product data")
				}
				upsertCalled = true
				return nil
			},
		}

		checkpointUpdated := false
		mockCheckpoint := &MockCheckpointRepository{
			GetLastSequenceIDFunc: func(ctx context.Context, workerName string) (int64, error) {
				return 5, nil
			},
			UpdateLastSequenceIDFunc: func(ctx context.Context, workerName string, lastSequenceID int64) error {
				if lastSequenceID != 10 {
					return fmt.Errorf("wrong checkpoint sequence")
				}
				checkpointUpdated = true
				return nil
			},
		}

		worker := NewProductProjectionWorker(mockStore, mockRepo, mockCheckpoint)
		err := worker.processBatch(ctx)

		if err != nil {
			t.Fatalf("expected no error, got %v", err)
		}
		if !upsertCalled {
			t.Error("Upsert was not called")
		}
		if !checkpointUpdated {
			t.Error("Checkpoint was not updated")
		}
	})

	t.Run("Empty Batch", func(t *testing.T) {
		mockStore := &MockEventStore{
			LoadFromSequenceFunc: func(ctx context.Context, fromSequence int64, limit int) ([]event.Envelope, error) {
				return []event.Envelope{}, nil
			},
		}
		mockCheckpoint := &MockCheckpointRepository{
			GetLastSequenceIDFunc: func(ctx context.Context, workerName string) (int64, error) {
				return 5, nil
			},
		}

		worker := NewProductProjectionWorker(mockStore, nil, mockCheckpoint)
		err := worker.processBatch(ctx)

		if err != nil {
			t.Fatalf("expected no error, got %v", err)
		}
	})

	t.Run("Skip Non-Product Events", func(t *testing.T) {
		mockStore := &MockEventStore{
			LoadFromSequenceFunc: func(ctx context.Context, fromSequence int64, limit int) ([]event.Envelope, error) {
				return []event.Envelope{
					{
						ID:         uuid.New(),
						SequenceID: 20,
						Type:       "SomeOtherEvent",
						Payload:    []byte("{}"),
					},
				}, nil
			},
		}

		mockRepo := &MockProductRepository{
			UpsertFunc: func(ctx context.Context, product *repository.ProductReadModel) error {
				t.Fatal("Upsert should not be called for non-product events")
				return nil
			},
		}

		checkpointUpdated := false
		mockCheckpoint := &MockCheckpointRepository{
			GetLastSequenceIDFunc: func(ctx context.Context, workerName string) (int64, error) {
				return 15, nil
			},
			UpdateLastSequenceIDFunc: func(ctx context.Context, workerName string, lastSequenceID int64) error {
				checkpointUpdated = true
				return nil
			},
		}

		worker := NewProductProjectionWorker(mockStore, mockRepo, mockCheckpoint)
		err := worker.processBatch(ctx)

		if err != nil {
			t.Fatalf("expected no error, got %v", err)
		}
		if !checkpointUpdated {
			t.Error("Checkpoint should be updated even if events are skipped")
		}
	})
}
