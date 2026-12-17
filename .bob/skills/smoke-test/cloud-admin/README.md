# Cloud Admin smoke testing

Repository: https://github.com/hashicorp/cloud-admin
Local path: `<consumer-repos-dir>/cloud-admin`

## Used packages

- `@hashicorp/design-system-components`

## Creating the branch

`X.X.X` is the release version calculated in Phase 1 of [SKILL.md](../SKILL.md).

Create a new branch from the latest `master` branch named `hds/smoke-test-X-X-X`.

## Updating packages to the RC tags

1. In `pnpm-workspace.yaml` add packages to the `minimumReleaseAgeExclude:`
   ```
   minimumReleaseAgeExclude:
     - '@hashicorp/design-system-components'
   ```

2. In `ui/package.json` update all packages to their RC tags

3. Run `pnpm i` in the root directory

4. In `ui` run `pnpm build` to ensure the build generates as expected

5. Commit the changes with the message `[TEST] Bump HDS packages to latest RC`

## Creating the smoke testing PR

1. Push the branch with `git push -u origin hds/smoke-test-X-X-X`. Per the guardrails in [SKILL.md](../SKILL.md), first confirm `origin` is `hashicorp/cloud-admin` and tell the user the repo, branch, and files being pushed.
2. Follow [pull_request_instructions.md](./pull_request_instructions.md) to fill out the PR body (based on the repo's own `.github/pull_request_template.md` if it exists) and the PR title.
3. Create the PR as a draft, passing the repo, base, and head explicitly: `gh pr create --draft --repo hashicorp/cloud-admin --base master --head hds/smoke-test-X-X-X --title "<title>" --body-file <file>`.

## Caveats

- If Cloud Admin is a full major version behind the RC for any package, flag it to the user but still proceed with the upgrade.
