#!/bin/bash

: << 'EOF'
AIq: Please help set uv project, add necessary dependencies needed for running the code and tests;
print out the exact commands that you will run.
EOF

# 1. Initialize uv project
uv init --name micrograd --no-readme

# 2. Add runtime dependencies
uv add torch numpy matplotlib scikit-learn

# 3. Add development/test dependencies  
uv add --dev pytest

# 4. Install the project in editable mode
uv pip install -e .

# 5. Verify installation by running tests
uv run pytest test/ -v

uv build

# uv publish --repository pypi

