package model

import (
	"errors"
	"github.com/google/uuid"
)

type PaymentMethod struct {
	ID        uuid.UUID `json:"id"`
	Name      string    `json:"name"`
	Icon      string    `json:"icon"`
	IsDefault bool      `json:"is_default"`
}

func NewPaymentMethod(id uuid.UUID, name string, icon string, isDefault bool) (*PaymentMethod, error) {
	if id == uuid.Nil {
		return nil, errors.New("id is required")
	}
	if name == "" {
		return nil, errors.New("name is required")
	}
	return &PaymentMethod{
		ID:        id,
		Name:      name,
		Icon:      icon,
		IsDefault: isDefault,
	}, nil
}
