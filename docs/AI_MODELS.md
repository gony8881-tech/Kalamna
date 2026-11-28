# Local AI Models & Model Manager — KALAMNA

> **Phase 0 Status:** No AI model binaries are bundled or downloaded. All engines are represented by clean domain contracts and Phase 0 stubs.

## Engine Architecture
- **ASR Engine (`AsrEngine`):** Target runtime is `whisper.cpp` (GGML quantized Whisper models stored under app-managed storage or `assets/models/asr/`).
- **Translation Engine (`TranslationEngine`):** Local quantized translation model(s) covering the 6 translation directions (`assets/models/translation/`).
- **NLP Engine (`NlpEngine`):** Sudanese dialect normalization, diacritic cleanup, and dictionary fallback (`assets/models/nlp/`).

## `LocalModelManager` Responsibilities (`lib/ai/model_manager/local_model_manager.dart`)
1. **Model Registry:** Lists installed models from `ModelVersionRepository` (`model_versions` SQLite table via domain abstraction).
2. **Mandatory Integrity Verification:** Rejects empty or malformed SHA-256 digests, verifies file existence and byte size, and hashes large model files inside a background `Isolate.run` before loading.
3. **Compatibility Checks:** Validates platform/RAM requirements (`minRamMb`) before attempting native allocation.
4. **Hot-Swapping:** Unloads any active model of the same `LocalModelType` before loading the replacement, registers the version, and activates it atomically.
5. **Memory Management:** `releaseMemory()` unloads all active models on low-memory events or session end.

## Audio Data Types & FFI Pipeline Decision (`lib/domain/interfaces/ai_pipeline_contracts.dart`)
To avoid boxed `List<int>` overhead when integrating `whisper.cpp` via `dart:ffi` in Phase 2, audio contracts strictly separate capture/decoding from ASR inference:
- **`AudioProcessor`:**
  - `normalizePcm16KhzFromFile(String audioFilePath) -> Future<Float32List>`: decodes/resamples recorded audio into 16 kHz mono normalized `Float32List` (`[-1.0, 1.0]`), matching `whisper_full()`'s native `const float * samples` input without redundant Dart object copying.
  - `convertToPcm16(Uint8List rawAudioBytes) -> Future<Int16List>`: provides zero-overhead typed PCM16 conversion for streaming microphone buffers.
- **`AsrEngine`:**
  - Accepts either `Float32List` (`transcribePcm`) or an audio file path (`transcribeFile`), keeping `whisper.cpp` swappable with any future on-device ASR runtime without changing `application/` or `presentation/`.
- **`TranslationEngine`:**
  - Provides both batch (`translate`) and streaming (`translateStream`) + `cancel()` hooks for responsive mobile inference in Phase 3.
