.PHONY: all build install clean test test-cover lint fmt vet help tidy
.PHONY: build-all build-linux-amd64 build-linux-arm64 build-darwin-amd64 build-darwin-arm64 build-windows-amd64 build-windows-arm64

# Variables
BINARY_DIR := bin
BINARIES := myskill
GO := go
GOFLAGS := -v
GOPATH := $(shell go env GOPATH)

# Version information
VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo "dev")
COMMIT ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo "unknown")
BUILD_TIME ?= $(shell date -u '+%Y-%m-%d_%H:%M:%S')

# Linker flags for version injection
LDFLAGS := -ldflags "-X github.com/awesome-skill/template/internal/version.Version=$(VERSION) \
                     -X github.com/awesome-skill/template/internal/version.Commit=$(COMMIT) \
                     -X github.com/awesome-skill/template/internal/version.BuildTime=$(BUILD_TIME)"

# Cross-compilation variables (kept for backward compatibility)
GOOS_LINUX := linux
GOARCH_AMD64 := amd64
BINARY_LINUX := myskill-linux-amd64

# Default target
all: build

# Build all CLIs
build:
	@echo "Building all CLIs..."
	@mkdir -p $(BINARY_DIR)
	@for binary in $(BINARIES); do \
		echo "Building $$binary..."; \
		$(GO) build $(GOFLAGS) $(LDFLAGS) -o $(BINARY_DIR)/$$binary ./cmd/$$binary || exit 1; \
	done
	@echo "Build complete! Binaries are in $(BINARY_DIR)/"

# Build all platforms
build-all: build-linux-amd64 build-linux-arm64 build-darwin-amd64 build-darwin-arm64 build-windows-amd64 build-windows-arm64
	@echo "All platform builds complete!"

# Build for Linux amd64
build-linux-amd64:
	@echo "Building for Linux amd64..."
	@mkdir -p $(BINARY_DIR)/linux-amd64
	GOOS=linux GOARCH=amd64 $(GO) build $(GOFLAGS) $(LDFLAGS) -o $(BINARY_DIR)/linux-amd64/myskill ./cmd/myskill
	@echo "Linux amd64 binary built: $(BINARY_DIR)/linux-amd64/myskill"

# Build for Linux arm64
build-linux-arm64:
	@echo "Building for Linux arm64..."
	@mkdir -p $(BINARY_DIR)/linux-arm64
	GOOS=linux GOARCH=arm64 $(GO) build $(GOFLAGS) $(LDFLAGS) -o $(BINARY_DIR)/linux-arm64/myskill ./cmd/myskill
	@echo "Linux arm64 binary built: $(BINARY_DIR)/linux-arm64/myskill"

# Build for macOS amd64 (Intel)
build-darwin-amd64:
	@echo "Building for macOS amd64..."
	@mkdir -p $(BINARY_DIR)/darwin-amd64
	GOOS=darwin GOARCH=amd64 $(GO) build $(GOFLAGS) $(LDFLAGS) -o $(BINARY_DIR)/darwin-amd64/myskill ./cmd/myskill
	@echo "macOS amd64 binary built: $(BINARY_DIR)/darwin-amd64/myskill"

# Build for macOS arm64 (Apple Silicon)
build-darwin-arm64:
	@echo "Building for macOS arm64..."
	@mkdir -p $(BINARY_DIR)/darwin-arm64
	GOOS=darwin GOARCH=arm64 $(GO) build $(GOFLAGS) $(LDFLAGS) -o $(BINARY_DIR)/darwin-arm64/myskill ./cmd/myskill
	@echo "macOS arm64 binary built: $(BINARY_DIR)/darwin-arm64/myskill"

# Build for Windows amd64
build-windows-amd64:
	@echo "Building for Windows amd64..."
	@mkdir -p $(BINARY_DIR)/windows-amd64
	GOOS=windows GOARCH=amd64 $(GO) build $(GOFLAGS) $(LDFLAGS) -o $(BINARY_DIR)/windows-amd64/myskill.exe ./cmd/myskill
	@echo "Windows amd64 binary built: $(BINARY_DIR)/windows-amd64/myskill.exe"

# Build for Windows arm64
build-windows-arm64:
	@echo "Building for Windows arm64..."
	@mkdir -p $(BINARY_DIR)/windows-arm64
	GOOS=windows GOARCH=arm64 $(GO) build $(GOFLAGS) $(LDFLAGS) -o $(BINARY_DIR)/windows-arm64/myskill.exe ./cmd/myskill
	@echo "Windows arm64 binary built: $(BINARY_DIR)/windows-arm64/myskill.exe"

# Install CLIs to system
install: build
	@echo "Installing CLIs to $(GOPATH)/bin..."
	@for binary in $(BINARIES); do \
		echo "Installing $$binary..."; \
		$(GO) install ./cmd/$$binary || exit 1; \
	done
	@echo "Installation complete!"

# Run all tests
test:
	@echo "Running tests..."
	$(GO) test -v ./...

# Run tests with coverage
test-cover:
	@echo "Running tests with coverage..."
	$(GO) test -v -cover -coverprofile=coverage.out ./...
	@echo "Generating coverage report..."
	$(GO) tool cover -html=coverage.out -o coverage.html
	@echo "Coverage report generated: coverage.html"

# Format code
fmt:
	@echo "Formatting code..."
	$(GO) fmt ./...

# Vet code
vet:
	@echo "Vetting code..."
	$(GO) vet ./...

# Run linters
lint: fmt vet
	@echo "Running golangci-lint..."
	@if command -v golangci-lint >/dev/null 2>&1; then \
		golangci-lint run; \
	else \
		echo "golangci-lint not installed. Install it from https://golangci-lint.run/"; \
	fi

# Tidy dependencies
tidy:
	@echo "Tidying dependencies..."
	$(GO) mod tidy

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	@rm -rf $(BINARY_DIR)
	@rm -f coverage.out coverage.html
	@echo "Clean complete!"

# Show help
help:
	@echo "Available targets:"
	@echo "  make build              - Build all CLIs for current platform (default)"
	@echo "  make build-all          - Build CLIs for all platforms"
	@echo "  make build-linux-amd64  - Build CLI for Linux amd64"
	@echo "  make build-linux-arm64  - Build CLI for Linux arm64"
	@echo "  make build-darwin-amd64 - Build CLI for macOS amd64 (Intel)"
	@echo "  make build-darwin-arm64 - Build CLI for macOS arm64 (Apple Silicon)"
	@echo "  make build-windows-amd64- Build CLI for Windows amd64"
	@echo "  make build-windows-arm64- Build CLI for Windows arm64"
	@echo "  make install            - Install CLIs to system (GOPATH/bin)"
	@echo "  make test               - Run all tests"
	@echo "  make test-cover         - Run tests with coverage report"
	@echo "  make fmt                - Format code with gofmt"
	@echo "  make vet                - Run go vet"
	@echo "  make lint               - Run all linters (fmt, vet, golangci-lint)"
	@echo "  make tidy               - Tidy dependencies"
	@echo "  make clean              - Clean build artifacts"
	@echo "  make help               - Show this help message"
