#!/bin/sh
set -eu

repo=${1:-"$(pwd)"}
worktree=${2:-"$(dirname "$repo")/golangci-lint-issue-worktree"}
cache=$(mktemp -d)

echo "GOLANGCI_LINT_CACHE=$cache"

echo
echo "== original checkout, shared cache =="
(
	cd "$repo"
	GOLANGCI_LINT_CACHE=$cache golangci-lint run -v ./...
)

echo
echo "== worktree, shared cache =="
(
	cd "$worktree"
	GOLANGCI_LINT_CACHE=$cache golangci-lint run -v ./...
)

echo
echo "== worktree, fresh cache =="
(
	cd "$worktree"
	GOLANGCI_LINT_CACHE=$(mktemp -d) golangci-lint run -v ./...
)
