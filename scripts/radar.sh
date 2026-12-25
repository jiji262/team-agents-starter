#!/usr/bin/env bash
# 把没合并的 PR 两两试合一遍
# 用法：bash scripts/radar.sh

main=main  # 主分支不叫 main 就改这里

# 试合两个版本，不碰你的文件
# 合不上就返回非 0，并列出冲突的文件
try() {
  git merge-tree --write-tree \
    --name-only --no-messages "$1" "$2"
}
if ! try HEAD HEAD >/dev/null; then
  echo "git 要 2.38 以上"
  exit 1
fi

# ① 取回主分支和所有没合并的 PR
prs=$(gh pr list --base "$main" \
  --limit 200 --json number \
  --jq '.[].number') || exit 1
refs=("$main")
for n in $prs; do
  refs+=("+pull/$n/head:refs/radar/$n")
done
git fetch -q origin "${refs[@]}" ||
  exit 1

# ② 先逐个和主分支试合
ok=()
for n in $prs; do
  if tree=$(try "origin/$main" \
    "refs/radar/$n")
  then
    # 假设合了它，主分支会变成 next
    next=$(git commit-tree "$tree" \
      -p "origin/$main" -m "#$n")
    ok+=("$n $next")
  else
    echo "#$n 和 $main 冲突，先更新它"
  fi
done

# ③ 再两两试合：先合 a，b 还能合吗
hit=0
for a in "${ok[@]}"; do
  for b in "${ok[@]}"; do
    x=${a% *} y=${b% *}
    [ "$x" -lt "$y" ] || continue
    files=$(try "${a#* }" \
      "refs/radar/$y") && continue
    hit=$((hit + 1))
    echo "#$x 和 #$y 会撞："
    echo "$files" | sed '1d; s/^/    /'
  done
done
echo "试完 ${#ok[@]} 个 PR，$hit 对会撞"
