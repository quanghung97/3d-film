# astara

Astara's backend, mobile app, contracts, and infrastructure are tracked in this
GitLab repository. The optional `docs/` checkout is a separate repository and
is not included when cloning Astara.

| Component | Path |
| --------- | ---- |
| NestJS backend | [`backend/`](backend/README.md) |
| Flutter app | [`mobile/`](mobile/README.md) |
| Shared contracts | `contracts/` |
| Infrastructure | `infra/` |

## Prerequisites

- **git** ≥ 2.13
- **Node.js** (LTS) with **npm** — required to install CodeGraph. Install via
  [nvm](https://github.com/nvm-sh/nvm):

  ```bash
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
  nvm install --lts
  ```

- **CodeGraph** — code-intelligence CLI powering the MCP tools (see
  [AGENTS.md](AGENTS.md) §6). Install it with:

  ```bash
  npm i -g @colbymchenry/codegraph
  codegraph install   # wire up agents (Claude Code, Cursor, etc.)
  ```

- **SSH access** to the Astara project on GitLab. Verify with:

  ```bash
  git ls-remote ssh://git@gitlab.kaopiz.com:7999/kso-prod/astara.git HEAD
  ```

  If this fails, check that your SSH key is registered on GitLab and that your
  account has access to the project.

## Quick start

Clone the repository from GitLab:

```bash
git clone ssh://git@gitlab.kaopiz.com:7999/kso-prod/astara.git
cd astara
```

Follow the [backend setup](backend/README.md) or [mobile setup](mobile/README.md)
for the component you are working on.
