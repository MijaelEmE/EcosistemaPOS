package api

import (
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/ecosistema-pos/backend/internal/usecase/command_handler"
	"github.com/ecosistema-pos/backend/internal/usecase/sync_handler"
	"github.com/gin-gonic/gin"
)

// SetupRouter configures the Gin router with all routes and handlers
func SetupRouter(
	saleHandler *command_handler.SaleHandler,
	pushHandler *sync_handler.PushHandler,
	productHandler *command_handler.ProductHandler,
	productRepo repository.ProductRepository,
) *gin.Engine {
	r := gin.Default()

	// Enable CORS
	r.Use(func(c *gin.Context) {
		c.Writer.Header().Set("Access-Control-Allow-Origin", "*")
		c.Writer.Header().Set("Access-Control-Allow-Credentials", "true")
		c.Writer.Header().Set("Access-Control-Allow-Headers", "Content-Type, Content-Length, Accept-Encoding, X-CSRF-Token, Authorization, accept, origin, Cache-Control, X-Requested-With")
		c.Writer.Header().Set("Access-Control-Allow-Methods", "POST, OPTIONS, GET, PUT, DELETE")

		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(204)
			return
		}

		c.Next()
	})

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

		products := v1.Group("/products")
		{
			products.POST("", CreateProductHandler(productHandler))
			products.GET("", GetProductsHandler(productRepo))
			products.GET("/:id", GetProductByIDHandler(productRepo))
			products.PUT("/:id", UpdateProductHandler(productHandler))
		}
	}

	return r
}
