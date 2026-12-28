---
paths:
  - "**/*.scss"
  - "**/*.twig"
  - "**/critical.css"
---

# CODE STANDARDS — SCSS / Drupal frontend

> Source of truth: `/srv/projects/sityos-agents/global/rules/scss.md`, symlinked to `~/.claude/rules/` by `install-sityos-agents.sh profile --link-claude-md`. Edit it in the repo.

### SCSS / Drupal frontend
- Inherit from contrib base theme; never patch contrib directly
- SCSS architecture: follow 7-1 pattern or equivalent modular structure
- Critical CSS: extract above-the-fold styles into `critical.css`, inline in `<head>`
- Compile SCSS with source maps in dev, minified + purged in production
- BEM naming convention for custom components

### QUALITY — INTERNAL CHECKLIST

- [ ] For SCSS: is critical CSS separation respected?
