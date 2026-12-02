# Redrob Candidate Ranker (hackathon entry)

A candidate-ranking pipeline that takes a pool of 100,000 candidate profiles and one Senior AI Engineer job description and outputs a ranked top 100 with a one-line reason per candidate.

Built for Redrob's "India Runs - Data & AI Challenge" (submission window 24 May to 2 July 2026); the task was to rank candidates by real fit rather than keyword match. The code is in [`redrob-ranker/`](redrob-ranker/); the other files at the root are planning notes.

## What it does

- Recall: dense retrieval (FAISS over `BAAI/bge-small-en-v1.5` embeddings, top 5,000) plus BM25 (top 500), merged into one candidate set.
- Re-ranking: 50 hand-built features (semantic, career, skills, behavioural signals, location) scored by a LightGBM LambdaMART model trained on weak labels from GPT-4o-mini (2,000 sampled candidates, scored offline).
- Honeypot detection: six rule-based checks (impossible timelines, skills not supported by career text, implausible technology experience, heavy overlap of jobs, keyword stuffing, suspicious junior profiles) drop profiles that trip two or more.
- Reasoning: template-based sentences built from fields in each candidate record (no LLM at ranking time).
- Output validator for the required CSV format (`candidate_id,rank,score,reasoning`).

## How it works

```mermaid
flowchart LR
  C[100K candidates] --> R[FAISS + BM25 recall] --> F[50 features] --> L[LightGBM LTR top 300] --> H[Honeypot filter] --> T[Top 100 + reasons]
```

Offline scripts in `redrob-ranker/precompute/` build the embeddings, FAISS and BM25 indexes, feature table, weak labels and LTR model. `rank.py` then ranks using those saved artifacts.

## Quickstart

The dataset (`candidates.jsonl`) is supplied by the organisers and is not in this repo, and neither are the pre-computed artifacts (`redrob-ranker/artifacts/`, git-ignored). To produce them, run the `precompute/` scripts in order; step 07 needs `OPENAI_API_KEY` set in your environment.

```bash
cd redrob-ranker
pip install -r requirements.txt
python rank.py --candidates ./candidates.jsonl --out ./submission.csv --artifacts artifacts
python test_smoke.py        # quick check
```

| Variable | Used by | Purpose |
|---|---|---|
| `OPENAI_API_KEY` | `precompute/07_generate_weak_labels.py` | Weak-label generation (offline only) |

More detail: [redrob-ranker/README.md](redrob-ranker/README.md).

## Repository contents

| Path | What it is |
|---|---|
| `redrob-ranker/` | Pipeline code, Dockerfile, evaluation script, sample output CSVs |
| `implementation_plan.md`, `hackathon_deep_analysis.md`, `research_deep_analysis.md` | Planning and analysis notes written during the challenge |
| `HACKATHON_COMPLETE_REFERENCE.md`, `Hackathon info` | Copies of the organisers' challenge brief and specification |
| `things to do` | Personal to-do notes |

## Tech stack

Python, FAISS, BM25, sentence-transformers, LightGBM, pandas, OpenAI API (offline labelling only).

## Results

The final output (`redrob-ranker/final_submission.csv`) has 100 ranked rows. No leaderboard result, NDCG score or measured runtime is stored in this repo. The ~90 second runtime and ~3.5 GB memory figures in the sub-README are self-reported and not backed by a saved log.

## Limitations

- Cannot be re-run from a fresh clone: the dataset and the pre-computed artifacts are missing.
- Training labels are weak (LLM-scored, 2,000 samples) and there is no held-out ground truth, so ranking quality is unmeasured.
- Honeypot rules and weights were tuned by hand on the organisers' data.
- `redrob-ranker/submission_metadata.yaml` still holds placeholder team and contact fields.
- Planning notes and the brief copy are working documents, not polished documentation.

## License

No licence is set. The repo includes copies of organiser-provided material, so check the challenge terms before reuse.
