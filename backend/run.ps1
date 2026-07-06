# PowerShell run script for development
# Usage: .\run.ps1

$Action = $args[0]

switch ($Action) {
  "up" {
    wsl -d Ubuntu -e bash -c "cd /mnt/d/AI_CODING/EnglishLearn/backend && docker compose up -d"
  }
  "down" {
    wsl -d Ubuntu -e bash -c "cd /mnt/d/AI_CODING/EnglishLearn/backend && docker compose down"
  }
  "migrate" {
    Write-Host "Running migration via Docker..."
    wsl -d Ubuntu -e bash -c "docker exec -i engcult-db psql -U dev -d english_cultivation < /mnt/d/AI_CODING/EnglishLearn/backend/migrations/001_init.sql"
  }
  "run" {
    wsl -d Ubuntu -e bash -c "cd /mnt/d/AI_CODING/EnglishLearn/backend && go run ./cmd/server/main.go"
  }
  "build" {
    wsl -d Ubuntu -e bash -c "cd /mnt/d/AI_CODING/EnglishLearn/backend && go build -o bin/server ./cmd/server/main.go"
  }
  default {
    Write-Host "Usage: .\run.ps1 [up|down|migrate|run|build]"
    Write-Host "  up       - Start PostgreSQL + Redis via Docker"
    Write-Host "  down     - Stop containers"
    Write-Host "  migrate  - Run database migrations"
    Write-Host "  run      - Start backend server"
    Write-Host "  build    - Build backend binary"
  }
}
