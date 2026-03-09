#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  cat <<'EOF'
Usage:
  ./scripts/new-react-assignment.sh <assignment-folder> [source-challenge-folder]

Examples:
  ./scripts/new-react-assignment.sh mortgage-repayment-calculator
  ./scripts/new-react-assignment.sh mortgage-repayment-calculator mortgage-repayment-calculator-main
EOF
  exit 1
fi

TARGET_DIR="$1"
SOURCE_DIR="${2:-}"

if [[ -e "$TARGET_DIR" ]]; then
  echo "Error: '$TARGET_DIR' already exists."
  echo "Choose a new folder name or remove the existing folder first."
  exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
  echo "Error: npm is required but not installed."
  exit 1
fi

echo "[1/5] Creating React + TypeScript project: $TARGET_DIR"
npx --yes create-vite@latest "$TARGET_DIR" --template react-ts

echo "[2/5] Installing dependencies"
(
  cd "$TARGET_DIR"
  npm install
)

if [[ -n "$SOURCE_DIR" ]]; then
  if [[ ! -d "$SOURCE_DIR" ]]; then
    echo "Error: source folder '$SOURCE_DIR' not found."
    exit 1
  fi

  echo "[3/5] Copying challenge assets from: $SOURCE_DIR"

  for item in assets design preview.jpg style-guide.md README-template.md README.md; do
    if [[ -e "$SOURCE_DIR/$item" ]]; then
      cp -R "$SOURCE_DIR/$item" "$TARGET_DIR/"
    fi
  done

  CHALLENGE_MARKUP_SOURCE=""
  if [[ -f "$SOURCE_DIR/src/challenge-starter.html" ]]; then
    CHALLENGE_MARKUP_SOURCE="$SOURCE_DIR/src/challenge-starter.html"
    BODY_HTML="$(cat "$CHALLENGE_MARKUP_SOURCE")"
  elif [[ -f "$SOURCE_DIR/index.html" ]]; then
    CHALLENGE_MARKUP_SOURCE="$SOURCE_DIR/index.html"

    BODY_HTML="$(awk '
      BEGIN { in_body = 0 }
      /<body[^>]*>/ {
        in_body = 1
        sub(/.*<body[^>]*>/, "")
        if (length($0)) print
        next
      }
      /<\/body>/ {
        sub(/<\/body>.*/, "")
        if (length($0)) print
        in_body = 0
        next
      }
      in_body { print }
    ' "$SOURCE_DIR/index.html")"
  fi

  if [[ -n "$CHALLENGE_MARKUP_SOURCE" ]]; then
    echo "[4/5] Applying challenge starter markup from: $CHALLENGE_MARKUP_SOURCE"

    if [[ -z "$BODY_HTML" ]]; then
      echo "Warning: Could not parse <body> from source index.html. Keeping Vite default screen."
    else
      JSX_BODY="$(printf '%s\n' "$BODY_HTML" \
        | perl -0pe 's/\bfor=/htmlFor=/g; s/\sclass(Name)?\s*=\s*"[^"]*"//g; s/\sclass(Name)?\s*=\s*'\''[^'\'']*'\''//g; s/<!--\s*(.*?)\s*-->/{\/\* $1 \*\/}/gs')"

      {
        cat <<'EOF'
function App() {
  return (
    <main>
EOF
        printf '%s\n' "$JSX_BODY" | sed 's/^/      /'
        cat <<'EOF'
    </main>
  )
}

export default App
EOF
      } > "$TARGET_DIR/src/App.tsx"
      rm -f "$TARGET_DIR/src/App.css" "$TARGET_DIR/src/index.css"
      if [[ -f "$TARGET_DIR/src/main.tsx" ]]; then
        perl -0pi -e "s/^import '\\.\\/index\\.css'\\n//m" "$TARGET_DIR/src/main.tsx"
      fi
    fi
  else
    echo "[4/5] Source index.html not found, keeping Vite default screen"
  fi
else
  echo "[3/5] Skipping challenge asset copy (no source folder provided)"
  echo "[4/5] Skipping challenge starter screen setup (no source folder provided)"
fi

echo "[5/5] Done"
echo
echo "Next steps:"
echo "  cd $TARGET_DIR"
echo "  npm run dev"
echo
echo "Then commit from repo root:"
echo "  git add $TARGET_DIR scripts/new-react-assignment.sh"
echo "  git commit -m \"Add $TARGET_DIR (React + TypeScript)\""
