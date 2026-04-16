package api

import (
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/ecosistema-pos/backend/internal/usecase/command_handler"
	"github.com/ecosistema-pos/backend/internal/usecase/sync_handler"
	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
)

// SetupRouter configures the Gin router with all routes and handlers
func SetupRouter(
	saleHandler *command_handler.SaleHandler,
	pushHandler *sync_handler.PushHandler,
	productHandler *command_handler.ProductHandler,
	productRepo repository.ProductRepository,
	shiftHandler *command_handler.ShiftHandler,
	shiftRepo repository.ShiftRepository,
	paymentMethodRepo repository.PaymentMethodRepository,
) *gin.Engine {
	r := gin.Default()

	// Configuración de CORS oficial
	r.Use(cors.New(cors.Config{
		AllowAllOrigins:  true,
		AllowMethods:     []string{"GET", "POST", "PUT", "PATCH", "DELETE", "HEAD", "OPTIONS"},
		AllowHeaders:     []string{"Origin", "Content-Length", "Content-Type", "Authorization"},
		AllowCredentials: true,
	}))

	v1 := r.Group("/api/v1")
	{
		commands := v1.Group("/commands")
		{
			commands.POST("/sales", SaleHandler(saleHandler))
			commands.POST("/shifts/start", StartShiftHandler(shiftHandler))
			commands.POST("/shifts/end", EndShiftHandler(shiftHandler))
		}

		v1.GET("/shifts/current", GetCurrentShiftHandler(shiftRepo))
		v1.GET("/payment-methods", GetPaymentMethodsHandler(paymentMethodRepo))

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
