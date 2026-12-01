#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'TEXT'
Usage: new-app.sh <Name> <bundle-prefix> [options]

Creates a new iPhone app from the glass-skeleton template.

  <Name>                  App name, a capital letter followed by letters and digits, like Tidepool
  <bundle-prefix>         Reverse domain, like com.example (bundle id becomes com.example.tidepool)

Options:
  --into <folder>         Where the app folder is created (default: current folder)
  --owner <name>          Copyright holder in the MIT license (default: git user.name)
  --proprietary           No LICENSE file and no license section, for closed source apps
  --package-path <path>   Use a local glass-skeleton checkout instead of the released package
TEXT
    exit 1
}

[ $# -ge 2 ] || usage
name=$1
prefix=$2
shift 2
into=.
owner=$(git config user.name 2>/dev/null || echo "")
proprietary=0
package=""
while [ $# -gt 0 ]; do
    case $1 in
        --into) into=$2; shift ;;
        --owner) owner=$2; shift ;;
        --proprietary) proprietary=1 ;;
        --package-path) package=$2; shift ;;
        *) usage ;;
    esac
    shift
done

[[ $name =~ ^[A-Z][A-Za-z0-9]*$ ]] || { echo "Name must start with a capital letter and contain only letters and digits." >&2; exit 1; }
[[ $prefix =~ ^[a-z0-9-]+(\.[a-z0-9-]+)+$ ]] || { echo "Bundle prefix must look like com.example." >&2; exit 1; }

root=$(cd "$(dirname "$0")/.." && pwd)
target="$into/$(echo "$name" | tr '[:upper:]' '[:lower:]')"
[ -e "$target" ] && { echo "$target already exists." >&2; exit 1; }

lower=$(echo "$name" | tr '[:upper:]' '[:lower:]')
year=$(date +%Y)
mkdir -p "$into"
cp -R "$root/Template" "$target"

find "$target" -depth -name '*__APP__*' | while read -r path; do
    mv "$path" "$(dirname "$path")/$(basename "$path" | sed "s/__APP__/$name/g")"
done

export name lower prefix year owner
find "$target" -type f ! -name '*.png' -print0 | xargs -0 perl -pi -e 's/__APP__/$ENV{name}/g; s/__LOWER__/$ENV{lower}/g; s/__BUNDLE__/$ENV{prefix}/g; s/__YEAR__/$ENV{year}/g; s/__OWNER__/$ENV{owner}/g'

if [ -n "$package" ]; then
    export package
    perl -0pi -e 's|    url: https://github.com/SirOpolov/glass-skeleton\n    from: \S+|    path: $ENV{package}|' "$target/project.yml"
fi

if [ $proprietary = 1 ]; then
    rm "$target/LICENSE"
    perl -ni -e 'print unless /license-MIT/' "$target/README.md"
    perl -0pi -e 's/\n## License\n.*//s' "$target/README.md"
fi

echo "Created $target"
echo
echo "Next:"
echo "  cd $target"
echo "  git init && git add -A && git commit -m \"Start $name\""
echo "  xcodegen generate"
