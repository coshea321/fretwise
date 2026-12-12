#!/usr/bin/env bash
# Mechanical checks for Fretwise. CI runs this on every PR; run it locally too:
#   bash .github/checks.sh
# BASE_REF (default origin/main) is what the cache version bump is compared against.
cd "$(dirname "$0")/.." || exit 1
fail=0
bad() { echo "FAIL $*"; fail=1; }
ok() { echo "ok   $*"; }

# 1. Scripts parse: sw.js and every inline <script> block in index.html.
if node --check sw.js 2>/dev/null; then ok "sw.js parses"; else bad "sw.js has a syntax error"; fi
err=$(node -e '
  const html=require("fs").readFileSync("index.html","utf8");
  const blocks=[...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m=>m[1]);
  if(!blocks.length){console.error("no inline scripts");process.exit(1)}
  for(const [i,b] of blocks.entries()){try{new Function(b)}catch(e){console.error("block "+(i+1)+": "+e.message);process.exit(1)}}
' 2>&1) && ok "index.html inline scripts parse" || bad "index.html script error: $err"

# 2. The page is whole: one DOCTYPE, ends with </html>, manifest is valid JSON.
[ "$(grep -ci '<!DOCTYPE html>' index.html)" = 1 ] && tail -c 200 index.html | grep -q '</html>' \
  && ok "index.html is one whole page" || bad "index.html has a missing or doubled DOCTYPE, or no </html> at the end"
node -e 'JSON.parse(require("fs").readFileSync("manifest.json","utf8"))' 2>/dev/null \
  && ok "manifest.json is valid JSON" || bad "manifest.json is not valid JSON"

# 3. Lessons, chords and strum patterns hang together.
out=$(node .github/data.js 2>&1) && ok "lesson data: $out" || bad "lesson data:"$'\n'"$out"

# 4. Every file the service worker caches exists.
cname() { sed -n "s/^const C='\([^']*\)'.*/\1/p"; }
missing=$(sed -n "s/.*F=\[\([^]]*\)\].*/\1/p" sw.js | head -1 | tr ',' '\n' | tr -d "' " \
  | grep -v '^\./$' | while read -r f; do [ -f "$f" ] || echo "$f"; done)
[ -n "$(cname < sw.js)" ] || bad "no const C='fretwise-vN' at the start of sw.js"
[ -z "$missing" ] && ok "every file in sw.js F exists" || bad "sw.js caches files that are missing: $(echo $missing)"

# 5. The cache version moved if anything the app serves changed since the base.
#    The service worker is cache-first: without a bump, installed copies never update.
base=${BASE_REF:-origin/main}
if git rev-parse -q --verify "$base" >/dev/null; then
  served=$(git diff --name-only "$base" -- . ':!*.md' ':!.github' ':!.claude' ':!.gitignore')
  if [ -n "$served" ] && [ "$(git show "$base:sw.js" | cname)" = "$(cname < sw.js)" ]; then
    bad "served files changed ($(echo $served)) but the cache is still $(cname < sw.js); bump it"
  else ok "cache version vs $base ($(cname < sw.js))"; fi
else ok "cache version not checked ($base not found)"; fi

# 6. Nothing loaded from other sites except Google Fonts; no network calls or tracking.
ext=$(grep -oE '(src|href)="(https?:)?//[^"]*"' index.html | grep -vE '//fonts\.(googleapis|gstatic)\.com')
[ -z "$ext" ] && ok "index.html loads nothing from other sites (Google Fonts aside)" || bad "index.html loads from another site: $(echo $ext)"
if grep -qE 'fetch\(|XMLHttpRequest|sendBeacon|new WebSocket|EventSource' index.html
then bad "index.html makes a network call"; else ok "index.html makes no network calls"; fi

# 7. No recordings or personal files committed (the tuner hears the room; nothing is saved).
data=$(git ls-files | grep -iE '\.(wav|mp3|m4a|ogg|webm|mp4|mov|json\.bak)$|backup.*\.json$')
[ -z "$data" ] && ok "no recordings or backups committed" || bad "possible personal files committed: $(echo $data)"

[ $fail -eq 0 ] && echo "All checks passed." || echo "Some checks failed."
exit $fail
