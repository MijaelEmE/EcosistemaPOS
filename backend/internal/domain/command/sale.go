package command

import (
	"github.com/google/uuid"
)

// CreateSale command to initiate a new sale
type CreateSale struct {
	SaleID     uuid.UUID `json:"sale_id"`
	CustomerID *uuid.UUID `json:"customer_id,omitempty"`
	Items      []SaleItem `json:"items"`
	TotalCents int        `json:"total_cents"`
}

type SaleItem struct {
	ProductID  uuid.UUID `json:"product_id"`
	Quantity   int       `json:"quantity"`
	PriceCents int       `json:"price_cents"`
}
