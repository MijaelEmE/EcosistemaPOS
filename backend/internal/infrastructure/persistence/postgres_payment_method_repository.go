package persistence

import (
	"context"
	"database/sql"
	"fmt"
	"github.com/ecosistema-pos/backend/internal/domain/model"
	"github.com/google/uuid"
)

// PostgresPaymentMethodRepository implements repository.PaymentMethodRepository for PostgreSQL
type PostgresPaymentMethodRepository struct {
	db *sql.DB
}

// NewPostgresPaymentMethodRepository creates a new PostgresPaymentMethodRepository
func NewPostgresPaymentMethodRepository(db *sql.DB) *PostgresPaymentMethodRepository {
	return &PostgresPaymentMethodRepository{db: db}
}

// GetByID retrieves a payment method by its ID
func (r *PostgresPaymentMethodRepository) GetByID(ctx context.Context, id uuid.UUID) (*model.PaymentMethod, error) {
	var pm model.PaymentMethod
	err := r.db.QueryRowContext(ctx,
		"SELECT id, name, icon, is_default FROM payment_methods WHERE id = $1",
		id,
	).Scan(&pm.ID, &pm.Name, &pm.Icon, &pm.IsDefault)

	if err == sql.ErrNoRows {
		return nil, nil
	}
	if err != nil {
		return nil, fmt.Errorf("getting payment method by id: %w", err)
	}
	return &pm, nil
}

// GetAll retrieves all payment methods
func (r *PostgresPaymentMethodRepository) GetAll(ctx context.Context) ([]*model.PaymentMethod, error) {
	rows, err := r.db.QueryContext(ctx, "SELECT id, name, icon, is_default FROM payment_methods ORDER BY is_default DESC, name ASC")
	if err != nil {
		return nil, fmt.Errorf("querying payment methods: %w", err)
	}
	defer rows.Close()

	methods := make([]*model.PaymentMethod, 0)
	for rows.Next() {
		var pm model.PaymentMethod
		if err := rows.Scan(&pm.ID, &pm.Name, &pm.Icon, &pm.IsDefault); err != nil {
			return nil, fmt.Errorf("scanning payment method row: %w", err)
		}
		methods = append(methods, &pm)
	}
	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("iterating payment method rows: %w", err)
	}
	return methods, nil
}

// Upsert inserts or updates a payment method
func (r *PostgresPaymentMethodRepository) Upsert(ctx context.Context, pm *model.PaymentMethod) error {
	_, err := r.db.ExecContext(ctx,
		`INSERT INTO payment_methods (id, name, icon, is_default, updated_at)
		 VALUES ($1, $2, $3, $4, NOW())
		 ON CONFLICT (id) DO UPDATE SET
			name = EXCLUDED.name,
			icon = EXCLUDED.icon,
			is_default = EXCLUDED.is_default,
			updated_at = NOW()`,
		pm.ID, pm.Name, pm.Icon, pm.IsDefault,
	)
	if err != nil {
		return fmt.Errorf("upserting payment method: %w", err)
	}
	return nil
}
