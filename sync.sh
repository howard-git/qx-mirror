#!/bin/bash
# 按「名字」找回上游文件，写到固定 out/<稳定名>；上游改路径/改大小写/改分支都不怕。
# manifest: 稳定名 | 仓库 | 匹配正则 [| 指定分支]   （不指定分支则依次试 HEAD/main/master）
set -u
HERE=$(cd "$(dirname "$0")" && pwd); OUT="$HERE/out"
mkdir -p "$OUT"; : > "$OUT/INDEX.md"; : > "$OUT/FAILS.txt"
MAN="${1:-$HERE/sources.list}"
ok=0; bad=0
while IFS='|' read -r name repo pat branch _; do
  name=$(echo "$name"|xargs); repo=$(echo "$repo"|xargs); pat=$(echo "$pat"|xargs); branch=$(echo "${branch:-}"|xargs)
  [ -z "$name" ] && continue; case "$name" in \#*) continue;; esac
  cands=(); [ -n "$branch" ] && cands+=("$branch")
  d=$(mktemp -d)
  def=$(git ls-remote --symref "https://github.com/$repo" HEAD 2>/dev/null | awk '/ref:/{sub("refs/heads/","",$2);print $2;exit}')
  [ -n "$def" ] && cands+=("$def"); cands+=(main master)
  found=""; usedbr=""; sha=""
  for br in "${cands[@]}"; do
    git clone -q --depth 1 --filter=blob:none --no-checkout --branch "$br" "https://github.com/$repo" "$d/r" 2>/dev/null || continue
    p=$(git -C "$d/r" ls-tree -r --name-only HEAD | grep -iE "$pat" | awk '{print length($0)"\t"$0}' | sort -n | head -1 | cut -f2-)
    if [ -n "$p" ]; then found="$p"; usedbr="$br"; sha=$(git -C "$d/r" rev-parse HEAD); break; fi
    rm -rf "$d/r"
  done
  rm -rf "$d"
  if [ -z "$found" ]; then
    bad=$((bad+1)); echo "MISS $name  (在 $repo 的 ${cands[*]} 里都找不到 /$pat/)"; echo "$name" >> "$OUT/FAILS.txt"
    echo "| $name | ⚠ 上游已删/换库，保留上一版 |" >> "$OUT/INDEX.md"; continue
  fi
  if curl -sfL --max-time 25 "https://raw.githubusercontent.com/$repo/$sha/$found" -o "$OUT/$name"; then
    ok=$((ok+1)); sz=$(wc -c < "$OUT/$name")
    echo "OK   $name  ($sz B)  <- $repo @$usedbr : $found  [${sha:0:7}]"
    echo "| $name | [$found](https://raw.githubusercontent.com/$repo/$usedbr/$found) | $usedbr | ${sha:0:7} | $sz B |" >> "$OUT/INDEX.md"
  else bad=$((bad+1)); echo "MISS $name (下载失败 $found)"; echo "$name" >> "$OUT/FAILS.txt"; rm -f "$OUT/$name"; fi
done < "$MAN"
echo "==== OK:$ok  MISS:$bad ===="
