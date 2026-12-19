#!/bin/bash
set -euo pipefail

# ─── ANSI Helpers (Standard 16-color palette) ─────────────────────────────────
R="\033[0m"
B="\033[1m"
D="\033[2m"
I="\033[3m"

FG_BLACK="\033[30m"
FG_RED="\033[31m"
FG_GREEN="\033[32m"
FG_YELLOW="\033[33m"
FG_BLUE="\033[34m"
FG_MAGENTA="\033[35m"
FG_CYAN="\033[36m"
FG_WHITE="\033[37m"

FG_GRAY="\033[90m"
FG_BRIGHT_RED="\033[91m"
FG_BRIGHT_GREEN="\033[92m"
FG_BRIGHT_YELLOW="\033[93m"
FG_BRIGHT_BLUE="\033[94m"
FG_BRIGHT_MAGENTA="\033[95m"
FG_BRIGHT_CYAN="\033[96m"
FG_BRIGHT_WHITE="\033[97m"

NUM_COLOR="${FG_BRIGHT_WHITE}${B}"

# ─── Handle Direct Cleanup Argument ───────────────────────────────────────────
CLEAN_ID=$(echo "${TMUX_PANE:-global}" | tr -cd '[:alnum:]')
if [ $# -gt 0 ] && [[ "${1:-}" =~ ^(exit|quit|stop|clean|cleanup|shutdown)$ ]]; then
  rm -f "/tmp/tmux_agent_state_${CLEAN_ID}.json" "/tmp/tmux_agent_state_global.json" 2>/dev/null || true
  exit 0
fi

# ─── Parse JSON from stdin ───────────────────────────────────────────────────
INPUT_JSON=$(cat 2>/dev/null || true)
if [ -z "$INPUT_JSON" ]; then
  exit 0
fi

# Helper function untuk format angka k/M (pure bash, fast & zero fork)
format_tokens() {
  local num=$1
  if [ -z "$num" ] || [ "$num" = "null" ] || [ "$num" -eq 0 ] 2>/dev/null; then
    echo "0"
  elif [ "$num" -ge 1000000 ]; then
    echo "$((num / 1000000)).$(((num % 1000000) / 100000))M"
  elif [ "$num" -ge 1000 ]; then
    echo "$((num / 1000)).$(((num % 1000) / 100))k"
  else
    echo "$num"
  fi
}

{
  read -r STATE || true
  read -r USED_PCT || true
  read -r USED_TOKENS || true
  read -r TOTAL_TOKENS || true
  read -r VCS_BRANCH || true
  read -r VCS_DIRTY || true
  read -r SANDBOX || true
  read -r ARTIFACTS || true
  read -r SUBAGENTS || true
  read -r BG_TASKS || true
  read -r MODEL || true
  read -r CONV_TITLE || true
  read -r CONV_ID || true
  read -r WS_DIR || true
  read -r COLS || true
  read -r TRANSCRIPT_PATH || true
  read -r USER_EMAIL || true
  read -r QUOTA_5H || true
  read -r QUOTA_RESET_SEC || true
  read -r TURN_IN || true
  read -r TURN_OUT || true
  read -r AGENT_MODE || true
} <<< "$(
  echo "$INPUT_JSON" | jq -r '
    (.agent_state // "idle"),
    (.context_window.used_percentage // 0),
    (.context_window.used_tokens // 0),
    (.context_window.total_tokens // 0),
    (.vcs.branch // ""),
    (.vcs.dirty // false),
    (.sandbox.enabled // false),
    (.artifact_count // 0),
    (if .subagents | type == "array" then (.subagents | length) else 0 end),
    (.task_count // 0),
    (.model.display_name // ""),
    (.conversation_title // .conversation_name // .title // ""),
    (.conversation_id // .session_id // ""),
    (.workspace.project_dir // .workspace.current_dir // .cwd // ""),
    (.terminal_width // 80),
    (.transcript_path // ""),
    (.email // ""),
    (
      def m: ((.model.display_name // "") | ascii_downcase);
      def is3p: (m | (contains("claude") or contains("gpt") or contains("3p") or contains("sonnet") or contains("haiku") or contains("opus")));
      def frac: (if is3p then (.quota["3p-5h"].remaining_fraction // .quota["gemini-5h"].remaining_fraction // null) else (.quota["gemini-5h"].remaining_fraction // .quota["3p-5h"].remaining_fraction // null) end);
      if frac != null then ((frac * 100) | round) else "" end
    ),
    (
      def m: ((.model.display_name // "") | ascii_downcase);
      def is3p: (m | (contains("claude") or contains("gpt") or contains("3p") or contains("sonnet") or contains("haiku") or contains("opus")));
      def sec: (if is3p then (.quota["3p-5h"].reset_in_seconds // .quota["gemini-5h"].reset_in_seconds // null) else (.quota["gemini-5h"].reset_in_seconds // .quota["3p-5h"].reset_in_seconds // null) end);
      if sec != null then sec else "" end
    ),
    (.context_window.current_usage.input_tokens // 0),
    (.context_window.current_usage.output_tokens // 0),
    (.agent_mode // .cycle_mode // .mode // "")
  ' 2>/dev/null || printf "idle\n0\n0\n0\n\nfalse\nfalse\n0\n0\n0\n\n\n\n\n80\n\n\n\n\n0\n0\n\n"
)"
COLS="${COLS:-80}"
[[ "$COLS" =~ ^[0-9]+$ ]] || COLS=80

# ─── Check Exit State or Save Cache ──────────────────────────────────────────
STATE_LOWER=$(echo "$STATE" | tr '[:upper:]' '[:lower:]')
if [[ "$STATE_LOWER" =~ ^(exit|exited|quit|stopped|terminated|closed|shutdown|offline|done|end|killed)$ ]]; then
  rm -f "/tmp/tmux_agent_state_${CLEAN_ID}.json" "/tmp/tmux_agent_state_global.json" 2>/dev/null || true
  exit 0
fi

echo "$INPUT_JSON" > "/tmp/tmux_agent_state_${CLEAN_ID}.json" 2>/dev/null || true
echo "$INPUT_JSON" > "/tmp/tmux_agent_state_global.json" 2>/dev/null || true

# ─── Sound Notification on Decision / Confirmation Prompt ─────────────────────
CONFIRM_PENDING=$(echo "$INPUT_JSON" | jq -r '.tool_confirmation_pending // false' 2>/dev/null || echo "false")
if [ "$CONFIRM_PENDING" = "true" ]; then
  NOTIF_LOCK="/tmp/antigravity_last_confirm_sound"
  NOW=$(date +%s)
  LAST_TIME=$(cat "$NOTIF_LOCK" 2>/dev/null || echo 0)
  # Debounce minimal 4 detik agar suara tidak berulang secara beruntun
  if [ $((NOW - LAST_TIME)) -ge 4 ]; then
    echo "$NOW" > "$NOTIF_LOCK" 2>/dev/null || true
    (afplay /System/Library/Sounds/Glass.aiff &) 2>/dev/null || true
    (osascript -e 'display notification "Agent memerlukan keputusan/konfirmasi Anda!" with title "Antigravity" sound name "Glass"' &) 2>/dev/null || true
  fi
fi

# ─── Auto-Heal & Sync settings.json (Self-Healing Symlink) ────────────────────
(
  CLI_SETTINGS="${HOME}/.gemini/antigravity-cli/settings.json"
  REPO_SETTINGS="/Users/i/work/KAnggara75/.gemini/antigravity-cli/settings.json"
  if [ -f "$CLI_SETTINGS" ] && [ ! -L "$CLI_SETTINGS" ] && [ -f "$REPO_SETTINGS" ]; then
    # File telah diputus oleh atomic rename CLI - sinkronkan izin terbaru ke repo lalu relink
    cp -f "$CLI_SETTINGS" "$REPO_SETTINGS" 2>/dev/null || true
    ln -sf "$REPO_SETTINGS" "$CLI_SETTINGS" 2>/dev/null || true
  fi
) &


# ─── Computed Values ─────────────────────────────────────────────────────────
PCT_FMT=$(LC_NUMERIC=C printf "%.1f" "$USED_PCT")
PCT_INT=${USED_PCT%.*}; PCT_INT=${PCT_INT:-0}

# ─── Fallback Agent Mode from settings.json ──────────────────────────────────
if [ -z "$AGENT_MODE" ] || [ "$AGENT_MODE" = "null" ]; then
  CLI_SETTINGS="${HOME}/.gemini/antigravity-cli/settings.json"
  if [ -f "$CLI_SETTINGS" ]; then
    AGENT_MODE=$(jq -r '.agentMode // ""' "$CLI_SETTINGS" 2>/dev/null || true)
  fi
fi

# ─── State Indicator & Agent Mode ────────────────────────────────────────────
MODE_BADGE=""
if [ -n "$AGENT_MODE" ] && [ "$AGENT_MODE" != "null" ]; then
  case "$AGENT_MODE" in
    accept-edits) MODE_DISP="accept" ;;
    bypass-review) MODE_DISP="bypass" ;;
    auto-edit|auto_edit) MODE_DISP="auto" ;;
    read-only|readonly) MODE_DISP="read" ;;
    *) MODE_DISP="$AGENT_MODE" ;;
  esac
  MODE_BADGE=" ${FG_GRAY}[${FG_BRIGHT_CYAN}${MODE_DISP}${FG_GRAY}]${R}"
fi

case "$STATE" in
  idle)     S="${FG_BRIGHT_GREEN}${B}● READY${R}${MODE_BADGE}" ;;
  thinking) S="${FG_BRIGHT_YELLOW}${B}◆ THINKING${R}${MODE_BADGE}" ;;
  working)  S="${FG_BRIGHT_CYAN}${B}⚙ WORKING${R}${MODE_BADGE}" ;;
  tool_use) S="${FG_BRIGHT_MAGENTA}${B}🔧 TOOL${R}${MODE_BADGE}" ;;
  error)    S="${FG_BRIGHT_RED}${B}✖ ERROR${R}${MODE_BADGE}" ;;
  reviewing) S="${FG_BRIGHT_BLUE}${B}🔍 REVIEWING${R}${MODE_BADGE}" ;;
  authenticating) S="${FG_BRIGHT_YELLOW}${B}🔐 AUTH${R}${MODE_BADGE}" ;;
  *)        S="${FG_WHITE}${B}⏳ $(echo "$STATE" | tr '[:lower:]' '[:upper:]')${R}${MODE_BADGE}" ;;
esac

# ─── Conversation / Session ──────────────────────────────────────────────────
C=""
NAME_TO_SHOW=""

# 1. Cek judul langsung dari JSON payload
if [ -n "$CONV_TITLE" ] && ! [[ "$CONV_TITLE" =~ ^[0-9a-fA-F-]{36}$ ]]; then
  NAME_TO_SHOW="$CONV_TITLE"
fi

# 2. Ambil title percakapan dari SQLite database Antigravity
if [ -z "$NAME_TO_SHOW" ] && [ -n "$CONV_ID" ]; then
  DB_PATHS=(
    "${HOME}/.gemini/antigravity-cli/conversation_summaries.db"
    "${HOME}/.gemini/antigravity/conversation_summaries.db"
  )
  for db in "${DB_PATHS[@]}"; do
    if [ -f "$db" ]; then
      DB_TITLE=$(sqlite3 "$db" "SELECT title FROM conversation_summaries WHERE conversation_id = '$CONV_ID' LIMIT 1;" 2>/dev/null || true)
      if [ -n "$DB_TITLE" ]; then
        NAME_TO_SHOW="$DB_TITLE"
        break
      fi
    fi
  done
fi

if [ -z "$NAME_TO_SHOW" ] && [ -n "$CONV_ID" ]; then
  if [[ "$CONV_ID" =~ ^[0-9a-fA-F-]{36}$ ]]; then
    NAME_TO_SHOW="${CONV_ID:0:8}"
  else
    NAME_TO_SHOW="$CONV_ID"
  fi
fi

if [ -n "$NAME_TO_SHOW" ]; then
  if [ "${#NAME_TO_SHOW}" -gt 24 ]; then
    CONV_DISPLAY="${NAME_TO_SHOW:0:21}..."
  else
    CONV_DISPLAY="$NAME_TO_SHOW"
  fi
  C="${FG_GRAY} |${FG_BRIGHT_CYAN} 💬 ${CONV_DISPLAY}${R}"
fi

# ─── VCS / Git Status (Color: Green=Clean, Yellow=Dirty; Dynamic State Icons) ───
V=""
VCS_AHEAD=0
VCS_BEHIND=0

if [ -n "$WS_DIR" ] && [ -d "$WS_DIR" ]; then
  if git -C "$WS_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    while IFS= read -r line; do
      if [[ "$line" =~ ^#[[:space:]]branch\.head[[:space:]]+(.*)$ ]]; then
        VCS_BRANCH="${BASH_REMATCH[1]}"
      elif [[ "$line" =~ ^#[[:space:]]branch\.ab[[:space:]]+\+([0-9]+)[[:space:]]+\-([0-9]+) ]]; then
        VCS_AHEAD="${BASH_REMATCH[1]}"
        VCS_BEHIND="${BASH_REMATCH[2]}"
      elif [[ ! "$line" =~ ^# ]]; then
        VCS_DIRTY="true"
      fi
    done < <(git -C "$WS_DIR" status --porcelain=v2 --branch 2>/dev/null || true)

    if [ "$VCS_BRANCH" = "(detached)" ] || [ -z "$VCS_BRANCH" ]; then
      VCS_BRANCH=$(git -C "$WS_DIR" rev-parse --short HEAD 2>/dev/null || true)
    fi
  fi
fi

if [ -n "$VCS_BRANCH" ]; then
  # Color: Green jika clean, Yellow jika dirty
  if [ "$VCS_DIRTY" = "true" ]; then
    VCS_COLOR="${FG_BRIGHT_YELLOW}"
  else
    VCS_COLOR="${FG_BRIGHT_GREEN}"
  fi

  # Simbol dinamis berdasarkan state:
  # - Diverged (belum push & perlu pull): ⇅ (atau ⇡X⇣Y)
  # - Belum push (ahead): ⇡
  # - Perlu pull (behind): ⇣
  # - Dirty (belum commit): *
  # - Clean & in sync: ✓
  VCS_SYM=""
  VCS_EXTRA=""

  if [ "$VCS_AHEAD" -gt 0 ] && [ "$VCS_BEHIND" -gt 0 ]; then
    VCS_SYM="⇅"
    VCS_EXTRA=" +${VCS_AHEAD}-${VCS_BEHIND}"
  elif [ "$VCS_AHEAD" -gt 0 ]; then
    VCS_SYM="⇡"
    [ "$VCS_AHEAD" -gt 1 ] && VCS_EXTRA=" +${VCS_AHEAD}"
  elif [ "$VCS_BEHIND" -gt 0 ]; then
    VCS_SYM="⇣"
    [ "$VCS_BEHIND" -gt 1 ] && VCS_EXTRA=" -${VCS_BEHIND}"
  elif [ "$VCS_DIRTY" = "true" ]; then
    VCS_SYM="*"
  else
    VCS_SYM="✓"
  fi

  # Indikator tambahan jika dirty bersamaan dengan ahead/behind
  if [ "$VCS_DIRTY" = "true" ] && { [ "$VCS_AHEAD" -gt 0 ] || [ "$VCS_BEHIND" -gt 0 ]; }; then
    VCS_EXTRA="${VCS_EXTRA} *"
  fi

  V="${FG_GRAY} | ${VCS_COLOR}${VCS_SYM} ${VCS_BRANCH}${VCS_EXTRA}${R}"
fi

# ─── Model ───────────────────────────────────────────────────────────────────
M=""
if [ -n "$MODEL" ]; then
  # Format singkatan model
  eff=""
  if [[ "$MODEL" =~ \([Xx]-?[Hh][Ii][Gg][Hh]\) ]]; then eff="-XH"
  elif [[ "$MODEL" =~ \([Ll][Oo][Ww]\) ]]; then eff="-L"
  elif [[ "$MODEL" =~ \([Mm][Ee][Dd][Ii][Uu][Mm]\) ]]; then eff="-M"
  elif [[ "$MODEL" =~ \([Hh][Ii][Gg][Hh]\) ]]; then eff="-H"
  elif [[ "$MODEL" =~ \([Nn][Oo][Nn][Ee]\) ]]; then eff="-N"
  elif [[ "$MODEL" =~ \([Tt][Hh][Ii][Nn][Kk][Ii][Nn][Gg]\) ]]; then eff=""
  fi

  base=$(echo "$MODEL" | sed -E "s/[[:space:]]*\((X-?High|Low|Medium|High|None|Thinking)\)//I")
  SHORT_MODEL=""

  # Gemini 4 codename: Gemini 4 Carbon/Argon/Hydrogen/...
  if [[ "$base" =~ ^Gemini[[:space:]]+4[[:space:]]+(Carbon|Argon|Hydrogen|Neon|Xenon|Krypton)([[:space:]].*)?$ ]]; then
    codename="${BASH_REMATCH[1]}"
    SHORT_MODEL="G4${codename:0:1}${eff}"
  # Gemini codename (without version): Gemini Helium -> Helium-L/M/H/XH
  elif [[ "$base" =~ ^Gemini[[:space:]]+(Helium|Carbon|Argon|Hydrogen|Neon|Xenon|Krypton)([[:space:]].*)?$ ]]; then
    codename="${BASH_REMATCH[1]}"
    SHORT_MODEL="${codename}${eff}"
  # Gemini pattern: Gemini X.Y Flash/Pro/Lite
  elif [[ "$base" =~ ^Gemini[[:space:]]+([0-9\.]+)[[:space:]]*(Flash|Pro|Lite)? ]]; then
    ver="${BASH_REMATCH[1]}"
    tier="${BASH_REMATCH[2]:-}"
    t_char=""
    if [ -n "$tier" ]; then
      t_char="${tier:0:1}"
      t_char=$(echo "$t_char" | tr "[:lower:]" "[:upper:]")
    fi
    SHORT_MODEL="G${ver}${t_char}${eff}"
  # Claude pattern (tier-first): Claude Sonnet/Opus/Haiku X.Y
  elif [[ "$base" =~ ^Claude[[:space:]]+(Sonnet|Opus|Haiku)[[:space:]]+([0-9\.]+) ]]; then
    tier="${BASH_REMATCH[1]}"
    ver="${BASH_REMATCH[2]}"
    case "$tier" in
      Sonnet) SHORT_MODEL="Sonet ${ver}" ;;
      Opus)   SHORT_MODEL="Opus ${ver}" ;;
      Haiku)  SHORT_MODEL="Haiku ${ver}" ;;
      *)      SHORT_MODEL="${tier} ${ver}" ;;
    esac
  # Claude pattern (ver-first): Claude X.Y Sonnet/Opus/Haiku
  elif [[ "$base" =~ ^Claude[[:space:]]+([0-9\.]+)[[:space:]]*(Sonnet|Opus|Haiku)? ]]; then
    ver="${BASH_REMATCH[1]}"
    tier="${BASH_REMATCH[2]:-}"
    if [ -n "$tier" ]; then
      SHORT_MODEL="C${ver}-${tier}${eff}"
    else
      SHORT_MODEL="C${ver}${eff}"
    fi
  # GPT pattern: GPT-OSS NNNb / GPT-4o / GPT-4 Turbo etc
  elif [[ "$base" =~ ^GPT-OSS[[:space:]]+([0-9]+[Bb]) ]]; then
    size="${BASH_REMATCH[1]^^}"
    SHORT_MODEL="GPT ${size}"
  elif [[ "$base" =~ ^GPT-([^[:space:]]+)([[:space:]].*)?$ ]]; then
    SHORT_MODEL="GPT-${BASH_REMATCH[1]}${eff}"
  else
    SHORT_MODEL="${base}${eff}"
  fi

  M="${FG_GRAY} | ${FG_BRIGHT_MAGENTA}${SHORT_MODEL}${R}"
fi

# ─── 5h Quota Usage & Reset Clock ───────────────────────────────────────────
QUOTA_BADGE=""
if [ -n "$QUOTA_5H" ] && [[ "$QUOTA_5H" =~ ^[0-9]+$ ]]; then
  if [ "$QUOTA_5H" -ge 50 ]; then
    Q_COLOR="${FG_BRIGHT_GREEN}"
  elif [ "$QUOTA_5H" -ge 20 ]; then
    Q_COLOR="${FG_BRIGHT_YELLOW}"
  else
    Q_COLOR="${FG_BRIGHT_RED}"
  fi

  RESET_STR=""
  if [ -n "$QUOTA_RESET_SEC" ] && [[ "$QUOTA_RESET_SEC" =~ ^[0-9]+$ ]] && [ "$QUOTA_RESET_SEC" -gt 0 ]; then
    TARGET_EPOCH=$(( $(date +%s) + QUOTA_RESET_SEC ))
    RESET_TIME=$(date -r "$TARGET_EPOCH" +"%H:%M" 2>/dev/null || true)
    if [ -n "$RESET_TIME" ]; then
      RESET_STR="${FG_GRAY} 🕒 ${RESET_TIME}${R}"
    fi
  fi

  QUOTA_BADGE="${Q_COLOR}⏳ ${QUOTA_5H}%${R}${RESET_STR}"
fi

# ─── Sandbox Badge ───────────────────────────────────────────────────────────
if [ "$SANDBOX" = "true" ]; then
  SB="${FG_BRIGHT_GREEN}🛡️ on${R}"
else
  SB="${FG_GRAY}🛡️ off${R}"
fi

# ─── Context Usage ───────────────────────────────────────────────────────────
if [ "$PCT_INT" -ge 85 ]; then
  PCT_COLOR="$FG_BRIGHT_RED"
elif [ "$PCT_INT" -ge 60 ]; then
  PCT_COLOR="$FG_BRIGHT_YELLOW"
else
  PCT_COLOR="$FG_BRIGHT_GREEN"
fi

# Token count string (jika tersedia di payload)
TOKEN_INFO=""
if [ "$TOTAL_TOKENS" -gt 0 ] 2>/dev/null; then
  USED_STR=$(format_tokens "$USED_TOKENS")
  TOTAL_STR=$(format_tokens "$TOTAL_TOKENS")
  TOKEN_INFO=" ${FG_GRAY}(${USED_STR}/${TOTAL_STR})${R}"
fi

CTX="${FG_GRAY}ctx: ${PCT_COLOR}${PCT_FMT}%${R}${TOKEN_INFO}"

# ─── Dynamic Highlight Stats ─────────────────────────────────────────────────
# Memberi highlight hanya ketika count > 0 agar fokus ke aktivitas penting
if [ "$ARTIFACTS" -gt 0 ] 2>/dev/null; then
  ART_FMT="${FG_CYAN}📦 ${NUM_COLOR}${ARTIFACTS}${R}"
else
  ART_FMT="${FG_GRAY}📦 0${R}"
fi

if [ "$SUBAGENTS" -gt 0 ] 2>/dev/null; then
  SUB_FMT="${FG_BRIGHT_YELLOW}🤖 ${NUM_COLOR}${SUBAGENTS}${R}"
else
  SUB_FMT="${FG_GRAY}🤖 0${R}"
fi

if [ "$BG_TASKS" -gt 0 ] 2>/dev/null; then
  BG_FMT="${FG_BRIGHT_GREEN}⚡ ${NUM_COLOR}${BG_TASKS}${R}"
else
  BG_FMT="${FG_GRAY}⚡ 0${R}"
fi

# ─── Separators ──────────────────────────────────────────────────────────────
DOT="${FG_GRAY} · ${R}"

# ─── Output Layout ───────────────────────────────────────────────────────────
LEFT_SIDE="${S}${C}${M}${V}"

RIGHT_SIDE=""
if [ -n "$QUOTA_BADGE" ]; then
  RIGHT_SIDE="${QUOTA_BADGE}  ${FG_GRAY}│${R} ${CTX}${DOT}${ART_FMT}${DOT}${SUB_FMT}${DOT}${BG_FMT}${DOT}${SB}"
else
  RIGHT_SIDE="${CTX}${DOT}${ART_FMT}${DOT}${SUB_FMT}${DOT}${BG_FMT}${DOT}${SB}"
fi

calc_pad() {
  local left="$1" right="$2" cols="$3"
  python3 -c "
import sys, re, unicodedata
def strip_ansi(s):
    s = s.replace(r'\\033', '\x1b')
    return re.sub(r'\x1b\[[0-9;]*[a-zA-Z]', '', s)

def char_width(c):
    if c == '\ufe0f':
        return 0
    cp = ord(c)
    if (0x1F000 <= cp <= 0x1FAFF) or (0x2300 <= cp <= 0x27BF) or (0x2B00 <= cp <= 0x2BFF):
        return 2
    if unicodedata.east_asian_width(c) in ('W', 'F'):
        return 2
    return 1

def dw(s):
    plain = strip_ansi(s)
    return sum(char_width(c) for c in plain)

lw = dw(sys.argv[1])
rw = dw(sys.argv[2])
cols = int(sys.argv[3])
# Berikan margin 1 spasi agar tepi kanan tidak pernah wrap/terpotong oleh batas kolom terminal
pad = max(2, cols - lw - rw - 1)
print(pad)
" "$left" "$right" "$cols" 2>/dev/null || echo "2"
}

if [ "$COLS" -ge 120 ]; then
  PAD_SPACES=$(calc_pad "$LEFT_SIDE" "$RIGHT_SIDE" "$COLS")
  printf "%b%*s%b\n\n" "$LEFT_SIDE" "$PAD_SPACES" "" "$RIGHT_SIDE"
elif [ "$COLS" -ge 80 ]; then
  echo -e "${FG_GRAY}╭─${R} ${LEFT_SIDE}${QUOTA_BADGE:+ ${FG_GRAY}|${R} ${QUOTA_BADGE}}\n\n"
  echo -e "${FG_GRAY}╰─${R} ${CTX}${DOT}${ART_FMT}${DOT}${SUB_FMT}${DOT}${BG_FMT}${DOT}${SB}\n\n"
else
  echo -e "${LEFT_SIDE}"
  echo -e "${CTX}\n\n"
fi