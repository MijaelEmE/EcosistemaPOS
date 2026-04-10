package api

import (
	"github.com/ecosistema-pos/backend/internal/usecase/command_handler"
	"github.com/ecosistema-pos/backend/internal/usecase/sync_handler"
	"github.com/gin-gonic/gin"
)

// SetupRouter configures the Gin router with all routes and handlers
func SetupRouter(saleHandler *command_handler.SaleHandler, pushHandler *sync_handler.PushHandler) *gin.Engine {
	r := gin.Default()

	v1 := r.Group("/api/v1")
	{
		commands := v1.Group("/commands")
		{
			commands.POST("/sales", SaleHandler(saleHandler))
		}

		sync := v1.Group("/sync")
		{
			sync.POST("/push", SyncPushHandler(pushHandler))
		}
	}

	return r
}
