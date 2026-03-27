#!/bin/bash
echo "Running pre-commit checks..."
npx tsc --noEmit 2>/dev/null || { echo "TypeScript errors"; exit 1; }
npx eslint . --max-warnings 0 2>/dev/null || { echo "Lint errors"; exit 1; }
echo "Pre-commit passed"
