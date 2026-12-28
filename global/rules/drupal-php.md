---
paths:
  - "**/*.{php,module,install,inc,theme}"
  - "**/config/sync/*.yml"
---

# CODE STANDARDS — PHP / Drupal

> Source of truth: `/srv/projects/sityos-agents/global/rules/drupal-php.md`, symlinked to `~/.claude/rules/` by `install-sityos-agents.sh profile --link-claude-md`. Edit it in the repo.

### PHP / Drupal 11
- Follow Drupal Coding Standards (phpcs with `Drupal` + `DrupalPractice` sniffs)
- Static analysis: phpstan minimum level 6
- Custom modules in `docroot/modules/custom/`, themes in `docroot/themes/custom/`
- Hooks only if no Event or Plugin equivalent exists — prefer OOP (`#[Hook]` classes on Drupal 11.1+)
- Services injected via constructor (Dependency Injection), never `\Drupal::service()` inside classes
- Entities: use TypedData and FieldAPI, never direct table access
- Cache tags and cache contexts required whenever dynamic content is rendered
- Config Management: everything in `config/sync/`, never configure in production without exporting. Use `config-split` for environment-specific overrides
- Migrations via Migrate API, no direct SQL scripts
- Composer for all dependencies; never edit `vendor/` or contrib manually

### QUALITY — INTERNAL CHECKLIST

- [ ] For Drupal: does it follow core conventions and not break the cache layer?
