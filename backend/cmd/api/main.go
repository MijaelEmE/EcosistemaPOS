package main

import (
	"context"
	"database/sql"
	"log"
	"os"

	"github.com/ecosistema-pos/backend/internal/infrastructure/api"
	"github.com/ecosistema-pos/backend/internal/infrastructure/persistence"
	"github.com/ecosistema-pos/backend/internal/usecase/command_handler"
	"github.com/ecosistema-pos/backend/internal/usecase/projection_worker"
	"github.com/ecosistema-pos/backend/internal/usecase/sync_handler"
	_ "github.com/lib/pq"
)

func main() {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	dbURL := os.Getenv("DATABASE_URL")
	if dbURL == "" {
		dbURL = "postgres://user:password@localhost:5432/ecosistema_pos?sslmode=disable"
	}

	db, err := sql.Open("postgres", dbURL)
	if err != nil {
		log.Fatalf("failed to connect to database: %v", err)
	}
	defer db.Close()

	if err := db.Ping(); err != nil {
		log.Fatalf("failed to ping database: %v", err)
	}

	// Initialize repositories
	eventStore := persistence.NewPostgresEventStore(db)
	productRepo := persistence.NewPostgresProductRepository(db)
	checkpointRepo := persistence.NewPostgresCheckpointRepository(db)
	shiftRepo := persistence.NewPostgresShiftRepository(db)
	paymentMethodRepo := persistence.NewPostgresPaymentMethodRepository(db)

	// Initialize use cases
	saleHandler := command_handler.NewSaleHandler(eventStore)
	pushHandler := sync_handler.NewPushHandler(eventStore)
	productHandler := command_handler.NewProductHandler(eventStore, productRepo)
	shiftHandler := command_handler.NewShiftHandler(eventStore, shiftRepo)

	// Initialize and start projection workers
	productProjectionWorker := projection_worker.NewProductProjectionWorker(eventStore, productRepo, checkpointRepo)
	go productProjectionWorker.Start(ctx)

	shiftProjectionWorker := projection_worker.NewShiftProjectionWorker(eventStore, shiftRepo, checkpointRepo)
	go shiftProjectionWorker.Start(ctx)

	paymentMethodProjectionWorker := projection_worker.NewPaymentMethodProjectionWorker(eventStore, paymentMethodRepo, checkpointRepo)
	go paymentMethodProjectionWorker.Start(ctx)

	// Setup router
	router := api.SetupRouter(saleHandler, pushHandler, productHandler, productRepo, shiftHandler, shiftRepo, paymentMethodRepo)

	// Start server
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	log.Printf("Server starting on port %s", port)
	if err := router.Run(":" + port); err != nil {
		log.Fatalf("failed to run server: %v", err)
	}
}
