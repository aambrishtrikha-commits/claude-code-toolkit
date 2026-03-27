# Claude Code Toolkit

Power-user configurations, custom commands, and workflow hooks for [Claude Code](https://claude.com/product/claude-code) — the CLI tool for agentic coding.

## What's Inside

```
claude-code-toolkit/
├── commands/           # Custom slash commands
│   ├── /review         # Deep code review with security focus
│   ├── /refactor       # Refactor with before/after diff
│   ├── /test           # Generate tests for current file
│   ├── /document       # Auto-document functions and modules
│   ├── /optimize       # Performance optimization pass
│   └── /secure         # Security audit current codebase
├── hooks/              # Pre/post execution hooks
│   ├── pre-commit.sh   # Lint + type-check before Claude commits
│   ├── post-task.sh    # Auto-run tests after Claude finishes a task
│   └── pre-push.sh     # Security scan before pushing
├── configs/            # Stack-specific .claude/ configurations
│   ├── react-vite/
│   ├── nextjs/
│   ├── cloudflare-workers/
│   ├── python-fastapi/
│   └── supabase/
└── prompts/            # Reusable prompt templates for Claude Code
    ├── codebase-audit.md
    ├── migration-guide.md
    └── architecture-review.md
```

## Quick Start

```bash
# Clone into your project
git clone https://github.com/aambrishtrikha-commits/claude-code-toolkit.git .claude-toolkit

# Copy the config for your stack
cp -r .claude-toolkit/configs/react-vite/.claude .

# Or cherry-pick individual commands
cp .claude-toolkit/commands/review.md .claude/commands/
```

## Custom Commands

### /review — Deep Code Review
```markdown
Review the current codebase with focus on:
1. Security vulnerabilities (OWASP Top 10)
2. Performance bottlenecks
3. Error handling gaps
4. Type safety issues
5. Dead code

For each finding:
- File and line reference
- Severity: CRITICAL / HIGH / MEDIUM / LOW
- Specific fix with code

Output as a prioritized table. CRITICAL items first.
```

### /refactor — Smart Refactoring
```markdown
Analyze the selected code for refactoring opportunities:
1. Extract repeated logic into functions
2. Simplify complex conditionals
3. Remove dead code paths
4. Improve naming clarity
5. Apply single-responsibility principle

For each change:
- Show BEFORE and AFTER
- Explain WHY this is better
- Ensure zero behavior change (pure refactor)

Run existing tests after to verify nothing broke.
```

### /test — Generate Tests
```markdown
Generate comprehensive tests for the current file:
1. Happy path tests for every exported function
2. Edge cases: null, undefined, empty, boundary values
3. Error cases: invalid input, network failures, timeouts
4. Integration points: mock external dependencies

Use the project's existing test framework.
Follow existing test file naming conventions.
Run tests after generating to verify they pass.
```

### /secure — Security Audit
```markdown
Scan the entire codebase for security issues:

1. Hardcoded secrets (API keys, tokens, passwords)
2. SQL injection vectors
3. XSS vulnerabilities
4. Missing input validation
5. Insecure dependencies (check package.json)
6. Missing CORS configuration
7. Exposed debug endpoints
8. Missing rate limiting
9. Insecure authentication patterns
10. Missing HTTPS enforcement

For each finding:
- File:line reference
- Severity: CRITICAL/HIGH/MEDIUM/LOW
- Specific remediation code

Output as severity-sorted table.
```

### /document — Auto-Documentation
```markdown
Document the current file:
1. Module-level JSDoc/docstring explaining purpose
2. Function-level documentation for all exports
3. Parameter types and descriptions
4. Return value descriptions
5. Usage examples for complex functions
6. Note any side effects

Match the project's existing documentation style.
Don't over-document obvious code. Focus on WHY, not WHAT.
```

### /optimize — Performance Pass
```markdown
Analyze for performance issues:
1. N+1 query patterns
2. Missing database indexes
3. Unnecessary re-renders (React)
4. Large bundle imports (tree-shaking opportunities)
5. Missing caching opportunities
6. Synchronous operations that should be async
7. Memory leaks (event listeners, intervals)

For each: current code → optimized code → expected improvement.
```

## Hooks

### pre-commit.sh
```bash
#!/bin/bash
# Run before Claude Code commits
echo "🔍 Running pre-commit checks..."

# Type check
npx tsc --noEmit 2>/dev/null
if [ $? -ne 0 ]; then
  echo "❌ TypeScript errors found. Fix before committing."
  exit 1
fi

# Lint
npx eslint . --max-warnings 0 2>/dev/null
if [ $? -ne 0 ]; then
  echo "❌ Lint errors found."
  exit 1
fi

echo "✅ Pre-commit passed"
```

### post-task.sh
```bash
#!/bin/bash
# Run after Claude Code completes a task
echo "🧪 Running post-task verification..."

# Run tests
npm test 2>/dev/null
if [ $? -ne 0 ]; then
  echo "⚠️  Some tests failed after Claude's changes."
  exit 1
fi

# Check bundle size (frontend projects)
if [ -f "vite.config.ts" ]; then
  npm run build 2>/dev/null
  echo "📦 Build successful"
fi

echo "✅ Post-task verification passed"
```

## Project Configurations

### React + Vite (.claude/settings.json)
```json
{
  "projectType": "react-vite",
  "conventions": {
    "components": "PascalCase, one component per file",
    "hooks": "use* prefix, separate files",
    "styles": "Tailwind utility classes, no CSS modules",
    "state": "Zustand for global, useState for local",
    "api": "TanStack Query, Axios instance in lib/api.ts",
    "testing": "Vitest + React Testing Library"
  },
  "security": {
    "noHardcodedSecrets": true,
    "noSourcemapsInProd": true,
    "envPrefix": "VITE_"
  },
  "rules": [
    "Never use any for TypeScript types",
    "All API calls through lib/api.ts",
    "No inline styles",
    "No console.log in production code"
  ]
}
```

### Cloudflare Workers (.claude/settings.json)
```json
{
  "projectType": "cloudflare-workers",
  "conventions": {
    "runtime": "Cloudflare Workers (not Node.js)",
    "framework": "Hono.js",
    "auth": "jose for JWT (NOT jsonwebtoken)",
    "password": "PBKDF2 (NOT bcrypt — exceeds CPU limit)",
    "validation": "Zod on all inputs",
    "database": "Supabase via service key"
  },
  "security": {
    "noBcrypt": true,
    "noJsonwebtoken": true,
    "noSourcemaps": true,
    "corsLocked": true
  },
  "rules": [
    "NEVER use bcrypt — use PBKDF2 via Web Crypto API",
    "NEVER use jsonwebtoken — use jose",
    "NEVER expose SUPABASE_SERVICE_KEY to frontend",
    "All secrets via wrangler secret, not wrangler.toml",
    "Constant-time password comparison only"
  ]
}
```

## Prompt Templates

### Codebase Audit (prompts/codebase-audit.md)
```markdown
Perform a comprehensive audit of this codebase:

1. **Architecture**: Is the structure clean? Any circular dependencies?
2. **Security**: Run the /secure command findings
3. **Performance**: Identify top 5 bottlenecks
4. **Code Quality**: Duplicated logic, dead code, complexity hotspots
5. **Dependencies**: Outdated, vulnerable, or unnecessary packages
6. **Testing**: Coverage gaps, missing edge cases
7. **Documentation**: Undocumented public APIs

Deliver as a prioritized report with specific file references and fixes.
```

## Topics

`claude-code` `cli` `developer-tools` `code-review` `security` `testing` `anthropic` `productivity`

## License

MIT

## Author

Built by [Ankit Ambrish Trikha](https://github.com/aambrishtrikha-commits)
