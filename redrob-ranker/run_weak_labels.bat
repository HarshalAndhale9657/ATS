@echo off
set OPENAI_API_KEY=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
python -u precompute/07_generate_weak_labels.py --features artifacts/features.parquet --candidates "d:\Hackathons\Data Challenge IndiaRuns\[PUB] India_runs_data_and_ai_challenge\[PUB] India_runs_data_and_ai_challenge\India_runs_data_and_ai_challenge\candidates.jsonl" --out artifacts --n 2000
