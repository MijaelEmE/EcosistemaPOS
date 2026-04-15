package api

import (
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/gin-gonic/gin"
	"net/http"
)

// GetPaymentMethodsHandler returns all payment methods
func GetPaymentMethodsHandler(repo repository.PaymentMethodRepository) gin.HandlerFunc {
	return func(c *gin.Context) {
		methods, err := repo.GetAll(c.Request.Context())
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusOK, methods)
	}
}
