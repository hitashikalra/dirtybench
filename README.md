# DirtyBench

**Confidently Wrong: LLM Data Agents Rarely Notice or Fix Dirty Warehouse Data**

DirtyBench is a controlled benchmark for studying whether LLM-based SQL agents detect and respond to data-quality faults in analytical data warehouses.

**Author:** Hitashi Kalra  
**Affiliation:** College of Computing and Informatics, Drexel University

## Research paper

The accompanying research preprint describes the benchmark design and evaluation. Add the Zenodo DOI here after the record is published and the DOI is registered:

- DOI: `10.5281/zenodo.25265465` (reserved; verify publication before citing as registered)
- GitHub repository: https://github.com/hitashikalra/dirtybench

## Benchmark overview

The paper describes seven injected warehouse faults:

1. Duplicate loads
2. Unit drift
3. Discount-scale changes
4. SCD Type 2 history rows
5. Soft-deleted records
6. Mixed currencies
7. Leftover test accounts

The benchmark is described as containing 20 business questions over nine warehouse variants, including a combined-fault variant. It uses gold answers, naive trap answers, and verified repairs.

## Evaluation described in the paper

The paper reports 1,440 runs across two open-weight models and four agent conditions. It reports 0.9% accuracy on fault-affected trials, with 92% of answers incorrect without warning.

## Repository status and reproducibility

This repository is currently being prepared. The benchmark implementation, warehouse builder, question set, prompts, evaluation harness, labels, and agent traces must be added and checked against the experiments before this repository can be treated as a complete reproducibility package.

No implementation files are represented here as executable or released until the actual project source is uploaded.

## Intended structure

```
dirtybench/
├── README.md
├── LICENSE
├── CITATION.cff
├── requirements.txt
├── data/
├── src/
├── experiments/
├── results/
├── traces/
└── tests/
```

The structure above is a proposed organization, not a claim that these directories currently contain the benchmark artifacts.

## Author and contribution

This research project is authored and maintained by **Hitashi Kalra**. No additional authors or contributors are claimed in this repository.

## Contact

For questions about the benchmark, open a GitHub issue in this repository.
