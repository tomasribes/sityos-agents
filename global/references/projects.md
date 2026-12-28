# Projects and stack

> Reference for `global/CLAUDE.md`: read it on demand, it is not loaded into every session. Source of truth: `/srv/projects/sityos-agents/global/references/projects.md`.

Projects live in `/srv/projects/<name>`. Cloned on the Beelink: `agencia-trt`, `beelink-architect`, `club100`, `finances-mcp`, `games-platform`, `sityos-agents`. Any other project below is not cloned there yet.

### Active projects

**Sityos AI** (`AI-Automation`) — Drupal 11 website and AI automation hub (Sityos Automate)
- Drupal 11 · PHP 8.4 · MySQL 8 · Redis 7 · `docroot/` (never `web/`) · prefix `sityos_` · languages en/es/ca
- Docker Compose + `make` (`make drush c="cr"`, `make composer c="..."`, `make build-sao`)
- Branches: PRs into `develop`; push to `master` deploys (`build-release.yml` → Droplet `sityos-production`)
- `finanzas-trp` is a branch of the same repo (`tomasribes/sityos-automate`), checked out in `/srv/projects/finanzas-trp`; worktrees in `AI-Automation-wt/`
- CEO system pilot (`goals.md`, `.ceo/`) · deploy details: `docs/agents/architecture-reference.md`

**Sityos Trading Platform** (`crypto-trading`) — AI-driven algorithmic trading (in development, not published)
- Python 3.12 monorepo of FastAPI services in `services/`: trading-orchestrator, risk-manager (hard gate), `mcp-exchange-cex` (ccxt/Binance testnet), `mcp-exchange-dex` (web3 · Uniswap v3 + 1inch on Arbitrum/Polygon), market-data, news, notifications
- `make up/test/lint` (ruff + `mypy --strict`) · paper trading by default
- Money-critical: never weaken risk checks, never touch `secrets/`

**finanzas-mcp** (`finances-mcp`) — Personal finance MCP server
- Node.js · TypeScript · MCP SDK · Enable Banking · Google Sheets · Gmail · Claude categorization
- Registered at user scope as MCP `finanzas-personales`

**viral-videos-platform** — AI-powered viral video production platform
- Monorepo of 5 microservices: platform-gateway (Turborepo: Express 5 + Next.js 15), viral-script-genie, audio-pipeline-manager, video-assembly-engine, viral-insight
- Node.js · TypeScript · PostgreSQL · Drizzle ORM · ElevenLabs · OpenAI · fal.ai · Replicate · FFmpeg · Claude API

**job-finder** — Personal job-search agent
- Python 3.12 · Typer · Pydantic v2 · SQLite · Anthropic SDK (Batches API) · personas in `config/personas/`
- CLI, prompts and docs in Spanish; code in English · works on `develop`

**YT-reyes-y-ruinas** — Automated video factory for the "Reyes y Ruinas" YouTube channel
- TypeScript (`tsx`) orchestration · Remotion · ElevenLabs · Pexels · FFmpeg
- Entry points: `/producir`, `/producir-guion`

**agencia-ia-trt** (`agencia-trt`) — Website and automation demos of the owner's AI agency
- Astro static site in `web/` · n8n flows in `automations/` · CEO system (`develop`)

**club100** — Private community for young entrepreneurs (landing and application form)
- Next.js · TypeScript · Docker Compose + `make` · CEO system (`develop`)

**games-platform** — Web gaming portal monorepo, in discovery; `prototypes/` is frozen

**beelink-architect** — Technical and operational record of the Beelink server (docs and scripts, in Catalan)

**sityos-agents** — Source of truth for this file, the `sityos-*` skills and the `ceo-system` plugin (local marketplace `sityos-agents`)

### Other projects (inactive or reference)
WebRoblox (Laravel/Filament) · WebRoblox-WP (WordPress) · uigen (Next.js/Prisma demo) · shopify-sito · eila-examens · study · Ogilvy (client work: Nestlé Goodnes, Nespresso…). Planned, no repo yet: **autoflow-ai** (AI workflow automation MCP server).

---

## STACK

```
CMS / Web backend  : Drupal 11 · PHP 8.4 · Composer · Drush · (legacy: Laravel, WordPress)
Frontend (Drupal)  : SCSS · critical.css · Twig · SDC · contrib base themes
Frontend (React)   : TypeScript · React · Next.js 15 · Remotion · ESLint + Prettier
Node backends      : Express 5 · Turborepo · Drizzle ORM · Zod
Trading / AI       : Python 3.12 · FastAPI · Anthropic SDK · ccxt · web3.py
Python tooling     : Pydantic v2 · Typer · ruff · mypy · pytest
MCP servers        : Node.js · TypeScript · MCP SDK (@modelcontextprotocol/sdk)
Media generation   : ElevenLabs · Replicate · fal.ai · FFmpeg · Redis workers
Databases          : PostgreSQL · MySQL (Drupal) · Redis · SQLite
APIs               : REST · GraphQL · OpenAPI 3.x · MCP (Model Context Protocol)
Infra              : Docker Compose · GitHub Actions · DigitalOcean (Droplets + App Platform)
Dev tooling        : Claude Code CLI · Linear · phpcs · phpstan
```
