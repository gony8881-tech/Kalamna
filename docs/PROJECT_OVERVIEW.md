# Project Overview — كلامنا | KALAMNA

- **App Name:** كلامنا | KALAMNA
- **Slogan:** كلامنا.. لغتنا تجمعنا.
- **Core Goal:** Provide reliable, privacy-preserving, **Offline-First** voice and text translation across Sudanese Arabic (`ar-SD`), Modern Standard Arabic (`ar`), and English (`en`).

## Supported Translation Directions
1. Sudanese Arabic (`ar-SD`) → English (`en`)
2. Sudanese Arabic (`ar-SD`) → Modern Standard Arabic (`ar`)
3. English (`en`) → Sudanese Arabic (`ar-SD`)
4. English (`en`) → Modern Standard Arabic (`ar`)
5. Modern Standard Arabic (`ar`) → Sudanese Arabic (`ar-SD`)
6. Modern Standard Arabic (`ar`) → English (`en`)

## Planned Capabilities
- Offline voice translation (`whisper.cpp` / local ASR + local translation model)
- Offline text translation
- Local translation history (`SQLite`)
- Sudanese cultural & dialect dictionary (`assets/dictionaries/sudanese_dictionary.json` + SQLite `dictionary`)
- User translation corrections (`corrections`)
- Opt-in local dataset contributions & export (`dataset_contributions`)

## Phase 0 Status
Only foundational architecture, visual identity, database schema, contracts, documentation, and Phase 0 shell UI are implemented. No AI inference or cloud APIs are used.
