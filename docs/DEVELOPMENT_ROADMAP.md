# Development Roadmap — KALAMNA

- **Phase 0: Project Foundation (Current)**
  - Clean Architecture & Modular folder layout
  - Visual identity (Sudan flag palette, RTL/LTR Arabic & English)
  - SQLite schema (6 tables) & repositories
  - Swappable AI engine contracts & `LocalModelManager`
  - Dictionary seed & technical documentation
- **Phase 1: Local Storage, Dictionary UI & Model Loader**
  - Full UI screens for Translation History, Dictionary search/add, Corrections, Settings, and Local Model Manager import/verification
- **Phase 2: Offline ASR (`whisper.cpp`) Integration**
  - Native FFI integration for `whisper.cpp`, 16 kHz PCM capture, and Sudanese speech recognition
- **Phase 3: Offline Translation Engine & Fine-Tuned Models**
  - Integrate quantized local translation models for all 6 translation directions + NLP post-processing
- **Phase 4: Dataset Studio & Model Training Pipeline**
  - Opt-in audio/transcription/correction studio, JSONL exporter, PyTorch/Hugging Face fine-tuning, and device benchmarking
