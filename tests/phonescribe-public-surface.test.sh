#!/usr/bin/env bash
set -euo pipefail

for file in \
  phonescribe/index.html \
  phonescribe/phonescribe.css \
  phonescribe/support/index.html \
  phonescribe/privacy/index.html \
  phonescribe/terms/index.html \
  apps/phonescribe.html \
  icons/phonescribe.png \
  assets/phonescribe/home.webp \
  assets/phonescribe/home.png \
  assets/phonescribe/backup-phone.webp \
  assets/phonescribe/backup-phone.png; do
  test -s "$file" || { echo "Missing PhoneScribe asset: $file" >&2; exit 1; }
done

grep -q 'phonescribe/' index.html
grep -q 'phonescribe/support/' support.html
grep -q 'id="apps-phonescribe"' privacy.html
grep -q 'id="apps-phonescribe"' terms.html
grep -q 'id="phonescribe"' deletion.html
grep -q 'id="phonescribe"' acknowledgements.html
grep -q 'PhoneScribe' headstart/index.html
grep -q 'PhoneScribe' apps/headstart.html

grep -q 'Coming soon' phonescribe/index.html
grep -q '\$14\.99' phonescribe/index.html
grep -q 'Paddle' phonescribe/privacy/index.html
grep -q 'RevenueCat' phonescribe/privacy/index.html
grep -q 'libimobiledevice' phonescribe/terms/index.html
grep -q '5830 E 2nd St' phonescribe/support/index.html
grep -q '5830 E 2nd St' phonescribe/privacy/index.html
grep -q 'closedby="any"' phonescribe/index.html

# Must not imply an unverified store or live binary download before v1.0 release tagging.
if grep -Eiq 'apps\.apple\.com|play\.google\.com|\.dmg"|\.exe"' phonescribe/index.html; then
  echo 'PhoneScribe page must not link to unverified store listings or binary downloads.' >&2
  exit 1
fi

# Verify every local href/src and #fragment anchor across PhoneScribe HTML pages
python3 - <<'PY'
import pathlib, re, sys

root = pathlib.Path(".")
pages = [
    root / "phonescribe/index.html",
    root / "phonescribe/support/index.html",
    root / "phonescribe/privacy/index.html",
    root / "phonescribe/terms/index.html",
    root / "apps/phonescribe.html",
]

attr_re = re.compile(r'''(?:href|src)=["']([^"']+)["']''')

for page in pages:
    html = page.read_text(encoding="utf-8")
    for raw in attr_re.findall(html):
        if raw.startswith(("http://", "https://", "mailto:", "tel:", "javascript:", "data:")):
            continue
        path_part, _, frag = raw.partition("#")
        path_part = path_part.split("?", 1)[0]
        if not path_part:
            target_file = page
        elif path_part.startswith("/"):
            target_file = root / path_part.lstrip("/")
        else:
            target_file = (page.parent / path_part).resolve()
        if target_file.is_dir():
            target_file = target_file / "index.html"
        if not target_file.is_file():
            print(f"Broken local link in {page}: {raw} -> {target_file} not found", file=sys.stderr)
            sys.exit(1)
        if frag:
            target_html = target_file.read_text(encoding="utf-8")
            id_pat = re.compile(rf'''id=["']{re.escape(frag)}["']''')
            if not id_pat.search(target_html):
                print(f"Missing #{frag} anchor in {target_file} (referenced from {page})", file=sys.stderr)
                sys.exit(1)
PY

echo 'PhoneScribe product, support, privacy, terms, and homepage surfaces verified.'
