##################################################
# Gitlab-CI Exporter - Makefile
##################################################
NAME           := gitlab-ci-exporter
FILES          := $(shell git ls-files */*.go)
COVERAGE_FILE  := coverage.out
REPOSITORY     := "helvethink/$(NAME)"
.DEFAULT_GOAL  := help
GOLANG_VERSION := 1.27.4
GOLANGCI_LINT_VERSION ?= v2.15.0
GO_FILES       := $(shell git ls-files '*.go' ':!:*.pb.go')

.PHONY: fmt
fmt: ## Format Go sources
	gofmt -w $(GO_FILES)

.PHONY: fmt-check
fmt-check: ## Fail if Go sources are not gofmt'ed
	@test -z "$$(gofmt -l $(GO_FILES))" || (gofmt -l $(GO_FILES) && exit 1)

.PHONY: lint
lint: ## Run all lint related tests againts the codebase
	@echo "--- Linting code..."
	docker run --rm -w /workdir -v $(PWD):/workdir golangci/golangci-lint:$(GOLANGCI_LINT_VERSION) golangci-lint run -c .golangci.yml --fix

.PHONY: run
run: ## Run the tests against the codebase
	@echo "Run app:"
	go run ./cmd/$(NAME)

.PHONY: coverage
coverage: ## Prints coverage report
	@echo "Running coverage:"
	./coverage.sh

.PHONY: coverage-html
coverage-html: ## Generates coverage report and displays it in the browser
	go tool cover -html=coverage.out

.PHONY: install
install: ## Build and install locally the binary (dev purpose)
	go install ./cmd/$(NAME)

.PHONY: build
build: ## Build the binaries using local GOOS
	go build -o ./bin/$(NAME) ./cmd/$(NAME)

.PHONY: build-docker
build-docker: ## Build a local image
	docker build -f Dockerfile.local -t $(REPOSITORY) .

.PHONY: docker-compose
docker-compose: ## Run docker compose
	cd examples/ && docker compose up --build

.PHONY: clean
clean: ## Remove binary if it exists
	rm -f ./bin/$(NAME) $(COVERAGE_FILE)

.PHONY: protoc
protoc: ## Generate golang from .proto files
	@command -v protoc 2>&1 >/dev/null        || (echo "protoc needs to be available in PATH: https://github.com/protocolbuffers/protobuf/releases"; false)
	@command -v protoc-gen-go 2>&1 >/dev/null || go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@v1.3.0
	protoc \
		--go_out=. --go_opt=paths=source_relative \
		--go-grpc_out=. --go-grpc_opt=paths=source_relative \
		pkg/monitor/protobuf/monitor.proto

.PHONY: all
all: lint run build coverage ## Test, builds and ship package for all supported platforms

.PHONY: help
help: ## Displays this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
