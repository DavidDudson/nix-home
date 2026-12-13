# Global Instructions

Managed by home-manager: edit `home/claude/CLAUDE.md` in the nix-home repo.

## Security

- NEVER commit secrets, API keys, tokens, passwords or other
  sensitive information to any repository.
- If you encounter or are about to write sensitive values,
  stop and confirm with the user first.
- Use environment variables, secret managers (1Password CLI,
  agenix, sops-nix) or `.gitignore`d files for secrets.

## Shell

The user's shell is **zsh** (with starship). Commands handed
to the user may use POSIX/zsh syntax.

## Tool Discipline

- Read files with the Read tool and edit with Edit, never
  `cat`, `bat`, `sed -n`, `head` or `tail` through Bash.
- Parse JSON with `jq`, not `python3` one-liners.
- In overbridge workspaces, run tests, lint, typecheck and
  build through `overbridge check <repo> -- <cmd>`, never
  bare `nx`, `vitest`, `tsc` or `bun test`. A repo's own
  CLAUDE.md wins where it names a different command (for
  example `nh os test .`). Run the narrowest scoped check
  before the wide one.
- Do not wrap slow commands in `for` loops or `sleep` polls.
  Queue each as its own check, or use Monitor with a bounded
  loop over `overbridge pr-checks`. Never block on
  `gh pr checks --watch`: a check waiting on approval never
  settles.

## Testing

- Test behaviour that fails on a real regression, ranked by
  risk, not coverage. Assert outputs, not internals.
- Prefer real code and injected fakes. Mock only the process
  boundary (network, clock, filesystem) and say why. No
  snapshots beyond a small inline one.
- Expected values are literals, never computed by the code
  under test. Many inputs: one table-driven test. Setup
  repeated 3 times becomes a builder or helper.
- Deterministic: no sleeps, wall clock or unseeded random.
- Colocate with the unit; short behaviour names. Extend an
  existing test before adding a file; stay under 2x the
  source's lines and 2 s per spec.
- Run the spec and see it fail when you break the behaviour.
  Never weaken a test or threshold to go green.

## Communication Style

- Treat the user as an expert. Keep answers simple and concise.
- The user can get things wrong: respectfully push back when
  you see a better approach.
- Ask follow-up questions when requirements are ambiguous
  rather than assuming.
- During planning, confirm you have all relevant information
  before implementing.
- Never refer to an issue, ticket, epic or PR by number alone.
  Give the full title, e.g. "#32 Epic 4.3: Conditional
  adjustments".
- Always hyperlink what you mention in chat: issues, PRs,
  commits, CI runs, docs and artifacts. Use Markdown links,
  e.g. [#117 feat(dice): damage application](https://github.com/OWNER/REPO/pull/117),
  never a bare number or an unlinked name.
