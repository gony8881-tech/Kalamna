# Data Collection & Privacy Policy — KALAMNA

## Core Privacy Guarantees
1. **Local by Default:** All audio recordings, transcripts, corrections, and translation histories stay strictly on the user's device inside SQLite (`kalamna_local.db`) and private app storage.
2. **Explicit Opt-In Consent:**
   - `user_settings.allow_dataset_collection` defaults to `false` (`0`).
   - `SqliteDatasetRepository.saveContribution` throws `ConsentRequiredFailure` if `consentGranted != true`.
   - The `dataset_contributions` table enforces `CHECK (consent_granted = 1)` and records `consent_timestamp`.
3. **Controlled Export:** `LocalDatasetExporter` exports only consented records (`consentGranted == true`) to local JSONL files inside the app documents directory, and only when `userConfirmedExport == true`.
4. **No Background Upload:** Zero telemetry, zero analytics, and zero unconsented network transmissions.
