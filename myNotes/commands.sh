#!/bin/bash

# Create virtual environment
python3 -m venv .venv

# Activate virtual environment
source .venv/bin/activate

# Install PyTorch (required for running tests)
pip install torch

# Or using the virtual environment's python directly:
# /Users/weiping/AI/ChenNotes/AndrejKarpathy/micrograd/.venv/bin/python -m pip install torch

# verify installation
python -m pip show torch
python -c "import torch; print(torch.__version__)"

# Install the local micrograd package in editable mode
pip install -e .

# Run tests to verify everything is set up correctly
pip install pytest
python -m pytest

# Run Jupyter Notebook (if needed)
# Follow /myNotes/running_notebooks_outside_vscode.md
uv add --dev jupyter
uv run jupyter notebook demo.ipynb
