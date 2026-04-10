package command

import (
	"github.com/google/uuid"
)

// CreateProduct command to create a new product
type CreateProduct struct {
	ID            uuid.UUID `json:"id"`
	Name          string    `json:"name"`
	SKU           string    `json:"sku"`
	PriceCents    int       `json:"price_cents"`
	Category      string    `json:"category"`
	StockQuantity int       `json:"stock_quantity"`
}

// UpdateProduct command to update an existing product
type UpdateProduct struct {
	ID            uuid.UUID `json:"id"`
	Name          string    `json:"name"`
	SKU           string    `json:"sku"`
	PriceCents    int       `json:"price_cents"`
	Category      string    `json:"category"`
	StockQuantity int       `json:"stock_quantity"`
}
