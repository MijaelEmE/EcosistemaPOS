package persistence

import (
	"context"
	"database/sql"
	"fmt"
	"time"

	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/google/uuid"
)

// PostgresProductRepository implements repository.ProductRepository for PostgreSQL
type PostgresProductRepository struct {
	db *sql.DB
}

// NewPostgresProductRepository creates a new PostgresProductRepository
func NewPostgresProductRepository(db *sql.DB) *PostgresProductRepository {
	return &PostgresProductRepository{db: db}
}

// ExistsBySKU checks if a product with the given SKU exists
func (r *PostgresProductRepository) ExistsBySKU(ctx context.Context, sku string) (bool, error) {
	var exists bool
	err := r.db.QueryRowContext(ctx, "SELECT EXISTS(SELECT 1 FROM products WHERE sku = $1)", sku).Scan(&exists)
	if err != nil {
		return false, fmt.Errorf("checking sku existence: %w", err)
	}
	return exists, nil
}

// GetByID retrieves a product by its ID
func (r *PostgresProductRepository) GetByID(ctx context.Context, id uuid.UUID) (*repository.ProductReadModel, error) {
	var p repository.ProductReadModel
	err := r.db.QueryRowContext(ctx,
		"SELECT id, name, sku, price_cents, category, stock_quantity FROM products WHERE id = $1",
		id,
	).Scan(&p.ID, &p.Name, &p.SKU, &p.PriceCents, &p.Category, &p.StockQuantity)

	if err == sql.ErrNoRows {
		return nil, nil
	}
	if err != nil {
		return nil, fmt.Errorf("getting product by id: %w", err)
	}
	return &p, nil
}

// GetAll retrieves all products from the read model, optionally filtered by updated_at since the given time
func (r *PostgresProductRepository) GetAll(ctx context.Context, since *time.Time) ([]*repository.ProductReadModel, error) {
	query := "SELECT id, name, sku, price_cents, category, stock_quantity FROM products"
	var args []interface{}

	if since != nil {
		query += " WHERE updated_at > $1"
		args = append(args, *since)
	}

	rows, err := r.db.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, fmt.Errorf("querying products: %w", err)
	}
	defer rows.Close()

	products := make([]*repository.ProductReadModel, 0)
	for rows.Next() {
		var p repository.ProductReadModel
		if err := rows.Scan(&p.ID, &p.Name, &p.SKU, &p.PriceCents, &p.Category, &p.StockQuantity); err != nil {
			return nil, fmt.Errorf("scanning product row: %w", err)
		}
		products = append(products, &p)
	}
	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("iterating product rows: %w", err)
	}
	return products, nil
}

// Upsert inserts or updates a product in the read model
func (r *PostgresProductRepository) Upsert(ctx context.Context, p *repository.ProductReadModel) error {
	_, err := r.db.ExecContext(ctx,
		`INSERT INTO products (id, name, sku, price_cents, category, stock_quantity, updated_at)
		 VALUES ($1, $2, $3, $4, $5, $6, NOW())
		 ON CONFLICT (id) DO UPDATE SET
			name = EXCLUDED.name,
			sku = EXCLUDED.sku,
			price_cents = EXCLUDED.price_cents,
			category = EXCLUDED.category,
			stock_quantity = EXCLUDED.stock_quantity,
			updated_at = NOW()`,
		p.ID, p.Name, p.SKU, p.PriceCents, p.Category, p.StockQuantity,
	)
	if err != nil {
		return fmt.Errorf("upserting product: %w", err)
	}
	return nil
}
