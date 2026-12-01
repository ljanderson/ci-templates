# ci-templates

Reusable GitHub Actions workflows that make up a security-gated CI pipeline. Each stage is a template; projects call the ones they need and override inputs when they need something more specific.

## Templates

| Template | What it does | Fails on |
| --- | --- | --- |
| `secrets-scan.yml` | gitleaks over full git history | Any committed secret |
| `sast.yml` | Semgrep static analysis | Any rule match |
| `container-scan.yml` | Builds the image, scans with Trivy | Fixable findings at or above `severity` |
| `iac-scan.yml` | `terraform fmt` / `validate`, then Checkov | Formatting, invalid config, policy violations |
| `workflow-lint.yml` | actionlint and zizmor on the caller's workflows | Syntax errors, workflow security issues |

Scanner results are published to the caller's **Security → Code scanning** tab as SARIF.

## Usage

```yaml
jobs:
  secrets:
    uses: <owner>/ci-templates/.github/workflows/secrets-scan.yml@v1
    permissions:
      contents: read

  sast:
    needs: secrets
    uses: <owner>/ci-templates/.github/workflows/sast.yml@v1
    permissions:
      contents: read
      security-events: write
    with:
      configs: p/python p/security-audit
```

See [vuln-api](https://github.com/<owner>/vuln-api) for a full consumer pipeline.

### Common inputs

Every template accepts `runs-on` (default `ubuntu-latest`) so a project can move to self-hosted runners without changing the template. Tool versions are inputs with pinned defaults, so an upgrade is a reviewed change here rather than a silent `latest`.

| Template | Inputs |
| --- | --- |
| `sast.yml` | `configs`, `path`, `semgrep-version` |
| `container-scan.yml` | `context`, `dockerfile`, `severity`, `ignore-unfixed`, `trivy-version` |
| `iac-scan.yml` | `working-directory`, `skip-checks`, `soft-fail`, `terraform-version`, `checkov-version` |
| `workflow-lint.yml` | `actionlint-version`, `zizmor-version` |

## Security design

- **Least privilege.** Workflows default to `permissions: {}`. Each job requests only what it uses, and callers grant permissions explicitly per job.
- **Pinned dependencies.** Third-party actions are pinned to full commit SHAs, with the version in a comment. Dependabot proposes updates; zizmor verifies the pins point at real upstream commits.
- **No credential persistence.** Checkout runs with `persist-credentials: false`.
- **No template injection.** Inputs reach shell steps through environment variables, never interpolated directly into `run:` blocks.
- **Downloads are verified.** Binaries fetched at runtime are checked against release checksums.
- **No cloud access.** IaC scanning runs `init -backend=false` and `validate` only. Nothing is planned or applied.

## Testing

`self-test.yml` runs every template against known-clean fixtures in `tests/fixtures/` on each pull request, so a template change that breaks a passing pipeline is caught before release. The other half, each gate blocking real findings, is demonstrated by consumer repos with planted vulnerabilities.

## Versioning

Releases are tagged `vX.Y.Z` with a moving major tag (`v1`). Consumers pin to the major tag to receive fixes, or to a full tag or SHA for strict reproducibility. Breaking input changes bump the major version.
