# jira-md-link

Generate a markdown link for a Jira issue using [jira-cli](https://github.com/ankitpokhrel/jira-cli).

## Requirements

- [jira-cli](https://github.com/ankitpokhrel/jira-cli) installed and configured (`jira init`)
- [jq](https://jqlang.github.io/jq/) for JSON parsing

## Install (run without full path)

Add the script to your PATH or create an alias:

```bash
# Option A: Add this repo to PATH (e.g. in ~/.zshrc or ~/.bashrc)
export PATH="/path/to/jira-md-link:$PATH"
# Then run: jira-md-link.sh CHANGE-12345

# Option B: Symlink into a directory already on PATH (e.g. ~/bin)
ln -s "$(pwd)/jira-md-link.sh" ~/bin/jira-md-link
# Then run: jira-md-link CHANGE-12345

# Option C: Alias (e.g. in ~/.zshrc or ~/.bashrc)
alias jira-md-link='/path/to/jira-md-link/jira-md-link.sh'
# Then run: jira-md-link CHANGE-12345
```

## Usage

```bash
jira-md-link.sh [--format bare|key|full] ISSUE-KEY
```

**Output formats** (default: `full`):

| Format | Flag | Output |
|--------|------|--------|
| **full** | `--format full` or omit | `[[KEY] Summary](https://site.atlassian.net/browse/KEY)` |
| **key** | `--format key` | `[KEY](https://site.atlassian.net/browse/KEY)` |
| **bare** | `--format bare` | `https://site.atlassian.net/browse/KEY` |

The script uses `jira issue view ISSUE-KEY --raw` to fetch the issue, derives the base URL from the API response (or from your `~/.config/.jira/.config.yml`), and prints the chosen format.

## Examples

```bash
$ jira-md-link.sh CHANGE-12345
[[CHANGE-12345] Add login flow](https://change.atlassian.net/browse/CHANGE-12345)

$ jira-md-link.sh --format key CHANGE-12345
[CHANGE-12345](https://change.atlassian.net/browse/CHANGE-12345)

$ jira-md-link.sh --format bare CHANGE-12345
https://change.atlassian.net/browse/CHANGE-12345
```

## Copy to clipboard

Pipe the output into your system’s clipboard so you can paste it directly:

```bash
# macOS
jira-md-link.sh CHANGE-12345 | pbcopy
# Or add a function that does this, e.g.
# alias jira-md-link="/path/to/jira-md-link/jira-md-link.sh"
# copy-jira-link() { jira-md-link "$@" | pbcopy; }

# Linux (X11; install xclip if needed)
jira-md-link.sh CHANGE-12345 | xclip -selection clipboard

# Linux (Wayland; install wl-copy if needed)
jira-md-link.sh CHANGE-12345 | wl-copy
```
