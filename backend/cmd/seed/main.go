package main

import (
	"context"
	"fmt"
	"log"
	"strings"
	"time"

	"github.com/360EntSecGroup-Skylar/excelize"
	"github.com/jackc/pgx/v5/pgxpool"
)

func main() {
	dsn := "postgres://dev:dev123@localhost:5432/english_cultivation?sslmode=disable"
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()

	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		log.Fatalf("connect db: %v", err)
	}
	defer pool.Close()

	f, err := excelize.OpenFile("/tmp/vocab.xlsx")
	if err != nil {
		log.Fatalf("open xlsx: %v", err)
	}

	rows := f.GetRows("总词汇表")
	log.Printf("total rows: %d (incl. header)", len(rows))

	insertSQL := `INSERT INTO vocabulary (word, pos, phonetic, definition_cn, textbook_tags, realm_id, difficulty, created_at)
		VALUES ($1, $2, $3, $4, $5, $6, $7, NOW())`

	tx, err := pool.Begin(ctx)
	if err != nil {
		log.Fatalf("begin tx: %v", err)
	}
	defer tx.Rollback(ctx)

	inserted := 0
	skipped := 0

	for i, row := range rows {
		if i == 0 {
			continue
		}
		if len(row) < 6 {
			skipped++
			continue
		}

		word := strings.TrimSpace(row[1])
		phonetic := strings.TrimSpace(row[2])
		pos := strings.TrimSpace(row[3])
		defCn := strings.TrimSpace(row[4])
		grade := strings.TrimSpace(row[5])

		if word == "" {
			skipped++
			continue
		}

		realmID := gradeToRealm(grade)
		difficulty := gradeToDifficulty(grade)

		_, err := tx.Exec(ctx, insertSQL, word, pos, phonetic, defCn, grade, realmID, difficulty)
		if err != nil {
			log.Fatalf("insert row %d (%s): %v", i, word, err)
		}
		inserted++
	}

	if err := tx.Commit(ctx); err != nil {
		log.Fatalf("commit: %v", err)
	}

	fmt.Printf("\nDone! Inserted: %d, Skipped: %d, Total: %d\n", inserted, skipped, len(rows)-1)
}

func gradeToRealm(grade string) int {
	switch {
	case strings.Contains(grade, "三年级"):
		return 2
	case strings.Contains(grade, "四年级"):
		return 2
	case strings.Contains(grade, "五年级"):
		return 3
	case strings.Contains(grade, "六年级"):
		return 3
	case strings.Contains(grade, "七年级"):
		return 4
	case strings.Contains(grade, "八年级"):
		return 4
	case strings.Contains(grade, "九年级"):
		return 5
	default:
		return 2
	}
}

func gradeToDifficulty(grade string) int {
	switch {
	case strings.Contains(grade, "三年级"):
		return 1
	case strings.Contains(grade, "四年级"):
		return 1
	case strings.Contains(grade, "五年级"):
		return 2
	case strings.Contains(grade, "六年级"):
		return 2
	case strings.Contains(grade, "七年级"):
		return 3
	case strings.Contains(grade, "八年级"):
		return 3
	case strings.Contains(grade, "九年级"):
		return 4
	default:
		return 1
	}
}
