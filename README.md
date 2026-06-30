# vimeo-vtt

Download VTT caption/subtitle files from every video in a Vimeo folder.

`vimeo-vtt` is designed for two workflows:

- CLI mode for repeatable work.
- Interactive mode for people who do not want to build a long command.

## Install

```bash
brew install masa0221/tap/vimeo-vtt
```

Development install before the first stable release:

```bash
brew install --HEAD masa0221/tap/vimeo-vtt
```

## Requirements

- `bash`
- `curl`
- `jq`
- Vimeo access token with access to the target folder and videos

Homebrew installs `jq` automatically.

## Vimeo access token

`vimeo-vtt` needs a Vimeo access token because it reads folder video metadata
and text track download links through the Vimeo API.

Create or manage a Vimeo API app from the official [Vimeo Developer Apps
page](https://developer.vimeo.com/apps), then generate an access token for that
app. Vimeo's official [API authentication
guide](https://developer.vimeo.com/api/authentication) explains how access
tokens work and which scopes to grant.

Make sure the token can access the target folder and videos. For private
folders or private videos, the token must belong to a Vimeo account that has
permission to view them.

## Usage

Interactive mode:

```bash
vimeo-vtt --interactive
```

CLI mode:

```bash
VIMEO_ACCESS_TOKEN="..." vimeo-vtt --folder-id 123456789
```

Avoid putting tokens directly in shell history when possible. These forms are safer:

```bash
export VIMEO_ACCESS_TOKEN="..."
vimeo-vtt --folder-id 123456789
```

```bash
op read 'op://Personal/Vimeo API/access_token' \
  | vimeo-vtt --folder-id 123456789 --token-stdin
```

The `op read ...` example uses the [1Password CLI](https://developer.1password.com/docs/cli/)
to read the token at runtime and pass it through standard input. 1Password is
not required. Use it only if your team already stores the Vimeo token there.
Otherwise, use `--interactive`, `VIMEO_ACCESS_TOKEN`, or `--token-file`.

## Options

| Option | Description |
|--------|-------------|
| `-f`, `--folder-id ID` | Vimeo folder/project ID |
| `-o`, `--output DIR` | Output directory. Default: `vimeo-vtt` |
| `-l`, `--language LANG` | Caption language prefix. Default: `en` |
| `-u`, `--user-id ID` | Vimeo user ID. Default: `me` |
| `-i`, `--interactive` | Prompt for missing values |
| `--all-tracks` | Download all caption/subtitle tracks |
| `--overwrite` | Replace existing `.vtt` files |
| `--dry-run` | Show what would be downloaded |
| `--token-env NAME` | Read token from env var. Default: `VIMEO_ACCESS_TOKEN` |
| `--token-file FILE` | Read token from a file |
| `--token-stdin` | Read token from stdin |
| `--per-page N` | Vimeo page size. Default: `100` |

## Examples

Download Japanese VTT files:

```bash
vimeo-vtt --folder-id 123456789 --output ./captions --language ja
```

Check targets without downloading:

```bash
vimeo-vtt --folder-id 123456789 --dry-run
```

Download every caption/subtitle track:

```bash
vimeo-vtt --folder-id 123456789 --all-tracks
```

Use a specific Vimeo user ID instead of `me`:

```bash
vimeo-vtt --user-id 987654321 --folder-id 123456789
```

## Output

Default output names use the Vimeo video title and video ID:

```text
captions/
└── Meeting-title--123456789.vtt
```

With `--all-tracks`, the language, track type, and track ID are included:

```text
captions/
└── Meeting-title--123456789--ja--subtitles--987654.vtt
```

Existing files are skipped unless `--overwrite` is specified.

## Notes

- Vimeo folders are exposed as projects in the Vimeo API.
- Pagination is handled automatically using Vimeo's `paging.next`.
- Signed VTT URLs are used only during the run and are not written to output files.

## Testing

```bash
./tests/run-tests.sh
```

## License

MIT
