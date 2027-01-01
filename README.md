# Yōmu Termux 星云终端 · OTA 分发仓 / OTA Distribution

🪐🎀 星球是秩序，星云是浪漫，克苏鲁是深渊。

这是 Yōmu Termux「星云终端」的公开 OTA 分发仓库，只放分发物：安装器脚本、OTA manifest 与本说明。不含任何密钥、token 或私人信息。

This is the public OTA distribution repository for the Yōmu Termux "Nebula Terminal". It contains only distribution artifacts: the installer script, the OTA manifest, and this README. No keys, tokens, or private information.

## v11.2.0 自动滚动与长任务熔断版 / Auto-Scroll & Long-Task Budget · Latest

真机 aider python3.12 干等 510 秒、界面不自动下滚根治：心跳直写 /dev/tty 单行原地刷新（不再经 tee 管道每 30 秒堆行）、阶段转场自动下滚；单组件 180 秒封顶熔断；python3.12 候选预检快速失败。Fixes the 510s aider wait and non-scrolling UI: heartbeat writes directly to /dev/tty in-place, per-component 180s budget cap, python3.12 candidate precheck.

## v11.1.0 失败清单清零版 / Failure-List Zeroing

真机失败单根治：镜像可达却误判离线跳过全部包组（主源优先单独验证 120 秒、成功补副源、部分成功纠偏、最多试 4 源、判离线前 DNS/直连/代理诊断）；Alpine/Debian 残破 rootfs 自动重置+ELF 解释器校验；aider 新增 python3.12 原生 venv 路径；字体镜像轮换；失败清单去重。Fixes false-offline misjudgment, broken proot rootfs, aider and font paths, and failure-list duplication.

## v11.0.0 前十抄烂版 / Top-10 Five-Dimension Parity

怼着社区 1-10 名抄烂：Oh My Zsh/Starship/Powerlevel10k/Zinit/Prezto/Antigen/Zplug/Fish（只学设计）/Oh My Fish/gum，五维拉满，新增中文命令前十对照/前十体检。真机修复 /proc/loadavg Permission denied 刷屏（探一次静默降级）与字体下载卡死（查询 25 秒封顶、镜像轮换熔断）。Top-10 parity; fixes loadavg spam and font hang. Design-level borrowing, first-party original, license compliant.

## v10.0.0 前三抄烂版 / Top-3 Five-Dimension Parity

怼着社区前三 Oh My Zsh(MIT)/Starship(ISC)/Powerlevel10k(MIT) 五维抄烂：自检（前三体检 doctor+timings+explain 合并、启动剖析）、功能（插件/主题/别名包/预设/模块/向导）、美化（主题图库、即时/瞬时提示符、模块化首页、五神仪式）、架构（执行层/状态机/模块注册表/层分离）、底层（即时提示符/compinit 缓存/懒加载/缓存管理/并行选源）。新增中文命令五维对照/前三体检/启动剖析/缓存管理/模块清单。设计借鉴第一方原创，许可证合规。Five-dimension parity with the community top three; design-level borrowing only, first-party original, license compliant.

## v9.5.1 递归根治版 / Recursion Root-Cause Fix

真机 shell level (1000) 实锤：自引用别名 grep/df/du/free/cat 被生成成 ~/.local/bin wrapper，安装器调用 grep 无限递归。根治：启动摘除 PATH 中 ~/.local/bin、SHLVL>50 守卫、wrapper 黑名单+历史遮蔽清理、自检新增递归深度/遮蔽扫描/阶段耗时预算。Self-referential alias wrappers caused infinite recursion; installer now strips ~/.local/bin from PATH, guards SHLVL, blacklists shadow wrappers, and self-check covers recursion depth and stage budgets.

## v9.5.0 并行选源·自检天花板版 / Parallel Mirrors + Doctor Self-Check

选源并行化根治真机超 100 秒：13 镜像并发测速选最快，总时限 15 秒封顶，最多试 2 源（每源 30 秒），全程预算 75 秒。自检抄大佬 doctor（Homebrew doctor/Oh My Zsh doctor/Starship timings/apt 诊断）：环境诊断、并行镜像探测、选源预算自动纠偏、性能剖析、定位建议。Parallel probing of all 13 mirrors (15s cap, 75s total budget) and doctor-grade self-check with environment diagnosis, budget auto-correction, timing profile and suggestions.

## v9.4.0 运行时自检版 / Runtime Self-Check

安装器自带自检：启动全检十项（终端宽度/tty/储存多路/大陆镜像可达/锁残留/孤儿进程/dpkg 状态/配置完整性/脚本语法/版本一致），异常自动修复（失效锁回收/.zshenv PATH 补齐/dpkg 半配置修复）或降级（窄屏短文案/非 tty 关仪式/离线继续/储存守卫），绝不整停；阶段间轻检一行汇总；中文命令「安装器自检」随时可跑，结果落盘 selfcheck-latest.txt。Runtime self-check: 10-point startup check, auto-repair or degradation, per-stage light checks, 安装器自检 anytime, results persisted.

## v9.3.0 全安装器彻查版 / Full Installer Deep Audit

全安装器逐段审计同类缺陷全量修复：日志尾行 41 处、离线总闸、换源/逐包预算、全量升级免白等修复、心跳仪表盘免 fork、窄屏短行、日志轮转、.zshrc 原子写入、内嵌助手 stdin /dev/null+递归杀树、rootfs 路径穿越守卫、全域超时。Full-installer deep audit: log tail everywhere, offline gate, retry budgets, fork-free heartbeat, atomic config writes, stdin/kill-tree fixes in embedded helpers, traversal guard, timeouts everywhere. Verified at 40 columns.

## v9.2.1 备份与更新源彻查版 / Backup & Mirror Deep Audit

逐行彻查备份与更新源：stdin /dev/null 防 SIGTTIN 挂起、超时递归杀进程树防孤儿 apt 占锁、日志只回显尾行、引号错配修复、心跳免 fork；备份 120 秒总时限诚实计数；选源探 InRelease、有可达不试不可达、总预算 240 秒、不重复更新索引。Deep audit of backup and mirror stages: no tty hang, no orphan apt lock, log tail only, 120s backup deadline, 240s mirror budget.

## v9.2.0 窄屏防刷屏版 / Narrow-Screen Anti-Spam

真机 0 分根治：心跳文案超竖屏宽度折行使回车失效、0.25 秒高频帧、看门狗第二输出源交错、每帧读储存，导致备份/更新源无限刷屏、OTA 失败、系统卡顿。根治：动态宽度截断（中文/emoji 双宽，绝不折行）、2 秒节流+负载守护、唯一输出源（owner 在位看门狗静默）、极短单行进度。40 列模拟零折行零刷屏。Heartbeat truncated to terminal width, 2s throttled single-source rendering with load guard; zero wrap/spam at 40 columns.

## v9.1.3 仪式心跳版 / Ritual Heartbeat

看门狗刷屏毁仪式感根治：心跳单行原地星轨呼吸不换行、转场平滑渐入、备份 n/总数进度条+增量跳过未变化文件，防卡死保留。Single-line breathing heartbeat, smooth transitions, incremental backup with progress bar.

## v9.1.2 序言直达防卡死版 / Preface-To-Step-1 Anti-Freeze

真机 v9.1.1 储存已修复但序言后仍卡住：默认关闭开场读键等待，动画纯定时播放（仅 YOMU_RITUAL_KEY_SKIP=1 才读键且硬截止），序言后 1 秒内必进第 1 步；全阶段看门狗每 8 秒可见心跳报当前阶段。No key-read wait by default; step 1 within 1s after preface; 8s watchdog heartbeat across every stage.

## v9.1.1 剩余储存多路读取版 / Storage Multi-Path Read

真机 df 超时只显示未知，根治五路读取任一成功显示真实数值、全失败才未知：stat -f → python os.statvfs → df 不同路径 → /proc/mounts 挂载点 stat → termux-info，每路 1 秒封顶、正值才缓存。备份后心跳熔断复核。Five-path free-space read; real value unless every path fails.

## v9.1.0 架构重构版 / Architecture Refactor

换架构：统一执行层 yomu_run（超时熔断+可见心跳+日志+失败隔离唯一入口）、阶段状态机、模块注册表、包安装层与配置生成层分离；裸命令审计全收口不许裸奔。功能美化仪式零回归，老版本直跳。Architecture refactor: unified execution layer, stage state machine, module registry, package/config separation; no bare long commands.

## v9.0.2 全程心跳版 / Full-Process Heartbeat Release

根治真机 v9.0.1 备份完成 2% 后完全不动：备份后轮转删除、选源探测、pkg 等待静默无可见心跳。全程可见心跳每 5 秒换行刷新已用时与当前动作；备份逐文件进度；轮转删除 120 秒熔断；选源每源 4 秒/整体 60 秒封顶、pkg update 45 秒熔断；网络全挂离线继续配置不整停。Fixes the post-backup freeze at 2%: visible heartbeat every 5s, per-file backup progress, capped mirror probing, offline-continue mode.

## v9.0.1 防卡死版 / Anti-Hang Release

根治真机 v9.0.0 卡在仪式序言后：仪表盘裸 df 无超时。df 硬超时+缓存、开场动画封顶、序言后立即进度心跳、全程阶段心跳与默认熔断、Ctrl+C 续跑；发布前全量检查逐项验证。Fixes the post-preface freeze: df hard timeout + cache, capped opening, immediate progress heartbeat, per-stage heartbeat and default fuse, Ctrl+C resume; full pre-release checks.

## v9.0.0 正式版 / Formal Release

功能美化双拉满：折腾圈各中心与全部菜单统一星云仪式版式（星轨边框/守护轮换/蓝紫粉渐变/蝴蝶结巨眼/加载仪式/成功失败反馈），主题四预设全覆盖+TUI 主题同步，底层/防烧屏/细节三核查，已知边界诚实清单，老版本直跳。Function and beauty both maxed: unified nebula ritual layout across every center and menu, four themes with TUI sync, triple audit (underlayer/burn-in/details), honest limits, old-version jump.

## v8.9.0 全折腾圈版 / Full Tinkering Edition

梦回当年：安卓折腾大类 Termux 全量落地，统一「折腾圈」菜单（服务器全家桶/下载/同步备份/RSS/笔记知识库/代码/模拟器/AI/网络/文件/密码/自动化/相册备份/智能家居/传感器/离线阅读/音乐库），逐类对照社区前三吸收（许可证合规），「折腾体检」实测、「安卓边界」诚实标注系统层。Every tinkering category Termux can do, benchmarked per-category against its community top 3, license-compliant, with honest system-layer boundaries.

## v8.8.0 细节超越版 / Detail-Surpassing Edition

对标前三逐项超越一档：启动测速、懒加载管理、fzf-tab 式补全预览、tmux 会话进程保存恢复、git delta 并排 diff 主题、命令打错中文友好提示、配置迁移检查、深度诊断。跨版本直跳加固：老版本直跳兼容、老配置保留、安装中断检查点幂等续跑、失败清单跨版本保留。One notch beyond the top-3 benchmark per item, with cross-version jump hardening for old installs.

## v8.7.0 社区前三对标版 / Community Top-3 Benchmark Edition

怼着社区第一第二第三吸收：① Oh My Zsh 约191.9k★(MIT) ② Starship 约61.5k★(ISC) ③ Powerlevel10k 约55.5k★(MIT)，Termux 专属 termux-style/termux-ohmyzsh(GPL只学设计)/T-Header。落地插件管理、提示符主题图库、别名包、框架体检、星舰预设、提示符解释/耗时/模块开关、配置向导、即时/瞬时提示符、目录缩写、配色/字体图库、横幅定制。Head-on absorption from the community top 3, license-compliant.

## v8.6.0 天花板全吸收版 / Ceiling Full-Absorption Edition

功能美化双抄：提示符分段、补全菜单、历史、智能跳转、fzf 预览、Git 状态、TUI 总菜单、快捷键、会话恢复、缩写、direnv 全量落地；美化主题一键同步全终端四主题、动画节奏四档。许可证合规，下一轮清单诚实保留。Features and beautification both absorbed; one-command theme sync; license-compliant with an honest next-round list.

## v8.5.0 基础审计版 / Basics Audit Edition

对照社区刚需清单逐项审计，新增「基础审计」实测齐全/待补/缺失；补齐额外按键三档、中文输入排查、剪贴板读写、解压/压缩、包管理、环境变量、别名管理、进程管理、定时任务、字体切换、配色四预设、Git菜单。许可证合规借鉴天花板：GPL 项目只学设计零拷贝，MIT/ISC 借鉴做法第一方原创。Item-by-item essentials audit with a real 基础审计 self-test; filled gaps across extra keys, Chinese input, clipboard, archives, packages, env vars, aliases, processes, cron, fonts, colors and Git. License-compliant: GPL projects design-only, MIT/ISC practices reimplemented first-party.

## v8.4.2 首页防卡死版 / Home Anti-Hang Edition

真机反馈重开后首页只有星轨边框、其余空白无提示符根治：每模块子进程看门狗（单模块 800ms、系统卡 1000ms，超时跳过降级）、整体 2 秒预算出提示符、模块配置校验回退、绝不空白页、动画非阻塞读键、系统卡命令逐个超时、启动自检日志。Root-caused the blank home screen after restart: per-module watchdog (800ms/1000ms caps, timeout skips gracefully), overall 2-second prompt budget, config validation fallback, never a blank page, non-blocking animation keys, per-command timeouts, startup self-check log.

## v8.4.0 线描模块版 / Line-Art Modular Edition

审美裁决落地：主视觉默认线描精致版（精细描线星云/巨眼/星球/蝴蝶结、蓝紫粉渐变、留白呼吸），真彩色块可选，「首页模式 线描/真彩」切换；双模式各自拉满（真彩主图 1080x630 高精重绘、chafa quad 符号集、守护双备）。首页完整模块化：七模块可开关/换样式/调顺序，「首页模块」中文菜单管理，配置持久化升级保留。Aesthetic verdict landed: refined line-art hero by default, truecolor blocks optional via 首页模式; both modes maxed (hi-res redraw, quad symbols). Fully modular home with toggle/restyle/reorder via 首页模块 menu, config persists across upgrades.

## v8.3.2 五项根治版 / Five-Fix Edition

真机五项反馈根治：OTA 清单缓存穿透+GitHub API 兜底（不再误报最新，显示源上版本与抓取时间）；守护小图/内部读文件改 _yomu_cat 绝对路径绕开 cat=bat 别名（无 File 头行号）；运行时间多路解析不假 0；局域网私网优选排除代理接口；中文命令全量 ~/.local/bin wrapper，非交互 shell 可调用。Five real-device fixes: OTA manifest cache-busting with GitHub API fallback; absolute-path cat bypassing the bat alias; multi-path uptime without fake zeros; LAN private-IP preference excluding proxy interfaces; all Chinese commands as ~/.local/bin wrappers callable non-interactively.

## v8.3.1 细节拉满版 / Detail-Maxed Edition

字符终端细节上限（不走 X11）：主视觉精修重绘（星云层次、星球光晕星环云带、蝴蝶结蕾丝、巨眼虹膜纤维血丝双高光、触手吸盘、十字星芒），chafa 参数调优（block+border+half、din99d、ordered 抖动）；开场八帧动画约 1.2 秒可跳过可关，铭文逐字、星轨双线边框流动一轮后静止；字标逐段六色流光、系统卡图标对齐、键帽式快捷、提醒徽章化、五神守护小图精修+低语文案；提示符星球/巨眼状态符。数据真实、不破版、不闪不跳、缓存启动快零回归。Detail-maxed within the character terminal (no X11): refined hero art, tuned chafa rendering, eight-frame opening, typewriter inscription, double orbit borders, six-color flowing wordmark, icon-aligned system card, keycap shortcuts, badge alerts, refined guardian thumbnails with whispers; zero regression.

## v8.3.0 深渊真彩版 / Abyss Truecolor Edition

首页仪式做满（字符终端物理上限）：原创程序化真彩主视觉（蓝紫粉星云、星球光晕星环、蝴蝶结、巨眼、触手）base64 内嵌，chafa 半块真彩渲染+缓存，宽度自适应不破版；开场星云汇聚、巨眼睁开四帧动画约 0.9 秒可跳过可关；字标流光、五神守护真彩小图按日轮换；chafa 不可用自动回退线框画，系统卡真实数据与既有修复零回归。Home ritual maxed: original procedural truecolor hero art embedded base64, chafa half-block rendering with cache, four-frame eye-opening opening, flowing wordmark, daily guardian thumbnails, graceful line-art fallback, zero regression.

## v8.2.4 硬链接根治版 / Hardlink-Fix Edition

Debian/Alpine/aider + 首页数据真机根治：安卓不许硬链接导致 tar 解包 rootfs 整包失败，改两遍法（硬链接成员排除解包后逐个复制成独立副本）；Debian/Alpine 共用大陆 lxc 镜像（清华主南大备，SHA256SUMS 校验）+ 无硬链接解包 + proot 直登验证；安装与补回顺序 Alpine→aider→Debian，aider 走 Alpine Python 3.12+uv 立即落地；首页储存/电池/局域网/运行时间多路解析兜底不再假 0/未知，守护文案完整。Real-device fixes: two-pass hardlink-free rootfs extraction for Android's no-hardlink filesystem; Debian/Alpine share mainland lxc mirrors with checksum verification and direct-login checks; Alpine-first order so aider lands on Python 3.12 immediately; home storage/battery/LAN/uptime multi-path parsing with no fake zeros.

## v8.2.3 待机安稳版 / Calm-Standby Edition

三修合一（真机反馈根治）：待机跳闪根治（增量重绘、安稳场景默认轮换、calm=1 安稳模式、旧配置迁移全覆盖）；Debian/aider 根治（补 PD_OVERRIDE_TARBALL_SHA256、大陆 lxc 镜像+gh-proxy 加速源、手动解包 proot 直登兜底、aider Alpine 第三路径、失败清单内嵌真实尾行+「导出诊断」）；首页仪式重做（原创星云主视觉、五神按日守护、时段问候、单栏系统卡零折行、真实剩余储存、四档宽度自适应）。Three real-device fixes: standby flicker eliminated (incremental redraw, calm scenes/mode, full config migration); Debian/aider fixed (tarball SHA override, mainland mirrors, direct-login fallback, Alpine aider path, embedded error tails); home-screen ritual rebuilt (original nebula artwork, daily guardian, single-column card, zero wrapping at four widths).

## v8.2.2 选源熔断版 / Mirror-Fuse Edition

真机卡死紧急修复：测速改测 Packages.gz 索引实际拉取；每源心跳守护+90 秒超时自动换源；apt 持久超时配置（15 秒/重试 1 次）全链路生效；所有长耗时网络步骤心跳+熔断（预检升级/包组安装/补回换源/Debian 下载/酒馆 git·npm/插件/aider/OTA·模型下载/网络诊断），git 低速判死，画面绝不静止挂死。Real-device freeze hotfix: probing fetches the actual Packages.gz index; per-mirror heartbeat with 90s auto-switch; persistent apt timeouts across installer/repair/upgrade/modules; heartbeat+fuse on every long network step with global git low-speed kill — the screen never hangs silently.

## v8.2.1 三顽固根治版 / Three-Stubborn-Failures Edition

dnsmasq 查实只在 root-repo 不在主源：安装/补回自动启用 root-repo（无 root 高端口可用，53/DHCP 需 root）。Debian 改走大陆 lxc-images 镜像 rootfs（清华主、南大备，SHA256SUMS 校验），官方 GitHub 兜底。aider 双路径（Debian+uv 3.12 主、原生 uv 兜底，双路尾行透传）。失败清单去嵌套。dnsmasq verified root-repo-only with auto-enable; Debian via mainland lxc-images mirrors with checksum verification; aider dual-path with honest glibc/Bionic labeling; failure list de-nested.

## v8.2.0 刚需体检版 / Essentials Checkup Edition

社区刚需共识补齐：「刚需体检」一键全检（存储/保活/备份/SSH/剪贴板/通知/tmux/空间/源/OTA/API 权限逐项/Boot/Widget/附加应用，✓/⚠/✗+修复命令，手动授权诚实引导不假装）+ 存储授权/后台保活（phantom 子进程限制中文说明）/完整备份恢复/SSH体检/密钥登录/文件互传/孤儿包清理/空间监控/故障自救/安全体检/刚需菜单。底层核查修复：并发锁防双开、Ctrl+C 信号清理、临时文件注册清理、.zshrc 写后校验回滚、OTA .part 原子改名、日志备份轮转、权限 700。Community-consensus essentials: one-command checkup with honest manual-grant guidance, storage/keep-alive/full-backup/SSH/file-transfer/orphan-cleanup/space-monitor/rescue/security commands, plus underlayer fixes (concurrency lock, signal cleanup, temp registry, config syntax rollback, atomic OTA download, log rotation).

## v8.1.0 深渊仪式版 / Abyss Ritual Edition

安装全程仪式（开场五神剪影+巨眼睁开+铭文逐字、安装中星轨进度/触手巨眼守护并行动画、终幕五神环绕星云爆发，全部原创字符画）+ 刚需仪表（进度百分比、剩余储存、已用时/预计剩余、当前源）+ 五神图鉴/巨眼窥视命令 + 中文化拉满。Ritual throughout the install (opening god silhouettes, opening eye, inscription; star-orbit progress with guardian animations; nebula-burst finale — all original character art), resident dashboard (progress %, remaining storage, elapsed/ETA, mirror), five-god codex and eye-gaze commands, full Simplified-Chinese output.

## 内容 / Contents

- `yomu-termux-install.sh` — 星云终端安装器（简体中文仪式感、蓝紫星云主题、本地 AI、AI 酒馆、桌面全家桶、星云待机防烧屏、全面升级到最新、OTA 持续更新）/ The Nebula Terminal installer (Simplified-Chinese ritual UI, blue-purple nebula theme, local AI, SillyTavern, desktop family, nebula standby with burn-in protection, upgrade-everything-to-latest, OTA continuous updates)
- `ota-manifest.json` — OTA 清单（version / url / sha256 / size / 中英双语更新日志 / min_version / published_at）/ OTA manifest (version, url, sha256, size, bilingual changelog, min_version, published_at)

## 安装 / Install

在 Termux（F-Droid 版）中下载安装器、校验 SHA-256 后运行。校验值见 `ota-manifest.json` 的 `sha256` 字段：

Download the installer in Termux (F-Droid build), verify its SHA-256 against the `sha256` field in `ota-manifest.json`, then run it:

```bash
curl -fL 'https://raw.githubusercontent.com/YaoMeng2333/yomu-termux-updates/main/yomu-termux-install.sh' -o ~/yomu-termux-install.sh
sha256sum ~/yomu-termux-install.sh   # 与 ota-manifest.json 的 sha256 比对 / compare with the manifest
bash ~/yomu-termux-install.sh
```

## OTA 用法 / OTA Usage

装完后默认源即本仓库，无需手动填源：

After installation the default OTA source is this repository; no manual setup needed:

- `OTA检查` / `ota-check` — 只查不装，显示双语更新日志 / check only, shows the bilingual changelog
- `OTA更新` / `ota-update` — 确认后下载、SHA-256 校验、备份旧版、原地升级，失败可回滚 / download after confirmation, SHA-256 verification, backup, in-place upgrade with rollback
- `OTA设置` / `ota-settings` — 改源/渠道/自动检查开关 / change source, channel, auto-check
- `全面升级` / `yomu-upgrade` — 软件包全部升级到最新（与 OTA 分工：全面升级升软件包，OTA 升终端本体）/ upgrade all packages to latest (separate from OTA, which upgrades the terminal itself)

每日至多一次自动检查，只提示、绝不自动安装。/ Auto-check runs at most once a day, notify-only, never auto-installs.

## 安全边界 / Security

- 只允许 HTTPS 源与下载地址；manifest 字段完整性校验，缺失拒绝。/ HTTPS sources and download URLs only; manifest fields are validated and incomplete manifests are rejected.
- 下载大小 + SHA-256 双校验，不符拒绝执行并删除坏文件。/ Size + SHA-256 double verification; mismatches are refused and the bad file is deleted.
- 禁止降级（`OTA更新 --force` 需二次确认）；升级前备份旧安装器与配置。/ No downgrades (`ota-update --force` requires a second confirmation); the old installer and config are backed up before upgrading.
- 不预置任何 token/密钥/账号/内容；酒馆与本地 AI 均本地运行、用户自备。/ No preset tokens, keys, accounts, or content; SillyTavern and local AI run locally with user-provided data.
- 大陆网络提示：`raw.githubusercontent.com` 在中国大陆时通时断，OTA 客户端已有重试与失败隔离，也可用 `OTA设置` 改自填源兜底。/ Mainland-China note: `raw.githubusercontent.com` can be intermittent; the OTA client retries with failure isolation, and a custom source can be set via `OTA设置`.

## 许可说明 / Licensing Note

安装器为原创脚本，仅通过 `pkg` 安装 Termux 官方/社区源软件包并写入原创配置，不复制 GPL/AGPL/LGPL 代码。各软件包遵循其自身许可证。

The installer is an original script; it only installs packages via `pkg` from official/community Termux repositories and writes original configuration. No GPL/AGPL/LGPL code is copied. Each package remains under its own license.
