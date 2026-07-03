#!/bin/sh
set -eu

repo=${1:-"$(pwd)"}
worktree=${2:-"$(dirname "$repo")/golangci-lint-issue-worktree"}
cache=$(mktemp -d)

echo "GOLANGCI_LINT_CACHE=$cache"

run_golangci_lint() {
	dir=$1
	cache_dir=$2

	(
		cd "$dir"
		set +e
		GOLANGCI_LINT_CACHE=$cache_dir golangci-lint run -v ./...
		status=$?
		set -e
		echo "exit status: $status"
	)
}

echo
echo "== original checkout, shared cache =="
run_golangci_lint "$repo" "$cache"

echo
echo "== worktree, shared cache =="
run_golangci_lint "$worktree" "$cache"

echo
echo "== worktree, fresh cache =="
run_golangci_lint "$worktree" "$(mktemp -d)"
