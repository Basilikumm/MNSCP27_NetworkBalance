#!/usr/bin/env bash
set -euo pipefail

python -m venv .venv
source .\venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m pip install -e .

nbdime config-git --enable
nbstripout --install --attributes .gitattributes
