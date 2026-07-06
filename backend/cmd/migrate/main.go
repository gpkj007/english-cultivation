package main

import (
	"fmt"
	"log"
	"os"
	"os/exec"
	"path/filepath"
)

func main() {
	migrationsDir := "migrations"

	files, err := os.ReadDir(migrationsDir)
	if err != nil {
		log.Fatalf("failed to read migrations dir: %v", err)
	}

	for _, f := range files {
		if filepath.Ext(f.Name()) != ".sql" {
			continue
		}

		path := filepath.Join(migrationsDir, f.Name())
		fmt.Printf("running migration: %s\n", f.Name())

		cmd := exec.Command("psql",
			"-h", "localhost",
			"-U", "dev",
			"-d", "english_cultivation",
			"-f", path,
		)
		cmd.Stdout = os.Stdout
		cmd.Stderr = os.Stderr

		if err := cmd.Run(); err != nil {
			log.Printf("migration %s failed: %v", f.Name(), err)
		} else {
			fmt.Printf("migration %s completed\n", f.Name())
		}
	}
}
