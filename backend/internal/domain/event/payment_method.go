package event

import (
	"github.com/google/uuid"
)

const (
	PaymentMethodCreatedType = "PaymentMethodCreated"
	PaymentMethodUpdatedType = "PaymentMethodUpdated"
	PaymentMethodDeletedType = "PaymentMethodDeleted"
)

// PaymentMethodCreated event payload
type PaymentMethodCreated struct {
	ID        uuid.UUID `json:"id"`
	Name      string    `json:"name"`
	Icon      string    `json:"icon"`
	IsDefault bool      `json:"is_default"`
}

// PaymentMethodUpdated event payload
type PaymentMethodUpdated struct {
	ID        uuid.UUID `json:"id"`
	Name      string    `json:"name"`
	Icon      string    `json:"icon"`
	IsDefault bool      `json:"is_default"`
}

// PaymentMethodDeleted event payload
type PaymentMethodDeleted struct {
	ID uuid.UUID `json:"id"`
}
