package repository

import (
	"context"
	"github.com/google/uuid"
)

// ProductReadModel defines the read model for a product
type ProductReadModel struct {
	ID            uuid.UUID
	Name          string
	SKU           string
	PriceCents    int
	Category      string
	StockQuantity int
}

// ProductRepository defines the operations for the product read model
type ProductRepository interface {
	ExistsBySKU(ctx context.Context, sku string) (bool, error)
	GetByID(ctx context.Context, id uuid.UUID) (*ProductReadModel, error)
	Upsert(ctx context.Context, product *ProductReadModel) error
}
