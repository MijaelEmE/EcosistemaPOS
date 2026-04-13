package persistence

import (
	"context"
	"database/sql"
	"fmt"

	"github.com/ecosistema-pos/backend/internal/domain/repository"
	"github.com/google/uuid"
)

type PostgresShiftRepository struct {
	db *sql.DB
}

func NewPostgresShiftRepository(db *sql.DB) *PostgresShiftRepository {
	return &PostgresShiftRepository{db: db}
}

func (r *PostgresShiftRepository) GetByID(ctx context.Context, id uuid.UUID) (*repository.ShiftReadModel, error) {
	var s repository.ShiftReadModel
	err := r.db.QueryRowContext(ctx,
		"SELECT id, status, initial_balance, final_balance, start_time, end_time FROM shifts WHERE id = $1",
		id,
	).Scan(&s.ID, &s.Status, &s.InitialBalance, &s.FinalBalance, &s.StartTime, &s.EndTime)

	if err == sql.ErrNoRows {
		return nil, nil
	}
	if err != nil {
		return nil, fmt.Errorf("getting shift by id: %w", err)
	}
	return &s, nil
}

func (r *PostgresShiftRepository) GetActiveShift(ctx context.Context) (*repository.ShiftReadModel, error) {
	var s repository.ShiftReadModel
	err := r.db.QueryRowContext(ctx,
		"SELECT id, status, initial_balance, final_balance, start_time, end_time FROM shifts WHERE status = 'OPEN' LIMIT 1",
	).Scan(&s.ID, &s.Status, &s.InitialBalance, &s.FinalBalance, &s.StartTime, &s.EndTime)

	if err == sql.ErrNoRows {
		return nil, nil
	}
	if err != nil {
		return nil, fmt.Errorf("getting active shift: %w", err)
	}
	return &s, nil
}

func (r *PostgresShiftRepository) Upsert(ctx context.Context, s *repository.ShiftReadModel) error {
	_, err := r.db.ExecContext(ctx,
		`INSERT INTO shifts (id, status, initial_balance, final_balance, start_time, end_time, updated_at)
		 VALUES ($1, $2, $3, $4, $5, $6, NOW())
		 ON CONFLICT (id) DO UPDATE SET
			status = EXCLUDED.status,
			initial_balance = EXCLUDED.initial_balance,
			final_balance = EXCLUDED.final_balance,
			start_time = EXCLUDED.start_time,
			end_time = EXCLUDED.end_time,
			updated_at = NOW()`,
		s.ID, s.Status, s.InitialBalance, s.FinalBalance, s.StartTime, s.EndTime,
	)
	if err != nil {
		return fmt.Errorf("upserting shift: %w", err)
	}
	return nil
}

func (r *PostgresShiftRepository) GetTotalSalesByShiftID(ctx context.Context, shiftID uuid.UUID) (int, error) {
	var total int
	err := r.db.QueryRowContext(ctx,
		"SELECT COALESCE(SUM((payload->>'total_cents')::int), 0) FROM events WHERE type = 'SaleCreated' AND payload->>'shift_id' = $1",
		shiftID,
	).Scan(&total)
	if err != nil {
		return 0, fmt.Errorf("calculating total sales for shift: %w", err)
	}
	return total, nil
}
