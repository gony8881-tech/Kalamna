# Training & Fine-Tuning Plan — KALAMNA

> **Phase 0 Status:** Training has **not** started. This document outlines the future workflow inside `training/`.

## Future Training Tracks
1. **Whisper Fine-Tuning (`training/whisper_finetuning/`):**
   - Collect and clean consented Sudanese Arabic speech (`16 kHz` mono WAV) across regions (Central, Northern, Western, Eastern, Southern Sudan).
   - Fine-tune Whisper using PyTorch + Hugging Face, evaluate WER on held-out dialect splits, and convert/quantize to GGML for `whisper.cpp`.
2. **Translation Fine-Tuning (`training/translation_finetuning/`):**
   - Build parallel corpora covering Sudanese Arabic ↔ MSA ↔ English (6 directions) augmented with `assets/dictionaries/sudanese_dictionary.json` and user-approved `corrections`.
   - Fine-tune compact multilingual/Arabic models via PyTorch & Hugging Face PEFT/LoRA, quantize for mobile RAM budgets, and verify SHA-256 digests in `ModelManager`.
3. **Evaluation (`training/evaluation/`):**
   - Track WER for ASR and BLEU/chrF++ plus native-speaker dialect naturalness checks.
