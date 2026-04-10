package command

import (
	"github.com/google/uuid"
)

// CreateProduct command to create a new product
type CreateProduct struct {
	ID            uuid.UUID `json:"id"`
	Name          string    `json:"name" binding:"required"`
	SKU           string    `json:"sku" binding:"required"`
	PriceCents    int       `json:"price_cents" binding:"min=0"`
	Category      string    `json:"category"`
	StockQuantity int       `json:"stock_quantity" binding:"min=0"`
}

// UpdateProduct command to update an existing product
type UpdateProduct struct {
	ID            uuid.UUID `json:"id"`
	Name          string    `json:"name" binding:"required"`
	SKU           string    `json:"sku" binding:"required"`
	PriceCents    int       `json:"price_cents" binding:"min=0"`
	Category      string    `json:"category"`
	StockQuantity int       `json:"stock_quantity" binding:"min=0"`
}
