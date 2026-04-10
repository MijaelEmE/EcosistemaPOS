package api

import (
	"errors"
	"net/http"

	"github.com/ecosistema-pos/backend/internal/domain/command"
	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/ecosistema-pos/backend/internal/usecase/command_handler"
	"github.com/ecosistema-pos/backend/internal/usecase/sync_handler"
	"github.com/gin-gonic/gin"
)

// SaleHandler handles sale related requests
func SaleHandler(h *command_handler.SaleHandler) gin.HandlerFunc {
	return func(c *gin.Context) {
		var cmd command.CreateSale
		if err := c.ShouldBindJSON(&cmd); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}

		if err := h.HandleCreateSale(c.Request.Context(), cmd); err != nil {
			if errors.Is(err, repository.ErrConcurrencyConflict) {
				c.JSON(http.StatusConflict, gin.H{"error": err.Error()})
				return
			}
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}

		c.Status(http.StatusCreated)
	}
}

// SyncPushHandler handles event sync push requests
func SyncPushHandler(h *sync_handler.PushHandler) gin.HandlerFunc {
	return func(c *gin.Context) {
		var events []event.Envelope
		if err := c.ShouldBindJSON(&events); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}

		if err := h.HandlePush(c.Request.Context(), events); err != nil {
			if errors.Is(err, repository.ErrConcurrencyConflict) {
				c.JSON(http.StatusConflict, gin.H{"error": err.Error()})
				return
			}
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}

		c.Status(http.StatusOK)
	}
}
