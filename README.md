# tts-agent

Root workspace for local TTS/STT experiments with one shared `uv` environment.

## Project Structure

- `cosyvoice/`: CosyVoice upstream source subproject
- `tts-roundtrip/`: minimal TTS->STT roundtrip implementation and scripts
- `models/`: local downloaded models (kept in place)
- `docs/`: all project documents, organized by type

## Shared Environment

The repository keeps exactly one Python environment at root.

```bash
uv sync
```

## Roundtrip Run

```bash
bash tts-roundtrip/scripts/run_roundtrip.sh
```

Generated artifacts are written to `tts-roundtrip/output/`.
