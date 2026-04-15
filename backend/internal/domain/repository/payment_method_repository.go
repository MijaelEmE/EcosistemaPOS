package repository

import (
	"context"
	"github.com/ecosistema-pos/backend/internal/domain/model"
	"github.com/google/uuid"
)

type PaymentMethodRepository interface {
	GetByID(ctx context.Context, id uuid.UUID) (*model.PaymentMethod, error)
	GetAll(ctx context.Context) ([]*model.PaymentMethod, error)
	Upsert(ctx context.Context, paymentMethod *model.PaymentMethod) error
}
