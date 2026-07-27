# life-light

Umbrella repository for the **harness** project. The application is split across
several independent repositories, each wired in here as a **git submodule**:

| Component  | Path        | Repository                          | Notes                          |
| ---------- | ----------- | ----------------------------------- | ------------------------------ |
| Backend    | `backend/`  | `harness-backend-django` **or** `harness-backend-nestjs` | Choose one template |
| Frontend   | `frontend/` | `harness-frontend-reactjs`          | React                          |
| Mobile     | `mobile/`   | `harness-mobile-flutter`            | Flutter                        |
| Docs       | `docs/`     | `harness-docs`                      | Documentation                  |
| Infra      | `infra/`    | _(local, not a submodule)_          | Infrastructure files           |

All submodule repositories are hosted on Bitbucket Server and cloned over SSH on
port **7999** (`ssh://git@bitbucket.kaopiz.com:7999/ksopr/...`).

## Prerequisites

- **git** ≥ 2.13
- **Node.js** (LTS) with **npm** — required to install CodeGraph. Install via
  [nvm](https://github.com/nvm-sh/nvm):

  ```bash
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
  nvm install --lts
  ```

- **CodeGraph** — code-intelligence CLI powering the MCP tools (see
  [AGENTS.md](AGENTS.md) §6). `install.sh` installs it automatically if missing,
  or install it manually:

  ```bash
  npm i -g @colbymchenry/codegraph
  codegraph install   # wire up agents (Claude Code, Cursor, etc.)
  ```

- **SSH access** to `bitbucket.kaopiz.com` on port `7999`. Verify with:

  ```bash
  ssh -p 7999 git@bitbucket.kaopiz.com
  ```

  You should see a Bitbucket greeting (not a connection error). If it fails,
  add your SSH key to Bitbucket and confirm the host/port are reachable.

## Quick start

Clone this repository, then run the interactive installer:

```bash
git clone ssh://git@bitbucket.kaopiz.com:7999/ksopr/life-light.git
cd life-light
./install.sh
```

## Using the installer

`install.sh` walks you through each component interactively:

1. **Backend** — pick a template by number:
   - `1) Django`  → `harness-backend-django`
   - `2) NestJS`  → `harness-backend-nestjs`
   - `3) Skip backend`
2. **Frontend / Mobile / Docs** — answer `y` / `N` for each to install or skip.

Each selected component is registered in `.gitmodules` and cloned via
`git submodule add`. Components you skip are left untouched, so you can install
only the parts you need and add the rest later by re-running the script.

When it finishes, it prints a summary of what was installed, skipped, or failed.
Review the result with:

```bash
git status
git diff .gitmodules
```

> The installer is **idempotent** — re-running it detects already-installed
> submodules and only syncs their URL instead of re-cloning.

## Working with the submodules afterward

Pull the latest commits for every installed submodule:

```bash
git submodule update --remote --merge
```

Clone the project elsewhere with all already-pinned submodules at once:

```bash
git clone --recurse-submodules ssh://git@bitbucket.kaopiz.com:7999/ksopr/life-light.git
```

If you cloned without `--recurse-submodules`, initialize what is pinned:

```bash
git submodule update --init --recursive
```

## Switching the backend template

To swap Django ↔ NestJS, remove the current backend submodule and re-run the
installer:

```bash
git submodule deinit -f backend
git rm -f backend
rm -rf .git/modules/backend
./install.sh   # choose the other template
```

## Repository structure

```
life-light/
├── install.sh        # interactive submodule installer
├── .gitmodules       # submodule definitions (filled in by install.sh)
├── backend/          # submodule: Django or NestJS
├── frontend/         # submodule: React
├── mobile/           # submodule: Flutter
├── docs/             # submodule: documentation
└── infra/            # local infrastructure files (not a submodule)
```
