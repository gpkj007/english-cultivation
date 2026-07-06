package service

import (
	"context"
	"fmt"
)

type CharacterService struct {
	svc *Service
}

type CreateCharacterRequest struct {
	Name        string `json:"name" binding:"required,max=50"`
	School      string `json:"school"`
	Grade       int    `json:"grade" binding:"min=3,max=12"`
	TextbookVer string `json:"textbook_ver"`
}

type CharacterBrief struct {
	ID        int64  `json:"id"`
	Name      string `json:"name"`
	RealmID   int    `json:"realm_id"`
	RealmName string `json:"realm_name"`
	SubStage  int    `json:"sub_stage"`
	Exp       int    `json:"exp"`
	SpiritRoot string `json:"spirit_root"`
	Grade     int    `json:"grade"`
}

type CharacterDetail struct {
	ID        int64  `json:"id"`
	Name      string `json:"name"`
	AvatarURL string `json:"avatar_url"`
	School    string `json:"school"`
	Grade     int    `json:"grade"`
	Textbook  string `json:"textbook_ver"`

	RealmID   int    `json:"realm_id"`
	RealmName string `json:"realm_name"`
	SubStage  int    `json:"sub_stage"`
	Exp       int    `json:"exp"`
	MaxExp    int    `json:"max_exp"`
	TotalExp  int    `json:"total_exp"`

	SpiritRoot    string `json:"spirit_root"`
	SpiritRootIcon string `json:"spirit_root_icon"`

	CurrentEnergy int   `json:"current_energy"`
	MaxEnergy     int   `json:"max_energy"`
	FatigueLevel  int   `json:"fatigue_level"`

	ConsecutiveDays int `json:"consecutive_days"`
	TotalDays       int `json:"total_practice_days"`
	Breakthroughs   int `json:"breakthrough_count"`
}

func (s *CharacterService) Create(accountID string, req *CreateCharacterRequest) (*CharacterBrief, error) {
	var id int64
	err := s.svc.DB.QueryRow(
		context.Background(),
		`INSERT INTO characters (account_id, name, school, grade, textbook_ver)
		 VALUES ($1, $2, $3, $4, $5) RETURNING id`,
		accountID, req.Name, req.School, req.Grade, req.TextbookVer,
	).Scan(&id)
	if err != nil {
		return nil, fmt.Errorf("create character failed: %w", err)
	}

	// Create energy and currency records for the character
	_, _ = s.svc.DB.Exec(context.Background(),
		`INSERT INTO character_energy (character_id) VALUES ($1)`, id)
	_, _ = s.svc.DB.Exec(context.Background(),
		`INSERT INTO character_currency (character_id) VALUES ($1)`, id)

	return s.getBrief(id)
}

func (s *CharacterService) List(accountID string) ([]*CharacterBrief, error) {
	rows, err := s.svc.DB.Query(
		context.Background(),
		`SELECT c.id, c.name, c.realm_id, COALESCE(r.name,'凡人'), c.sub_stage, c.current_exp,
		        COALESCE(sr.name,''), c.grade
		 FROM characters c
		 LEFT JOIN realms r ON r.id = c.realm_id
		 LEFT JOIN spirit_roots sr ON sr.id = c.spirit_root_id
		 WHERE c.account_id = $1 AND c.deleted_at IS NULL
		 ORDER BY c.created_at DESC`,
		accountID,
	)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var list []*CharacterBrief
	for rows.Next() {
		b := &CharacterBrief{}
		if err := rows.Scan(&b.ID, &b.Name, &b.RealmID, &b.RealmName, &b.SubStage, &b.Exp, &b.SpiritRoot, &b.Grade); err != nil {
			return nil, err
		}
		list = append(list, b)
	}
	return list, nil
}

func (s *CharacterService) GetDetail(characterID, accountID string) (*CharacterDetail, error) {
	d := &CharacterDetail{}
	err := s.svc.DB.QueryRow(
		context.Background(),
		`SELECT c.id, c.name, COALESCE(c.avatar_url,''), COALESCE(c.school,''),
		        c.grade, COALESCE(c.textbook_ver,''),
		        c.realm_id, COALESCE(r.name,'凡人'), c.sub_stage, c.current_exp,
		        COALESCE(r.max_exp,1000), c.total_exp,
		        COALESCE(sr.name,'无'), COALESCE(sr.icon_url,''),
		        COALESCE(ce.current_energy,100), COALESCE(ce.max_energy,100),
		        COALESCE(ce.fatigue_level,0),
		        c.consecutive_days, c.total_practice_days, c.breakthrough_count
		 FROM characters c
		 LEFT JOIN realms r ON r.id = c.realm_id
		 LEFT JOIN spirit_roots sr ON sr.id = c.spirit_root_id
		 LEFT JOIN character_energy ce ON ce.character_id = c.id
		 WHERE c.id = $1 AND c.account_id = $2 AND c.deleted_at IS NULL`,
		characterID, accountID,
	).Scan(
		&d.ID, &d.Name, &d.AvatarURL, &d.School,
		&d.Grade, &d.Textbook,
		&d.RealmID, &d.RealmName, &d.SubStage, &d.Exp,
		&d.MaxExp, &d.TotalExp,
		&d.SpiritRoot, &d.SpiritRootIcon,
		&d.CurrentEnergy, &d.MaxEnergy, &d.FatigueLevel,
		&d.ConsecutiveDays, &d.TotalDays, &d.Breakthroughs,
	)
	if err != nil {
		return nil, fmt.Errorf("character not found: %w", err)
	}
	return d, nil
}

func (s *CharacterService) getBrief(id int64) (*CharacterBrief, error) {
	b := &CharacterBrief{}
	err := s.svc.DB.QueryRow(
		context.Background(),
		`SELECT c.id, c.name, c.realm_id, COALESCE(r.name,'凡人'), c.sub_stage, c.current_exp,
		        COALESCE(sr.name,''), c.grade
		 FROM characters c
		 LEFT JOIN realms r ON r.id = c.realm_id
		 LEFT JOIN spirit_roots sr ON sr.id = c.spirit_root_id
		 WHERE c.id = $1`, id,
	).Scan(&b.ID, &b.Name, &b.RealmID, &b.RealmName, &b.SubStage, &b.Exp, &b.SpiritRoot, &b.Grade)
	return b, err
}

func (s *CharacterService) Activate(characterID, accountID string) error {
	tx, _ := s.svc.DB.Begin(context.Background())
	defer tx.Rollback(context.Background())

	tx.Exec(context.Background(),
		`UPDATE characters SET is_active = FALSE WHERE account_id = $1`, accountID)
	tx.Exec(context.Background(),
		`UPDATE characters SET is_active = TRUE WHERE id = $1 AND account_id = $2`,
		characterID, accountID)

	return tx.Commit(context.Background())
}
