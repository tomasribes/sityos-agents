---
paths:
  - "**/*.{ts,tsx,mts,cts}"
---

# CODE STANDARDS — TypeScript / Node.js

> Source of truth: `~/ai-projects/sityos-agents/global/rules/typescript.md`, symlinked to `~/.claude/rules/` by `install-sityos-agents.sh --link-claude-md`. Edit it in the repo.

### TypeScript / Node.js
- `strict: true` always
- Functional React components + hooks, no class components
- Props typed with interfaces, never `any`
- MCP servers: use `@modelcontextprotocol/sdk`, define tools with Zod schemas, handle errors with `McpError`

### QUALITY — INTERNAL CHECKLIST

- [ ] For MCP: are tool schemas valid and error responses well-formed?
