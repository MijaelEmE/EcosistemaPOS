package event

import (
	"github.com/google/uuid"
)

const (
	SaleCreatedType = "SaleCreated"
)

// SaleCreated event payload
type SaleCreated struct {
	SaleID     uuid.UUID  `json:"sale_id"`
	ShiftID    uuid.UUID  `json:"shift_id"`
	CustomerID *uuid.UUID `json:"customer_id,omitempty"`
	Items      []SaleItem `json:"items"`
	Payments   []Payment  `json:"payments"`
	TotalCents int        `json:"total_cents"`
}

type SaleItem struct {
	ProductID  uuid.UUID `json:"product_id"`
	Quantity   int       `json:"quantity"`
	PriceCents int       `json:"price_cents"`
}

type Payment struct {
	Method      string `json:"method"`
	AmountCents int    `json:"amount_cents"`
	Reference   string `json:"reference,omitempty"`
}
