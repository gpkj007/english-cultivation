package service

import (
	"context"
	"fmt"
	"math/rand"
	"sync"
	"time"
)

type PracticeService struct {
	svc           *Service
	correctIdxMap sync.Map
}

type StartPracticeRequest struct {
	CharacterID string `json:"character_id" binding:"required"`
	PracticeType int   `json:"practice_type" binding:"min=1,max=6"`
}

type PracticeSessionResp struct {
	SessionID    int64   `json:"session_id"`
	CurrentEnergy int    `json:"current_energy"`
	MaxEnergy    int    `json:"max_energy"`
	Multiplier   float64 `json:"multiplier"`
}

type QuestionResp struct {
	VocabID  int64    `json:"vocab_id"`
	Word     string   `json:"word"`
	Phonetic string   `json:"phonetic"`
	Choices  []string `json:"choices"`
	Correct  int      `json:"correct"`
}

type AnswerReq struct {
	VocabID   int64 `json:"vocab_id" binding:"required"`
	ChoiceIdx int   `json:"choice_idx" binding:"min=0,max=3"`
}

type AnswerResp struct {
	Correct    bool   `json:"correct"`
	Definition string `json:"definition"`
	Proficiency int   `json:"proficiency"`
}

type FinishResp struct {
	TotalQuestions int `json:"total_questions"`
	CorrectCount  int `json:"correct_count"`
	Score         int `json:"score"`
	ExpGained     int `json:"exp_gained"`
	EnergyLeft    int `json:"energy_left"`
}

func (s *PracticeService) Start(charID string, practiceType int) (*PracticeSessionResp, error) {
	ctx := context.Background()

	var energy, maxEnergy int
	var multiplier float64
	err := s.svc.DB.QueryRow(ctx,
		`SELECT current_energy, max_energy FROM character_energy WHERE character_id = $1`, charID,
	).Scan(&energy, &maxEnergy)
	if err != nil {
		return nil, fmt.Errorf("character energy not found: %w", err)
	}
	if energy <= 5 {
		return nil, fmt.Errorf("energy exhausted")
	}

	multiplier = calcMultiplier(energy)

	var sessionID int64
	err = s.svc.DB.QueryRow(ctx,
		`INSERT INTO practice_sessions (character_id, practice_type, start_energy, end_energy, energy_multiplier)
		 VALUES ($1, $2, $3, $3, $4) RETURNING id`,
		charID, practiceType, energy, multiplier,
	).Scan(&sessionID)
	if err != nil {
		return nil, fmt.Errorf("create session: %w", err)
	}

	return &PracticeSessionResp{
		SessionID:     sessionID,
		CurrentEnergy: energy,
		MaxEnergy:     maxEnergy,
		Multiplier:    multiplier,
	}, nil
}

func (s *PracticeService) NextQuestion(sessionID int64, charID string) (*QuestionResp, error) {
	ctx := context.Background()

	var grade, realmID int
	err := s.svc.DB.QueryRow(ctx,
		`SELECT grade, realm_id FROM characters WHERE id = $1`, charID,
	).Scan(&grade, &realmID)
	if err != nil {
		return nil, fmt.Errorf("character not found: %w", err)
	}

	maxRealm := realmID
	if maxRealm < 2 {
		maxRealm = gradeToRealmID(grade)
	}

	r, err := s.currentRealm(charID, maxRealm)
	if err != nil {
		return nil, err
	}

	rows, err := s.svc.DB.Query(ctx,
		`SELECT v.id, v.word, v.phonetic, v.definition_cn
		 FROM vocabulary v
		 WHERE v.realm_id IN ($1, GREATEST($1 - 1, 2))
		   AND v.id NOT IN (
		     SELECT vocab_id FROM character_vocabulary
		     WHERE character_id = $2 AND status = 2
		   )
		 ORDER BY RANDOM() LIMIT 4`,
		r, charID,
	)
	if err != nil {
		return nil, fmt.Errorf("fetch vocab: %w", err)
	}
	defer rows.Close()

	type vocabItem struct {
		id       int64
		word     string
		phonetic string
		defCn    string
	}
	var items []vocabItem
	for rows.Next() {
		var v vocabItem
		if err := rows.Scan(&v.id, &v.word, &v.phonetic, &v.defCn); err != nil {
			return nil, err
		}
		items = append(items, v)
	}

	if len(items) < 4 {
		return nil, fmt.Errorf("not enough vocabulary")
	}

	correct := rand.Intn(4)
	q := items[correct]
	choices := make([]string, 4)
	for i, item := range items {
		choices[i] = item.defCn
	}

	rand.Shuffle(4, func(i, j int) {
		choices[i], choices[j] = choices[j], choices[i]
	})

	var correctIdx int
	for i, c := range choices {
		if c == q.defCn {
			correctIdx = i
			break
		}
	}

	s.correctIdxMap.Store(sessionID, correctIdx)

	return &QuestionResp{
		VocabID:  q.id,
		Word:     q.word,
		Phonetic: q.phonetic,
		Choices:  choices,
		Correct:  correctIdx,
	}, nil
}

func (s *PracticeService) SubmitAnswer(sessionID int64, charID string, vocabID int64, choiceIdx int) (*AnswerResp, error) {
	ctx := context.Background()

	var defCn string
	err := s.svc.DB.QueryRow(ctx,
		`SELECT definition_cn FROM vocabulary WHERE id = $1`, vocabID,
	).Scan(&defCn)
	if err != nil {
		return nil, fmt.Errorf("vocab not found: %w", err)
	}

	v, ok := s.correctIdxMap.Load(sessionID)
	correctIdx := 0
	if ok {
		correctIdx = v.(int)
	}
	isCorrect := choiceIdx == correctIdx

	if isCorrect {
		s.svc.DB.Exec(ctx,
			`INSERT INTO character_vocabulary (character_id, vocab_id, status, proficiency, learned_count, correct_count)
			 VALUES ($1, $2, 1, 10, 1, 1)
			 ON CONFLICT (character_id, vocab_id) DO UPDATE SET
			   proficiency = LEAST(100, character_vocabulary.proficiency + 5),
			   correct_count = character_vocabulary.correct_count + 1,
			   learned_count = character_vocabulary.learned_count + 1,
			   status = CASE WHEN character_vocabulary.proficiency + 5 >= 100 THEN 2 ELSE 1 END,
			   updated_at = NOW()`,
			charID, vocabID,
		)
		s.svc.DB.Exec(ctx,
			`UPDATE practice_sessions SET correct_count = correct_count + 1, question_count = question_count + 1 WHERE id = $1`,
			sessionID,
		)
	} else {
		s.svc.DB.Exec(ctx,
			`INSERT INTO character_vocabulary (character_id, vocab_id, status, proficiency, learned_count, wrong_count)
			 VALUES ($1, $2, 1, 5, 1, 1)
			 ON CONFLICT (character_id, vocab_id) DO UPDATE SET
			   proficiency = GREATEST(0, character_vocabulary.proficiency - 3),
			   wrong_count = character_vocabulary.wrong_count + 1,
			   learned_count = character_vocabulary.learned_count + 1,
			   updated_at = NOW()`,
			charID, vocabID,
		)
		s.svc.DB.Exec(ctx,
			`UPDATE practice_sessions SET question_count = question_count + 1 WHERE id = $1`,
			sessionID,
		)
	}

	var prof int
	s.svc.DB.QueryRow(ctx,
		`SELECT COALESCE(proficiency,0) FROM character_vocabulary WHERE character_id = $1 AND vocab_id = $2`,
		charID, vocabID,
	).Scan(&prof)

	return &AnswerResp{
		Correct:     isCorrect,
		Definition:  defCn,
		Proficiency: prof,
	}, nil
}

func (s *PracticeService) Finish(sessionID int64, charID string) (*FinishResp, error) {
	ctx := context.Background()

	var sess struct {
		typ      int
		qCount   int
		corCount int
		energy   int
		mult     float64
	}
	err := s.svc.DB.QueryRow(ctx,
		`SELECT practice_type, question_count, correct_count, start_energy, energy_multiplier
		 FROM practice_sessions WHERE id = $1`, sessionID,
	).Scan(&sess.typ, &sess.qCount, &sess.corCount, &sess.energy, &sess.mult)
	if err != nil {
		return nil, fmt.Errorf("session not found: %w", err)
	}

	energyCost := sess.qCount * 2
	baseScore := sess.corCount * 10
	finalScore := int(float64(baseScore) * sess.mult)
	expGained := finalScore

	remaining := sess.energy - energyCost
	if remaining < 0 {
		remaining = 0
	}

	s.svc.DB.Exec(ctx,
		`UPDATE practice_sessions
		 SET end_energy = $1, base_score = $2, final_score = $3,
		     duration = $4, finished_at = NOW()
		 WHERE id = $5`,
		remaining, baseScore, finalScore, sess.qCount*15, sessionID,
	)

	s.svc.DB.Exec(ctx,
		`UPDATE character_energy
		 SET current_energy = GREATEST(0, current_energy - $1), updated_at = NOW()
		 WHERE character_id = $2`,
		energyCost, charID,
	)

	s.svc.DB.Exec(ctx,
		`UPDATE characters SET current_exp = current_exp + $1, total_exp = total_exp + $2
		 WHERE id = $3`,
		expGained, expGained, charID,
	)

	today := time.Now().Truncate(24 * time.Hour)
	s.svc.DB.Exec(ctx,
		`INSERT INTO daily_practice (character_id, practice_date, total_exp_gained, base_exp_gained, session_count)
		 VALUES ($1, $2, $3, $4, 1)
		 ON CONFLICT (character_id, practice_date) DO UPDATE SET
		   total_exp_gained = daily_practice.total_exp_gained + $3,
		   base_exp_gained = daily_practice.base_exp_gained + $4,
		   session_count = daily_practice.session_count + 1`,
		charID, today, expGained, baseScore,
	)

	var energyLeft int
	s.svc.DB.QueryRow(ctx,
		`SELECT current_energy FROM character_energy WHERE character_id = $1`, charID,
	).Scan(&energyLeft)

	return &FinishResp{
		TotalQuestions: sess.qCount,
		CorrectCount:  sess.corCount,
		Score:         finalScore,
		ExpGained:     expGained,
		EnergyLeft:    energyLeft,
	}, nil
}

func (s *PracticeService) currentRealm(charID string, maxRealm int) (int, error) {
	ctx := context.Background()
	for r := 2; r <= maxRealm; r++ {
		var total, mastered int
		err := s.svc.DB.QueryRow(ctx,
			`SELECT COUNT(*), COALESCE(SUM(CASE WHEN cv.status = 2 OR cv.proficiency >= 100 THEN 1 ELSE 0 END), 0)
			 FROM vocabulary v
			 LEFT JOIN character_vocabulary cv ON cv.vocab_id = v.id AND cv.character_id = $1
			 WHERE v.realm_id = $2`,
			charID, r,
		).Scan(&total, &mastered)
		if err != nil {
			return 2, fmt.Errorf("check realm %d: %w", r, err)
		}
		if total == 0 {
			continue
		}
		if float64(mastered)/float64(total) < 0.8 {
			return r, nil
		}
	}
	return maxRealm, nil
}

func gradeToRealmID(grade int) int {
	switch {
	case grade >= 3 && grade <= 4:
		return 2
	case grade >= 5 && grade <= 6:
		return 3
	case grade >= 7 && grade <= 8:
		return 4
	case grade >= 9 && grade <= 10:
		return 5
	case grade >= 11:
		return 6
	default:
		return 2
	}
}
