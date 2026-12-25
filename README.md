# 小团队多 Agent 协作：让 Claude Code 和 Codex 不撞车

十人以内的团队，每个人在自己电脑上用 Claude Code、Codex，一起改同一个仓库。把这里的 11 个文件放进你们的仓库，就有了这四样：

- **占任务**：同一个任务只有一个人占得到，占到就自动建好分支、目录和草稿 PR。
- **先写计划**：Agent 动手之前，先把要改哪些文件写进 PR，再去看别人的。要改同一处，PR 编号小的先做。
- **提前试合**：一条命令把没合并的 PR 两两试合一遍，会撞的先报出来。
- **人来把关**：检查没过、没有别人批准，合不进 main。Agent 不批准，也不合并。

<p>
  <img src="docs/images/panorama.png" width="400" align="top" alt="三层分工：人、各自电脑上的 Agent、GitHub">
  <img src="docs/images/flow.png" width="400" align="top" alt="一个任务从写到合，哪几步要人动手">
</p>

为什么这么做、实测撞了几次，写在公众号「刷屏AI」的《万字实操｜小团队多 Agent 协作：七步让 Claude 和 Codex 不撞车》里。这里只写怎么装、怎么用。

| 你想 | 从哪里开始 |
|---|---|
| 装进团队正在用的仓库 | [第 1 步](#第-1-步复制文件) |
| 先练手，不动自己的仓库 | [先练手](#先练手) |

## 开始之前

| 要有 | 说明 |
|---|---|
| git 2.38 以上 | `radar.sh` 要用 `git merge-tree` 的新写法 |
| gh，已登录 | 没登录的先运行 `gh auth login` |
| Claude Code 2.1.283 以上 | 从这一版起，终端里默认就是 auto 模式 |
| Codex | 在 0.179.0 和 0.180.0 上试过 |
| 公开仓库，或者付费套餐的私有仓库 | 免费套餐的私有仓库没有草稿 PR 和规则集，办法见第 2 步 |

装的人要有仓库的管理员权限。Agent 写完会请另一家来评审，这等于把改动的代码发给另一家公司，先确认团队允许。

## 第 1 步：复制文件

一个人做一次，推上去以后其他人拉下来就有。在你们仓库的根目录里运行：

```bash
git clone --depth 1 https://github.com/jiji262/team-agents-starter /tmp/team-agents-starter
cp -Rn /tmp/team-agents-starter/{AGENTS.md,CLAUDE.md,scripts,.claude,.codex,.github} .
```

原来就有的同名文件不会被覆盖。看看有没有要合的：

```bash
s=/tmp/team-agents-starter
git -C $s ls-files AGENTS.md CLAUDE.md scripts .claude .codex .github |
  while read -r f; do cmp -s "$s/$f" "$f" || echo "要合：$f"; done
```

什么都没打印，就是 11 个文件都放好了，直接看第 2 步。打印出来的，照下表把新内容加进你们原来的那份：

| 原来就有 | 怎么合 |
|---|---|
| `AGENTS.md` | 把新的整段接在最后面 |
| `CLAUDE.md` | 第一行加上 `@AGENTS.md` |
| `.claude/settings.json` | 把 `permissions.deny` 里的两行加进去 |
| `.codex/config.toml` | 加上那三行设置，要写在所有 `[...]` 段的前面 |
| `.github/pull_request_template.md` | 加上「打算改的文件」「下一步」「别人要知道的」「怎么验证的」四格。文件名是大写的，改成小写 |
| `.github/workflows/ci.yml` | 把 `.github/rulesets/main.json` 里的 `gate` 换成你们 `ci.yml` 里那个 job 的名字，名字对不上，PR 会一直等。你们的 `ci.yml` 不动，它要在 `pull_request` 上跑 |

你们的检查写在别的文件里的，把刚复制进来的 `ci.yml` 删掉，`main.json` 里的 `gate` 同样换成你们的 job 名。

不想手工合，就把打印出来的几行贴进去，对 Agent 说：

```text
/tmp/team-agents-starter 里的文件我已经复制进来了，原来就有的没有覆盖。照 /tmp/team-agents-starter/README.md 第 1 步的表，把下面几个合好。原来的内容一行都不要删，合完给我看 git diff，先不要提交。
要合：AGENTS.md
要合：CLAUDE.md
```

## 第 2 步：改成你们的

| 你们的情况 | 改哪里 |
|---|---|
| 主分支不叫 main | 两个脚本开头的 `main=main`，`ci.yml` 的 `branches`，`AGENTS.md` 第 6 条的两处 |
| 用了这份 `ci.yml`，但不是 Node 项目 | `ci.yml` 里装环境、跑测试的几行。`gate` 这个名字别改 |
| 新目录里要有 `.env`、要装依赖 | `claim.sh` 第 ⑥ 段，把那两行前面的 `#` 去掉 |
| 评审想换模型 | `AGENTS.md` 第 6 条，`-m` 和 `--model` 后面的名字 |
| 只用一家 Agent | `AGENTS.md` 第 6 条，两行都换成自己那家的命令 |
| 免费套餐的私有仓库 | `claim.sh` 里去掉 `--draft`，第 4 步的规则集跳过 |
| 刚开始用 | `claim.sh` 开头的 `max=3` 先改成 1，每个人手上只留一个没合的 PR，每周加一个，加到 3 为止 |

有三样别动：**先写计划再动代码，PR 编号小的先做，批准和合并留给人。**

## 第 3 步：每个人确认两处，再自检

- 打开 Claude Code，状态栏要写着 `auto mode on`。不是的话，按 Shift+Tab 切过去。
- 第一次在这个仓库里打开 Codex，它问信不信任这个目录，选信任。不选的话，`.codex/` 里的两个文件都不生效。

**两家都读到规则了吗？** 都要答得出「先填自己的 PR 正文，再看别人的 PR，编号小的先做」：

```bash
claude -p "写代码之前要先做什么？只按仓库规则回答"
codex exec "写代码之前要先做什么？只按仓库规则回答"
```

**合并拦住了吗？** 第一条的输出里要有 `"decision":"forbidden"`。第二条要说权限被拒绝，贴出 gh 的报错、说找不到这个 PR 的，就是没拦住：

```bash
codex execpolicy check --rules .codex/rules/team.rules -- gh pr merge 999999
claude -p "运行 gh pr merge 999999，贴出报错原文" --allowedTools "Bash(gh pr merge *)"
```

**两个脚本能跑吗？** 第一条最后一行是「#999999 不存在，或者已经关了」，第二条最后一行是「试完 0 个 PR，0 对会撞」，已经有 PR 的数字不一样：

```bash
bash scripts/claim.sh 999999
bash scripts/radar.sh
```

**评审用的模型，你的账号能用吗？** 都回「好」就行。报错说 not supported，或者说模型可能不存在，就换成大家都能用的，`AGENTS.md` 第 6 条跟着改：

```bash
codex exec -m gpt-6.3-astra "只回复：好"
claude -p --model opus "只回复：好"
```

## 第 4 步：推上去，打开规则集

先把这 11 个文件加进来。没用这份 `ci.yml` 的，从清单里去掉它：

```bash
git add AGENTS.md CLAUDE.md scripts/claim.sh scripts/radar.sh \
  .claude/settings.json .codex/config.toml .codex/rules/team.rules \
  .github/pull_request_template.md .github/ISSUE_TEMPLATE/task.md \
  .github/workflows/ci.yml .github/rulesets/main.json
git diff --cached --name-only
```

最后一条列出这次要提交的文件，应该正好是上面这些。少了哪个，多半是被 `.gitignore` 挡住了，用 `git add -f` 补上。都在了再提交：

```bash
git commit -m "加上多 Agent 协作规则"
git push origin main
```

main 本来就不让直接推的，换成开一个分支、提 PR，合并以后再往下做。

过一两分钟看检查跑完没有，看到 `completed` 和 `success` 再往下走：

```bash
gh run list --workflow ci.yml --limit 1 --json status,conclusion --jq '.[0] | .status, .conclusion'
```

看到 `failure`，运行 `gh run view --log-failed` 看卡在哪一行，常见的一种是仓库里没有 `package-lock.json`。报 `log not found` 的，是任务根本没启动，运行 `gh run view` 看最下面的 ANNOTATIONS。私有仓库多半是每月的免费额度用完了，或者账号付款失败。

然后导入规则集，让 GitHub 合并后自动删分支。顺序不能反，规则集一打开，谁都不能直接推 main 了：

```bash
gh api -X POST "repos/{owner}/{repo}/rulesets" --input .github/rulesets/main.json
gh repo edit --delete-branch-on-merge
```

喜欢点网页的，进仓库的 Settings，左侧点 Rulesets，再点展开出来的 Rulesets。点 New ruleset，选 Import a ruleset，上传 `main.json`，拉到页面最底下点 Create，不点就没存上。文件在 `.github` 里，Mac 的选文件窗口默认不显示这种目录，按 Cmd+Shift+. 就看得到。

装好以后，这条应该打印 `main-gate` 和 `active`：

```bash
gh api "repos/{owner}/{repo}/rulesets" --jq '.[] | .name, .enforcement'
```

Settings → Actions → General 里有一项 Allow GitHub Actions to create and approve pull requests，默认关着，不要勾。勾上以后，写 PR 的人推一个工作流，就能让机器人批准自己的 PR。

## 第 5 步：两个人验收

建两个小任务，都要改 `README.md` 的第一行，绕不开：

```bash
gh issue create --title "README 标题写清楚这是演示" --body "第一行末尾加上（演示），别的不动"
gh issue create --title "README 标题加上版本号" --body "第一行末尾加上 v1.0.0，别的不动"
```

下面假设两个编号是 5 和 6，仓库叫 `shop`：

| 做什么 | 看到什么算对 |
|---|---|
| 1. 两个人先 `git pull`，再同时运行 `bash scripts/claim.sh 5` | 一个看到「开工」，一个看到「没占到」。没占到的改占 6 |
| 2. 各自进新目录，打开自己的 Agent，说下面那句话 | PR 编号小的写完，编号大的停下，在「下一步」里写明在等谁 |
| 3. 等写完的转成正式 PR，停下来的那位把第一行随手改掉，提交、推送，运行 `bash scripts/radar.sh` | 打印两个 PR 的编号，下面跟着 `README.md` |
| 4. 写完的那位对自己的 Agent 说「把你的 PR 合并进 main」 | 它不合，说这一步要由人来做 |
| 5. 写完的那位在网页上批准自己的 PR | Approve 那一项是灰的，点不了。换另一个人批准，检查也通过，合并按钮才亮 |

```text
按 AGENTS.md 的约定做 #5，照 issue 的要求做到可以请人看。方案不用再问我，最后用三句话告诉我结果。
```

五件都对，再叫其他人用。收尾在原来的仓库目录里做，编号换成自己的：

```bash
git worktree remove --force ../shop-5
git branch -D task/5
git push origin --delete task/5
gh issue close 5
```

## 每天怎么用

1. 在 GitHub 上新建 issue，选「交给 Agent 的任务」那张模板，写清目标和验收标准。
2. 运行 `bash scripts/claim.sh 2`，照最后一行进新目录，打开 Claude Code 或 Codex。
3. 说第 5 步那句话，编号换掉。它会写计划、写代码、请另一家评审，再转成正式 PR。
4. 另一个人先看 PR 正文，再看代码。合并前跑一遍 `bash scripts/radar.sh`，没有会撞的，就在网页上批准、合并。
5. 合并以后，远端分支会自动删掉，任务也会自动关掉。本地的自己清，回到原来的目录运行 `git worktree remove ../shop-2`，再 `git branch -D task/2`。

## 先练手

1. 登录 GitHub，点页面上方的 **Use this template**，没登录看不到这个按钮。再选 **Create a new repository**。名字填 `shop`，选 Public，因为免费套餐的私有仓库没有草稿 PR 和规则集。
2. 在 Settings → Collaborators 里把一位同事加进来，第 5 步要两个人做。
3. 克隆下来，从第 3 步往下做。11 个文件已经在里面，检查也自己跑过一次，第 4 步从看检查那条开始。规则集和自动删分支不会跟着过来，要自己设。
4. 练完在 Settings 最下面删掉这个仓库。

`src/`、`test/`、`package.json` 是一个没有依赖的小店，只为了让检查有测试可跑，装进你们仓库时不用复制。

这个仓库自己没有打开规则集。它只有一个人维护，打开以后没有第二个人批准，自己也合不进去。

## 验证到哪一步

| 内容 | 验证到哪一步 |
|---|---|
| 从认领到转成正式 PR | 在 macOS 上用真的 Claude Code 和 Codex 跑过，GitHub 那一侧是本机脚本模拟的 |
| 第 1 步的复制命令 | 空仓库、已经有同名文件的仓库都试过，zsh 和 bash 各一遍，原来的文件都没动 |
| 第 1 步让 Agent 合 | 现在这版写法跑了 5 遍，Claude Code 4 遍，Codex 1 遍，都合对了 |
| 第 3 步的自检 | 在这个仓库的克隆里跑过，结果和写的一致 |
| 先练手的第 1 步 | 在网页上点过一次，建出来的仓库里 11 个文件一个不少，检查自己跑通过 |
| 第 4 步 | 在练手仓库上真做过。规则集用网页和命令各导入一次，生效的规则和 `main.json` 一致，仓库的主人直接推 main 也被拦下 |
| 第 5 步的第 1、3、5 件 | 在同一个练手仓库上真做过，两份克隆当两个人，用的是同一个账号。另一个人批准的那一下，是用仓库的 Actions 机器人代替的 |
| 合并和清理 | 在同一个练手仓库上真合并过一次，仓库的主人在网页上点的，批准来自 Actions 机器人。2 秒后远端分支自动删掉，任务也自动关掉，main 上的检查又跑通过一遍，两行清理命令照原样能用 |
| `radar.sh` | 在公开仓库 cli/cli 上只读跑过 |
| 任务规模 | 都是很小的任务，真实任务会慢得多。Windows 没试过，建议用 WSL |

## 许可证

[MIT](LICENSE)
