package command_handler

import (
	"context"
	"encoding/json"
	"fmt"
	"time"

	"github.com/ecosistema-pos/backend/internal/domain/command"
	"github.com/ecosistema-pos/backend/internal/domain/event"
	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/google/uuid"
)

// ProductHandler handles commands related to products
type ProductHandler struct {
	eventStore  repository.EventStore
	productRepo repository.ProductRepository
}

// NewProductHandler creates a new ProductHandler
func NewProductHandler(eventStore repository.EventStore, productRepo repository.ProductRepository) *ProductHandler {
	return &ProductHandler{
		eventStore:  eventStore,
		productRepo: productRepo,
	}
}

// HandleCreateProduct processes the CreateProduct command
func (h *ProductHandler) HandleCreateProduct(ctx context.Context, cmd command.CreateProduct) error {
	// Validation
	if cmd.ID == uuid.Nil {
		return fmt.Errorf("product id is required")
	}
	if cmd.Name == "" {
		return fmt.Errorf("product name is required")
	}
	if cmd.SKU == "" {
		return fmt.Errorf("product sku is required")
	}
	if cmd.PriceCents < 0 {
		return fmt.Errorf("product price cannot be negative")
	}
	if cmd.StockQuantity < 0 {
		return fmt.Errorf("product stock cannot be negative")
	}

	// SKU uniqueness check
	exists, err := h.productRepo.ExistsBySKU(ctx, cmd.SKU)
	if err != nil {
		return fmt.Errorf("failed to check sku uniqueness: %w", err)
	}
	if exists {
		return fmt.Errorf("product with sku %s already exists", cmd.SKU)
	}

	// Prepare event payload
	productCreated := event.ProductCreated{
		ID:            cmd.ID,
		Name:          cmd.Name,
		SKU:           cmd.SKU,
		PriceCents:    cmd.PriceCents,
		Category:      cmd.Category,
		StockQuantity: cmd.StockQuantity,
	}

	payload, err := json.Marshal(productCreated)
	if err != nil {
		return fmt.Errorf("failed to marshal event: %w", err)
	}

	// Wrap in envelope
	envelope := event.Envelope{
		ID:        uuid.New(),
		StreamID:  cmd.ID,
		Version:   1, // Initial version
		Type:      event.ProductCreatedType,
		Payload:   payload,
		CreatedAt: time.Now(),
	}

	// Append to store with expected version 0 (new stream)
	if err := h.eventStore.Append(ctx, cmd.ID, 0, []event.Envelope{envelope}); err != nil {
		return fmt.Errorf("failed to append event: %w", err)
	}

	return nil
}

// HandleUpdateProduct processes the UpdateProduct command
func (h *ProductHandler) HandleUpdateProduct(ctx context.Context, cmd command.UpdateProduct) error {
	// Validation
	if cmd.ID == uuid.Nil {
		return fmt.Errorf("product id is required")
	}
	if cmd.Name == "" {
		return fmt.Errorf("product name is required")
	}
	if cmd.SKU == "" {
		return fmt.Errorf("product sku is required")
	}
	if cmd.PriceCents < 0 {
		return fmt.Errorf("product price cannot be negative")
	}
	if cmd.StockQuantity < 0 {
		return fmt.Errorf("product stock cannot be negative")
	}

	// Verify product exists and check SKU uniqueness if SKU changed
	existingProduct, err := h.productRepo.GetByID(ctx, cmd.ID)
	if err != nil {
		return fmt.Errorf("failed to retrieve product: %w", err)
	}
	if existingProduct == nil {
		return fmt.Errorf("product with id %s not found", cmd.ID)
	}

	if existingProduct.SKU != cmd.SKU {
		exists, err := h.productRepo.ExistsBySKU(ctx, cmd.SKU)
		if err != nil {
			return fmt.Errorf("failed to check sku uniqueness: %w", err)
		}
		if exists {
			return fmt.Errorf("product with sku %s already exists", cmd.SKU)
		}
	}

	// Prepare event payload
	productUpdated := event.ProductUpdated{
		ID:            cmd.ID,
		Name:          cmd.Name,
		SKU:           cmd.SKU,
		PriceCents:    cmd.PriceCents,
		Category:      cmd.Category,
		StockQuantity: cmd.StockQuantity,
	}

	payload, err := json.Marshal(productUpdated)
	if err != nil {
		return fmt.Errorf("failed to marshal event: %w", err)
	}

	// Load existing stream to find current version
	events, err := h.eventStore.Load(ctx, cmd.ID)
	if err != nil {
		return fmt.Errorf("failed to load event stream: %w", err)
	}
	if len(events) == 0 {
		return fmt.Errorf("event stream for product %s not found", cmd.ID)
	}
	currentVersion := events[len(events)-1].Version

	// Wrap in envelope
	envelope := event.Envelope{
		ID:        uuid.New(),
		StreamID:  cmd.ID,
		Version:   currentVersion + 1,
		Type:      event.ProductUpdatedType,
		Payload:   payload,
		CreatedAt: time.Now(),
	}

	// Append to store with current version for OCC
	if err := h.eventStore.Append(ctx, cmd.ID, currentVersion, []event.Envelope{envelope}); err != nil {
		return fmt.Errorf("failed to append event: %w", err)
	}

	return nil
}
