package api

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"github.com/stretchr/testify/assert"
)

type mockProductRepo struct {
	getAllFunc func(since *time.Time) ([]*repository.ProductReadModel, error)
}

func (m *mockProductRepo) GetAll(ctx context.Context, since *time.Time) ([]*repository.ProductReadModel, error) {
	if m.getAllFunc != nil {
		return m.getAllFunc(since)
	}
	return nil, nil
}

func (m *mockProductRepo) ExistsBySKU(ctx context.Context, sku string) (bool, error) {
	return false, nil
}
func (m *mockProductRepo) GetByID(ctx context.Context, id uuid.UUID) (*repository.ProductReadModel, error) {
	return nil, nil
}
func (m *mockProductRepo) Upsert(ctx context.Context, product *repository.ProductReadModel) error {
	return nil
}

func TestGetProductsHandler(t *testing.T) {
	gin.SetMode(gin.TestMode)

	t.Run("Valid since parameter", func(t *testing.T) {
		sinceStr := "2023-10-01T12:00:00Z"
		expectedSince, _ := time.Parse(time.RFC3339, sinceStr)

		mockRepo := &mockProductRepo{
			getAllFunc: func(since *time.Time) ([]*repository.ProductReadModel, error) {
				assert.NotNil(t, since)
				assert.True(t, expectedSince.Equal(*since))
				return []*repository.ProductReadModel{
					{ID: uuid.New(), Name: "P1", SKU: "S1"},
				}, nil
			},
		}

		w := httptest.NewRecorder()
		c, _ := gin.CreateTestContext(w)
		c.Request, _ = http.NewRequest("GET", "/products?since="+sinceStr, nil)

		handler := GetProductsHandler(mockRepo)
		handler(c)

		assert.Equal(t, http.StatusOK, w.Code)
		var products []*repository.ProductReadModel
		err := json.Unmarshal(w.Body.Bytes(), &products)
		assert.NoError(t, err)
		assert.Len(t, products, 1)
	})

	t.Run("Invalid since format", func(t *testing.T) {
		mockRepo := &mockProductRepo{}

		w := httptest.NewRecorder()
		c, _ := gin.CreateTestContext(w)
		c.Request, _ = http.NewRequest("GET", "/products?since=invalid", nil)

		handler := GetProductsHandler(mockRepo)
		handler(c)

		assert.Equal(t, http.StatusBadRequest, w.Code)
		assert.Contains(t, w.Body.String(), "invalid since format")
	})

	t.Run("No since parameter", func(t *testing.T) {
		mockRepo := &mockProductRepo{
			getAllFunc: func(since *time.Time) ([]*repository.ProductReadModel, error) {
				assert.Nil(t, since)
				return []*repository.ProductReadModel{}, nil
			},
		}

		w := httptest.NewRecorder()
		c, _ := gin.CreateTestContext(w)
		c.Request, _ = http.NewRequest("GET", "/products", nil)

		handler := GetProductsHandler(mockRepo)
		handler(c)

		assert.Equal(t, http.StatusOK, w.Code)
	})
}
