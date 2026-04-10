package event

import (
	"github.com/google/uuid"
)

const (
	ProductCreatedType = "ProductCreated"
	ProductUpdatedType = "ProductUpdated"
)

// ProductCreated event payload
type ProductCreated struct {
	ID            uuid.UUID `json:"id"`
	Name          string    `json:"name"`
	SKU           string    `json:"sku"`
	PriceCents    int       `json:"price_cents"`
	Category      string    `json:"category"`
	StockQuantity int       `json:"stock_quantity"`
}

// ProductUpdated event payload
type ProductUpdated struct {
	ID            uuid.UUID `json:"id"`
	Name          string    `json:"name"`
	SKU           string    `json:"sku"`
	PriceCents    int       `json:"price_cents"`
	Category      string    `json:"category"`
	StockQuantity int       `json:"stock_quantity"`
}
