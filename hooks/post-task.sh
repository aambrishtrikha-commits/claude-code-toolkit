#!/bin/bash
echo "Running post-task verification..."
npm test 2>/dev/null || { echo "Tests failed"; exit 1; }
echo "Post-task passed"
