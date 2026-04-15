package persistence

import (
	"context"
	"testing"
	"time"

	"github.com/DATA-DOG/go-sqlmock"
	"github.com/google/uuid"
	"github.com/stretchr/testify/assert"
)

func TestPostgresProductRepository_GetAll(t *testing.T) {
	db, mock, err := sqlmock.New()
	if err != nil {
		t.Fatalf("an error '%s' was not expected when opening a stub database connection", err)
	}
	defer db.Close()

	repo := NewPostgresProductRepository(db)
	ctx := context.Background()

	t.Run("GetAll without since", func(t *testing.T) {
		rows := sqlmock.NewRows([]string{"id", "name", "sku", "price_cents", "category", "stock_quantity"}).
			AddRow(uuid.New(), "Product 1", "SKU-1", 100, "Cat 1", 10).
			AddRow(uuid.New(), "Product 2", "SKU-2", 200, "Cat 2", 20)

		mock.ExpectQuery("SELECT id, name, sku, price_cents, category, stock_quantity FROM products").
			WillReturnRows(rows)

		products, err := repo.GetAll(ctx, nil)
		assert.NoError(t, err)
		assert.Len(t, products, 2)
		assert.NoError(t, mock.ExpectationsWereMet())
	})

	t.Run("GetAll with since", func(t *testing.T) {
		since := time.Now().Add(-1 * time.Hour)
		rows := sqlmock.NewRows([]string{"id", "name", "sku", "price_cents", "category", "stock_quantity"}).
			AddRow(uuid.New(), "Product 3", "SKU-3", 300, "Cat 3", 30)

		// The query uses $1 for the since parameter
		mock.ExpectQuery("SELECT id, name, sku, price_cents, category, stock_quantity FROM products WHERE updated_at > \\$1").
			WithArgs(since).
			WillReturnRows(rows)

		products, err := repo.GetAll(ctx, &since)
		assert.NoError(t, err)
		assert.Len(t, products, 1)
		assert.Equal(t, "SKU-3", products[0].SKU)
		assert.NoError(t, mock.ExpectationsWereMet())
	})
}
