.PHONY: up down run build migrate test lint clean

up:
	docker compose up -d

down:
	docker compose down

run:
	go run ./cmd/server/main.go

build:
	go build -o bin/server ./cmd/server/main.go

migrate:
	go run ./cmd/migrate/main.go

test:
	go test ./... -v -race -count=1

lint:
	golangci-lint run ./...

tidy:
	go mod tidy

vendor:
	go mod vendor

clean:
	rm -rf bin/ tmp/
