package repository

import (
	"context"
	"time"

	"github.com/google/uuid"
)

// ProductReadModel defines the read model for a product
type ProductReadModel struct {
	ID            uuid.UUID `json:"id"`
	Name          string    `json:"name"`
	SKU           string    `json:"sku"`
	PriceCents    int       `json:"price_cents"`
	Category      string    `json:"category"`
	StockQuantity int       `json:"stock_quantity"`
}

// ProductRepository defines the operations for the product read model
type ProductRepository interface {
	ExistsBySKU(ctx context.Context, sku string) (bool, error)
	GetByID(ctx context.Context, id uuid.UUID) (*ProductReadModel, error)
	GetAll(ctx context.Context, since *time.Time) ([]*ProductReadModel, error)
	Upsert(ctx context.Context, product *ProductReadModel) error
}
