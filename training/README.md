# KALAMNA | كلامنا — Offline AI Model Training Workspace

> **Phase 0 Notice:** No training, dataset ingestion, or model downloading has started in Phase 0. This directory establishes the structured workspace for future offline AI development.

## Planned Subdirectories
- `datasets/`: Curated and anonymized local/consented Sudanese Arabic ↔ MSA ↔ English datasets (JSONL / audio segments).
- `whisper_finetuning/`: PyTorch / Hugging Face scripts for fine-tuning Whisper on Sudanese Arabic speech (`ar-SD`) before quantization for `whisper.cpp`.
- `translation_finetuning/`: PyTorch / Hugging Face fine-tuning pipelines for compact seq2seq / decoder translation models across the 6 supported directions.
- `evaluation/`: Automated WER, BLEU, chrF++, and human dialect accuracy evaluation scripts.

## Tooling Stack (Planned for Phase 2+)
- Python 3.11+
- PyTorch
- Hugging Face (`transformers`, `datasets`, `peft`, `accelerate`)
- `whisper.cpp` & `llama.cpp` quantization converters
