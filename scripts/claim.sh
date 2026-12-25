#!/usr/bin/env bash
# 认领一个任务
# 用法：bash scripts/claim.sh 2

main=main  # 主分支不叫 main 就改这里
max=3      # 每人最多几个没合的 PR

n=${1:?后面要写任务编号}
branch=task/$n

# ① 手上没合的太多，先不开新的
open=$(gh pr list --author @me \
  --json number --jq length) || exit 1
if [ "$open" -ge "$max" ]; then
  echo "你有 $open 个没合的 PR，先收尾"
  exit 1
fi

# ② 新目录放在仓库旁边，如 ../shop-2
cd "$(git rev-parse \
  --path-format=absolute \
  --git-common-dir)/.." || exit 1
dir=$PWD-$n
if [ -e "$dir" ] ||
  git show-ref -q "heads/$branch"
then
  echo "本机还留着 #${n}，先清掉"
  exit 1
fi

# ③ 任务还开着才接
title=$(gh issue view "$n" \
  --json state,title --jq \
  'select(.state=="OPEN").title')
if [ -z "$title" ]; then
  echo "#$n 不存在，或者已经关了"
  exit 1
fi

# ④ 抢占：同名分支，远端只收第一个
git fetch -q origin "$main" || exit 1
mark=$(git commit-tree \
  "origin/$main^{tree}" \
  -p "origin/$main" \
  -m "认领 #$n $RANDOM$RANDOM")
ref=refs/heads/$branch
# 冒号后面留空：远端没有才推得上去
if ! git push -q origin "$mark:$ref" \
  --force-with-lease="$ref:"
then
  echo "没占到 #${n}，多半有人在做"
  exit 1
fi

# ⑤ 建目录，开草稿 PR，正文用模板
tpl=.github/pull_request_template.md
if ! git worktree add -q \
    "$dir" "$branch" ||
  ! cd "$dir" ||
  ! gh pr create --draft \
    --base "$main" --head "$branch" \
    --title "$title" \
    --body "Closes #$n

$(cat $tpl)"
then
  echo "占到了，但没建完，看上面报错"
  exit 1
fi

# ⑥ 新目录没有依赖和 .env，按需打开
# cp "$OLDPWD/.env" .
# npm ci

echo "开工：cd $dir"
