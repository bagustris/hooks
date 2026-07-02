 #!/bin/bash
INPUT=$(cat)
TRANSCRIPT_PATH=$(echo "$INPUT" | jq -r '.transcript_path')
TRIGGER=$(echo "$INPUT" | jq -r '.trigger')
SESSION_ID=$(echo "$INPUT" | jq -r '.session_id')

BACKUP_DIR="${CLAUDE_PROJECT_DIR}/.claude/transcript-backups"
mkdir -p "$BACKUP_DIR" 2>/dev/null

if [ -f "$TRANSCRIPT_PATH" ]; then
  TIMESTAMP=$(date +%Y%m%d-%H%M%S)
  BACKUP_FILE="$BACKUP_DIR/${TIMESTAMP}_${TRIGGER}_${SESSION_ID:0:8}.jsonl"
  cp "$TRANSCRIPT_PATH" "$BACKUP_FILE" 2>/dev/null && echo "Backed up transcript to $BACKUP_FILE" >&2
fi

exit 0      
