# Vault smoke testing

Repository: https://github.com/hashicorp/vault-enterprise
Local path: `<consumer-repos-dir>/vault-enterprise`

## Used packages

- `@hashicorp/design-system-components`
- `@hashicorp/design-system-tokens`

## Creating the branch

`X.X.X` is the release version calculated in Phase 1 of [SKILL.md](../SKILL.md).

Create a new branch from the latest `main` branch named `hds/smoke-test-X-X-X`.

## Updating packages to the RC tags

1. In `ui/package.json` update all packages to their RC tags

2. In `ui` run `pnpm i`

3. In `ui` run `pnpm build` to ensure the build generates as expected

4. Commit the changes with the message `[TEST] Bump HDS packages to latest RC`

## Creating the smoke testing PR

1. Push the branch with `git push -u origin hds/smoke-test-X-X-X`. Per the guardrails in [SKILL.md](../SKILL.md), first confirm `origin` is `hashicorp/vault-enterprise` and tell the user the repo, branch, and files being pushed.
2. Follow [pull_request_instructions.md](./pull_request_instructions.md) to fill out the PR body (based on the repo's own `.github/pull_request_template.md` if it exists) and the PR title.
3. Create the PR as a draft, passing the repo, base, and head explicitly: `gh pr create --draft --repo hashicorp/vault-enterprise --base main --head hds/smoke-test-X-X-X --title "<title>" --body-file <file>`.

## Caveats

- If Vault is a full major version behind the RC for any package, flag it to the user but still proceed with the upgrade.
