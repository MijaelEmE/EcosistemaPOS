package api

import (
	"net/http"

	"github.com/ecosistema-pos/backend/internal/domain/command"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/ecosistema-pos/backend/internal/usecase/command_handler"
	"github.com/gin-gonic/gin"
)

func StartShiftHandler(h *command_handler.ShiftHandler) gin.HandlerFunc {
	return func(c *gin.Context) {
		var cmd command.StartShift
		if err := c.ShouldBindJSON(&cmd); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}

		if err := h.HandleStartShift(c.Request.Context(), cmd); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}

		c.Status(http.StatusCreated)
	}
}

func EndShiftHandler(h *command_handler.ShiftHandler) gin.HandlerFunc {
	return func(c *gin.Context) {
		var cmd command.EndShift
		if err := c.ShouldBindJSON(&cmd); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}

		if err := h.HandleEndShift(c.Request.Context(), cmd); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}

		c.Status(http.StatusOK)
	}
}

func GetCurrentShiftHandler(repo repository.ShiftRepository) gin.HandlerFunc {
	return func(c *gin.Context) {
		shift, err := repo.GetActiveShift(c.Request.Context())
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}

		if shift == nil {
			c.Status(http.StatusNotFound)
			return
		}

		c.JSON(http.StatusOK, shift)
	}
}
