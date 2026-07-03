# golangci-lint worktree cache issue reproducer

This repository reproduces a golangci-lint issue where cached goanalysis
issues keep absolute paths from another worktree.

Expected behavior:

- `foo.go` triggers a `govet` printf diagnostic.
- `.golangci.yml` excludes `govet` diagnostics whose relative path is exactly
  `foo.go`.
- The original checkout and a git worktree should both report `0 issues`.

Actual behavior with a shared `GOLANGCI_LINT_CACHE`:

- The original checkout reports `0 issues`.
- The worktree can report the cached diagnostic using a path from the original
  checkout, such as `../golangci-lint-issue/foo.go`.
- Because the relative path is no longer exactly `foo.go`, the exclusion rule
  does not match.

```sh
cache=$(mktemp -d)

cd ~/src/github.com/skaji/golangci-lint-issue
GOLANGCI_LINT_CACHE=$cache golangci-lint run -v ./...

cd ~/src/github.com/skaji/golangci-lint-issue-worktree
GOLANGCI_LINT_CACHE=$cache golangci-lint run -v ./...

GOLANGCI_LINT_CACHE=$(mktemp -d) golangci-lint run -v ./...
```

The same sequence can be run with:

```sh
./reproduce.sh
```
