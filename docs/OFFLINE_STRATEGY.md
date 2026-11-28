# Offline-First Strategy — KALAMNA

KALAMNA is engineered from Day 1 to operate **without internet access** for all core user workflows:

1. **Zero Cloud Dependency for Translation:** No paid APIs and no cloud inference servers.
2. **On-Device Storage:**
   - SQLite (`kalamna_local.db`) stores history, dictionary entries, corrections, model metadata, and user settings locally.
   - Bundled JSON dictionary (`assets/dictionaries/sudanese_dictionary.json`) seeds offline lookups immediately on first launch.
3. **On-Device AI Execution (Phase 2–3):**
   - Phase 2 integrates local audio capture and `whisper.cpp` ASR on-device.
   - Phase 3 integrates quantized translation and NLP models locally through `LocalModelManager` with strict RAM management.
4. **Model Distribution Strategy:**
   - Base APK remains lightweight; large quantized model weights can be side-loaded or installed locally and verified via SHA-256 checksums before activation.
