# vimeo-vtt Agent Guide

Small Bash CLI for downloading Vimeo VTT caption/subtitle files from a folder.

## Conventions

- Keep the distributed tool as a single executable file: `vimeo-vtt`.
- Keep implementation sections clear: args, prompts, validation, token resolution, API, download flow.
- Use `jq` for JSON parsing. Do not parse Vimeo API JSON with ad hoc `grep`/`sed`.
- Do not write tokens, signed captions URLs, or API responses to the repository.
- Add or update tests under `tests/` for behavior changes.

## Release

This tool is distributed through `masa0221/homebrew-tap`.

1. Commit and tag this repo.
2. Push the tag to GitHub.
3. Update `Formula/vimeo-vtt.rb` in `homebrew-tap` with the release source.
