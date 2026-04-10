package main

import (
	"database/sql"
	"log"
	"os"

	"github.com/ecosistema-pos/backend/internal/infrastructure/api"
	"github.com/ecosistema-pos/backend/internal/infrastructure/persistence"
	"github.com/ecosistema-pos/backend/internal/usecase/command_handler"
	"github.com/ecosistema-pos/backend/internal/usecase/sync_handler"
	_ "github.com/lib/pq"
)

func main() {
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

	// Initialize use cases
	saleHandler := command_handler.NewSaleHandler(eventStore)
	pushHandler := sync_handler.NewPushHandler(eventStore)

	// Setup router
	router := api.SetupRouter(saleHandler, pushHandler)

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
