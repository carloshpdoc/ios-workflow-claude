<!--
Thanks for the PR! A few quick checks before you submit:

- For new commands / skills / agents: resolve project-specific values at runtime
  (detect from the project, infer from git/the branch, or ask). Do NOT add new
  {{PLACEHOLDER}} template tokens - plugins can't substitute them at install time.
  Use <descriptive-tags> in examples and explain how they're resolved.
- For changes to a plugin: bump the `version` in its `.claude-plugin/plugin.json`
  so installs pick up the update.
- For changes to README.md: update README.pt-br.md in the same PR to avoid drift.
  Both files have the same section order today.
- Don't include real Jira IDs, Notion URLs, internal class names, or company-specific
  filenames in examples. Use generic placeholders or <descriptive-tags>.
-->

## What changed

<!-- One or two sentences. The "why" matters more than the "what". -->

## Type of change

- [ ] New command / skill / agent
- [ ] Bug fix in existing command / skill / agent
- [ ] Plugin manifest / marketplace change (`.claude-plugin/*`)
- [ ] Documentation only
- [ ] Refactor / cleanup (no behavior change)

## Verification

How did you test this?

- [ ] `python3 -m json.tool` passes on every changed manifest
- [ ] `/plugin marketplace add <local path>` + `/plugin install <name>@carloshpdoc-plugins` works
- [ ] Invoked the changed command/skill in a real project
- [ ] N/A - docs / refactor only

## Content hygiene (for new content)

- [ ] No real Jira IDs, Notion URLs, person names, internal class/module names
- [ ] No new `{{PLACEHOLDER}}` template tokens (values resolved at runtime instead)
- [ ] Examples use `MyApp`, `PROJ`, `mycompany.atlassian.net`, etc.

## Documentation parity

- [ ] Changes to `README.md` are mirrored in `README.pt-br.md` (or N/A: this PR doesn't touch the README)
- [ ] No em-dashes (`—`) reintroduced - use hyphens (`-`)

## Related issues

<!-- Closes #N -->
