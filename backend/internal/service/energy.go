package service

import (
	"context"
	"time"
)

type EnergyService struct {
	svc *Service
}

type EnergyResponse struct {
	Current      int `json:"current_energy"`
	Max          int `json:"max_energy"`
	FatigueLevel int `json:"fatigue_level"`
	Multiplier   float64 `json:"multiplier"`
}

func (s *EnergyService) Get(characterID string) (*EnergyResponse, error) {
	e := &EnergyResponse{}
	err := s.svc.DB.QueryRow(
		context.Background(),
		`SELECT current_energy, max_energy, fatigue_level
		 FROM character_energy WHERE character_id = $1`,
		characterID,
	).Scan(&e.Current, &e.Max, &e.FatigueLevel)
	if err != nil {
		return nil, err
	}
	e.Multiplier = calcMultiplier(e.Current)
	return e, nil
}

func (s *EnergyService) Recover(characterID string) {
	s.svc.DB.Exec(context.Background(),
		`UPDATE character_energy SET current_energy = max_energy,
		 fatigue_level = 0, updated_at = NOW()
		 WHERE character_id = $1`, characterID)
}

func calcMultiplier(energy int) float64 {
	switch {
	case energy > 80:
		return 1.0
	case energy > 60:
		return 0.8
	case energy > 30:
		return 0.6
	case energy > 5:
		return 0.3
	default:
		return 0.0
	}
}

// Background energy recovery goroutine
func (s *EnergyService) StartRecoveryLoop() {
	go func() {
		for {
			time.Sleep(30 * time.Second)
			s.svc.DB.Exec(context.Background(),
				`UPDATE character_energy
				 SET current_energy = LEAST(max_energy, current_energy + 1),
				     fatigue_level = CASE WHEN current_energy >= max_energy THEN 0 ELSE fatigue_level END,
				     updated_at = NOW()
				 WHERE current_energy < max_energy`)
		}
	}()
}
