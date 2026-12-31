# data/

| Path | What it is |
|---|---|
| `raw/*.parquet` | TPC-H tables at scale factor 0.02, generated with `tpchgen-cli parquet -s 0.02` |
| `answers.json` | Gold answer, trap answer and "affected" flag for all 20 questions x 9 warehouse variants |
| `manual_flags.json` | Hand labels: which reported data issues correctly name an injected fault (all 74 non-empty `data_issues` were read) |
| `warehouses/` | Not committed. `python src/build.py` writes the 9 DuckDB files here |

Build the warehouses with your own DuckDB version. A file written by a newer DuckDB can't be opened by an older one.

To regenerate `raw/` from scratch:
```
pip install tpchgen-cli
tpchgen-cli parquet -s 0.02 --output-dir=data/raw
```
