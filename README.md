# Path-based exclusions can fail in git worktrees

This repository reproduces a golangci-lint issue where a path-based exclusion
works in one checkout, but fails in a git worktree when the goanalysis issue
cache is reused.

# Steps to reproduce

Note that `foo.go` triggers a `govet` printf diagnostic,
but we exclude `govet` diagnostics for `foo.go` in `.golangci.yml`.

```
❯ git clone https://github.com/skaji/golangci-lint-issue

❯ cd golangci-lint-issue

❯ golangci-lint run
0 issues.

❯ git worktree add -b test ../golangci-lint-issue-worktree

❯ cd ../golangci-lint-issue-worktree

❯ golangci-lint run
../golangci-lint-issue/foo.go:6:14: printf: fmt.Printf format %d has arg "x" of wrong type string (govet)
	fmt.Printf("%d", "x")
	            ^
1 issues:
* govet: 1
```

golangci-lint should report 0 issues in the worktree as well,
but it reports a cached issue from the original checkout.
