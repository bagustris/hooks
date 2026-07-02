# hooks

Personal Claude Code hook scripts, installed globally at `~/.claude/hooks`.

## PreCompact: transcript backup

`backup-transcript.sh` runs before Claude Code compacts a session (manual
`/compact` or automatic, when the context limit is hit) and copies the raw
JSONL transcript somewhere safe before the summary discards the detail.

Backups land per-project at:

```
<project>/.claude/transcript-backups/YYYYMMDD-HHMMSS_<trigger>_<session8>.jsonl
```

- `<trigger>` is `manual` or `auto`, taken from the hook's `trigger` field.
- `<session8>` is the first 8 characters of the session id, to keep multiple
  concurrent sessions from colliding.
- The script never blocks compaction (always exits `0`) and fails silently
  (logged to stderr only) if the transcript file isn't there yet.

### Requirements

- `jq`
- `bash`

### Install

1. Clone this repo to `~/.claude/hooks` (already the case if you're reading
   this from there).
2. `chmod +x ~/.claude/hooks/backup-transcript.sh`
3. Merge `settings.json`'s `PreCompact` block into your `~/.claude/settings.json`.

   **If `~/.claude/settings.json` already has a `"hooks"` key** (it almost
   certainly does), merge the `PreCompact` array into the existing `hooks`
   object — do not add a second top-level `"hooks"` key. JSON silently keeps
   only the last duplicate key, so a second `"hooks"` block will delete your
   other hooks (e.g. `PreToolUse`) without any error message.

   ```json
   {
     "hooks": {
       "PreToolUse": [ /* ...whatever you already have... */ ],
       "PreCompact": [
         {
           "matcher": "*",
           "hooks": [
             {
               "type": "command",
               "command": "$HOME/.claude/hooks/backup-transcript.sh",
               "timeout": 30
             }
           ]
         }
       ]
     }
   }
   ```

4. In each **project** repo where you use Claude Code, add to `.gitignore`
   so transcripts (which can contain secrets, tokens, or proprietary
   snippets) never get committed:

   ```
   .claude/transcript-backups/
   ```

### Verifying

After editing `~/.claude/settings.json`, validate it's still parseable
JSON before starting a new session:

```bash
python3 -m json.tool ~/.claude/settings.json > /dev/null && echo OK
```
