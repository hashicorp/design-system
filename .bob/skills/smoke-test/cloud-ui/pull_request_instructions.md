# Cloud UI smoke testing PR instructions

Steps for filling out the Cloud UI smoke testing PR. `X.X.X` is the release version calculated in Phase 1 of [SKILL.md](../SKILL.md). The HDS PR link is the Phase 1 smoke testing PR in `hashicorp/design-system`.

## PR title

[DO NOT MERGE] Smoke testing HDS X.X.X

## PR body

Use the Cloud UI repo's own `.github/pull_request_template.md` as the basis for the PR body, preserving its headings, comments, and checklists. Fill it out as follows:

- Add this alert at the very top of the body:
  ```
  > [!IMPORTANT]
  > DO NOT MERGE. Smoke testing latest HDS release
  ```
- Under `Description`, use:
  ```
  Smoke testing the upcoming [HDS components X.X.X release](<HDS PR link>)
  ```
- If the major version gap caveat in [SKILL.md](../SKILL.md) applies, add this line directly under the `Description` text:
  ```
  Note: <package> is currently on <installed version>, a full major version behind <RC version>.
  ```
- Leave all other fields in the template unchanged

If a section above doesn't exist in the repo's template, skip it. If the repo's template has sections not listed here, leave them as they are.
