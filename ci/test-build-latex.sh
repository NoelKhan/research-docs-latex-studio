#!/usr/bin/env bash
# Tests build-latex's error dump with fake make/latexmk in a fixture copy of
# ci/. Run: bash research-docs-latex-studio/ci/test-build-latex.sh
set -u
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
base="$(cd "$here/.." && pwd)/.ci/test-build-latex"
app="$base/app"
fails=0

rm -rf "$base"
mkdir -p "$app/ci" "$base/bin"
cp "$here/run.sh" "$here/lib.sh" "$app/ci/"
# make writes two LaTeX logs, each with far more error output than one dump
# shows (more than a pipe buffer, so a reader that stops early gets SIGPIPE)
cat >"$base/bin/make" <<'MAKE'
#!/bin/sh
mkdir -p build
for d in a b; do
  i=0
  : >"build/$d.log"
  while [ "$i" -lt 3000 ]; do
    echo "$d.tex:$i: Undefined control sequence" >>"build/$d.log"
    i=$((i + 1))
  done
done
exit 2
MAKE
printf '#!/bin/sh\nexit 0\n' >"$base/bin/latexmk"
chmod +x "$base/bin/make" "$base/bin/latexmk"

check() { # description, command...
  desc="$1"
  shift
  if "$@"; then echo "ok   $desc"; else
    echo "FAIL $desc"
    fails=$((fails + 1))
  fi
}

(cd "$app" && PATH="$base/bin:$PATH" STAGES=build-latex bash ci/run.sh) >"$base/out.txt" 2>&1
echo $? >"$base/rc"
log="$app/.ci/latest/build-latex.log"
check "exit 1" test "$(cat "$base/rc")" = 1
check "stage failed" grep -q '"name":"build-latex","status":"fail"' "$app/.ci/latest/report.json"
check "first log dumped" grep -q '^== build/a.log' "$log"
check "second log dumped too" grep -q '^== build/b.log' "$log"
check "each dump capped at 40 lines" test "$(grep -c '^[0-9]*:b.tex:' "$log")" = 40

if [ "$fails" -eq 0 ]; then
  echo "all build-latex checks passed"
else
  echo "$fails check(s) failed"
  exit 1
fi
