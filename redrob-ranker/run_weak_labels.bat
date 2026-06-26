@echo off
REM Weak label generation script.
REM Set your OpenAI API key as an environment variable before running:
REM   set OPENAI_API_KEY=sk-...
REM
REM Usage:
REM   run_weak_labels.bat

if "%OPENAI_API_KEY%"=="" (
    echo ERROR: OPENAI_API_KEY environment variable not set.
    echo Please set it before running this script:
    echo   set OPENAI_API_KEY=sk-your-key-here
    exit /b 1
)

python -u precompute/07_generate_weak_labels.py ^
    --features artifacts/features.parquet ^
    --candidates "d:\Hackathons\Data Challenge IndiaRuns\[PUB] India_runs_data_and_ai_challenge\[PUB] India_runs_data_and_ai_challenge\India_runs_data_and_ai_challenge\candidates.jsonl" ^
    --out artifacts ^
    --n 2000
