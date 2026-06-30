#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/vimeo-vtt-test.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

assert_file() {
  [[ -f "$1" ]] || fail "missing file: $1"
}

assert_contains() {
  grep -Fq -- "$2" "$1" || fail "expected '$2' in $1"
}

test_help() {
  "$ROOT/vimeo-vtt" --help > "$TMP_DIR/help.txt"
  assert_contains "$TMP_DIR/help.txt" "Usage:"
  assert_contains "$TMP_DIR/help.txt" "--interactive"
}

test_required_args() {
  if "$ROOT/vimeo-vtt" --token test-token >"$TMP_DIR/noargs.out" 2>"$TMP_DIR/noargs.err"; then
    fail "expected missing folder ID to fail"
  fi
  assert_contains "$TMP_DIR/noargs.err" "folder ID is required"
}

write_fake_curl() {
  mkdir -p "$TMP_DIR/bin"
  cat > "$TMP_DIR/bin/curl" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

out=""
url=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -o)
      out="$2"
      shift 2
      ;;
    -H)
      shift 2
      ;;
    -*)
      shift
      ;;
    *)
      url="$1"
      shift
      ;;
  esac
done

write() {
  if [[ -n "$out" ]]; then
    printf '%s\n' "$1" > "$out"
  else
    printf '%s\n' "$1"
  fi
}

case "$url" in
  *"/me/projects/folder-1/videos"*"&page=1"*)
    write '{"data":[{"uri":"/videos/111","name":"First Video"}],"paging":{"next":"/me/projects/folder-1/videos?per_page=1&page=2&fields=uri,name"}}'
    ;;
  *"/me/projects/folder-1/videos"*"&page=2"*)
    write '{"data":[{"uri":"/videos/222","name":"Second/Video"}],"paging":{"next":null}}'
    ;;
  *"/videos/111/texttracks"*)
    write '{"data":[{"id":10,"language":"ja","type":"subtitles","link":"https://captions.example/111-ja.vtt"},{"id":11,"language":"en","type":"subtitles","link":"https://captions.example/111-en.vtt"}]}'
    ;;
  *"/videos/222/texttracks"*)
    write '{"data":[{"id":20,"language":"en","type":"subtitles","link":"https://captions.example/222-en.vtt"}]}'
    ;;
  "https://captions.example/111-ja.vtt")
    write 'WEBVTT

00:00:00.000 --> 00:00:01.000
hello'
    ;;
  *)
    echo "unexpected url: $url" >&2
    exit 9
    ;;
esac
EOF
  chmod +x "$TMP_DIR/bin/curl"
}

test_download_with_pagination() {
  write_fake_curl

  PATH="$TMP_DIR/bin:$PATH" "$ROOT/vimeo-vtt" \
    --folder-id folder-1 \
    --token test-token \
    --per-page 1 \
    --language ja \
    --output "$TMP_DIR/out" \
    > "$TMP_DIR/download.out"

  assert_file "$TMP_DIR/out/First-Video--111.vtt"
  assert_contains "$TMP_DIR/out/First-Video--111.vtt" "WEBVTT"
  assert_contains "$TMP_DIR/download.out" "fetched page 1"
  assert_contains "$TMP_DIR/download.out" "fetched page 2"
  assert_contains "$TMP_DIR/download.out" "skipped    : 1"
}

test_help
test_required_args
test_download_with_pagination

echo "OK"
