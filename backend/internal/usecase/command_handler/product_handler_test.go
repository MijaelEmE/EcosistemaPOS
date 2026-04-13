package command_handler

import (
	"context"
	"fmt"
	"testing"
	"time"

	"github.com/ecosistema-pos/backend/internal/domain/command"
	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/google/uuid"
)

// MockEventStore is a manual mock implementation of repository.EventStore
type MockEventStore struct {
	AppendFunc func(ctx context.Context, streamID uuid.UUID, expectedVersion int, events []event.Envelope) error
	LoadFunc   func(ctx context.Context, streamID uuid.UUID) ([]event.Envelope, error)
}

func (m *MockEventStore) Append(ctx context.Context, streamID uuid.UUID, expectedVersion int, events []event.Envelope) error {
	if m.AppendFunc != nil {
		return m.AppendFunc(ctx, streamID, expectedVersion, events)
	}
	return nil
}

func (m *MockEventStore) Load(ctx context.Context, streamID uuid.UUID) ([]event.Envelope, error) {
	if m.LoadFunc != nil {
		return m.LoadFunc(ctx, streamID)
	}
	return nil, nil
}

func (m *MockEventStore) LoadFrom(ctx context.Context, streamID uuid.UUID, fromVersion int) ([]event.Envelope, error) {
	return nil, nil
}

func (m *MockEventStore) LoadFromSequence(ctx context.Context, fromSequence int64, limit int) ([]event.Envelope, error) {
	return nil, nil
}

func (m *MockEventStore) AppendBatch(ctx context.Context, batch []repository.StreamBatch) error {
	return nil
}

// MockProductRepository is a manual mock implementation of repository.ProductRepository
type MockProductRepository struct {
	ExistsBySKUFunc func(ctx context.Context, sku string) (bool, error)
	GetByIDFunc     func(ctx context.Context, id uuid.UUID) (*repository.ProductReadModel, error)
	UpsertFunc      func(ctx context.Context, product *repository.ProductReadModel) error
}

func (m *MockProductRepository) ExistsBySKU(ctx context.Context, sku string) (bool, error) {
	if m.ExistsBySKUFunc != nil {
		return m.ExistsBySKUFunc(ctx, sku)
	}
	return false, nil
}

func (m *MockProductRepository) GetByID(ctx context.Context, id uuid.UUID) (*repository.ProductReadModel, error) {
	if m.GetByIDFunc != nil {
		return m.GetByIDFunc(ctx, id)
	}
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

func TestProductHandler_HandleCreateProduct(t *testing.T) {
	ctx := context.Background()
	productID := uuid.New()
	sku := "SKU-123"

	t.Run("Success", func(t *testing.T) {
		mockStore := &MockEventStore{
			AppendFunc: func(ctx context.Context, streamID uuid.UUID, expectedVersion int, events []event.Envelope) error {
				if streamID != productID {
					return fmt.Errorf("unexpected stream ID")
				}
				if expectedVersion != 0 {
					return fmt.Errorf("expected version 0")
				}
				if len(events) != 1 || events[0].Type != event.ProductCreatedType {
					return fmt.Errorf("unexpected event")
				}
				return nil
			},
		}
		mockRepo := &MockProductRepository{
			ExistsBySKUFunc: func(ctx context.Context, s string) (bool, error) {
				if s != sku {
					return false, fmt.Errorf("unexpected SKU")
				}
				return false, nil
			},
		}
		handler := NewProductHandler(mockStore, mockRepo)

		cmd := command.CreateProduct{
			ID:            productID,
			Name:          "Test Product",
			SKU:           sku,
			PriceCents:    1000,
			Category:      "Electronics",
			StockQuantity: 10,
		}

		err := handler.HandleCreateProduct(ctx, cmd)
		if err != nil {
			t.Fatalf("expected no error, got %v", err)
		}
	})

	t.Run("Missing ID", func(t *testing.T) {
		handler := NewProductHandler(nil, nil)
		cmd := command.CreateProduct{
			Name: "Test",
			SKU:  "SKU",
		}

		err := handler.HandleCreateProduct(ctx, cmd)
		if err == nil {
			t.Fatal("expected error, got nil")
		}
	})

	t.Run("SKU Already Exists", func(t *testing.T) {
		mockRepo := &MockProductRepository{
			ExistsBySKUFunc: func(ctx context.Context, s string) (bool, error) {
				return true, nil
			},
		}
		handler := NewProductHandler(nil, mockRepo)

		cmd := command.CreateProduct{
			ID:   productID,
			Name: "Test",
			SKU:  sku,
		}

		err := handler.HandleCreateProduct(ctx, cmd)
		if err == nil {
			t.Fatal("expected error, got nil")
		}
		expectedErr := fmt.Sprintf("product with sku %s already exists", sku)
		if err.Error() != expectedErr {
			t.Errorf("expected error %q, got %q", expectedErr, err.Error())
		}
	})
}

func TestProductHandler_HandleUpdateProduct(t *testing.T) {
	ctx := context.Background()
	productID := uuid.New()
	sku := "SKU-123"

	t.Run("Success - No SKU Change", func(t *testing.T) {
		mockStore := &MockEventStore{
			LoadFunc: func(ctx context.Context, streamID uuid.UUID) ([]event.Envelope, error) {
				return []event.Envelope{{Version: 1}}, nil
			},
			AppendFunc: func(ctx context.Context, streamID uuid.UUID, expectedVersion int, events []event.Envelope) error {
				if expectedVersion != 1 {
					return fmt.Errorf("expected version 1")
				}
				return nil
			},
		}
		mockRepo := &MockProductRepository{
			GetByIDFunc: func(ctx context.Context, id uuid.UUID) (*repository.ProductReadModel, error) {
				return &repository.ProductReadModel{ID: productID, SKU: sku}, nil
			},
		}
		handler := NewProductHandler(mockStore, mockRepo)

		cmd := command.UpdateProduct{
			ID:            productID,
			Name:          "Updated Product",
			SKU:           sku,
			PriceCents:    2000,
			Category:      "Gadgets",
			StockQuantity: 20,
		}

		err := handler.HandleUpdateProduct(ctx, cmd)
		if err != nil {
			t.Fatalf("expected no error, got %v", err)
		}
	})

	t.Run("Product Not Found", func(t *testing.T) {
		mockRepo := &MockProductRepository{
			GetByIDFunc: func(ctx context.Context, id uuid.UUID) (*repository.ProductReadModel, error) {
				return nil, nil
			},
		}
		handler := NewProductHandler(nil, mockRepo)

		cmd := command.UpdateProduct{
			ID:   productID,
			Name: "Test",
			SKU:  sku,
		}

		err := handler.HandleUpdateProduct(ctx, cmd)
		if err == nil {
			t.Fatal("expected error, got nil")
		}
	})
}
