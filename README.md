# Path-based exclusions can fail in git worktrees

This repository reproduces a golangci-lint issue where a path-based exclusion
works in one checkout, but fails in a git worktree when the goanalysis issue
cache is reused.

The same `.golangci.yml` is used in both directories.

Expected behavior:

- `foo.go` triggers a `govet` printf diagnostic.
- `.golangci.yml` excludes `govet` diagnostics whose relative path is exactly
  `foo.go`.
- The original checkout and the git worktree should both report `0 issues`.

Actual behavior with a shared `GOLANGCI_LINT_CACHE`:

- The original checkout reports `0 issues`.
- The worktree reports the `govet` diagnostic.
- The reported path points back to the original checkout, for example
  `../golangci-lint-issue/foo.go`.
- The exclusion rule no longer matches, even though the worktree has the same
  config and a fresh cache reports `0 issues`.

```sh
cache=$(mktemp -d)

cd ~/src/github.com/skaji/golangci-lint-issue
GOLANGCI_LINT_CACHE=$cache golangci-lint run -v ./...

cd ~/src/github.com/skaji/golangci-lint-issue-worktree
GOLANGCI_LINT_CACHE=$cache golangci-lint run -v ./...

GOLANGCI_LINT_CACHE=$(mktemp -d) golangci-lint run -v ./...
```

The same sequence can be run from the original checkout with:

```sh
./reproduce.sh
```

Observed output:

```text
== original checkout, shared cache ==
Skipped 1 issues by rules: [Path: "^foo\\.go$", Linters: "govet"]
0 issues.
exit status: 0

== worktree, shared cache ==
Skipped 0 issues by rules: [Path: "^foo\\.go$", Linters: "govet"]
../golangci-lint-issue/foo.go:6:14: printf: fmt.Printf format %d has arg "x" of wrong type string (govet)
1 issues:
* govet: 1
exit status: 1

== worktree, fresh cache ==
Skipped 1 issues by rules: [Path: "^foo\\.go$", Linters: "govet"]
0 issues.
exit status: 0
```

The likely cause is that cached goanalysis issues store
`token.Position.Filename` as an absolute path. After the cache is reused from a
different worktree, golangci-lint computes the issue's relative path from the
stale absolute path, so `foo.go` becomes `../golangci-lint-issue/foo.go`.
