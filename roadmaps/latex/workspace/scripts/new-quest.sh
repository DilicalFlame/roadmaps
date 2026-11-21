#!/bin/sh
# Start a quest from the template: scripts/new-quest.sh <track> <quest-id>
set -eu
[ $# -eq 2 ] || { echo "usage: $0 <track> <quest-id>" >&2; exit 2; }
dir="quests/$1/$2"
[ -e "$dir" ] && { echo "$dir already exists" >&2; exit 1; }
mkdir -p "$dir"
sed "s/QUEST-ID/$2/" templates/quest/main.tex > "$dir/main.tex"
echo "created $dir/main.tex"
