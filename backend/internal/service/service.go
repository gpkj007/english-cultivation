package service

import (
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/redis/go-redis/v9"
	"github.com/english-cultivation/backend/internal/config"
	"go.uber.org/zap"
)

type Service struct {
	Logger *zap.Logger
	DB     *pgxpool.Pool
	Redis  *redis.Client
	Config *config.Config

	Auth      *AuthService
	Character *CharacterService
	Energy    *EnergyService
	Practice  *PracticeService
}

func New(logger *zap.Logger, db *pgxpool.Pool, rdb *redis.Client, cfg *config.Config) *Service {
	svc := &Service{
		Logger: logger,
		DB:     db,
		Redis:  rdb,
		Config: cfg,
	}
	svc.Auth = &AuthService{svc: svc}
	svc.Character = &CharacterService{svc: svc}
	svc.Energy = &EnergyService{svc: svc}
	svc.Practice = &PracticeService{svc: svc}
	return svc
}
