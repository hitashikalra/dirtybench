#!/bin/bash
# Rebuild every table, figure and export in the paper from the traces in results/traces/.
# Does not call any model.
set -e
cd "$(dirname "$0")/.."
[ -d data/warehouses ] || python src/build.py
python src/score.py results/traces/*.jsonl > results/score_table.txt
python src/make_results.py results/traces/*.jsonl --out results/tables
python src/attempts.py results/traces/*.jsonl > /dev/null
python src/fig_notice.py results/figures/notice.pdf results/traces/*.jsonl > /dev/null
python src/export_artifacts.py
echo "Done: results/score_table.txt, results/tables/, results/figures/, results/summary.csv, sql/, prompts/"
