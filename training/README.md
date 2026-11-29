# KALAMNA | كلامنا — Offline AI Model Training & Conversion Workspace

> **Phase 2 Setup:** This workspace is prepared for offline translation model conversion and future fine-tuning. No model weights have been downloaded yet.

## Goal
Convert an offline seq2seq translation model (such as `Helsinki-NLP/opus-mt` for Arabic ↔ English) into **ONNX** format for local on-device inference without cloud dependencies.

## Planned Subdirectories
- `datasets/`: Curated and anonymized local/consented Sudanese Arabic ↔ MSA ↔ English datasets (JSONL / audio segments).
- `whisper_finetuning/`: PyTorch / Hugging Face scripts for fine-tuning Whisper on Sudanese Arabic speech (`ar-SD`) before quantization for `whisper.cpp`.
- `translation_finetuning/`: PyTorch / Hugging Face fine-tuning and ONNX export pipelines for compact translation models across the 6 supported directions.
- `evaluation/`: Automated WER, BLEU, chrF++, and human dialect accuracy evaluation scripts.

## Setup & Installation
Install the required Python packages from the project root:

```bash
pip install -r training/requirements.txt
```

## Running the Conversion Script
After installing the dependencies on a workstation (or environment with `torch`, `transformers`, and `onnx`), run [`training/convert_to_onnx.py`](convert_to_onnx.py) from the project root:

```bash
python3 training/convert_to_onnx.py
```

By default, the script downloads `Helsinki-NLP/opus-mt-ar-en` and its tokenizer, exports the model with dynamic sequence axes (`dynamic_axes`), validates the ONNX graph, and saves `model.onnx` + tokenizer files into:

```text
training/onnx_models/ar_to_en/
```

You can also customize the model, output directory, or opset version:

```bash
python3 training/convert_to_onnx.py \
  --model Helsinki-NLP/opus-mt-ar-en \
  --output training/onnx_models/ar_to_en \
  --opset 14
```

## Tooling Stack
- Python 3.11+ (verified locally on Termux: Python 3.13.5 / pip 26.1.2)
- PyTorch (`torch>=2.0.0`)
- Hugging Face (`transformers==4.38.2`, `datasets`, `sentencepiece`, `sacremoses`)
- ONNX (`onnx`, `onnxruntime`)
