package api

import (
	"fmt"
	"net/http"
	"time"

	"github.com/ecosistema-pos/backend/internal/domain/command"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/ecosistema-pos/backend/internal/usecase/command_handler"
	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

// CreateProductHandler handles POST requests to create a product
func CreateProductHandler(h *command_handler.ProductHandler) gin.HandlerFunc {
	return func(c *gin.Context) {
		var cmd command.CreateProduct
		if err := c.ShouldBindJSON(&cmd); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}

		// Generate ID if not provided by client
		if cmd.ID == uuid.Nil {
			cmd.ID = uuid.New()
		}

		if err := h.HandleCreateProduct(c.Request.Context(), cmd); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}

		c.JSON(http.StatusCreated, gin.H{"id": cmd.ID})
	}
}

// GetProductsHandler handles GET requests to list products
func GetProductsHandler(repo repository.ProductRepository) gin.HandlerFunc {
	return func(c *gin.Context) {
		var since *time.Time
		sinceStr := c.Query("since")
		if sinceStr != "" {
			t, err := time.Parse(time.RFC3339, sinceStr)
			if err != nil {
				c.JSON(http.StatusBadRequest, gin.H{"error": "invalid since format, use RFC3339"})
				return
			}
			since = &t
		}

		products, err := repo.GetAll(c.Request.Context(), since)
		if err != nil {
			fmt.Printf("DATABASE ERROR in GetProducts: %v\n", err)
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}

		c.JSON(http.StatusOK, products)
	}
}

// GetProductByIDHandler handles GET requests to retrieve a single product
func GetProductByIDHandler(repo repository.ProductRepository) gin.HandlerFunc {
	return func(c *gin.Context) {
		idStr := c.Param("id")
		id, err := uuid.Parse(idStr)
		if err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid product id"})
			return
		}

		product, err := repo.GetByID(c.Request.Context(), id)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}

		if product == nil {
			c.JSON(http.StatusNotFound, gin.H{"error": fmt.Sprintf("product with id %s not found", id)})
			return
		}

		c.JSON(http.StatusOK, product)
	}
}

// UpdateProductHandler handles PUT requests to update a product
func UpdateProductHandler(h *command_handler.ProductHandler) gin.HandlerFunc {
	return func(c *gin.Context) {
		idStr := c.Param("id")
		id, err := uuid.Parse(idStr)
		if err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid product id"})
			return
		}

		var cmd command.UpdateProduct
		if err := c.ShouldBindJSON(&cmd); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}

		// Ensure the ID in the URL matches the body or override it
		cmd.ID = id

		if err := h.HandleUpdateProduct(c.Request.Context(), cmd); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}

		c.Status(http.StatusOK)
	}
}
