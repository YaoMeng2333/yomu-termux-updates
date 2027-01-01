#!/data/data/com.termux/files/usr/bin/bash
# 神楽坂妖夢 · Yōmu Termux 简体中文仪式感终端 · 深渊真彩版 v8.3.0（完整包含 v1-v8.2.4）
# 星球是秩序，星云是浪漫，克苏鲁是深渊。
set -u

# v8 OTA 版本体系：语义化版本号 + 构建日期，OTA manifest 与 version.txt 以此为准。
YOMU_VERSION="8.3.0"
YOMU_BUILD_DATE="2027-01-01"

timestamp="$(date +%Y%m%d-%H%M%S)"
backup_dir="$HOME/.yomu-termux-backup-$timestamp"
config_dir="$HOME/.config/yomu-termux"
plugin_dir="$HOME/.local/share/yomu-termux/plugins"

purple='\033[38;2;167;139;250m'
blue='\033[38;2;96;165;250m'
pink='\033[38;2;244;114;182m'
cyan='\033[38;2;103;232;249m'
gold='\033[38;2;251;191;36m'
red='\033[38;2;248;113;113m'
reset='\033[0m'

# ===== v8.1 深渊仪式引擎：全程仪式 + 刚需仪表（全部第一方原创字符画）=====
# 星球是秩序，星云是浪漫，克苏鲁是深渊。五邪神仅取剪影意象原创绘制，零拷贝原作图。
# 强特效只在安装仪式与用户主动触发的深渊/图鉴/巨眼模式；待机默认安稳（v8.0.1 教训）。
export LANG="${LANG:-zh_CN.UTF-8}" LANGUAGE="${LANGUAGE:-zh_CN:zh:en_US:en}" LC_MESSAGES="${LC_MESSAGES:-zh_CN.UTF-8}"
ritual_start_epoch="$(date +%s)"
ritual_pct=0
ritual_stage_name="仪式序幕"
ritual_guardian_idx=0
ritual_group_done=0
ritual_whisper_idx=0
ritual_god_names=("克苏鲁" "黄衣之王哈斯塔" "克图格亚" "奈亚拉托提普" "犹格索托斯")
ritual_whispers=(
  "低语：星轨正在对齐，触手在边缘蠕动……"
  "低语：巨眼半睁，注视着每一次写入……"
  "低语：黄衣的褶皱里，进度如潮汐推进……"
  "低语：火焰之神守着缓存，星云在汇聚……"
  "低语：千面之神窃笑，镜像在大陆彼端回应……"
  "低语：光球门扉微启，万物归一，一即万物……"
)
ritual_enabled() { [ -t 1 ] && [ -z "${YOMU_NO_RITUAL:-}" ]; }
ritual_pause() {
  # $1=秒。任意键跳过整段仪式（返回 1）；无 tty 时直接睡满（模拟可测）。
  if ritual_enabled && [ -r /dev/tty ]; then
    local _k=""
    if IFS= read -r -s -n 1 -t "$1" _k < /dev/tty 2>/dev/null; then
      ritual_skip=1
      return 1
    fi
    return 0
  fi
  sleep "$1"
}
ritual_skip=0
ritual_god_art() {
  case "$1" in
    0) printf '%s\n' '        .-~~~~-.' '       /  o  o  \' '      |   ~~~~   |   克苏鲁 · 触手之主' '   ~~~~\  ||||  /~~~~' '  ~~~~~~\/~~~~\/~~~~~~' ;;
    1) printf '%s\n' '         /\' '        /  \' '       / /\ \' '      / /  \ \   黄衣之王哈斯塔 · 黄衣褶皱' '     /_/____\_\' '    ~~~~~~~~~~~~' ;;
    2) printf '%s\n' '        (  )' '       ) )( (' '      (  \/  )   克图格亚 · 活火焰' '       \/\/\/' '      ~~~~~~~~' ;;
    3) printf '%s\n' '       .-~~~~-.' '      /  ^  ^  \' '      |  \____/  |  奈亚拉托提普 · 千面窃笑' '       \  ~~~~  /' '        `-....-`' ;;
    *) printf '%s\n' '      o   .   o' '    .   .-""-.   .' '   o   /  ✦✦  \   o  犹格索托斯 · 光球门扉' '    .   `-..-`   .' '      o   .   o' ;;
  esac
}
ritual_eye_art() {
  # $1=0 闭合 1 半睁 2 全睁（瞳孔位置随 $2 左右窥视）
  local pupil="${2:-◉}"
  case "$1" in
    0) printf '%s\n' '          .-~~~~~~~~-.' '       .~   ~~~~~~~~   ~.' '        `-..________..-`   巨眼闭合' ;;
    1) printf '%s\n' '          .-~~~~~~~~-.' "       .~     ${pupil}       ~.   巨眼半睁" '        `-..________..-`' ;;
    *) printf '%s\n' '          .-~~~~~~~~-.' '       .~   .-~~~~-.   ~.' "      (     (   ${pupil}    )     )  巨眼全睁 · 深渊凝视" '       `~   `-....-`   ~`' '          `-~~~~~~~~-`' ;;
  esac
}
ritual_free_space() {
  local kb
  kb="$(df -k "$HOME" 2>/dev/null | awk 'NR==2 {print $4}')"
  case "$kb" in ''|*[!0-9]*) kb=0 ;; esac
  printf '%s' "$kb"
}
ritual_dashboard() {
  # 刚需仪表：真实阶段进度百分比 + 剩余储存 + 已用时/预计剩余 + 当前源。特效不遮挡。
  local pct="$ritual_pct" kb gb_tenths elapsed eta bar="" i filled
  kb="$(ritual_free_space)"
  gb_tenths=$(( kb / 1024 / 102 ))  # 0.1GB 单位
  elapsed=$(( $(date +%s) - ritual_start_epoch ))
  filled=$(( pct * 24 / 100 ))
  i=0; while [ "$i" -lt 24 ]; do
    if [ "$i" -lt "$filled" ]; then bar="${bar}✦"; else bar="${bar}·"; fi
    i=$((i + 1))
  done
  if [ "$pct" -ge 6 ] && [ "$pct" -lt 100 ]; then
    eta=$(( elapsed * (100 - pct) / pct ))
    eta="预计剩余约 $((eta / 60)) 分 $((eta % 60)) 秒"
  elif [ "$pct" -ge 100 ]; then eta="仪式完成"; else eta="预计剩余计算中"; fi
  local space_color="$cyan"
  [ "$gb_tenths" -lt 80 ] && space_color="$gold"
  [ "$gb_tenths" -lt 30 ] && space_color="$red"
  printf "${purple}🪐 星轨进度 [%s] %s%% · 阶段：%s${reset}\n" "$bar" "$pct" "$ritual_stage_name"
  printf "${space_color}💾 设备剩余储存：%s.%s GB${reset} · 已用时 %s 分 %s 秒 · %s · 当前源：%s · 守护：%s\n" \
    $((gb_tenths / 10)) $((gb_tenths % 10)) $((elapsed / 60)) $((elapsed % 60)) "$eta" \
    "${selected_mirror_name:-待选源}" "${ritual_god_names[$((ritual_guardian_idx % 5))]}"
  if [ "$gb_tenths" -lt 30 ]; then
    warn_msg "剩余储存不足 3GB：重型层将按存储守卫跳过并记入清单，主体继续安装。"
  fi
}
ritual_whisper() {
  printf "${purple}%s${reset}\n" "${ritual_whispers[$((ritual_whisper_idx % 6))]}"
  ritual_whisper_idx=$((ritual_whisper_idx + 1))
}
section() {
  local title="$1" step_pct=""
  case "$title" in
    "第 1 步"*) step_pct=2 ;; "第 2 步"*) step_pct=6 ;; "第 3 步"*) step_pct=62 ;;
    "第 4 步"*) step_pct=66 ;; "第 5 步"*) step_pct=70 ;; "第 6 步"*) step_pct=73 ;;
    "第 7 步"*) step_pct=76 ;; "第 8 步"*) step_pct=80 ;; "第 9 步"*) step_pct=88 ;;
    "第 10 步"*) step_pct=93 ;; "第 11 步"*) step_pct=96 ;; "第 12 步"*) step_pct=98 ;;
    "安装汇总"*) step_pct=100 ;;
  esac
  if [ -n "$step_pct" ] && [ "$step_pct" -gt "$ritual_pct" ]; then ritual_pct="$step_pct"; fi
  ritual_stage_name="$title"
  ritual_guardian_idx=$((ritual_guardian_idx + 1))
  printf "\n${purple}╭─ 🎀 %s${reset}\n" "$title"
  if command -v toilet >/dev/null 2>&1 && ritual_enabled; then
    toilet -f future --gay 'YOMU' 2>/dev/null | head -n 3 || true
  fi
  ritual_whisper
  ritual_dashboard
}
run_with_ritual() {
  # $1=日志文件 $2=中文标签 其余=命令。真实安装后台运行，守护动画+心跳并行不阻塞；
  # 画面绝不静止：每 0.25 秒刷新已等时长与超时倒计时。YOMU_TIMEOUT_SEC>0 时超时
  # 熔断（杀进程树、返回 124），绝不无限挂起。动画只占一行并在结束时清除，
  # 完整日志随后原样输出，失败警告绝不被特效遮挡。非 tty 时每 10 秒打一行心跳。
  local log_file="$1" label="$2"; shift 2
  local timeout_sec="${YOMU_TIMEOUT_SEC:-0}"
  case "$timeout_sec" in ''|*[!0-9]*) timeout_sec=0 ;; esac
  "$@" > "$log_file" 2>&1 &
  local pid=$! frame=0 rc=0 kb gb start_epoch elapsed last_beat=-1 timed_out=0
  start_epoch="$(date +%s)"
  YOMU_BG_PID="$pid"; YOMU_CURRENT_LOG="$log_file"
  local frames=("~~~触手蠕动~~~" "👁 巨眼窥视" "✦ 星轨旋转 ✦" "🎀 蝴蝶结守护" "◉ 瞳孔转动")
  while kill -0 "$pid" 2>/dev/null; do
    elapsed=$(( $(date +%s) - start_epoch ))
    if [ "$timeout_sec" -gt 0 ] && [ "$elapsed" -ge "$timeout_sec" ]; then
      timed_out=1
      printf '\r\033[K'
      warn_msg "「$label」已等待 ${elapsed} 秒达到超时上限 ${timeout_sec} 秒，熔断终止并自动换源/隔离处理（不是死机）。"
      pkill -TERM -P "$pid" 2>/dev/null || true
      kill -TERM "$pid" 2>/dev/null || true
      sleep 2
      pkill -KILL -P "$pid" 2>/dev/null || true
      kill -KILL "$pid" 2>/dev/null || true
      break
    fi
    if ritual_enabled; then
      kb="$(ritual_free_space)"; gb=$(( kb / 1024 / 1024 ))
      if [ "$timeout_sec" -gt 0 ]; then
        printf '\r\033[K%s %s · %s%% · 剩余 %sGB · 已等 %s 秒（超时熔断 %s 秒）· 守护：%s' \
          "${frames[$((frame % 5))]}" "$label" "$ritual_pct" "$gb" "$elapsed" "$timeout_sec" \
          "${ritual_god_names[$(((ritual_guardian_idx + frame / 8) % 5))]}"
      else
        printf '\r\033[K%s %s · %s%% · 剩余 %sGB · 已等 %s 秒 · 守护：%s' \
          "${frames[$((frame % 5))]}" "$label" "$ritual_pct" "$gb" "$elapsed" \
          "${ritual_god_names[$(((ritual_guardian_idx + frame / 8) % 5))]}"
      fi
    elif [ $((elapsed / 10)) -ne "$last_beat" ]; then
      last_beat=$((elapsed / 10))
      printf '✦ 心跳：%s 进行中，已等 %s 秒%s\n' "$label" "$elapsed" \
        "$([ "$timeout_sec" -gt 0 ] && printf '（超时熔断 %s 秒）' "$timeout_sec")"
    fi
    frame=$((frame + 1))
    sleep 0.25
  done
  wait "$pid" 2>/dev/null || rc=$?
  [ "$timed_out" -eq 1 ] && rc=124
  YOMU_BG_PID=""; YOMU_CURRENT_LOG=""
  ritual_enabled && printf '\r\033[K'
  return "$rc"
}
run_logged_ritual() {
  # $1=中文标签 其余=命令。日志完整透传（含英文原始报错），返回命令退出码。
  local label="$1"; shift
  local log_file rc=0
  mkdir -p "$HOME/.config/yomu-termux/logs"
  log_file="$HOME/.config/yomu-termux/logs/$(date +%Y%m%d-%H%M%S)-$(printf '%s' "$label" | tr '/ ' '__').log"
  run_with_ritual "$log_file" "$label" "$@" || rc=$?
  command cat "$log_file"
  if [ "$rc" -ne 0 ]; then zh_error_hint "$log_file"; warn_msg "完整日志：$log_file"; fi
  YOMU_LAST_LOG="$log_file"; YOMU_LAST_RC="$rc"
  return "$rc"
}
zh_error_hint() {
  # 英文原始报错保留尾行，此处配简体中文解释与下一步。
  local log_file="$1"
  if grep -Eiq '404|not found' "$log_file" 2>/dev/null; then
    warn_msg "中文解释：镜像上找不到该文件（同步滞后或包已下架），将自动换源重试或记入失败清单。"
  elif grep -Eiq 'temporary failure|name or service|could not resolve' "$log_file" 2>/dev/null; then
    warn_msg "中文解释：域名解析失败，多为网络或 DNS 问题；可运行「网络诊断」排查后「补回组件」。"
  elif grep -Eiq 'timed out|timeout|connection|unable to connect|failed to fetch' "$log_file" 2>/dev/null; then
    warn_msg "中文解释：网络连接失败或超时（大陆网络常见），将换镜像重试，失败记入清单不整停。"
  elif grep -Eiq 'CANNOT LINK EXECUTABLE|post-installation script' "$log_file" 2>/dev/null; then
    warn_msg "中文解释：动态库代差导致程序无法启动，将全量升级到同一代后重试。"
  elif grep -Eiq 'no space left' "$log_file" 2>/dev/null; then
    warn_msg "中文解释：储存空间不足，请清理空间后运行「补回组件」。"
  elif grep -Eiq 'permission denied' "$log_file" 2>/dev/null; then
    warn_msg "中文解释：权限不足，该组件将隔离跳过并记入清单，主体不受影响。"
  else
    warn_msg "中文解释：该步骤未成功，原始报错见上方尾行；已隔离处理，主体继续，事后可用「补回组件」重试。"
  fi
}
ritual_opening() {
  ritual_stage_name="深渊仪式序幕"
  if ! ritual_enabled; then
    printf "${purple}🪐 神楽坂妖夢 · Yōmu Termux 深渊真彩版 v%s${reset}\n" "$YOMU_VERSION"
    printf "${pink}星球是秩序 · 星云是浪漫 · 克苏鲁是深渊 · 万物归一，一即万物${reset}\n"
    ritual_dashboard
    return 0
  fi
  ritual_skip=0
  printf '\033[2J\033[H'
  printf "${purple}        ·  ✦   ·    ⋆      ·   ✧\n     ✧    星 云 汇 聚    ·    ✦\n        ⋆   ·   ✦    ·   ⋆${reset}\n"
  printf "${cyan}（任意键跳过开场仪式）${reset}\n"
  ritual_pause 1 || { printf "${gold}已跳过开场仪式，直接进入安装。${reset}\n"; ritual_dashboard; return 0; }
  printf '\033[2J\033[H'
  printf "${blue}           .-~~~~-.\n        .~  🪐     ~.      星球升起\n       (    🎀 神楽坂妖夢   )\n        `~.______.~`  蝴蝶结徽记${reset}\n"
  ritual_pause 1 || { ritual_dashboard; return 0; }
  local gi=0
  while [ "$gi" -lt 5 ]; do
    printf '\033[2J\033[H'
    printf "${purple}五邪神剪影依次浮现（%s/5）${reset}\n\n" $((gi + 1))
    ritual_god_art "$gi"
    ritual_pause 0.8 || { ritual_dashboard; return 0; }
    gi=$((gi + 1))
  done
  local ei=0
  while [ "$ei" -lt 3 ]; do
    printf '\033[2J\033[H'
    printf "${red}深渊深处，巨眼缓缓睁开……${reset}\n\n"
    ritual_eye_art "$ei" "◉"
    ritual_pause 0.8 || { ritual_dashboard; return 0; }
    ei=$((ei + 1))
  done
  printf '\033[2J\033[H'
  printf "${gold}"
  local inscription="万 物 归 一 ， 一 即 万 物" ch
  for ch in $inscription; do printf '%s ' "$ch"; sleep 0.12; done
  printf "${reset}\n\n"
  printf "${pink}🎀 神楽坂妖夢 · Yōmu Termux 深渊真彩版 v%s${reset}\n" "$YOMU_VERSION"
  printf "星球是秩序，星云是浪漫，克苏鲁是深渊。\n"
  printf "仪式序言：全程守护、进度可见、储存可见、失败隔离不整停。\n"
  ritual_pause 1 || true
  ritual_dashboard
}
ritual_finale() {
  ritual_pct=100
  ritual_stage_name="深渊仪式终幕"
  if ! ritual_enabled; then
    printf "${gold}✦ 五神环绕 · 巨眼闭合 · 星云爆发 · 万物归一，一即万物 ✦${reset}\n"
    ritual_dashboard
    return 0
  fi
  ritual_skip=0
  printf '\033[2J\033[H'
  printf "${purple}五神环绕星云终端${reset}\n\n"
  local gi=0
  while [ "$gi" -lt 5 ]; do ritual_god_art "$gi"; printf '\n'; gi=$((gi + 1)); done
  ritual_pause 1.2 || true
  printf '\033[2J\033[H'
  ritual_eye_art 2 "◉"; ritual_pause 0.7 || true
  printf '\033[2J\033[H'
  ritual_eye_art 1 "◉"; ritual_pause 0.7 || true
  printf '\033[2J\033[H'
  ritual_eye_art 0
  printf "${gold}\n✦  ·  ⋆  星 云 爆 发  ✦  ·  ⋆\n   🎀 神楽坂妖夢 · 深渊仪式完成 🎀\n   万物归一，一即万物${reset}\n"
  ritual_dashboard
}
ok_msg() { printf "${cyan}✓ %s${reset}\n" "$1"; }
warn_msg() { printf "${gold}⚠ %s${reset}\n" "$1"; }
fail_msg() { printf "${red}✗ %s${reset}\n" "$1"; }


# ===== v8.2 底层核查修复：并发锁 / 信号处理 / 临时文件清理 / 终端状态恢复 =====
# 并发锁：mkdir 原子占锁防双开安装互相踩配置；锁内记 PID，死锁（进程已亡）自动回收。
YOMU_LOCK_DIR="$config_dir/.install.lock"
YOMU_LOCK_OWNED=0
YOMU_BG_PID=""
YOMU_CURRENT_LOG=""
YOMU_TMP_PATHS=()
yomu_tmp_register() { [ -n "${1:-}" ] && YOMU_TMP_PATHS+=("$1"); }
YOMU_CLEANED=0
yomu_cleanup() {
  [ "$YOMU_CLEANED" -eq 1 ] && return 0
  YOMU_CLEANED=1
  # 杀掉仪式并行后台进程及其子进程，防残留/僵尸；恢复光标与颜色；清临时文件；释放锁。
  if [ -n "$YOMU_BG_PID" ]; then
    pkill -TERM -P "$YOMU_BG_PID" 2>/dev/null || true
    kill -TERM "$YOMU_BG_PID" 2>/dev/null || true
    wait "$YOMU_BG_PID" 2>/dev/null || true
    YOMU_BG_PID=""
  fi
  printf '\033[?25h%s\n' "$reset"
  [ -n "$YOMU_CURRENT_LOG" ] && rm -f "$YOMU_CURRENT_LOG"
  local _tp
  for _tp in "${YOMU_TMP_PATHS[@]:-}"; do
    [ -n "$_tp" ] && rm -rf "$_tp"
  done
  if [ "$YOMU_LOCK_OWNED" -eq 1 ]; then
    rm -rf "$YOMU_LOCK_DIR"
    YOMU_LOCK_OWNED=0
  fi
}
yomu_on_signal() {
  printf '\n%s⚠ 收到中断信号，正在清理后台进程/临时文件并恢复终端……%s\n' "$gold" "$reset"
  yomu_cleanup
  printf '%s🎀 已安全中断：已装组件保留，配置有安装前备份，重跑安装器可原地继续（幂等）。%s\n' "$cyan" "$reset"
  exit "$1"
}
if [ -z "${YOMU_NO_LOCK:-}" ]; then
  mkdir -p "$config_dir"
  if ! mkdir "$YOMU_LOCK_DIR" 2>/dev/null; then
    _lock_pid="$(cat "$YOMU_LOCK_DIR/pid" 2>/dev/null || echo '')"
    if [ -n "$_lock_pid" ] && kill -0 "$_lock_pid" 2>/dev/null; then
      fail_msg "已有另一个 Yōmu 安装器在运行（PID $_lock_pid），拒绝双开以免配置互踩。等它跑完，或确认它已死后删除 $YOMU_LOCK_DIR 再重跑。"
      exit 1
    fi
    warn_msg "发现失效安装锁（原进程已不在），自动回收后继续。"
    rm -rf "$YOMU_LOCK_DIR"
    mkdir "$YOMU_LOCK_DIR" || { fail_msg "无法取得安装锁：$YOMU_LOCK_DIR"; exit 1; }
  fi
  printf '%s\n' "$$" > "$YOMU_LOCK_DIR/pid"
  YOMU_LOCK_OWNED=1
fi
trap 'yomu_on_signal 130' INT
trap 'yomu_on_signal 143' TERM
trap 'yomu_cleanup' EXIT

ritual_opening

if [ -z "${PREFIX:-}" ] || [ ! -d "$PREFIX" ]; then
  fail_msg "没有检测到 Termux 环境，请在 Termux 里运行，不要在普通 Linux 里运行。"
  exit 1
fi

if [ -f "$HOME/.zshrc" ] && grep -q "神楽坂妖夢" "$HOME/.zshrc" 2>/dev/null; then
  ok_msg "检测到现有 Yōmu 配置：将原地升级到刚需体检版 v8.2（完整包含 v1-v8.1），先完整备份，不用卸载、不用先恢复。"
fi

section "第 1 步：备份当前配置（原地升级前）"
mkdir -p "$backup_dir" "$config_dir" "$plugin_dir" "$HOME/.termux" "$HOME/.config/fastfetch"
for file in \
  "$HOME/.zshrc" \
  "$HOME/.bashrc" \
  "$HOME/.tmux.conf" \
  "$HOME/.termux/colors.properties" \
  "$HOME/.termux/termux.properties" \
  "$HOME/.termux/font.ttf" \
  "$HOME/.config/starship.toml" \
  "$HOME/.config/fastfetch/config.jsonc" \
  "$HOME/.config/yomu-termux/logo.txt" \
  "$HOME/.config/yomu-termux/README-上限版.md" \
  "$HOME/.config/yomu-termux/boot-example.sh" \
  "$HOME/.config/yomu-termux/安装图形外层.sh" \
  "$HOME/.config/yomu-termux/安装Debian简体中文.sh" \
  "$HOME/.config/yomu-termux/启动桌面.sh" \
  "$HOME/.config/yomu-termux/安装失败清单.txt" \
  "$HOME/.config/yomu-termux/补回组件.sh" \
  "$HOME/.config/yomu-termux/安装Root层.sh" \
  "$HOME/.config/yazi/yazi.toml" \
  "$HOME/.config/yazi/theme.toml" \
  "$HOME/.config/lazygit/config.yml" \
  "$HOME/.config/nvim/init.lua" \
  "$HOME/.config/atuin/config.toml" \
  "$HOME/.config/zellij/config.kdl" \
  "$HOME/.config/mpv/mpv.conf" \
  "$HOME/.config/glow/glow.yml" \
  "$HOME/.shortcuts/星云.sh" \
  "$HOME/.shortcuts/深渊.sh" \
  "$HOME/.shortcuts/五神图鉴.sh" \
  "$HOME/.shortcuts/巨眼窥视.sh" \
  "$HOME/.shortcuts/系统信息.sh" \
  "$HOME/.shortcuts/中文帮助.sh" \
  "$HOME/.shortcuts/上限菜单.sh" \
  "$HOME/.shortcuts/游戏菜单.sh" \
  "$HOME/.shortcuts/网络诊断.sh" \
  "$HOME/.shortcuts/补回组件.sh" \
  "$HOME/.config/yomu-termux/安装TUR层.sh" \
  "$HOME/.config/yomu-termux/安装桌面全家桶.sh" \
  "$HOME/.config/yomu-termux/安装发行版.sh" \
  "$HOME/.config/yomu-termux/安装虚拟化层.sh" \
  "$HOME/.config/yomu-termux/安装AI外层.sh" \
  "$HOME/.config/yomu-termux/安装酒馆.sh" \
  "$HOME/.shortcuts/酒馆.sh" \
  "$HOME/.shortcuts/社区菜单.sh" \
  "$HOME/.shortcuts/服务器菜单.sh" \
  "$HOME/.config/yomu-termux/安装我的世界服务器.sh" \
  "$HOME/.config/yomu-termux/安装编程代理.sh" \
  "$HOME/.config/yomu-termux/安装NetHunter.sh" \
  "$HOME/.config/yomu-termux/安装DNS去广告.sh" \
  "$HOME/.config/yomu-termux/安装机器人脚手架.sh" \
  "$HOME/.config/yomu-termux/standby.conf" \
  "$HOME/.shortcuts/待机.sh" \
  "$HOME/.shortcuts/待机设置.sh" \
  "$HOME/.shortcuts/全面升级.sh" \
  "$HOME/.shortcuts/检查更新.sh" \
  "$HOME/.config/yomu-termux/version.txt" \
  "$HOME/.config/yomu-termux/ota.conf" \
  "$HOME/.shortcuts/OTA更新.sh" \
  "$HOME/.shortcuts/OTA检查.sh" \
  "$HOME/.shortcuts/OTA设置.sh" \
  "$HOME/.shortcuts/刚需体检.sh" \
  "$HOME/.shortcuts/刚需菜单.sh" \
  "$HOME/.shortcuts/完整备份.sh" \
  "$HOME/.shortcuts/空间监控.sh" \
  "$HOME/.shortcuts/故障自救.sh"; do
  if [ -e "$file" ]; then
    relative_path="${file#$HOME/}"
    mkdir -p "$backup_dir/$(dirname "$relative_path")"
    cp -a "$file" "$backup_dir/$relative_path"
  fi
done
ok_msg "旧配置已备份到：$backup_dir"
# v8.2 底层：权限最小化 + 日志轮转 + 备份轮转（空间紧，防日志/备份无限膨胀）
chmod 700 "$config_dir" "$backup_dir" 2>/dev/null || true
for _log in "$config_dir"/*.log; do
  [ -f "$_log" ] || continue
  _log_size="$(stat -c %s "$_log" 2>/dev/null || echo 0)"
  if [ "$_log_size" -gt 2097152 ]; then
    tail -c 524288 "$_log" > "$_log.rotate" && mv "$_log.rotate" "$_log"
    ok_msg "日志已轮转（>2MB 只留尾部 512KB）：$_log"
  fi
done
# 配置备份只留最近 5 份、OTA 备份只留最近 3 份（只动 Yōmu 自家目录，逐份报明）
_prune_old() {
  local _keep="$1"; shift
  local _n=0 _d
  for _d in $(ls -dt "$@" 2>/dev/null); do
    _n=$((_n + 1))
    if [ "$_n" -gt "$_keep" ]; then
      rm -rf "$_d" && ok_msg "旧备份已轮转删除（只留最近 $_keep 份）：$_d"
    fi
  done
}
_prune_old 5 "$HOME"/.yomu-termux-backup-*
_prune_old 3 "$config_dir"/ota-backup/*

# v8 失败/跳过清单：逐项记录，结尾汇总，补回组件命令读取重试。
failure_file="$config_dir/安装失败清单.txt"
success_count=0
failure_count=0
skip_count=0
{
  printf '# Yōmu Termux v8 安装失败/跳过清单\n'
  printf '# 格式：状态|类型|名称|原因|下一步\n'
  printf '# 生成时间：%s\n' "$(date '+%F %T')"
} > "$failure_file"
record_success() { success_count=$((success_count + 1)); }
record_failure() {
  failure_count=$((failure_count + 1))
  printf '失败|%s|%s|%s|%s\n' "$1" "$2" "$3" "$4" >> "$failure_file"
}
err_tail() { tail -n 3 "$1" 2>/dev/null | tr '\n|' '  ' | cut -c1-220; }
# v8.2.3 诊断闭环：失败清单内嵌真实尾行5行+退出码+日志路径，禁止「见上方输出」
log_dir="$config_dir/logs"; mkdir -p "$log_dir"; chmod 700 "$log_dir" 2>/dev/null || true
err_tail5() { tail -n 5 "$1" 2>/dev/null | tr '\n|' ' ⏎ ' | cut -c1-600; }
record_failure_log() { # 类型 名称 原因 下一步 日志 退出码
  failure_count=$((failure_count + 1))
  printf '失败|%s|%s|%s（退出码 %s；真实尾行：%s；日志：%s）|%s\n' "$1" "$2" "$3" "${6:-?}" "$(err_tail5 "$5")" "$5" "$4" >> "$failure_file"
}
record_skip() {
  skip_count=$((skip_count + 1))
  printf '跳过|%s|%s|%s|%s\n' "$1" "$2" "$3" "$4" >> "$failure_file"
}


# ===== 中国大陆网络适配：软件源自动测速选源 + 失败换源 =====
# 候选条目核实自 Termux 官方 Mirrors wiki（termux-packages wiki/Mirrors.md）：
# 官方主站/CloudFlare + 大陆镜像（清华 TUNA、北外 BFSU、中科大 USTC、南大 NJU、
# 重邮 CQUPT、华科 HUST、上海交大 SJTU、阿里云、中科院 ISCAS、CERNET、浙大 ZJU）。
# 尊重已有代理环境变量：不覆盖、不打印代理值。
apt_dir="$PREFIX/etc/apt"
sources_backup_dir="$backup_dir/apt-sources"
sources_backed_up=0
root_repo_enabled=0
[ -f "$apt_dir/sources.list.d/root.list" ] && root_repo_enabled=1
mirror_order_file="$(mktemp)"; yomu_tmp_register "$mirror_order_file"
mirror_index=0
selected_mirror_name=""
selected_mirror_root_url=""
mirror_candidates() {
  command cat <<'MIRRORS'
清华TUNA|https://mirrors.tuna.tsinghua.edu.cn/termux/apt/termux-main|https://mirrors.tuna.tsinghua.edu.cn/termux/apt/termux-root|https://mirrors.tuna.tsinghua.edu.cn/termux/apt/termux-x11
北外BFSU|https://mirrors.bfsu.edu.cn/termux/apt/termux-main|https://mirrors.bfsu.edu.cn/termux/apt/termux-root|https://mirrors.bfsu.edu.cn/termux/apt/termux-x11
中科大USTC|https://mirrors.ustc.edu.cn/termux/termux-main|https://mirrors.ustc.edu.cn/termux/termux-root|https://mirrors.ustc.edu.cn/termux/termux-x11
华科HUST|https://mirrors.hust.edu.cn/termux/apt/termux-main|https://mirrors.hust.edu.cn/termux/apt/termux-root|https://mirrors.hust.edu.cn/termux/apt/termux-x11
南大NJU|https://mirrors.nju.edu.cn/termux/apt/termux-main|https://mirrors.nju.edu.cn/termux/apt/termux-root|https://mirrors.nju.edu.cn/termux/apt/termux-x11
重邮CQUPT|https://mirrors.cqupt.edu.cn/termux/termux-main|https://mirrors.cqupt.edu.cn/termux/termux-root|https://mirrors.cqupt.edu.cn/termux/termux-x11
上海交大SJTU|https://mirror.sjtu.edu.cn/termux/termux-main|https://mirror.sjtu.edu.cn/termux/termux-root|https://mirror.sjtu.edu.cn/termux/termux-x11
阿里云|https://mirrors.aliyun.com/termux/termux-main|https://mirrors.aliyun.com/termux/termux-root|https://mirrors.aliyun.com/termux/termux-x11
中科院ISCAS|https://mirror.iscas.ac.cn/termux/apt/termux-main|https://mirror.iscas.ac.cn/termux/apt/termux-root|https://mirror.iscas.ac.cn/termux/apt/termux-x11
CERNET|https://mirrors.cernet.edu.cn/termux/apt/termux-main|https://mirrors.cernet.edu.cn/termux/apt/termux-root|https://mirrors.cernet.edu.cn/termux/apt/termux-x11
浙大ZJU|https://mirrors.zju.edu.cn/termux/apt/termux-main|https://mirrors.zju.edu.cn/termux/apt/termux-root|https://mirrors.zju.edu.cn/termux/apt/termux-x11
官方主站|https://packages.termux.dev/apt/termux-main|https://packages.termux.dev/apt/termux-root|https://packages.termux.dev/apt/termux-x11
官方CloudFlare|https://packages-cf.termux.dev/apt/termux-main|https://packages-cf.termux.dev/apt/termux-root|https://packages-cf.termux.dev/apt/termux-x11
MIRRORS
}
write_apt_timeout_conf() {
  # v8.2.2 选源卡死根治：apt 连接/读取超时 15 秒、重试 1 次，写持久 apt.conf.d，
  # 安装器/补回/全面升级/一键模块所有 apt 调用统一生效，镜像挂起不再无限等待。
  mkdir -p "$apt_dir/apt.conf.d" 2>/dev/null || return 0
  cat > "$apt_dir/apt.conf.d/99-yomu-timeout" <<'EOF_APT_TIMEOUT'
// Yōmu v8.2.2 网络超时熔断：镜像挂起时快速失败换源，绝不无限等待
Acquire::http::Timeout "15";
Acquire::https::Timeout "15";
Acquire::ftp::Timeout "15";
Acquire::Retries "1";
Acquire::http::Pipeline-Depth "0";
Acquire::https::Pipeline-Depth "0";
EOF_APT_TIMEOUT
}
backup_sources_once() {
  [ "$sources_backed_up" -eq 1 ] && return 0
  mkdir -p "$sources_backup_dir"
  [ -f "$apt_dir/sources.list" ] && cp -a "$apt_dir/sources.list" "$sources_backup_dir/sources.list"
  if [ -d "$apt_dir/sources.list.d" ]; then
    mkdir -p "$sources_backup_dir/sources.list.d"
    cp -a "$apt_dir/sources.list.d/." "$sources_backup_dir/sources.list.d/" 2>/dev/null || true
  fi
  sources_backed_up=1
  ok_msg "现有软件源配置已备份到：$sources_backup_dir"
}
write_sources() {
  # $1=name $2=main $3=root $4=x11
  backup_sources_once
  mkdir -p "$apt_dir/sources.list.d"
  printf '# Yōmu v4 自动选源：%s（原配置备份在 %s）\ndeb %s stable main\n' "$1" "$sources_backup_dir" "$2" > "$apt_dir/sources.list"
  printf '# Yōmu v4 自动选源：%s\ndeb %s x11 main\n' "$1" "$4" > "$apt_dir/sources.list.d/x11.list"
  if [ "$root_repo_enabled" -eq 1 ]; then
    printf '# Yōmu v4 自动选源：%s\ndeb %s root stable\n' "$1" "$3" > "$apt_dir/sources.list.d/root.list"
  fi
  selected_mirror_name="$1"
  selected_mirror_root_url="$3"
}
probe_mirrors() {
  : > "$mirror_order_file"
  local idx=0 line name main_url root_url x11_url t
  while IFS='|' read -r name main_url root_url x11_url; do
    idx=$((idx + 1))
    t="999"
    printf '  · %s：探测索引拉取中（Packages.gz 实际拉取，非仅连通）……' "$name"
    if command -v curl >/dev/null 2>&1; then
      # v8.2.2：测索引文件实际拉取（Range 首 1KB），连通快但索引同步异常的镜像在此暴露；
      # 要求 HTTP 200/206 且真有字节落下，否则判不可达排到最后。
      probe_out="$(curl -sSL --connect-timeout 3 --max-time 6 -r 0-1023 -o /dev/null \
        -w '%{time_total} %{http_code} %{size_download}' \
        "$main_url/dists/stable/main/binary-aarch64/Packages.gz" 2>/dev/null || printf '999 000 0')"
      t="${probe_out%% *}"; probe_rest="${probe_out#* }"
      probe_code="${probe_rest%% *}"; probe_size="${probe_rest##* }"
      case "$t" in ''|*[!0-9.]*) t="999" ;; esac
      case "$probe_code" in 200|206) ;; *) t="999" ;; esac
      case "$probe_size" in ''|0|*[!0-9]*) t="999" ;; esac
    fi
    printf '%s %02d|%s|%s|%s|%s\n' "$t" "$idx" "$name" "$main_url" "$root_url" "$x11_url" >> "$mirror_order_file"
    if [ "$t" = "999" ]; then
      printf '\r\033[K  · %s：索引拉取不可达或异常，排到最后兜底\n' "$name"
    else
      printf '\r\033[K  · %s：%ss（索引可拉取）\n' "$name" "$t"
    fi
  done <<EOF_PROBE
$(mirror_candidates)
EOF_PROBE
  sort -k1,1n -k2,2n "$mirror_order_file" -o "$mirror_order_file"
}
try_mirror_at_index() {
  local target="$1" idx=0 t prio name main_url root_url x11_url
  while IFS='|' read -r t name main_url root_url x11_url; do
    idx=$((idx + 1))
    if [ "$idx" -eq "$target" ]; then
      write_sources "$name" "$main_url" "$root_url" "$x11_url"
      local mirror_timeout="${YOMU_MIRROR_TIMEOUT:-90}"
      printf "${cyan}尝试软件源：%s（拉取索引中，心跳守护，%s 秒超时自动换源）${reset}\n" "$name" "$mirror_timeout"
      local update_rc=0
      YOMU_TIMEOUT_SEC="$mirror_timeout" run_with_ritual "$config_dir/.pkg-update.log" "等待 $name 索引" pkg update -y || update_rc=$?
      if [ "$update_rc" -eq 0 ]; then
        mirror_index="$target"
        ok_msg "软件源已选定：$name（pkg update 成功）"
        return 0
      fi
      if [ "$update_rc" -eq 124 ]; then
        warn_msg "软件源 $name 索引拉取超时熔断（${mirror_timeout} 秒），自动换下一个镜像。"
      else
        warn_msg "软件源 $name 的 pkg update 失败（报错尾行：$(err_tail "$config_dir/.pkg-update.log")），换下一个镜像。"
      fi
      return 1
    fi
  done < "$mirror_order_file"
  return 1
}
select_mirror_and_update() {
  write_apt_timeout_conf
  section "中国大陆网络适配：探测候选镜像并自动选源"
  if [ -n "${http_proxy:-}${https_proxy:-}${HTTP_PROXY:-}${HTTPS_PROXY:-}${all_proxy:-}${ALL_PROXY:-}" ]; then
    ok_msg "检测到代理环境变量：已尊重现有代理，不覆盖、不显示凭据。"
  fi
  probe_mirrors
  local total idx
  total="$(wc -l < "$mirror_order_file" | tr -d ' ')"
  idx=1
  while [ "$idx" -le "$total" ]; do
    if try_mirror_at_index "$idx"; then
      return 0
    fi
    idx=$((idx + 1))
  done
  record_failure "网络" "软件源" "全部候选镜像 pkg update 失败（网络类）" "运行「网络诊断」查看镜像/DNS/代理，再运行「补回组件」"
  fail_msg "全部候选镜像都无法更新软件源（含官方兜底）。已记录到失败清单；请运行「网络诊断」或检查网络/代理后重跑。"
  return 1
}
switch_next_mirror() {
  local total next
  total="$(wc -l < "$mirror_order_file" | tr -d ' ')"
  next=$((mirror_index + 1))
  while [ "$next" -le "$total" ]; do
    if try_mirror_at_index "$next"; then
      return 0
    fi
    next=$((next + 1))
  done
  return 1
}
# v8.2.1 dnsmasq 根治：dnsmasq 只在 termux root-packages（root-repo），主源永远
# Unable to locate package，换镜像无用。自动启用 root-repo 并把 root 源指向当前镜像。
ensure_root_repo() {
  if [ "$root_repo_enabled" -eq 1 ] && [ -f "$apt_dir/sources.list.d/root.list" ]; then return 0; fi
  warn_msg "该包位于 root-repo（不在主源），自动启用 root-repo……"
  write_apt_timeout_conf
  local _rr_rc=0
  YOMU_TIMEOUT_SEC=300 run_logged_ritual "启用 root-repo" pkg install -y "${apt_keep_opts[@]}" root-repo || _rr_rc=$?
  if [ "$_rr_rc" -ne 0 ]; then
    warn_msg "root-repo 启用失败（报错见上），无法安装 root 源包。"
    return 1
  fi
  root_repo_enabled=1
  mkdir -p "$apt_dir/sources.list.d"
  local root_url="${selected_mirror_root_url:-https://mirrors.tuna.tsinghua.edu.cn/termux/apt/termux-root}"
  printf '# Yōmu v8.2.1 自动启用 root-repo：%s\ndeb %s root stable\n' "${selected_mirror_name:-清华TUNA}" "$root_url" > "$apt_dir/sources.list.d/root.list"
  YOMU_TIMEOUT_SEC=90 run_with_ritual "$config_dir/.pkg-update.log" "等待 root 源索引" pkg update -y || warn_msg "root 源索引更新失败/超时，继续尝试安装。"
  ok_msg "root-repo 已启用（root 源：$root_url）。"
  return 0
}
is_locate_failure() { grep -Eiq 'unable to locate package|no installation candidate' "$1"; }
is_network_failure() {
  grep -Eiq '404|not found|unable to fetch some archives|failed to fetch|temporary failure|connection|timed out|timeout|network|unable to connect|could not resolve|name or service|502|503|504|429|hash sum mismatch|size mismatch|mirror|ssl|tls|certificate' "$1"
}
is_link_failure() {
  # ffmpeg/atuin 类：postinst 试运行本体时动态库代差导致链接失败，连带依赖未配置。
  grep -Eiq 'CANNOT LINK EXECUTABLE|post-installation script|dependency problems|not configured yet|error processing package.*configure' "$1"
}
# v7 最新前沿：非交互全量升级，conffile 冲突默认保留现有配置（force-confold+force-confdef，
# Termux apt/pkg 通用参数）；DEBIAN_FRONTEND 防 debconf 挂死。
export DEBIAN_FRONTEND=noninteractive
# v8.2.2：git 低速熔断（<1KB/s 持续 30 秒判死），clone/pull/fetch 不再无限挂起
export GIT_HTTP_LOW_SPEED_LIMIT=1024 GIT_HTTP_LOW_SPEED_TIME=30 GIT_TERMINAL_PROMPT=0
apt_keep_opts=(-o Dpkg::Options::=--force-confold -o Dpkg::Options::=--force-confdef)
link_repair_done=0
pending_upgrade_count() {
  apt list --upgradable 2>/dev/null | tail -n +2 | wc -l | tr -d ' '
}
full_upgrade_latest() {
  # $1=原因。全量升到源最新同一代；失败只记录不整停。两轮 update/upgrade+修复。
  local reason="${1:-全面升级}" round pending step_failed=0
  section "最新前沿 · 全量升级到最新（$reason）"
  for round in 1 2; do
    printf "${purple}✦ 全量升级第 %s 轮：pkg update → pkg upgrade（保留现有配置）→ dpkg 修复 → fix-broken${reset}\n" "$round"
    YOMU_TIMEOUT_SEC=120 run_logged_ritual "更新软件源索引" pkg update -y || { warn_msg "更新软件源索引失败（第 $round 轮），继续尝试升级与修复。"; step_failed=1; }
    YOMU_TIMEOUT_SEC=1800 run_logged_ritual "全量升级软件包" pkg upgrade -y "${apt_keep_opts[@]}" || { warn_msg "全量升级未完全成功（第 $round 轮），继续配置修复。"; step_failed=1; }
    YOMU_TIMEOUT_SEC=900 run_logged_ritual "修复未配置软件包" dpkg --configure -a --force-confold --force-confdef || { warn_msg "仍有未配置软件包（第 $round 轮）。"; step_failed=1; }
    YOMU_TIMEOUT_SEC=900 run_logged_ritual "修复损坏依赖" apt-get --fix-broken install -y "${apt_keep_opts[@]}" || { warn_msg "损坏依赖修复未完全成功（第 $round 轮）。"; step_failed=1; }
    pending="$(pending_upgrade_count)"
    case "$pending" in ''|*[!0-9]*) pending=0 ;; esac
    if [ "$pending" -eq 0 ]; then
      ok_msg "全量升级完成：待升级包 0 个，已是当前软件源最新同一代。"
      return 0
    fi
    warn_msg "第 $round 轮后仍有待升级包 $pending 个。"
  done
  pending="$(pending_upgrade_count)"
  case "$pending" in ''|*[!0-9]*) pending=0 ;; esac
  if [ "$pending" -gt 0 ] || [ "$step_failed" -eq 1 ]; then
    record_failure "升级" "全量升级" "两轮 update/upgrade+dpkg修复后仍有待升级 $pending 个或步骤失败（$reason；当前源：$selected_mirror_name）" "运行「全面升级」重试，或「网络诊断」后「补回组件」"
    warn_msg "全量升级未完全收敛，已记录清单，继续可继续部分，不整停。"
  fi
  return 0
}
print_version_report() {
  section "版本报告（最新前沿核对）"
  local pending pkg_total
  pending="$(pending_upgrade_count)"; case "$pending" in ''|*[!0-9]*) pending='未知' ;; esac
  pkg_total="$(dpkg-query -W -f='${binary:Package}\n' 2>/dev/null | wc -l | tr -d ' ')"
  printf '  Yōmu 星云终端：v%s（构建 %s，OTA 持续更新见「OTA检查」）\n' "$YOMU_VERSION" "$YOMU_BUILD_DATE"
  printf '  Termux 软件包：已装 %s 个 · 待升级 %s 个 · 当前源 %s\n' "${pkg_total:-未知}" "$pending" "${selected_mirror_name:-未选定}"
  printf '  Zsh：%s\n' "$(zsh --version 2>/dev/null || printf '未安装')"
  printf '  Git：%s\n' "$(git --version 2>/dev/null || printf '未安装')"
  printf '  Node.js：%s · npm：%s（npm 随 nodejs 包同代，不单独跨代升级防兼容问题）\n' "$(node -v 2>/dev/null || printf '未安装')" "$(npm -v 2>/dev/null || printf '未安装')"
  printf '  Python：%s\n' "$(python3 --version 2>/dev/null || printf '未安装')"
  printf '  aider：%s\n' "$(aider --version 2>/dev/null | head -n 1 || printf '未安装')"
  if [ -d "$HOME/SillyTavern/.git" ]; then
    printf '  AI 酒馆 SillyTavern：%s（release 分支）\n' "$(git -C "$HOME/SillyTavern" log -1 --format='%h %cs' 2>/dev/null || printf '版本未知')"
  else
    printf '  AI 酒馆 SillyTavern：未搭建或更新失败（见失败清单）\n'
  fi
  local plugin_name
  for plugin_name in zsh-autosuggestions zsh-syntax-highlighting zsh-completions; do
    if [ -d "$plugin_dir/$plugin_name/.git" ]; then
      printf '  Zsh 插件 %s：%s\n' "$plugin_name" "$(git -C "$plugin_dir/$plugin_name" rev-parse --short HEAD 2>/dev/null || printf '未知')"
    else
      printf '  Zsh 插件 %s：未安装（见失败清单）\n' "$plugin_name"
    fi
  done
  if [ -f "$config_dir/maple-font-version.txt" ]; then
    printf '  Maple Mono NF CN 字体：%s（GitHub 最新 release 核对）\n' "$(command cat "$config_dir/maple-font-version.txt")"
  else
    printf '  Maple Mono NF CN 字体：版本未记录（下载失败时保留旧字体，见失败清单）\n'
  fi
  printf '  本地模型：Qwen2.5 GGUF 0.5B/1.5B/3B Q4_K_M 目录（模型不自动换代，用户选档下载；已下模型不擅自删除）\n'
  printf '  兼容约束：Minecraft 默认 1.21.11+Java21（最新版需 Java25，Termux 无包）；酒馆需 Node20+，依赖按其 lockfile 最新兼容版。\n'
}
install_one_package() {
  # $1=包名 $2=分组。网络类换源重试；链接/postinst 类自动全量升级后重试一次；
  # 最终失败分类记录并跳过，绝不整停。
  local package_name="$1" group_name="$2" network_attempts=0 root_attempt_done=0 log_file
  log_file="$(mktemp)"
  while true; do
    if YOMU_TIMEOUT_SEC=900 run_with_ritual "$log_file" "正在安装 $package_name" pkg install -y "${apt_keep_opts[@]}" "$package_name"; then
      command cat "$log_file"
      rm -f "$log_file"
      record_success
      ok_msg "上限组件已安装（源最新版）：$package_name"
      return 0
    fi
    command cat "$log_file"
    if is_link_failure "$log_file" && [ "$link_repair_done" -eq 0 ]; then
      link_repair_done=1
      warn_msg "$package_name 疑似动态库代差/postinst 链接失败：自动全量升级到同一代后重试。"
      full_upgrade_latest "修复 $package_name 链接失败"
      continue
    fi
    if is_locate_failure "$log_file" && [ "$root_attempt_done" -eq 0 ]; then
      root_attempt_done=1
      case "$package_name" in
        dnsmasq|btop|tcpdump|tshark)
          warn_msg "$package_name 主源无此包（root-repo 专属），启用 root-repo 后重试。"
          if ensure_root_repo; then continue; fi
          ;;
        *) warn_msg "$package_name 当前源无此包，换源重试。" ;;
      esac
    fi
    if is_network_failure "$log_file" && [ "$network_attempts" -lt 2 ]; then
      network_attempts=$((network_attempts + 1))
      warn_msg "$package_name 疑似网络类失败（第 $network_attempts 次换源重试）：换镜像并更新软件源。"
      if ! switch_next_mirror; then
        YOMU_TIMEOUT_SEC=90 run_with_ritual "$log_file" "等待软件源索引" pkg update -y || true
      fi
      continue
    fi
    break
  done
  if is_link_failure "$log_file"; then
    record_failure "软件包" "$package_name" "链接/postinst 失败：全量升级重试后仍失败（分组：$group_name）" "运行「全面升级」后「补回组件」"
  elif is_network_failure "$log_file"; then
    record_failure "软件包" "$package_name" "网络类失败：换源重试后仍失败（分组：$group_name，当前源：$selected_mirror_name；报错尾行：$(err_tail "$log_file")）" "运行「网络诊断」后「补回组件」"
  else
    record_failure "软件包" "$package_name" "包本身/依赖问题：pkg 安装失败（分组：$group_name；报错尾行：$(err_tail "$log_file")）" "运行「补回组件」或 pkg install -y $package_name 看报错"
  fi
  zh_error_hint "$log_file"
  rm -f "$log_file"
  warn_msg "上限组件安装失败，已分类记录并跳过，不影响主体：$package_name"
  return 1
}
install_group_latest() {
  # $1=分组，其余=包名。先整组装最新版；整组失败逐包重试定位坏包，坏包隔离其余继续。
  local group_name="$1"; shift
  local log_file package_name
  log_file="$(mktemp)"
  if YOMU_TIMEOUT_SEC=1800 run_with_ritual "$log_file" "正在安装 $group_name" pkg install -y "${apt_keep_opts[@]}" "$@"; then
    command cat "$log_file"; rm -f "$log_file"
    for package_name in "$@"; do record_success; done
    ok_msg "上限组已安装（源最新版）：$group_name"
    return 0
  fi
  command cat "$log_file"
  if is_link_failure "$log_file" && [ "$link_repair_done" -eq 0 ]; then
    link_repair_done=1
    warn_msg "$group_name 疑似动态库代差/postinst 链接失败：自动全量升级到同一代后整组重试。"
    full_upgrade_latest "修复 $group_name 链接失败"
    if YOMU_TIMEOUT_SEC=1800 run_with_ritual "$log_file" "正在安装 $group_name" pkg install -y "${apt_keep_opts[@]}" "$@"; then
      command cat "$log_file"; rm -f "$log_file"
      for package_name in "$@"; do record_success; done
      ok_msg "上限组全量升级后已安装（源最新版）：$group_name"
      return 0
    fi
    command cat "$log_file"
  fi
  rm -f "$log_file"
  warn_msg "$group_name 整组安装失败，逐包重试定位坏包（坏包隔离跳过，其余继续，配置照常写入）。"
  for package_name in "$@"; do
    install_one_package "$package_name" "$group_name" || true
  done
  return 0
}
install_optional_group() {
  local group_name="$1"; shift
  ritual_group_done=$((ritual_group_done + 1))
  local group_pct=$((6 + ritual_group_done * 52 / 44))
  [ "$group_pct" -gt 58 ] && group_pct=58
  [ "$group_pct" -gt "$ritual_pct" ] && ritual_pct="$group_pct"
  ritual_stage_name="安装包组：$group_name"
  ritual_guardian_idx=$((ritual_guardian_idx + 1))
  printf "${purple}✦ 上限层 · %s${reset}\n" "$group_name"
  ritual_whisper
  ritual_dashboard
  install_group_latest "$group_name" "$@"
}
refresh_avail_gb() {
  avail_kb="$(df -k "$HOME" 2>/dev/null | awk 'NR==2 {print $4}')"
  case "$avail_kb" in ''|*[!0-9]*) avail_kb=0 ;; esac
  avail_gb=$(( avail_kb / 1024 / 1024 ))
}
install_tier_group() {
  local min_gb="$1" group_name="$2"; shift 2
  refresh_avail_gb
  if [ "$avail_gb" -ge "$min_gb" ]; then
    install_optional_group "$group_name（可用约 ${avail_gb}GB）" "$@"
  else
    printf "${purple}✦ 上限层 · %s（存储守卫跳过）${reset}\n" "$group_name"
    local package_name
    for package_name in "$@"; do
      record_skip "软件包" "$package_name" "可用空间约 ${avail_gb}GB，小于本组守卫 ${min_gb}GB（分组：$group_name）" "清出空间后运行「补回组件」"
      warn_msg "存储守卫跳过，已记录：$package_name"
    done
  fi
}

section "第 2 步：自动选源、预检全量升级并安装核心仪式组件"
if ! select_mirror_and_update; then
  warn_msg "镜像自动选源失败，已记录；继续用现有软件源尝试预检与安装，配置照常写入，不整停。"
fi
# v7 预检修复：装任何新包之前，先把已有包全量升到同一代最新，
# 根治 V2 旧代库 + 新包 ffmpeg/atuin postinst 链接失败。
full_upgrade_latest "预检修复：新旧代差归一"
install_group_latest "核心仪式组件" \
  zsh git curl wget unzip jq \
  starship fastfetch figlet toilet cmatrix chafa \
  eza bat fzf zoxide ripgrep fd tree nano vim tmux \
  termux-api
ok_msg "核心仪式组件处理完成（失败包已隔离记录，配置继续写入；补回：补回组件）"

# 上限层可选包：只用已核实存在于 Termux 官方源（termux-main）的包名，分组失败隔离。
# 存储空间检查：重型层按可用空间决定是否默认执行，空间不足只跳过重型层并给出模块入口。
avail_kb="$(df -k "$HOME" 2>/dev/null | awk 'NR==2 {print $4}')"
case "$avail_kb" in ''|*[!0-9]*) avail_kb=0 ;; esac
avail_gb=$(( avail_kb / 1024 / 1024 ))
printf "${cyan}存储检查：可用约 %s GB（v8 全装预计新增占用约 8–16 GB，含开发/AI/数据库/X11桌面全家桶/TUR/多发行版；重型组按空间分档）${reset}\n" "$avail_gb"

install_optional_group "TUI 工作台" yazi lazygit neovim helix kakoune zellij atuin carapace lf broot navi tealdeer ranger nnn
install_optional_group "监控与信息" gotop htop procs dust duf ncdu bmon onefetch
install_optional_group "仪式与媒体" gum glow mpv ffmpeg pipes.sh cava cmus ncmpcpp mpd cbonsai nyancat sl cowsay fortune hollywood peaclock tty-clock jp2a catimg asciinema play-audio
# v6 待机包核实（v7 保留）：tty-clock 在 Termux 官方源（BSD 3-Clause）已装入上组；cava 已在组内作频谱场景；
# lavat/genact/asciiquarium 未核实到官方/TUR 包，不装不假装，待机场景以原创星云时钟+已装动画轮换。
install_optional_group "网络与同步" aria2 rclone syncthing openssh mosh rsync nmap cloudflared
install_optional_group "开发与下载" python nodejs python-yt-dlp
# ===== v3 审计补全：与 Termux 官方源差集（包名均经 termux-packages 官方列表核实）=====
install_optional_group "Shell 全家桶" fish nushell elvish tcsh mksh oils-for-unix
install_optional_group "编辑器全家桶" emacs micro vis joe fresh-editor
install_optional_group "文件与模糊查找补全" mc vifm television
install_optional_group "会话提示符与信息补全" screen abduco dtach byobu oh-my-posh macchina neofetch screenfetch tokei hyperfine
install_optional_group "终端游戏" bsd-games 2048-c pacman4console nethack crawl angband vitetris moon-buggy bastet nudoku greed gnuchess stockfish frotz ninvaders nsnake sssnake tty-solitaire
install_optional_group "浏览器 RSS 邮件日历任务" w3m lynx links elinks newsboat aerc neomutt mutt alpine isync notmuch calcurse taskwarrior timewarrior
install_optional_group "媒体补全" ncspot sox flac opus-tools vorbis-tools mpg123 mediainfo exiftool viu timg aalib libcaca go-musicfox
install_optional_group "网络补全" gh gitui tig xh httpie doggo iperf3 speedtest-go traceroute whois
install_optional_group "压缩与文档轻量" 7zip zip tar gzip bzip2 zstd lz4 brotli qpdf
install_optional_group "安全与备份" age gnupg pass gopass rbw sops minisign restic borgbackup
install_optional_group "开发工具链" clang cmake ninja make gdb lldb binutils pkg-config autoconf automake libtool patch shellcheck direnv mise
install_optional_group "数据库轻量" sqlite duckdb litecli pgcli mycli usql
install_optional_group "本地 AI 轻量引擎" aichat tgpt espeak
# ===== v4 真正上限审计补全：自托管/安卓开发/虚拟化/自动化/硬件（包名经官方列表核实）=====
install_optional_group "自动化与服务管理" cronie termux-services runit
# ===== v5 社区上限补全：服务器/NAS/硬核小众（bitcoin/boinc/alist/darkhttpd/croc 经官方包列表核实）=====
install_optional_group "社区服务器与NAS" alist darkhttpd croc unbound
# dnsmasq 在 root-repo 不在主源（v8.2.1 根治）：启用 root-repo 后单独装。
# 无 root 可用范围：高端口（如 5353）本机/局域网 DNS 转发可用；绑 53 端口与
# DHCP 广播需 root，路由器 DHCP 也发不了带端口的 DNS——去广告主力仍是 AdGuard 5353 方案。
printf "${purple}✦ 社区服务器与NAS · dnsmasq（root-repo 专属包）${reset}\n"
if ensure_root_repo; then
  install_one_package dnsmasq "社区服务器与NAS（root-repo）" || true
  ok_msg "dnsmasq 说明：无 root 只能绑高端口（如 5353）做 DNS 转发；53 端口/DHCP 需 root，去广告用「DNS去广告」AdGuard 5353。"
else
  record_failure "软件包" "dnsmasq" "root-repo 启用失败，dnsmasq 在 root 源不在主源" "运行「补回组件」自动启用 root-repo 重试"
fi
install_tier_group 2 "硬核小众层" bitcoin boinc boinctui
install_optional_group "硬件与USB" libusb mesa mesa-vulkan-icd-freedreno vulkan-loader-generic virglrenderer pipewire
install_tier_group 2 "自托管服务层" nginx apache2 caddy gitea gogs kubo tor samba bftpd unfs3
install_tier_group 4 "自托管重型层" jellyfin-server
install_tier_group 2 "安卓开发层" android-tools aapt aapt2 apksigner dx d8
install_tier_group 4 "安卓NDK层" ndk-sysroot ndk-multilib
install_tier_group 4 "虚拟化引擎层" qemu-system-x86-64-headless qemu-system-aarch64-headless qemu-user-x86-64 qemu-user-i386 qemu-utils
install_tier_group 2 "语言中型层" ruby php lua54 luajit perl dart zig nim deno bun
install_tier_group 2 "文档中型层" pandoc poppler ghostscript imagemagick graphicsmagick typst mdbook hugo zola graphviz plantuml
install_tier_group 2 "数据库服务层" postgresql mariadb redis valkey mongosh influxdb monetdb
install_tier_group 2 "本地 AI 引擎层" ollama llama-cpp onnxruntime
install_tier_group 4 "语言与工具重型层" openjdk-21 kotlin scala groovy gradle maven ant crystal elixir erlang gleam ghc cabal-install racket sbcl swift octave gnuplot powershell beanshell
install_tier_group 4 "本地 AI 后端重型层" llama-cpp-backend-vulkan llama-cpp-backend-opencl ollama-backend-vulkan python-onnxruntime
if [ "$avail_gb" -ge 3 ]; then
  install_optional_group "开发语言重型层" golang rust
else
  for package_name in golang rust; do
    record_skip "软件包" "$package_name" "可用空间约 ${avail_gb}GB，小于 3GB 守卫" "清出空间后运行「补回组件」"
  done
  warn_msg "可用空间不足 3 GB，跳过 golang/rust 重型层，已记录到失败清单。"
fi

# 图形外层：x11-repo + Termux:X11 配套包 + XFCE 桌面 + VNC（失败隔离，不毁主体）
if [ "$avail_gb" -ge 3 ]; then
  printf "${purple}✦ 图形外层 · X11 桌面（重型，失败只跳过）${reset}\n"
  if install_one_package x11-repo "图形外层"; then
    full_upgrade_latest "启用 X11 源后对齐最新"
    install_optional_group "X11 桌面" termux-x11-nightly xfce4 tigervnc pulseaudio dbus
    install_tier_group 6 "X11 图形应用重型层" browsh termusic firefox chromium libreoffice
    install_tier_group 6 "桌面环境全家桶" lxqt mate cinnamon fluxbox openbox i3 sway dosbox dosbox-x code-oss mgba bochs
    install_tier_group 8 "桌面与兼容重型层" plasma wine-stable hangover hangover-wowbox64 qemu-system-x86-64
  else
    record_failure "模块" "安装图形外层" "x11-repo 安装失败" "运行 bash ~/.config/yomu-termux/安装图形外层.sh"
    for package_name in termux-x11-nightly xfce4 tigervnc pulseaudio dbus browsh termusic firefox chromium libreoffice lxqt mate cinnamon fluxbox openbox i3 sway dosbox dosbox-x code-oss mgba bochs plasma wine-stable hangover hangover-wowbox64 qemu-system-x86-64; do
      record_skip "软件包" "$package_name" "x11-repo 未启用" "运行「补回组件」或安装图形外层模块"
    done
    warn_msg "x11-repo 安装失败，跳过 X11 桌面，已记录到失败清单。"
  fi
else
  for package_name in termux-x11-nightly xfce4 tigervnc pulseaudio dbus browsh termusic firefox chromium libreoffice lxqt mate cinnamon fluxbox openbox i3 sway dosbox dosbox-x code-oss mgba bochs plasma wine-stable hangover hangover-wowbox64 qemu-system-x86-64; do
    record_skip "软件包" "$package_name" "可用空间约 ${avail_gb}GB，小于 3GB 守卫" "清出空间后运行「补回组件」"
  done
  warn_msg "可用空间不足 3 GB，跳过 X11 桌面重型层，已记录到失败清单。"
fi

# Termux:GUI 配套包（APK 本体需同来源手动安装，脚本不能替装）
install_optional_group "Termux:GUI 配套" termux-gui-package

# TUR 社区仓库层：tur-repo 启用（社区预编译包，非 Termux 官方包，信任说明见 README）。
# TUR 由 tur.kcubeterm.com 托管、无已知大陆镜像，失败隔离并记入清单，可经模块重试。
printf "${purple}✦ 社区外层 · TUR 仓库（失败只跳过）${reset}\n"
if install_one_package tur-repo "TUR社区层"; then
  full_upgrade_latest "启用 TUR 源后对齐最新"
  install_tier_group 4 "TUR社区层" ppsspp scummvm retroarch mesa-zink virglrenderer-android winetricks boxedwine code-server python-polars
else
  record_failure "模块" "安装TUR层" "tur-repo 安装失败" "运行 bash ~/.config/yomu-termux/安装TUR层.sh"
  for package_name in ppsspp scummvm retroarch mesa-zink virglrenderer-android winetricks boxedwine code-server python-polars; do
    record_skip "软件包" "$package_name" "tur-repo 未启用" "运行「补回组件」或安装TUR层模块"
  done
  warn_msg "tur-repo 安装失败，跳过 TUR 社区层，已记录到失败清单。"
fi


# ===== v8.2.4 硬链接根治：Debian/Alpine 共用大陆 lxc 镜像 + 无硬链接解包 =====
# 真机根因：安卓文件系统不许硬链接，tar 解包 rootfs 时
# 「Cannot hard link to './usr/bin/perl': Permission denied」整包失败。
# 实测 GNU tar --hard-dereference 只影响打包、解包仍建硬链接，故两遍法：
# 先列出硬链接成员并排除解包，再逐个把目标文件复制成独立副本（内容一致、
# inode 独立）；设备节点跳过、目录权限延迟恢复、符号链接原样保留。
_yomu_strip_rel() { # $1=成员路径 $2=strip 层数 → 输出 dest 内相对路径
  local p="$1" n="$2"
  p="${p#./}"
  while [ "$n" -gt 0 ]; do
    case "$p" in */*) p="${p#*/}" ;; *) p='' ;; esac
    n=$((n - 1))
  done
  printf '%s' "$p"
}
_yomu_extract_rootfs() { # $1=缓存包 $2=dest $3=strip $4=日志
  local cache="$1" dest="$2" strip="$3" log_file="$4"
  local pairs excludes name target rel_name rel_target progress guard
  pairs="$(mktemp)"; excludes="$(mktemp)"
  tar -tvf "$cache" 2>/dev/null | sed -n 's/^h[^ ]*  *[^ ]*  *[0-9][0-9]*  *[0-9-]*  *[0-9:]* *\(.*\) link to \(.*\)$/\1|\2/p' > "$pairs" || true
  cut -d'|' -f1 "$pairs" > "$excludes" 2>/dev/null || true
  rm -rf "$dest"; mkdir -p "$dest"
  if ! tar --hard-dereference --strip-components="$strip" --exclude='./dev/*' --exclude='dev/*' \
       --exclude-from="$excludes" --delay-directory-restore --no-same-owner \
       -xf "$cache" -C "$dest" 2>"$log_file"; then
    # 兜底：proot --link2symlink 内解包，硬链接自动转符号链接
    if command -v proot >/dev/null 2>&1; then
      rm -rf "$dest"; mkdir -p "$dest"
      proot --link2symlink -0 tar --strip-components="$strip" --exclude='./dev/*' --exclude='dev/*' \
        --delay-directory-restore --no-same-owner -xf "$cache" -C "$dest" 2>>"$log_file" || { rm -f "$pairs" "$excludes"; return 1; }
    else
      rm -f "$pairs" "$excludes"; return 1
    fi
  fi
  # 硬链接成员逐个复制成独立副本（链式硬链接多轮直到无进展）
  guard=0
  while [ -s "$pairs" ] && [ "$guard" -lt 10 ]; do
    guard=$((guard + 1)); progress=0
    local rest; rest="$(mktemp)"
    while IFS='|' read -r name target; do
      [ -n "$name" ] || continue
      rel_name="$(_yomu_strip_rel "$name" "$strip")"
      rel_target="$(_yomu_strip_rel "$target" "$strip")"
      if [ -n "$rel_name" ] && [ -e "$dest/$rel_target" ]; then
        mkdir -p "$dest/$(dirname "$rel_name")"
        cp -L "$dest/$rel_target" "$dest/$rel_name" 2>>"$log_file" && chmod --reference="$dest/$rel_target" "$dest/$rel_name" 2>/dev/null; [ -e "$dest/$rel_name" ] && progress=1 || printf '%s|%s\n' "$name" "$target" >> "$rest"
      else
        printf '%s|%s\n' "$name" "$target" >> "$rest"
      fi
    done < "$pairs"
    mv "$rest" "$pairs"
    [ "$progress" -eq 1 ] || break
  done
  if [ -s "$pairs" ]; then
    echo "✗ 硬链接副本补齐失败，剩余：$(head -n 5 "$pairs" | tr '\n' ' ')" >> "$log_file"
    rm -f "$pairs" "$excludes"; return 1
  fi
  rm -f "$pairs" "$excludes"
  return 0
}
_yomu_lxc_fetch() { # $1=镜像基址 $2=名称 $3=缓存文件名 $4=体积提示 → 打印 cache|sha
  local base="$1" label="$2" cache_name="$3" hint="$4"
  local cache_dir="$HOME/.cache/yomu-termux" listing latest url sha cache
  mkdir -p "$cache_dir"
  listing="$(curl -fsSL --connect-timeout 8 --max-time 25 "$base/" 2>/dev/null)" || return 1
  latest="$(printf '%s' "$listing" | grep -oE 'href="[0-9]{8}_[0-9]{2}%3A[0-9]{2}/"' | tail -n 1 | sed 's/href="//; s/"//')"
  [ -n "$latest" ] || return 1
  url="$base/$latest/rootfs.tar.xz"
  sha="$(curl -fsSL --connect-timeout 8 --max-time 25 "$base/$latest/SHA256SUMS" 2>/dev/null | awk '$2=="rootfs.tar.xz"{print $1}')"
  [ -n "$sha" ] || return 1
  cache="$cache_dir/$cache_name"
  echo "✦ rootfs 源：$label（构建 $latest，$hint，断点续传）……" >&2
  if command -v aria2c >/dev/null 2>&1; then
    aria2c -c -x 4 -s 4 --retry-wait=3 --max-tries=5 --connect-timeout=15 --timeout=60 --lowest-speed-limit=1K -d "$cache_dir" -o "$cache_name" "$url" >&2 || return 1
  else
    curl -fL -C - --retry 5 --connect-timeout 10 --speed-limit 1024 --speed-time 30 -o "$cache" "$url" >&2 || return 1
  fi
  if ! printf '%s  %s\n' "$sha" "$cache" | sha256sum -c - >/dev/null 2>&1; then
    echo "✗ $label rootfs SHA-256 校验不符，删除坏文件换下一源。" >&2
    rm -f "$cache"; return 1
  fi
  echo "✓ $label rootfs SHA-256 校验通过。" >&2
  printf '%s|%s\n' "$cache" "$sha"
}
_yomu_distro_dest() { printf '%s/var/lib/proot-distro/installed-rootfs/%s' "${PREFIX:-/data/data/com.termux/files/usr}" "$1"; }
_yomu_distro_exec() { # $1=别名 其余=容器内命令；手动解包走 proot 直登，否则 proot-distro login
  local alias_name="$1"; shift
  local dest; dest="$(_yomu_distro_dest "$alias_name")"
  if [ -f "$HOME/.config/yomu-termux/$alias_name-manual-login" ] && [ -d "$dest" ]; then
    HOME=/root proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -b "$HOME:/root/home-termux" -w /root "$@"
  else
    proot-distro login "$alias_name" -- "$@"
  fi
}
_yomu_install_lxc_distro() { # $1=别名 $2=显示名 $3=lxc相对路径 $4=缓存名 $5=关键文件 $6=shell $7=体积提示
  local alias_name="$1" label="$2" lxc_rel="$3" cache_name="$4" key_file="$5" shell_path="$6" hint="$7"
  local log_file; log_file="$(mktemp)"
  local dest; dest="$(_yomu_distro_dest "$alias_name")"
  if [ -e "$dest/$key_file" ]; then
    echo "✓ $label 已安装（关键文件 $key_file 在位），跳过下载。"
    rm -f "$log_file"; return 0
  fi
  local cache='' cache_sha='' src_label='' out=''
  if out="$(_yomu_lxc_fetch "https://mirrors.tuna.tsinghua.edu.cn/lxc-images/images/$lxc_rel" "清华TUNA lxc $label" "$cache_name" "$hint")"; then
    cache="${out%%|*}"; cache_sha="${out##*|}"; src_label='清华TUNA lxc镜像'
  elif out="$(_yomu_lxc_fetch "https://mirrors.nju.edu.cn/lxc-images/images/$lxc_rel" "南大NJU lxc $label" "$cache_name" "$hint")"; then
    cache="${out%%|*}"; cache_sha="${out##*|}"; src_label='南大NJU lxc镜像'
  else
    echo "⚠ 下载阶段：大陆 lxc 镜像均失败，兜底 proot-distro 官方 GitHub 直连 $label（大陆可能不通）……" >&2
    if timeout -k 10 900 proot-distro install "$alias_name" >"$log_file" 2>&1 && [ -e "$dest/$key_file" ]; then
      command cat "$log_file"; rm -f "$log_file"
      echo "✓ $label 已从官方源安装。"
      return 0
    fi
    command cat "$log_file"
    echo "✗ $label 下载阶段全失败（清华/南大 lxc + 官方 GitHub）。报错尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)"
    rm -f "$log_file"; return 1
  fi
  echo "✓ 下载阶段成功（源：$src_label），进入安装阶段（无硬链接解包）……"
  # 先试 proot-distro 本地包注册；其解包若撞硬链接失败，落手动两遍法
  if PD_OVERRIDE_TARBALL_URL="file://$cache" PD_OVERRIDE_TARBALL_SHA256="$cache_sha" PD_OVERRIDE_TARBALL_STRIP_OPT=0 \
       timeout -k 10 600 proot-distro install "$alias_name" >"$log_file" 2>&1 && [ -e "$dest/$key_file" ]; then
    command cat "$log_file"; rm -f "$log_file"
    rm -f "$HOME/.config/yomu-termux/$alias_name-manual-login"
    echo "✓ $label 已从 $src_label 安装（proot-distro 注册）。"
    return 0
  fi
  command cat "$log_file"
  echo "⚠ proot-distro 本地包未成功，手动无硬链接解包兜底（已校验 SHA-256）……"
  if _yomu_extract_rootfs "$cache" "$dest" 0 "$log_file"; then
    rm -f "$dest/etc/resolv.conf"
    printf 'nameserver 223.5.5.5\nnameserver 119.29.29.29\n' > "$dest/etc/resolv.conf"
    mkdir -p "$dest/root" "$dest/tmp"; chmod 1777 "$dest/tmp" 2>/dev/null || true
    # 完整性验证：关键文件 + proot 直登 uname/id
    if [ -e "$dest/bin/sh" ] && [ -e "$dest/$key_file" ] \
       && HOME=/root proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -w /root "$shell_path" -lc 'echo "yomu-distro-ok $(uname -m) $(id -u)"' >>"$log_file" 2>&1 \
       && grep -q 'yomu-distro-ok' "$log_file"; then
      mkdir -p "$HOME/.config/yomu-termux"
      printf 'manual\n' > "$HOME/.config/yomu-termux/$alias_name-manual-login"
      echo "✓ $label 手动解包完成且 proot 直登验证通过（源：$src_label；$(grep 'yomu-distro-ok' "$log_file" | tail -n 1)）。"
      rm -f "$log_file"; return 0
    fi
    echo "✗ $label 解包完成但完整性/直登验证失败（关键文件 $key_file；尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-400)）"
  else
    echo "✗ $label 解包失败（报错尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)）"
  fi
  rm -rf "$dest"; rm -f "$log_file"; return 1
}
install_alpine_rootfs() {
  # Alpine 3.22：apk python3 为 3.12.x，aider 的 Python<3.13 路径靠它，先行落地
  _yomu_install_lxc_distro alpine Alpine 'alpine/3.22/arm64/default' alpine-lxc-rootfs.tar.xz sbin/apk /bin/sh '约 3.6MB'
}
install_debian_rootfs() {
  _yomu_install_lxc_distro debian Debian 'debian/trixie/arm64/default' debian-lxc-rootfs.tar.xz usr/bin/perl /bin/bash '约 90MB'
}

# 安装顺序（v8.2.4）：Alpine 先行（约 3.6MB 小而快），成功后 aider 立即有
# Python 3.12 路径；Debian 随后。任一发行版成功 aider 即有路。
install_optional_group "proot 容器" proot-distro
alpine_ready=0; debian_ready=0
if [ "$avail_gb" -ge 2 ] && command -v proot-distro >/dev/null 2>&1; then
  printf "${purple}✦ 发行版外层 · proot Alpine 3.22 先行（轻量，失败只跳过）${reset}\n"
  YOMU_ALPINE_LOG="$log_dir/$(date +%Y%m%d-%H%M%S)-alpine.log"
  if install_alpine_rootfs 2>&1 | tee "$YOMU_ALPINE_LOG"; [ "${PIPESTATUS[0]}" -eq 0 ]; then
    record_success; alpine_ready=1
    ok_msg "Alpine rootfs 已安装（大陆 lxc 镜像 + 无硬链接解包）。"
  else
    record_failure_log "模块" "Alpine" "Alpine 大陆 lxc 镜像（清华/南大）+官方兜底下载或安装失败" "运行 bash ~/.config/yomu-termux/安装发行版.sh alpine；或「导出诊断」" "$YOMU_ALPINE_LOG" 1
    warn_msg "Alpine 安装失败，已记录并跳过。"
  fi
  if [ "$alpine_ready" -eq 1 ]; then
    if YOMU_TIMEOUT_SEC=900 run_logged_ritual "Alpine 全量升级" _yomu_distro_exec alpine sh -lc 'sed -i "s|https\?://dl-cdn.alpinelinux.org|https://mirrors.tuna.tsinghua.edu.cn|g" /etc/apk/repositories 2>/dev/null; apk --timeout 30 update && apk --timeout 30 upgrade'; then
      ok_msg "proot Alpine 已全量升级到其源最新。"
    else
      record_failure "模块" "Alpine全量升级" "proot Alpine apk update/upgrade 未完全成功" "进入 Alpine 手动 apk update && apk upgrade，或重跑安装器"
      warn_msg "proot Alpine 全量升级未完全成功，已记录，不影响主体。"
    fi
  fi
  printf "${purple}✦ 图形外层 · proot Debian 简体中文（重型，失败只跳过）${reset}\n"
  YOMU_DEBIAN_LOG="$log_dir/$(date +%Y%m%d-%H%M%S)-debian.log"
  if install_debian_rootfs 2>&1 | tee "$YOMU_DEBIAN_LOG"; [ "${PIPESTATUS[0]}" -eq 0 ]; then
    record_success; debian_ready=1
    ok_msg "Debian rootfs 已安装（大陆 lxc 镜像 + 无硬链接解包）。"
  else
    record_failure_log "模块" "Debian" "Debian 大陆 lxc 镜像（清华/南大）+官方兜底下载或安装失败" "运行 bash ~/.config/yomu-termux/安装Debian简体中文.sh；或「导出诊断」发清单截图" "$YOMU_DEBIAN_LOG" 1
    warn_msg "Debian 安装失败，已记录并跳过。"
  fi
  if [ "$debian_ready" -eq 1 ]; then
    if YOMU_TIMEOUT_SEC=1200 run_logged_ritual "Debian 中文 locale" _yomu_distro_exec debian bash -lc 'for f in /etc/apt/sources.list /etc/apt/sources.list.d/debian.sources; do [ -f "$f" ] && cp -a "$f" "$f.yomu-bak" && sed -i "s|https\?://deb.debian.org|https://mirrors.tuna.tsinghua.edu.cn|g; s|https\?://security.debian.org/debian-security|https://mirrors.tuna.tsinghua.edu.cn/debian-security|g; s|https\?://ftp.debian.org|https://mirrors.tuna.tsinghua.edu.cn|g" "$f"; done; apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y locales && sed -i "s/^# zh_CN.UTF-8/zh_CN.UTF-8/" /etc/locale.gen && locale-gen zh_CN.UTF-8 && update-locale LANG=zh_CN.UTF-8 LANGUAGE=zh_CN:zh'; then
      ok_msg "Debian 简体中文 locale 已生成（zh_CN.UTF-8）。"
    else
      record_failure "模块" "Debian简体中文locale" "locale 生成失败" "运行 bash ~/.config/yomu-termux/安装Debian简体中文.sh"
      warn_msg "Debian 简体中文 locale 设置失败，已记录并跳过。"
    fi
    if YOMU_TIMEOUT_SEC=1800 run_logged_ritual "Debian 全量升级" _yomu_distro_exec debian bash -lc 'export DEBIAN_FRONTEND=noninteractive; apt-get -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 -o Acquire::Retries=1 update && apt-get -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 -o Acquire::Retries=1 upgrade -y -o Dpkg::Options::=--force-confold -o Dpkg::Options::=--force-confdef && dpkg --configure -a --force-confold --force-confdef; apt-get --fix-broken install -y -o Dpkg::Options::=--force-confold -o Dpkg::Options::=--force-confdef'; then
      ok_msg "proot Debian 已全量升级到其源最新（保留现有配置）。"
    else
      record_failure "模块" "Debian全量升级" "proot Debian apt update/upgrade 未完全成功" "进入 Debian 手动 apt-get update && apt-get upgrade，或重跑安装器"
      warn_msg "proot Debian 全量升级未完全成功，已记录，不影响主体。"
    fi
  fi
elif [ "$avail_gb" -lt 2 ]; then
  record_skip "模块" "Alpine" "可用空间约 ${avail_gb}GB，小于 2GB 守卫" "清出空间后运行「补回组件」"
  record_skip "模块" "Debian" "可用空间约 ${avail_gb}GB，小于 2GB 守卫" "清出空间后运行「补回组件」"
  warn_msg "可用空间不足 2 GB，跳过 Alpine/Debian 重型层，已记录到失败清单。"
fi

# pip/npm/Go 注册表大陆镜像：仅未配置时设置，已配置不动，备份原配置。
section "中国大陆网络适配：pip/npm/Go 注册表镜像（未配置才设置）"
mkdir -p "$HOME/.config/pip"
if [ -f "$HOME/.config/pip/pip.conf" ] && grep -q 'index-url' "$HOME/.config/pip/pip.conf" 2>/dev/null; then
  ok_msg "pip 已配置 index-url，保持不动。"
elif [ -n "${PIP_INDEX_URL:-}" ]; then
  ok_msg "检测到 PIP_INDEX_URL 环境变量，保持不动。"
else
  [ -f "$HOME/.config/pip/pip.conf" ] && cp -a "$HOME/.config/pip/pip.conf" "$backup_dir/pip.conf.bak"
  printf '[global]\nindex-url = https://pypi.tuna.tsinghua.edu.cn/simple\n' > "$HOME/.config/pip/pip.conf"
  ok_msg "pip 已设置清华 TUNA PyPI 镜像。"
fi
if [ -f "$HOME/.npmrc" ] && grep -q '^registry=' "$HOME/.npmrc" 2>/dev/null; then
  ok_msg "npm 已配置 registry，保持不动。"
else
  [ -f "$HOME/.npmrc" ] && cp -a "$HOME/.npmrc" "$backup_dir/.npmrc.bak"
  printf 'registry=https://registry.npmmirror.com\n' >> "$HOME/.npmrc"
  ok_msg "npm 已设置 npmmirror 镜像。"
fi
if command -v go >/dev/null 2>&1; then
  current_goproxy="$(go env GOPROXY 2>/dev/null || printf '')"
  case "$current_goproxy" in
    ''|'https://proxy.golang.org,direct'|'https://proxy.golang.org')
      go env -w GOPROXY=https://goproxy.cn,direct >/dev/null 2>&1 \
        && ok_msg "Go 已设置 GOPROXY=https://goproxy.cn,direct。" \
        || warn_msg "Go GOPROXY 设置失败，可手动执行：go env -w GOPROXY=https://goproxy.cn,direct"
      ;;
    *) ok_msg "Go GOPROXY 已配置，保持不动。" ;;
  esac
else
  ok_msg "未检测到 go，跳过 GOPROXY 设置（装好 golang 后可手动 go env -w GOPROXY=https://goproxy.cn,direct）。"
fi


section "AI 酒馆 SillyTavern 搭建（中国大陆网络，失败隔离）"
# 官方仓库 github.com/SillyTavern/SillyTavern 的 release 分支，Node.js 20+。
# 大陆网络：git 浅克隆带重试直连官方仓库，不用不明第三方代理/镜像；
# npm 依赖走上方已配置的 npmmirror 注册表。失败记入失败清单、主体不中断，
# 一键模块 ~/.config/yomu-termux/安装酒馆.sh 可重试。默认不常驻运行，
# 安全默认只监听 127.0.0.1:8000，不开局域网/公网、不做端口转发。
# 官方口径：SillyTavern 官方不正式支持 Termux，社区可跑、官方不保证。
setup_sillytavern() {
  tavern_dir="$HOME/SillyTavern"
  refresh_avail_gb
  if [ "$avail_gb" -lt 1 ]; then
    record_skip "模块" "安装酒馆" "可用空间约 ${avail_gb}GB，小于酒馆守卫 1GB" "清出空间后运行 bash ~/.config/yomu-termux/安装酒馆.sh"
    warn_msg "存储守卫跳过 AI 酒馆，已记录。"
    return 0
  fi
  if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
    record_failure "模块" "安装酒馆" "nodejs/npm 未安装（酒馆需要 Node.js 20+）" "pkg install -y nodejs 后运行 bash ~/.config/yomu-termux/安装酒馆.sh"
    warn_msg "nodejs 未安装，跳过 AI 酒馆，已记录。"
    return 0
  fi
  node_major="$(node -v 2>/dev/null | sed 's/^v//; s/\..*//')"
  case "$node_major" in ''|*[!0-9]*) node_major=0 ;; esac
  if [ "$node_major" -lt 20 ]; then
    record_failure "模块" "安装酒馆" "Node.js 版本过低（需要 20+，当前 $(node -v 2>/dev/null)）" "升级 nodejs 后运行 bash ~/.config/yomu-termux/安装酒馆.sh"
    warn_msg "Node.js 版本过低，跳过 AI 酒馆，已记录。"
    return 0
  fi
  export GIT_TERMINAL_PROMPT=0
  if [ -d "$tavern_dir/.git" ]; then
    printf "${purple}✦ AI 酒馆已存在，更新中（保护 data/ 用户数据）……${reset}\n"
    _tavern_log="$(mktemp)"
    if ! YOMU_TIMEOUT_SEC=600 run_with_ritual "$_tavern_log" "更新 AI 酒馆" git -C "$tavern_dir" pull --rebase --autostash \
       && ! YOMU_TIMEOUT_SEC=600 run_with_ritual "$_tavern_log" "更新 AI 酒馆重试" git -C "$tavern_dir" pull --rebase --autostash; then
      command cat "$_tavern_log"
      record_failure "模块" "安装酒馆" "网络类失败：git pull 更新重试后仍失败（大陆直连 GitHub 可能不通）" "检查网络/代理后运行 bash ~/.config/yomu-termux/安装酒馆.sh"
      warn_msg "AI 酒馆更新失败，已记录，继续使用现有版本。"
    fi
  elif [ -e "$tavern_dir" ]; then
    record_failure "模块" "安装酒馆" "~/SillyTavern 已存在但不是 git 仓库，未覆盖" "手动检查该目录后运行 bash ~/.config/yomu-termux/安装酒馆.sh"
    warn_msg "~/SillyTavern 已存在但不是 git 仓库，未覆盖，已记录。"
    return 0
  else
    printf "${purple}✦ 克隆 AI 酒馆 SillyTavern（官方 release 分支，浅克隆）……${reset}\n"
    tavern_clone_ok=0
    attempt=1
    while [ "$attempt" -le 3 ]; do
      _tavern_log="$(mktemp)"
      if YOMU_TIMEOUT_SEC=600 run_with_ritual "$_tavern_log" "克隆 AI 酒馆" timeout -k 10 600 git clone --depth=1 -b release https://github.com/SillyTavern/SillyTavern "$tavern_dir"; then
        tavern_clone_ok=1
        break
      fi
      rm -rf "$tavern_dir"
      attempt=$((attempt + 1))
      sleep 2
    done
    if [ "$tavern_clone_ok" -ne 1 ]; then
      record_failure "模块" "安装酒馆" "网络类失败：git clone 官方仓库重试 3 次仍失败（大陆直连 GitHub 可能不通）" "检查网络/代理后运行 bash ~/.config/yomu-termux/安装酒馆.sh"
      warn_msg "AI 酒馆克隆失败，已记录，不影响终端主体。"
      return 0
    fi
  fi
  # 安全默认：首次生成 config.yaml 时强制只监听本机；已有用户配置不覆盖。
  if [ ! -f "$tavern_dir/config.yaml" ] && [ -f "$tavern_dir/default/config.yaml" ]; then
    cp "$tavern_dir/default/config.yaml" "$tavern_dir/config.yaml"
    sed -i 's/^listen:.*/listen: false/; s/^port:.*/port: 8000/' "$tavern_dir/config.yaml"
  fi
  printf "${purple}✦ 安装酒馆 npm 依赖（npmmirror 大陆注册表）……${reset}\n"
  _tavern_log="$(mktemp)"
  if YOMU_TIMEOUT_SEC=900 run_with_ritual "$_tavern_log" "安装酒馆 npm 依赖" bash -c 'cd "$1" && npm install --no-audit --no-fund --fetch-timeout=60000 --fetch-retries=2' _ "$tavern_dir" \
     || YOMU_TIMEOUT_SEC=900 run_with_ritual "$_tavern_log" "安装酒馆 npm 依赖重试" bash -c 'cd "$1" && npm install --no-audit --no-fund --fetch-timeout=60000 --fetch-retries=2' _ "$tavern_dir"; then
    record_success
    ok_msg "AI 酒馆 SillyTavern 已搭建：输入「酒馆」启动，浏览器开 http://127.0.0.1:8000"
  else
    record_failure "模块" "安装酒馆" "npm 依赖安装重试后仍失败（大陆网络或原生模块编译问题）" "运行 bash ~/.config/yomu-termux/安装酒馆.sh 重试，或进 ~/SillyTavern 手动 npm install 看报错"
    warn_msg "AI 酒馆依赖安装失败，已记录，可用一键模块重试。"
  fi
}
setup_sillytavern

# ===== v7 AI 编程代理全面最新：aider 每次升级到最新；已装 npm 全局代理升 @latest =====
# Claude Code/Codex/Gemini CLI/opencode 需账号或境外网络，只给一键模块与说明，绝不预置密钥。
if [ "$(df -Pk "$HOME" 2>/dev/null | awk 'NR==2{print $4}')" -ge 2097152 ] 2>/dev/null; then

# v8.2.1 aider 双路径根治：PyPI 版 aider-chat 锁 Python >=3.10,<3.13，系统 3.14 直装必失败。
# 路径一（主）：proot Debian 内 uv 指定 Python 3.12 隔离（Debian 现走大陆镜像可装）。
# 路径二（兜底）：Termux 原生 uv（官方 main 源有 uv 包）隔离——但 uv 托管的 CPython 是
# glibc 版、原生 Bionic 跑不了，兜底实际靠 uv 发现的系统解释器；两路都失败透传双路尾行。
install_aider() {
  local log_file; log_file="$(mktemp)"
  local py_minor=99
  command -v python3 >/dev/null 2>&1 && py_minor="$(python3 -c 'import sys;print(sys.version_info[1])' 2>/dev/null || printf 99)"
  if [ "$py_minor" -lt 13 ] 2>/dev/null; then
    if python3 -m pip install --timeout 30 --retries 2 --upgrade aider-chat > "$log_file" 2>&1 \
       || python3 -m pip install --timeout 30 --retries 2 --upgrade -i https://mirrors.ustc.edu.cn/pypi/simple aider-chat > "$log_file" 2>&1; then
      command cat "$log_file"; rm -f "$log_file"; return 0
    fi
    command cat "$log_file"
    echo "✗ aider pip 安装失败（报错尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)）"
    rm -f "$log_file"; return 1
  fi
  echo "ℹ 系统 Python 3.$py_minor 超出 aider-chat 支持范围（<3.13），三路径隔离安装（Alpine 先行/Debian/原生 uv）……"
  local debian_tail='' native_tail=''
  # 路径一（先行可靠）：Alpine 先行安装，apk python3 为 3.12.x（v3.22 实查 3.12.16）、uv 在 community
  local alpine_tail=''
  if [ -d "$PREFIX/var/lib/proot-distro/installed-rootfs/alpine" ]; then
    echo "✦ 路径一：proot Alpine 内 Python 3.12 + uv 隔离……"
    if _yomu_distro_exec alpine sh -lc '
      set -e
      sed -i "s|https\?://dl-cdn.alpinelinux.org|https://mirrors.tuna.tsinghua.edu.cn|g" /etc/apk/repositories 2>/dev/null || true
      apk --timeout 30 update
      apk --timeout 60 add --no-cache python3 py3-pip uv git curl ca-certificates bash
      python3 -c "import sys; assert sys.version_info[:2] < (3,13), sys.version"
      export UV_DEFAULT_INDEX=https://pypi.tuna.tsinghua.edu.cn/simple
      uv tool install --force --python /usr/bin/python3 aider-chat || UV_DEFAULT_INDEX=https://mirrors.ustc.edu.cn/pypi/simple uv tool install --force --python /usr/bin/python3 aider-chat
      "$HOME/.local/bin/aider" --version
    ' > "$log_file" 2>&1; then
      command cat "$log_file"
      mkdir -p "$HOME/.local/bin"
      printf '%s\n' '#!/data/data/com.termux/files/usr/bin/bash' \
        'dest="${PREFIX:-/data/data/com.termux/files/usr}/var/lib/proot-distro/installed-rootfs/alpine"' \
        'if [ -f "$HOME/.config/yomu-termux/alpine-manual-login" ]; then HOME=/root exec proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -b "$HOME:/root/home-termux" -w /root /root/.local/bin/aider "$@"; fi' \
        'exec proot-distro login alpine -- /root/.local/bin/aider "$@"' > "$HOME/.local/bin/aider"
      chmod +x "$HOME/.local/bin/aider"
      echo "✓ aider 已隔离安装（路径一 Alpine Python 3.12 + uv），命令 aider 可用。"
      rm -f "$log_file"; return 0
    fi
    command cat "$log_file"
    alpine_tail="$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)"
    echo "⚠ 路径一 Alpine 失败（尾行：$alpine_tail），试路径三……"
  else
    alpine_tail='proot Alpine 尚未安装'
    echo "⚠ 路径一跳过：Alpine 未装，试路径三……"
  fi
  # 路径二：Debian + uv Python 3.12
  if [ -d "$PREFIX/var/lib/proot-distro/installed-rootfs/debian" ]; then
    echo "✦ 路径二：proot Debian 内 uv 指定 Python 3.12……"
    if YOMU_TIMEOUT_SEC=1800 run_with_ritual "$log_file" "Debian 内隔离安装 aider" _yomu_distro_exec debian bash -lc '
      set -e
      export DEBIAN_FRONTEND=noninteractive
      apt-get -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 -o Acquire::Retries=1 update -qq
      apt-get -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 -o Acquire::Retries=1 install -y -qq python3 python3-venv ca-certificates curl git >/dev/null
      [ -x "$HOME/.aider-venv/bin/uv" ] || { python3 -m venv "$HOME/.aider-venv"; "$HOME/.aider-venv/bin/pip" install -q -i https://pypi.tuna.tsinghua.edu.cn/simple uv || "$HOME/.aider-venv/bin/pip" install -q -i https://mirrors.ustc.edu.cn/pypi/simple uv; }
      export UV_DEFAULT_INDEX=https://pypi.tuna.tsinghua.edu.cn/simple
      export UV_PYTHON_INSTALL_MIRROR=https://gh-proxy.com/https://github.com/astral-sh/python-build-standalone/releases/download
      "$HOME/.aider-venv/bin/uv" tool install --force --python 3.12 aider-chat \
        || { unset UV_PYTHON_INSTALL_MIRROR; "$HOME/.aider-venv/bin/uv" tool install --force --python 3.12 aider-chat; }
      "$HOME/.local/bin/aider" --version
    '; then
      command cat "$log_file"
      mkdir -p "$HOME/.local/bin"
      printf '%s\n' '#!/data/data/com.termux/files/usr/bin/bash' \
        'dest="${PREFIX:-/data/data/com.termux/files/usr}/var/lib/proot-distro/installed-rootfs/debian"' \
        'if [ -f "$HOME/.config/yomu-termux/debian-manual-login" ]; then HOME=/root exec proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -b "$HOME:/root/home-termux" -w /root /root/.local/bin/aider "$@"; fi' \
        'exec proot-distro login debian -- /root/.local/bin/aider "$@"' > "$HOME/.local/bin/aider"
      chmod +x "$HOME/.local/bin/aider"
      echo "✓ aider 已隔离安装（路径二 Debian + Python 3.12），命令 aider 可用。"
      rm -f "$log_file"; return 0
    fi
    command cat "$log_file"
    debian_tail="$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)"
    echo "⚠ 路径二失败（尾行：$debian_tail），试下一路径……"
  else
    debian_tail='proot Debian 尚未安装'
    echo "⚠ 路径二跳过：Debian 未装，试下一路径……"
  fi
  # 路径三：Termux 原生 uv（官方 main 源）隔离
  echo "✦ 路径三：Termux 原生 uv 隔离……"
  if ! command -v uv >/dev/null 2>&1; then
    YOMU_TIMEOUT_SEC=600 run_with_ritual "$log_file" "安装 uv" pkg install -y uv || true
  fi
  if command -v uv >/dev/null 2>&1; then
    if UV_DEFAULT_INDEX=https://pypi.tuna.tsinghua.edu.cn/simple YOMU_TIMEOUT_SEC=900 run_with_ritual "$log_file" "原生 uv 隔离安装 aider" uv tool install --force --python 3.12 aider-chat \
       && "$HOME/.local/bin/aider" --version >> "$log_file" 2>&1; then
      command cat "$log_file"
      echo "✓ aider 已隔离安装（路径三原生 uv + Python 3.12），命令 aider 可用。"
      rm -f "$log_file"; return 0
    fi
    command cat "$log_file"
    native_tail="$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)"
  else
    native_tail='原生 uv 安装失败'
  fi
  echo "✗ aider 三路径均失败。路径一（Alpine）尾行：$alpine_tail；路径二（Debian）尾行：$debian_tail；路径三（原生 uv）尾行：$native_tail"
  echo "ℹ 说明：uv 托管 CPython 为 glibc 版、Termux 原生 Bionic 跑不了，路径二多半在此折戟；可靠路径是补好 Alpine 后重跑（补回组件已按 Alpine→aider→Debian 顺序）。"
  rm -f "$log_file"; return 1
}
  section "最新前沿：aider 编程代理（Python 版本适配隔离安装）"
  YOMU_AIDER_LOG="$log_dir/$(date +%Y%m%d-%H%M%S)-aider.log"
  if install_aider 2>&1 | tee "$YOMU_AIDER_LOG"; [ "${PIPESTATUS[0]}" -eq 0 ]; then
    ok_msg "aider 编程代理已升级/安装到最新（模型密钥用户自填，本地 Ollama 亦可对接）。"
  else
    record_failure_log "模块" "编程代理aider" "aider 三路径（Alpine/Debian/原生 uv）均失败" "运行 bash ~/.config/yomu-termux/安装编程代理.sh 重试；或「导出诊断」" "${YOMU_AIDER_LOG:-$log_dir/aider.log}" "${YOMU_AIDER_RC:-1}"
    warn_msg "aider 升级失败，已记录到失败清单，主体不受影响。"
  fi
else
  record_skip "模块" "编程代理aider" "可用空间不足 2GB，跳过默认安装/升级" "清空间后运行 bash ~/.config/yomu-termux/安装编程代理.sh"
fi
if command -v npm >/dev/null 2>&1; then
  for agent_spec in "opencode:opencode-ai" "gemini:@google/gemini-cli" "codex:@openai/codex"; do
    agent_cmd="${agent_spec%%:*}"; agent_pkg="${agent_spec#*:}"
    if command -v "$agent_cmd" >/dev/null 2>&1; then
      _agent_log="$(mktemp)"
      if YOMU_TIMEOUT_SEC=600 run_with_ritual "$_agent_log" "升级 $agent_pkg" npm install -g --fetch-timeout=60000 --fetch-retries=2 "$agent_pkg@latest"; then
        ok_msg "npm 全局代理已升级到最新：$agent_pkg"
      else
        record_failure "模块" "$agent_pkg" "npm 全局升级 @latest 失败（大陆镜像/网络问题）" "运行「全面升级」重试"
        warn_msg "npm 全局代理升级失败，已记录：$agent_pkg"
      fi
    fi
  done
fi

section "第 3 步：安装 Zsh 插件（GitHub 下载带重试）"
clone_or_update() {
  repo="$1"
  dir="$2"
  export GIT_TERMINAL_PROMPT=0
  if [ -d "$dir/.git" ]; then
    _plug_log="$(mktemp)"
    YOMU_TIMEOUT_SEC=300 run_with_ritual "$_plug_log" "更新 Zsh 插件" git -C "$dir" pull --ff-only || YOMU_TIMEOUT_SEC=300 run_with_ritual "$_plug_log" "更新 Zsh 插件重试" git -C "$dir" pull --ff-only       || { record_failure "插件" "$dir" "网络类失败：git pull 重试后仍失败" "检查网络/代理后重跑安装器"; warn_msg "插件更新失败，已记录，继续使用现有版本：$dir"; }
  else
    attempt=1
    while [ "$attempt" -le 3 ]; do
      _plug_log="$(mktemp)"
      if YOMU_TIMEOUT_SEC=300 run_with_ritual "$_plug_log" "下载 Zsh 插件" git clone --depth=1 "$repo" "$dir"; then
        return 0
      fi
      rm -rf "$dir"
      attempt=$((attempt + 1))
      sleep 2
    done
    record_failure "插件" "$repo" "网络类失败：git clone 重试 3 次仍失败（大陆直连 GitHub 可能不通）" "检查网络/代理后重跑安装器"
    warn_msg "插件下载失败，已记录，不影响终端主体：$repo"
  fi
}
clone_or_update "https://github.com/zsh-users/zsh-autosuggestions" "$plugin_dir/zsh-autosuggestions"
clone_or_update "https://github.com/zsh-users/zsh-syntax-highlighting" "$plugin_dir/zsh-syntax-highlighting"
clone_or_update "https://github.com/zsh-users/zsh-completions" "$plugin_dir/zsh-completions"
ok_msg "历史建议、语法高亮、补全增强已准备"

section "第 4 步：下载 Maple Mono NF CN 简体中文仪式字体"
font_tmp="$(mktemp -d)"; yomu_tmp_register "$font_tmp"
font_ok=0
font_version=""
if curl -fsSL --retry 3 --retry-delay 2 --connect-timeout 10 --max-time 60 "https://api.github.com/repos/subframe7536/maple-font/releases/latest" -o "$font_tmp/release.json"; then
  font_version="$(jq -r '.tag_name // empty' "$font_tmp/release.json" 2>/dev/null)"
  font_url="$(jq -r '
    [.assets[]
      | select(.name | test("NF"; "i"))
      | select(.name | test("CN"; "i"))
      | select(.name | endswith(".zip"))
      | select(.name | test("Hinted|VF|NFMono|NFPropo|Narrow|Slim|NR|SL"; "i") | not)
    ] | sort_by(.name | length) | .[0].browser_download_url // empty
  ' "$font_tmp/release.json")"
  if [ -n "$font_url" ] && curl -fL --retry 3 --retry-delay 2 --connect-timeout 10 --speed-limit 1024 --speed-time 30 --max-time 180 "$font_url" -o "$font_tmp/font.zip"; then
    unzip -q -o "$font_tmp/font.zip" -d "$font_tmp/font" >/dev/null 2>&1 || true
    font_file="$(find "$font_tmp/font" -type f \( -iname '*Regular*.ttf' -o -iname '*Regular*.otf' \) | head -n 1)"
    if [ -z "$font_file" ]; then
      font_file="$(find "$font_tmp/font" -type f \( -iname '*.ttf' -o -iname '*.otf' \) | head -n 1)"
    fi
    if [ -n "$font_file" ]; then
      cp "$font_file" "$HOME/.termux/font.ttf"
      font_ok=1
      [ -n "$font_version" ] && printf '%s\n' "$font_version" > "$config_dir/maple-font-version.txt"
      ok_msg "Maple Mono NF CN 已更新到最新 release ${font_version:-（版本未知）}：圆角、连字、Nerd Font 图标、简体中文齐全"
    fi
  fi
fi
rm -rf "$font_tmp"
if [ "$font_ok" -ne 1 ]; then
  record_failure "字体" "Maple Mono NF CN" "网络类失败：字体下载重试后仍失败或解压失败（大陆直连 GitHub 可能不通）" "检查网络后重跑安装器"
  warn_msg "字体下载失败，已记录并保留原字体；配色、中文界面和仪式提示符仍会生效。"
fi

section "第 5 步：写入蓝紫星云配色与扩展键盘"
cat > "$HOME/.termux/colors.properties" <<'EOF'
# Yōmu 星云浪漫：深空蓝紫底、粉色蝴蝶结、cyan色辉光
background=#070816
foreground=#EDE9FE
cursor=#F472B6
color0=#111827
color1=#FB7185
color2=#6EE7B7
color3=#FBBF24
color4=#60A5FA
color5=#C084FC
color6=#67E8F9
color7=#EDE9FE
color8=#475569
color9=#FDA4AF
color10=#A7F3D0
color11=#FDE68A
color12=#93C5FD
color13=#E9D5FF
color14=#A5F3FC
color15=#FFFFFF
EOF

cat > "$HOME/.termux/termux.properties" <<'EOF'
# Yōmu Termux 仪式键盘
use-black-ui=true
bell-character=ignore
terminal-cursor-style=bar
terminal-cursor-blink-rate=500
extra-keys=[
  ['ESC','/','-','HOME','UP','END','PGUP'],
  ['TAB','CTRL','ALT','LEFT','DOWN','RIGHT','PGDN']
]
EOF
ok_msg "深空蓝紫配色、粉色光标、两行扩展键盘已写入"

section "第 6 步：写入 Starship 双行仪式提示符"
cat > "$HOME/.config/starship.toml" <<'EOF'
# 神楽坂妖夢 · 星球是秩序，星云是浪漫，克苏鲁是深渊
add_newline = true
command_timeout = 1200
scan_timeout = 80
format = """
[╭─](bold #A78BFA)[🪐 神楽坂妖夢](bold #F472B6)[ · ](fg:#64748B)$directory$git_branch$git_status$python$nodejs$rust$golang$cmd_duration
[╰─🎀](bold #F472B6) $character"""
right_format = "$time"

[directory]
style = "bold #67E8F9"
format = "[📂 $path]($style) "
truncation_length = 4
truncate_to_repo = true
read_only = " 🔒"

[git_branch]
style = "bold #C084FC"
format = "[🌿 $branch]($style) "
symbol = ""

[git_status]
style = "bold #FBBF24"
format = "([✨ $all_status$ahead_behind]($style) )"

[python]
style = "bold #6EE7B7"
format = "[🐍 $version]($style) "

[nodejs]
style = "bold #86EFAC"
format = "[⬢ $version]($style) "

[rust]
style = "bold #FDBA74"
format = "[🦀 $version]($style) "

[golang]
style = "bold #7DD3FC"
format = "[🐹 $version]($style) "

[cmd_duration]
min_time = 2000
style = "bold #FDE68A"
format = "[⏳ $duration]($style) "

[time]
disabled = false
style = "bold #93C5FD"
format = "[🕰 $time]($style)"
time_format = "%H:%M"

[character]
success_symbol = "[❯](bold #F472B6)"
error_symbol = "[✗](bold #FB7185)"
vimcmd_symbol = "[◆](bold #A78BFA)"
EOF
ok_msg "双行提示符已写入：星球、蝴蝶结、目录、Git、语言版本、耗时、时间"

section "第 7 步：写入 Fastfetch 简体中文系统卡"
cat > "$config_dir/logo.txt" <<'EOF'
        ✦        👁        ✦
     ╭──────────────────╮
  ✦  │   🪐  Y Ō M U   │  ✦
     │      🎀         │
     ╰──────────────────╯
        星云是浪漫
EOF

cat > "$HOME/.config/fastfetch/config.jsonc" <<EOF
{
  "logo": { "type": "none" },
  "display": {
    "separator": " ◆ ",
    "color": { "keys": "magenta", "title": "cyan" }
  },
  "modules": [
    { "type": "title", "format": "神楽坂妖夢 · Yōmu Termux" },
    "separator",
    { "type": "host", "key": "设备" },
    { "type": "os", "key": "系统" },
    { "type": "kernel", "key": "内核" },
    { "type": "uptime", "key": "运行" },
    { "type": "packages", "key": "软件包" },
    { "type": "shell", "key": "终端" },
    { "type": "cpu", "key": "处理器" },
    { "type": "memory", "key": "内存" },
    { "type": "disk", "key": "储存", "folders": "$HOME" },
    { "type": "battery", "key": "电池" },
    { "type": "datetime", "key": "时间", "format": "{year}-{month-pretty}-{day-pretty} {hour-pretty}:{minute-pretty}" },
    "separator",
    { "type": "colors", "symbol": "circle" }
  ]
}
EOF
ok_msg "Fastfetch 已中文化单栏精简：设备、系统、内核、内存、真实储存、电池、时间（首页走原创星云卡）"

# v8.3.0 首页真彩主视觉：第一方原创程序化生成图（星云/星球/蝴蝶结/巨眼/触手/五神），
# base64 内嵌、安装时解码到配置目录，chafa 半块真彩渲染+缓存；零拷贝任何原作图。
mkdir -p "$config_dir/art"
rm -rf "$HOME/.cache/yomu-termux" 2>/dev/null || true
base64 -d > "$config_dir/art/home-main.png" <<'EOF_ART_HOME_MAIN'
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
EOF_ART_HOME_MAIN
base64 -d > "$config_dir/art/frame1.png" <<'EOF_ART_FRAME1'
iVBORw0KGgoAAAANSUhEUgAAAtAAAAGkCAIAAACXboWBAADdd0lEQVR42u2dd/wctZn/H2nWuIALtjGY4m4DNs1UgwklENIDCaRy
l3BJfrmScsklufbLhZS7XAnp139JjiRHSIEEUgkhISQYTAmm2YC7TTEu2NiAcfmu9PtDu1qNRtJIGmlmdr+j17xgvN/ZWY1G0vPW
R48eoTEj50INE0JQ44QA90VWU/nszwJHCEOThkcxUkpqnsPZk89gJ2u23dUUo0fObC8EUudq2h/5dCnw0lKroY2GNur5FA1qDLei
y2a7/ghS22KsY9EhZGkCEeD62nLhKWqdT5cCLy15dkxnnnjhMG3MDW00JrOWxSUezXNFSmu23cWOBjpjDyYR4DoXbn/ks9J06RWf
DAMcjDZiMUe95Y3+o6KGNoYBZDSP3KSGOZpU/x7e543e+cAt/L/D15APABg1tNFY3KYoGuZoep5ij9CAkX3y9OGIRRv9MkkxAJMp
DW00NmMQi6hx+8gWTv/6czTOHKUVdTkpGdGaNAzJFwFGgJyO1L+qRgptPhG2faA6Dlj7ddzjWpesDoQRQqiZYXSuSN0U4b30dZkA
0Lply6odIGx8I7Qmj6DM3lkXvvOJtQ/UNPMx06VXfPKK847cN+GUR+7/jfg5rlf9q3GT7QMBo38Ndt8O4sPboboSYT/WquAl2efY
gfv4VXr0h1Vn8swL/4j/d1jZL9FdVHIdHY5qrXMdbWij6Qdj256GM/qHPPoXOxrmKDOTd97yP/y/dc95HNrIfoLqEvjLsTso9VUF
6qri5dkhfzXrcYa7g0Ltq1atUrBpckqHc6WrnUuHdX5oU7WK5Dla3kSkuOK8I9nJ7EUnrln6ADu/+jdPsJNWPzaYfqSNehRcQxv1
Qo3fHPpSADhv868byHB9ZD8LkSrwmLbh9PPfxk7uvvXb9at6NXMjRRgGxtW3RA/N+niqXn/1lcK/OvBxhcAZ/ILqFI6+WFbUD5kc
mLCS9U4BcnvagkX3rujFjLr10PPmXXwhAKy88RYAOH/zb6BJ0dKth54HALzAxdKmwSwEkWijtswBfbucp7bZTtn+ukpo5WSSCR5X
nHckAw4RR6pXOJpFzA1tDBPaAIBT558hMgdLzAreemPnnw15BOcMXsia2ogCYQcGIH3UBvuROfo023UpvVJEkeuvvpJPsqTFj6oU
jkbeGK60MdxQQ1zXKtIGlzeyiQkeDXlE5QxJ5EiPoYuSx+nnv6X+CkdfSx3l5PmM489hJ3c99NtG5Hj7OR/95m8/66RzSLRRvcLh
asjP+oO/uuN//7npT/uVr420cdqCs9jJPcvvGDDUYCmrbSgTt5FM82iwwwM1DHqG5Ysrgh133/odzhw1p41GM8ilDXZuyRyNyGFO
rUoqeF/YxkbeqIQ22HmlzBEeNbJG0cYiNlMtASWNbNneeqOpSAtix923fqe/2mZ/MUc9M5yy5fXbqTWbpk04YeOzD/YJcPhyQwX2
u85rbk3ZQJVDW7CiCJzf2jrw5j+nJW3oBY/bGrxIl+e5fpJGLnNAGPeOqHWVhKu6ONSq03IG0Ahhg0WnFQXxTO+AUaOVq9lMHjnh
RMqYY+dDPpbUK6st77fdN7QxeKnvVuoOA9ooIQZ5RvAY1uTBOAOKzZ44vVxaxwFrUDfVvou1HVNFuOuh37r6cPRXeuLZB46ccOLj
O5fbXHzmCRcsPn/+qp0X3PngrywLP+vAAd5OowglEYfvmnTGCecd/653PvS1r9/14G/ignMtzayjbUM1eQR7S3zqgjPZyb3L7yy9
VFGBB3S4+NeO8oYhMd/Slw4/7Pi1r6ShK8aXusxVFTNwkaxjyNsG4qqSbhKTAmmg8qztOl7bB1x0wvkAcMUll199wzUAsPTBW7uP
1i5D4ShOGx7pjBPOE8+jMke9mb40eQOVnFsjZ8SjjZJQIyxtcIv7667gMfDk8es4ksa8iy/89Y1gzxzspfuaORQHO0JKEwihEFa8
JLUkUG6blEMb0ieMORBKXJmjmlUqrvKGSBtRmaPm8oa1/UZ1yH9QNqqXsOH+ZPlf2DTrwKlrX/DDjtLI4/6HFEFRTzr+pX3HGQVR
oDB20Grz3yfMYXWHaMwR5jXV1iEXAdKJHH/4kr/g54vPn9/hjLFtuORydj53/EJ+gdNaWXTgqGMqGafnXnLW5X/Jzxecdhw7GXnY
vL1Pr2Tny+95mF9w5zVXBTY+9VsD0l/LUiqRwcoSNny+++sp55hN5qZZB4r/9IAPljpTLVtCzjrf35243X7hJ7N/nXhLZ7L2pBMu
CIkaU84JxRm5MLfyxlv8SqyYqav10NxDMK80t/Uz6kKWSnvTbm6qFrWXKxx8SgWEWRXXVN9lsXdc8y9dy4DJgx3nHebDwc4H0pGn
zuniP/grdnJjXiiUQaWNEuezUvzhBB/yVEth8rj/wV8pOYMn/tf7H/xVceZgnFEcNSSAi9aZFfEnrbWXpodg3qQ+SxZet0sfvFWa
VfGmDaj/5m1sVYvoMByJNhp5w5I22LmBOepNG9WgRq68ERw+pKkWhh2nnvvGe2/7vquwYaYNiTzYV/ywo7ik4Q0ZHU8OXzgrgB2R
vDqGHXPUceZC2JSuNLSMEddLZI4itAF9tFvswC9SqjNtOPVQA0YbxVUNS9oQScJgOF1nXlKCxyOb/9KaOXKFDYPa4SR1FJQ0QikZ
BZmjMHY0zDGIzDEoaemDt84dv7AgbVQBHC7dtxS0466HfovvOT0GbdRc3mhoo39pwy9Zwoe9+MFt+b/ceAtMOQfyplr8aEOSOszM
4c0Z9oTh7QdTrBWghjma1Dcih2pWha9DCZ5aTZXoa3mjtCjgN/7vP9v7cDSo4Spv2FtNS/FDZ2uVUy0lJ4+pk3Igo7jIUUzqqPX0
SiNyDJPEZk8iMUcLASqzNpRlPZBr71CVYTN/15w3FinrtAVnWUSwCJDzH/3vZzlB17UY+1vYCCh+5MKH5Ft6wZbf8T8te/CWIvKG
KHIsPKFHFb+a8hInScMSMoLLGKG6xNpIHUHWdiZ1CgjmndUqlhQJVg85Y6j3wmvsdLVIaXc9+BsWdSLbEIo3DXTQqGP7CDgWXf6R
pfkrYJFrv1BP2rDJ26kLziyHNvoB2gLcLSxq/GrKS0oIvB3EPLPFtBds+V0Q2uBp4i1XLjzhQoYaNkVRFWRIRSHiVwAb62Oqa8cc
UK8gpN75rHgZs3sZlqF4lSYLlQccZXk+VkIbFcgb1WoAtaeN6oWNMmkjlNleeeMtE2+5MixwbL/wk04BSCqBjFoyR1hjUx/mKMeC
1knkaJijm4a1D0dxA3PacWff8/DtDW30O22gvtsPz9o2Oy14mXfxhdtCZ0ZJGzWEjBK6Gi+vDhquUQSZWyke1hOVMrGiy2eRX69P
GfZtQyhH4RhIeeO0485mJ/c8vCR4hksxgQ1txCrqCuWNIlrCiFefFFDe4CLH5K8sqfnSkhJEjgIKQaNzBM9kM7FSjcgRUeEosBN9
GcPNtJnx+cV7Hl5y2nGL73n4juAZLmU/2IGkjVoIG/WkDXBZ8FIy6NRQyZh38YW/uhGCM4eX1IGmTliw6dnlgdrawOgctEAmq+pz
qG8BemeYnn78OXfbxZIQTXbw6GHRgcNbd4D+Sfc8HH5Jal/I+w1tDECyj/YRG32GW3KyN1MnLGD/HTjmqFc5l1yA5aTTjz+H/deK
OeI/WayZDgS45hWxTxGnJvJGQxt9J2/kEkBsCGA/UcIPhRQ5ukt5K6yBjDMC0cYgNf/+7rfLGfDc/dDvAOBu92iZ9hb8yPHz2RFA
4QjCDWWF+kClZynCUlhUQuZrMplSjUbSCBuV0EwfqxHRui/76ZWnn10hZIMGajW0eP6rnljRbrCeKmTtJZV4j/pPjvh97Z6Hfmdf
h8XytLH+R4w/RiSPJ3c+CsbpmOhTKjVcbVEDk4MCV8WGNqJl/k2L3s1Ovrf0q7kX3zLl7H6UN5pkEDluuREu3HJ71B7SfTq/YY4g
v1Dx5Ihj6VW7uidMatVs7gP1zy+iCFmpu69on9OG8w3ftOhdInl8b+nXzN+/cMuSW26EhjkGJq288ZYLtywJUWNpXi9fiZGuCXMU
7DOpRekH9x4tUnR9o47kpgQfoMqlFiri0oajfeqPxSmVllVDG+XRhl+6cMsSFrWzH9PkryyZeMuVAW/I1sT2OW2UUV3d21aNvLYL
9wzRv16ziVRUesZizQBs3PGg8lyrcDSDmJrIG8Mjz6iK9lN24TQ6xwBpG2ErP82tqC5iQY10joHIw3DIc/hkwxk8qRWOMy58Ozsa
eaOcrJYib1Q7iKktbSDDDcU5FMN8CgIkHf1rZfvinv08UAkrddRF56haQqhK5AhgRIaVmyMaO2pBljbEf951yzcb4Iia1eExmVJb
2nD9eduv/HLKWX0kcjAseNmWOwHg9w/eFCTe6MRbrjzlhFcAwC+nnAkA/VUaoeUNKeWMjB2dImg5ucr/PqWVZoDGz2HAPNOYuSqa
1UhZauX3n97GpgzgKJ/aqlkKG2k32n4Yu4iPgYPWvrgOTC/beucv+2FihaHGRVuX8nd96omvvPeBnxdkjom3XHnqia9kN2Q3v/lG
6AvsWHnjLS/bemf83RgUSwdPOubk+x+9j9Vep7mVQHEhA+gcxQxVCZMUKDQ3eOdZFDlK2ra+9EQzwFGGluBQ9IePnfvUc6tgABMq
QGVN6IiwtFHSyqw6Mwef6WA0UEISsaO25MFoo5SfwhJ2nHTMyd7MgQBHikXdb31sblgOXalafLfPjb8TG0VafITGjT4u++npF/wh
O7n7V9/yRTYfGzl17Fx2ssmKOVx+IsQwHfXlrrAF5Q1cm6ZSF9pwrQY3H7KoVsaVocbLt95lLql77v+pt8gx8ZYrTzvp1caRD/3F
IWfUDTtKpA211MFpQyinQgPKaka1RfcAo5Gzl79zPYr7vqkuZ7V61+mCCvNzauAoaBWKGNGpY+duslU4+gg4Gtrob9oo6AdaE+bo
oMa2uy2vv+f+nwKAE3awVbU5tCGkX0w+vSbYURFtyMxR1Aw1zOHLHAgQlK4SpeCjfrMqQkGF+bmAUyphbGcU2gjzeMNrXqOhjUF6
6QbUSLrP2E73Kbec/l7GDfZSBxc2bjn9vRfe/W82X2FZ+kWfuHdES9hg6lz9OerAHAjhEvY6H4COHUNn5oL6BGKhpZZTkD3/wikc
Ja/zaeSN4SBvoHBvGJfyruslcnBHjVdtu8f+W22gt5z+XnbOuIFJHTq1g8cK47Qhftc+MbWjEvKoVN6w0jkcB8DVM0fNRQ797Unp
BUXT+aL1ecvBZ1WywFHyguxS1qaiWNDg/V004CtTyiW8QOiGwmQb625+0yGnlWZKGWo4cUbK9p/+Zz0R4u5/5+dL7/9J9uJFJ70m
94tO6WeTTysTO+pBG7YWwNoWBbFGtFhmK1wlS3MbeASnSFL49VKX5y8jtnqIUqL9DhzI79oqgKOqxSmorDcYBTj6hTYMa2eUNyyB
OQqihgQNrtxQ5LuVYMfKG295+da7MnYjyjDXqY7Rwq6FIZij2sgcYb6rK/YaAocyVzR8EQ0KcDTyRiNv9BdthOUMm7vFY47iqJEl
BiduKPLdSrBDSRuu8FG+E4DGBtAaMkflIof57bhlz+Y9UxLn5Wrxsx9EDi1wNPLGAMgbDW1EpI0saiB3d6KbJp8a0IL6OWrYE4Ml
NxT5riV2hCUPG9qIYL+jModSDxmmzIGK5K1I1xKNOTRl0U8iR4Wbt/WL/3/wQOb1LZzhQxuuqCFxBirgs4zDGa0gkoY9ixi4wUAb
QRJ/xp+FXc9iXAGSfcviJ6TSQFvWcZmQtIG7F38UWqFQ8v71yDtvwXZfyPNPL0AkqDgAhnin/r86fvQJ4doArlWNkvv5epBK5H3S
UcFXWLJg4Jd/VFI+kXix5beyy9uUhPGzyYUmVhhqvPqZ+9wHT+0i0KBkDu8vFhQ8ChbgK7bebQOXNikNH+X149aGnKiGnA4mp6hM
UjPv0fLMunXZIgqpWLEWy2S7L6WcgBxh8LrvgMM7KkMtgKPW3hvDgDacUAO628A6EYaIFwglhi/+dNLJHibTGzXM2GEpUXgDR3Dm
KIIdEm1gpHMqdK5pXfLoD+Zwgo9KmSPmdxEGa5+YEsijo39Y1z0KtJT1sQ1wOBjQRt4YENrwBg6XHCKcV2FYbyCwReJXhE7MwVDj
tduXpbNCAIC4l7/IHE4TIq+457/Ef9502h/bfzc4c3hgx8obb/GYhHKFDwqElh0LshBz2MDHgDBH1k5ZBDsvlTnYLzssRyLxq1nN
gKORN6qWNyqbTKknbVx2xhXX3XW1Uw4xJBYZoJC+rKDfSy5zcJ9QGTW0fYMDgiBKAeDnp/+JU545czjRRiTgELEjlzz8aMOPPLgZ
oJVtDuLJHAaTW+hZKptYoVrUyMlbdcARlDlOOe7M3z98Z+FqFoA5hgNwNPJGzeWNKNoGAw6bvCFA5ml7ikDUPA6bMHfzzpAbGuuY
Qy1puCdi7LZcoaGIwhGVOXIFj+K04QEfoiWIRx5RmSNlAftR5LDpN+opclgXmgE4TjnuTHZSkDmCAEexVSqekBF9CUYg+kFBs6S4
28L5py5bcW+18kYdgooWzKc+KgbOkzRwbieFhO4KITh0/FwAOHS8M3NQVUElyKRqFEeNzmMipGQORJOfn/5u9w6x0Bv/xel/JiFL
YVub8kdhSKFbzMK8ajQdeNu9TlIleaT/hYWpNwSZPWuC2GyEkPVdE1pgoSkCQos14wIrVtwXVvTarvqLWHC4Cj0t4V3IvchRnbJi
T2EsN7Gvk97v7x9eespxi37/8FJNX22dT9Gq+sJHMYWjmwPkXG/qDxzBV8OiLG2wky5z9GNc0TJoAxk1FB1VXHrG26+/65venCG2
fKmEXGnDBjV+PHEhs45hUSP7swBtSjqP70Ebr7r3vxWiwqnvcb1PWOYwSEccO1beeIvkaRsKO9LqAdJUOar6pcCjZ3EMivTqSwih
xR87/ICDNUY3ZwW5Z6MZyLBUfsoIrmVbVuHjzHrt0OMLHAUUjrrKGzVMSqO+bMW9GYWj7+SN+KhhfD4dbZxwzPGLz5+/aufxDz76
kA1q0DTUsHNd2fjRBs8qVg2lXrt92Y9vZCcPdskgjAnEchtvAQYCQ9W+Wd3CEBI0YAMjjJ/e2DvP2qPMDyZFCpyDBVG4Hrczv4TA
xeE319yKe7RSJD8YRxDE1mCG6HSoV5/jyhzC0nSczxyqqoUhf8tdnDfbhJ17WlQwWIuikC3UDse37BWQA2E/5iigcAjA4Rn7cxjL
G0F/EUXLVdWv0kvbOOGY4wHgiksuv/qGawDgwUcfMnCG1KMZbKH76AZl86mijcTufu3c7tJpIPGTU98ZRN7wFjkMd4sNInaDxrZX
m0qMN297qCOu8GEz145oceYgRcby9swh77hmMOGZlisjQl7JEKvG5VFSJEjtpI5SR3CRg7oUplbhKHMjclSGlap0TF5uhgxuCgvP
e31HSvnNDyMUFPZpd3ZfF2cx7Yua/fv4Y47P8sfylM6BoTv4Q2mTH0ruQTTJ5g9h4g4ZWi4RetIhJ87wpg0I7X39s1PfY88cCgoM
EEA6PY6Uf4J5e+RyHjbDixSlxWB7HEPQpvxyxPkTpA0soWV5r2kOjIRncRc8zG1bG0gNWQyAwddbIZIhxEVDyakeCqHcF2cbqxCo
zzvzwgY0YcxJBS2rSzcdnWwCzREE3eQl5uIUXZVaeO7rxX8uu+2GOAUVGJLcOqVuuvT0P+Tni8+fz04WjW0vfa5jpJfcuoJfcMPd
385WWhyuNGgGJorfOgk6JPjxKX/k8a3X3Pv1GBDjpHOY+5EgTn+5UkrBqmIp1bQtcMoAKD7eIeE0JEsDplNi6u5T5laoAWpljkBi
JXU4jQbtf825zrSgSVErbVx5A9W4rUUtupS/xQ/u/l/+z1U7F8wdvxAA4Pz5nDMYZDDOiIcajDZQjpEoI3Z7HyXs2OFh6z/59fTK
FT0BKwm7VS52MMQ0YwcBpGOOBBCfoLF1tJSesQB/dB08abDmHr+XFVtcwJ1fRK+aeIPs3JdVzb4pMSQHNBx9QMPWeY8NS1E35LZ4
eLaumsob1rQhjfmWP/awdPUNd38bIQVqhE6JtPQEA8oe5pfCU7xcRpI3LK9R6SLv4T1R92ilD/FPbl2bx7cYE0hH+G7X7s4JwmZx
y+D2wVkEAWaHc89erNkI3ZTu6ZBn/5XuCzy+e2JXAC6hxZXSq+a/JhTup8oHDlTib5VsR2sqbwitH9ncXZxDyc6nDABtSH0ZBsp7
2Bvu/hb//MZ7vl1KZ5KOPUqRvZJRpMvDCEtHDNrg+YxUdj859T0ALeGQUitz+HQ9fvARfcBnjR0MUfyYoxB5iPBRuO8SD1rgbeAu
rHgkRhsnnvt6XZWWPi8IJSK7+hppbPua/M1RSSTg58MxwA4cQYWKYt4bRpefvlwKa9XZoZyez9yrcvN/yelvu/Geb5v7rOCoARaT
JkXKH7v0WSSt5XrTxmt//z/8PFdt9vPk8BZIAAAKLPGtcoN5xfui3hlGeudWA5H47MFBg8cOabu3AmRZG3Xt7oRzLnnwtze4Z9X2
5044duGDjyyzuyexq6gk1AuihVtDETeOQhBQKyGqdrRRWMyoaylFljesC1lUNQTzb7WPWgjaSETaQBSZhQ2/cZKTgKH8bvD6Uz8J
2l//8JU9khiPYaN26HJLUUIAEcF1w7JJOmseoecmzTsqF2+5yhrrQRv2necJxy7k/w2lf+A6aXNF3j+aMGZhgR+OXQreu7Wh2D9X
XN7IIAUqoRSF6JnYlbsLEUOITopnPrf5IQQXnyYrHHzdY6Jl/8T+BfciOSIe0csI+9aNJXijIgA/PvkdxeUNy+QtpRQQORT2gFKa
J360VGXlNGJzGp0n1FS3U7di0WAJMu8pnzeWdXRX7N6Q2n/Be6QrpkvPeMd1S6/2M/moXipVJx1/zEkPPXq/nzpifoP59ZPmv8Ti
IpW3J2wLFVqTWc+Eyv0xHCgT9tUA+z29PSBaXWkfgx/sNnpA2rDQ4ritJfhcE+OuvM6DoZxCR5qrSbYfxKhGI5IyaYN9y485fnLq
O/1+UW+cRnT7x/2pTk9fMRIwyfVEoaiZySOxrmCpCKcIEyAooWIlI849TLcSUtomdrsYYqCk271YxPQEgbHj9rpdmq9ysQXbTZpY
UKZEGzbqCFVvkSMvcsl3DmPLoIAY5lZCvCrkW4aBxhP9zxhhdcKY1V7Ktf9qlcIFFvB3LWijBajVPdepxwh1pOkf33ut0+jToJOb
F5hIDSHGREaRdKMvbVTDRr7qSF7lGiEcDv68OdCpqD9J+ijS0Km47QemWDwcHz9JELYcW/KZSpsJF1pKh5OjHcbnDHbE7U01k5V+
0wgYMEZJ1Nx6Khw17nz6YKkSKn9qDXlXEVxqxqggb/g39RRtQF745wR7/FbioGroG16tICNIuvi+b3g/lLfI4ZHmzpnNTlatXhOv
Y+UDUAxI1DnSNaQFzpMyWpGjhx0AQDLok2YOYrfXaW6EDB7bg/2XNTfWy+kED8YcBZEAI0w0Kn1A2pCgwaBVYNPwIyHFtjdyrXJl
BPMoj94GLVWPKeHlDTGUQzVF6q5mdK5FNmMgiRPYGIvTBgaMAec6xHnRBvipGuII2EnSYEscLY/+lTeK4JcTqXDakM4jDUB53UgQ
1tWQ3Jrjg784L/4pxZhiavxdPsNodksnmtXmZsGDos7hmo4/5vjF58/P7kjAUCMUbThJFLHFDI8qhwZlPNPyLov4EIC8LkRev1Ty
68QRi035XIEhyO1uvb1YldOKSB6dkW5viCwbPyIGdw3mCooc3g3KNQYIEVeb6gEQ7Cu53ma6JXNFaOP1931L9MxV/4TRvFz8+2/e
eMrbvZkjiDOH7h1lB9OGEbbU77F7EkrMu57ijiBHwS68rKCLJKY+g+bQSvc+bR1ziItv9czh31tSROwhQeSME4898cFHHhRy5tTJ
tNVjkDhg4f1FD2lEMLWsN3CSOjy6fWqfMQ9P2BIMbckLRgZFpkEFb4DLoahsPB/lNT3u0QQRyt7EclCCMTU7h9qXpX5da2o+PsFu
I/jZs2cmpQxQmBTEjoDaxqwzz9WVV7xn+fEpf+S3GNhGZeG3FX/C8HPZlcns3DzuQgjZK1W2EWmR1X0AEgqIHX6NukjPYyl1KPZZ
PPYE1lyLBwXAebTRfzYBIXepA/m8wKhPcfCYkyMrHPGBA9VI3rAoGBz8Xec8QhwXVmQKKCSPolx7kOLChlKZMKCGvqgKCRuzZ89k
J+vXbvAuao8ldT88+Q+LyBtZ2lh9561a/UqfvEUOALj4vm/Y6BNKH47iLjXsV2zu0yZtm47RdTiY4wuSr3tRmtrNlUrVieasnPSn
ScnbQ+TSN5zRqw+5+yz+4K5v+tJGfVNB/w9KqZPIQVwuXrjgtGXL73HYrd69Y/IBjmY+JTxwIIiY8wjAkQsQVoSB1PMsCFD+o9nS
Rj5wiG4mmVsGmEaZMWt6EdrwII8itCEBB2OOtXfeZuzUqE7zKCi06JhD159W5bpr2a0HZo48/mirbBsjj2xGsoRRkDly9S+ucFxx
yeVX33ANO3/o0YcKaxtxdYZC44DCwAEAhLRjVM6FC05jJ8uW3+0EQAPAgv06n+Js2b3WlLrFB0TqOY7cQ9Tnxel8myioDrQB8k4N
ZtqgiFJEc6dRbEuSIhvaQIjY00bW6zMIbbC3YONSGpY2AMBMGx3OYIc7MZhTLq8UicQaMFn+umuQVuw07sociQq12avK5iI7p+k3
r8H8TBOL72bZojhtOPTUug1izP1iLayMaz23yvay5ffw/8ZLLesGUJ4rBnKLzlsbILbpcQoEM/X9bpgo6cFj62INgiCa5CACzgV2
K0kju/sTym6M0mkdidlfgRWOsSW1fEuJmOWTbLps2TXiP69beHl0cxu0bkjE43pzy10nXnHyG2667wdOP8HujPOmRHs/rxlZujGH
l8rQkUY6zNGGbujSfFUk3a9S/ziebZshwfLHHl5w9HH8nH3FZk8ZXGDYJ7fW+BtatIWagKFlKY3otBCEEFB1j6ScbcHW+9w9sOL3
XVx1cB21rFGF+sF+VRQiZgVHqqzgO+lz/DHHPfzYinq+OF1nZKYNYBEYi9GGrtroacPkHWkwP2dd+gfs5I7rvxOQM1yTyB+58JGV
N4IARK7oEvB3+RvJJY/suzNMHiEECeQsGsKACRDMmYPF7SzaxfmtBeitkWHhPaSGQwlGDLypGTuwL3Ow1pQv/i9/7OElt65Y/tjD
YrszM4cHbVS7F4k0Nmjb7VeXE9iUomy/VDxiR27hF1U4oElloUZHaQgZbttEGwBw3NHza8sc7sVs05AsVrWo19EkWh6yow2po+O0
AQBnXfoWS+bAoTeGuGDh63617EcVih9lko0leehsD3OP5cyhG8wgZMUcHamjOuYQqzrJhBRjrYlS3HtOSvuiH+g72ij8vIo4Y51q
pWKOmqeowFH2iqywtbdSVQMVLJCHHn3YW+FA9pspaL5r/qKHvFE32ogwwRQ+kuAFC1+XZQ6D+BEPApjIUQJkFHlZa++8bdaZ565b
ehuy2q1Ca6AZc7DORWQO3cIrGy9Cb+YQqn2LZLayw4gQis0kVUDkAHXs1ALj7CIzKfVJCU7apKjrKDM+0SgRRdq2Blv/fP2GvNVm
CrluZ4DsyjnYhig5tGHhBsW9U6Ujl1QMV8ahjfx9K3ThDUTakPcHL4U2MBAcZ8dLxhk62ogkOcycPb0qSSO3pvN3O3P29MXnz+dZ
5X9dt/S2IP0PryEYoAXYHFHGMt4MSievmtYCxbwhyX0kVA+FAHt+q+/jcZhqCK2VabbYIHDigae63SiyQ6d95a4KOJDy3aOCeUWB
mxCy3QREGjm5CirZkBvmy6S+MuldkASp42qqMJQGwvbdmTGIkywWnnXpW9iJbj7FjzOyBYVC7OxAQkDPjFkdEx5qGXCMxDLJl2LG
y6rYsAilueq38wtw3X2esu1RKKRHr1SX6dQ1Xb+UwgNfStulvWus9U2vS2rrXqJ6s+K27rVaFz6x6AoU9cLcJen+UZgaI78q1Ac0
6lpiZhXBQdLIrlB1GhLpRkjS5wvmHeO0cYrlIrrONZFpw1tbKkwbinTH9d9hRyhVg0JC67HLgy4x411/2jB/ElBZEYSE/Oibzn0f
wvJh0RBwd9MA9SqNPJGDFrYBCCUIlVGN8cDtFKbUObw3bn3l5R8sS9fQDMvedNZ7vnfHfweijMgRUiuTN5DDs+agRoSWg1CRKrhg
7jHsv8tXParOKTVgR47nh1R0SYR6zuWNV5/6Rnbys99fVwlt6H8rjKpRz3TWpX9wx/X/W7dcvWzhJfxcjG4Jl3R8ZsXolr9cdkPY
boqPPzFChELe+mq5fkw86Kjtzz/ugCAW4gff8FY9UW92UQGggESd4+LT3nbjPd/2wI6S1Y4mufevNPi3mlUq0eQNtdV3jfBdaizR
5aselWlDl32qHgCBwcsMyUaUzQWEsqZZ2gCAV51ymZk5QtBGyzqHPqpGv7QNtjCnWuZg7UWaHmIMwf60aueyzqdCdMuokgxnDoQg
QYha6Bw8/xMOOsqZOTh5qJhD53yqsBIZ7BDbNe3IJPTi097mzRwMOwzMYf5rk/oxOQAHLkNVsO2Ry598oYB1swbS5xSFyXC+O0XQ
N8J8U1asWiU5qVCliwAyCx4ZtSOd024MRLd9XA2Q4fn1NEl4z/hG8vq0pA2ObsVNdZG09PpvL7r0bUuv/7Z0KxK0cGzyabhm49rH
p806SvrE/tn5s+i+kn1YLFVSlF8gCWBm6Hc9/+TM2dPXrdmAPTpKPXMAQAKIeQ8g88gUISDCx9nQ9fd825s2zFIHBmzpnqB7F669
o2HHYN5REBqlpbvUf9Uq2cyjFlvT5D48RmAZvaNUs33SeZcGGjRUQBv6zEShjXzU0M22huZCBIn2QAmg1NNd+OZ3SQ+effYktKQx
eLRRf3cNHXNEopmA99m49nHluX0GDNkQ/6TzuHJ6inVrNihvVbwgPGYJlUvJitCGhB3ZIvJ+4x60ARZ78ZQXPj/y8P6yM999xXlH
Xnbmu0vuIpLRBxzBXIgWLjjtda+8YPP2Z57euol7DCLAvTVlxUqA0cZhM+Y/vf4RPf0gm6P4u6DWvyUWgtnAU5WLJdLrIgZhw7Rf
Se5aVubGAYluUavrYtd8qambJUYbs447ee3yZRIgpn+rKGcgQAAJezsYyX6vqzatmHt4Z6q+M5+CsLQnApfrsP7lpou5BYBLPDyG
JeoDQcWhgbhPcfZw2h4soA/gzh27Wnsm3v9IzrYR02YdtXPHLlfdMaf9dq8xP7smGG6q6PLn2NW7gYizJJDePglRbYfTNQIUiW2Z
9jxQbTrSnGEkP1JNNW/XpyD2mnfjZhd7KLannYpgkO6g2TcojOJ6r0AdclT3CJTRBgAsWDh5xbJt8486ecUT94UbBPM3oq4DnTa8
cEFvcax4HjDd/5vr+X+rTdSl5/IOROZhxXP6KYvdgzBqMe2hCsOCbvne1wHglu9+rTRJDWtc8H72++vY0aEN9zygft1AUKpRtZ4C
V+4OGJs2LBObeZHmX8I+e5Ea2C03jzrRW8/iM3RLfwVTmw2kaBHqpYPRFB1TO9rcTVbVKFPnaCkJY+GCU5ctvzd4/2ukjTouYcof
zYjyhjjoD/5bCBXJZ2nplu99XQ5ZGLS/YNMoDBlxtLC+w7KLqx4+2InaDaL0xLw9XOdcPLpfYz0cMs+M4+66FveQwGoPjwRQWwkH
yOSwZQhFylGjcqXNnAi13Q7a4OpR2/Tyt76fnVw0fdrhMzuZn73oRO5d/8KsD/KLf37NFy3B5bo7vyr2mTZeHK03nfV/lEvF5o5f
yC/6/h1frREElGIMnEx4XNqwRo1yVrc7vKRMBXQtGr5+T4K8Ip0X9qxgQzrzQDsrDGsHKbnyhugmUh8tRFxpUm0ohci0ARgIgdwF
UEPR6gcGShyCpnPmSNsWRAGQmjlCQQZFCNE+2zQkfNKVAMqnn19c+xUAmDRu3r0Ap7765ezDKwC+//XOgsSf31mSiW99747/t2pn
V+EQlootW34vggEc6NHQXVhE2kDI5osL5h3D/rli1aqaWTyUZ/dJrpghbEBFccUVcmjmonPXLV3SF/VcBxD94osaGzUsI77nDIsB
R1qgJLShFqVD5oJKbVEboOY4Y0LHoyQQbcyfd+yKlY9Ak+Kke3/6C84cLF0XmjYMLkotBOj+5b8/acEp4qf3L/99AdooaVBCY8xc
uNhOBDmutChacHd+zfx583oNde5cP+bQSSPFF8HzO1PazpoQBInBA0uKaYgAUO4cilIUpeLCgd4dlMu8EdKq3DMXLWb/DcUcOJAi
RVSvyRUsIkVMr+uow3YhsbYYMe7YZoIoUB125L4FZOGESFACAFjfGLtrZwAAhpRKg8rTgiLCRQ5CUTpLbSmT3cfR9odYaMvmZkpR
20wbSuYg+r5U2QVT3sCz0x+FV5pghJVyAw1Hn4q15dJz8hxQ58cRmeP6O/8nEweBylwdzs62OGFw5rh/+e9d737SeZfWwRu0TiP4
EAMNXxwJQhsSLtjfjV8s3hmhRLMXpe1SBexHG9q7Ob+7dUuXRKKN7c+tbQZe5aSDDzqSQUAuc7ALELQV0CA6a2KMCOFSRwwBiflV
EGnhqKZJtgBnsYMigqiTpzxQVQ9knqfvrJ0pNvWxYuUjSoXD0kWgf9Mx8+Y/unIFZGZOAoaxeWbn6knj57Dzm675CsD7b7rzf/xu
deL8UxafP3/VzlMeWOFGCy1OIg8sv2/J+IUPLL9PwSbGSsTWuzLmiL0+QrQpqEvlh0+c/9T2FQF/RA3MmRbAhsvEU8ZAlaMGWLt9
OHmHYMBZx3JEaYKAUJQtBNTxA6U+kOHyOhME5lA2BnmDMwd/cc8+vwGa1G9px/NPhLrVhHEzpZrsRxs2zJ0o+uSUe4dkpVqAM4Yq
4wtFEQAQhIGSTEPDnbBgmZkSsySDAOUOiBHFgE3P++iqR5XjAd3GY9qNJTqZx9nOvPhQEdnFW7J0Lz1m3nzOHEiOkYjNK1aksjIH
4Nr27Ep325RIiteJ808RzzlzIJS/e62ihz1xwckPLHdYmHv/b66vUOE4fOL8cMxhH1gNsWgSJqHP60+uTWHFypV8VqU+PhzMwyuL
HRhRQpF3txs87XrhqcYGN8kvPbtrXRGhhesoAnnLooWFSynovEqxgjlcZBWECVXTQ05T1ax/KT9RILpBGqUR5WmPNSyPrlzBFY6Y
JRKggxVpI8sc+QpHljb8mKP02tSpSU9tX1E+bXS7g+DahoFRsIE56r+OM+ksW8HdkOhsj2zKSwMhggAIdX6Q3bu3NMavScNHaBl/
0LRMHz6UP+OgdOwEFrorAURDLvWMwxwIY0rcbmtgjvrQBmeOuOhQgDbEQB3q7Q+FNa3X3WGKw4QmH3hG775nveu6O76WpY3yQ4kb
lIWSqCKPA1xzkl/vkd1lqlzVaEEsAAD880f+7q+v+nsQ2CJhnZ1QaMzVI4tfNOXXSRukaFKT7NO4Aw8XjJ+DjSEqjxbdACDAnmpe
hlk5q4KSvNV81GlwF9Po+20WTbPvpa3BHVowr7ky8wnzT2InVwhrWh9ccb/hBWkVDsYmg0sbnr9aR9pIZabWCx17SJEuNNG99MUX
nx5uhuHeR25rrGO16dRjzx28h3KaJTxozFTfTrGazeURwrQ2Qbec/Fi9F7DY/0QJtMHYgjOHRBs2L2hYbU+PKvpVHD5f1c2hGHw8
ZcLQpxd396XzREMJDfMNH3YBo9NV4X6kPFcP1WYj5aXgqEEicJ6T/5zIHCJt2KRhBRwRNY8yUcM73kZAuYKf2NbU2uhkDTQ0qVaV
qi6wUhtnzxLSa05760/uuTbqwK1gTA4tbWhuW1zecEoPrrh/yfiFrrTRAEeltOFMJwgA5s+dC0KMr8rnUyTBAwF66RvffvhM8tI3
vv3X3/9mAw1NalJfw4ppZZkwK1piByyL9rRNc904JNoQmaPfUcPnXhXai0MOOjPY0JTiqBWtmF3EoTKQGzOKKvc6V2bA5aE4W7zu
lEt/9PvrXb6I7Ioo0T9RO/cy1vW89I1vB4Arzjvy6t88AQC/vq7DHEm6buzOm1IZc+BhALDiHR8wXLPt/Ysbc9Wk4Zkmf8UUgO7E
b/4nAOx8fqP5JqKH6ZDBnumVjw6LZC6gUecwlGtVcM4vih3Qq09960/vvTZeBi0NvSWaGO6WopDMdSQgcGR2bHnDGX/0g7v+x6Wy
WCgcdaGN/hE2orBOWsmwpA0UTi5Emdgvyhyef9nl0ocvveztnDlkpBhzeKr6JAgR+SfmX/2vyrrOUpGV0A2sNKnm0GBODCnMiS+g
ZbuxUIVQYT0fajYj/TYdE482gmsKtrQRO1Fss0tcbl3IUThqBBwVKhzpnzYrHFl5w/TTmVstWPyy5Ut+aQaOSKiRGyWWMYd02T9+
+G/4ubjx8ZqlD7Dzp9b1Hv//XvUZ7c2zwCHWqLy6juUYplgoDZop6dYDb/+TBlaaVC00nPK/vU2zepvCd4fvZ176ZnZy5/XfBUe3
vozRUgOHuDnRkNl6UWJSODIX0NhemrqAHEadI4aJirc41nxnBW2kv0CC4w+y5ZsGOAoAhyJcJopHG+xEYg572vBWNYLEpOcKB59S
AYBbr7sGAHBe1acs8HiXOeadef7KO25zquucObK0oSnvlnspIQC4/+1/HKpSN+zSd5SQhQaHHd41qS3BBCGcNli64/rvFDOKMnDM
mjNt7eqNIYEjfU09gSMGdoSdPfFEjczXSAy9JQRw9InTaFWrQF1oo/gTLV/yS53C0Rfp1uuukWZVfn3dNxnKEITMzIHalHY9v+ad
eT4AzDvr3B5zWAt6LmnIrwmc9M3/UndkeVzI3/npr7/s7h9eBwC/78O3LEFSQONdWhKlhWGSJNpg/123ZoMVbUD/TJoQZMMcYU1E
rlm3p43cW5mmUbpZiUIbgdKwWKXiIW9Q5Ly5vIO8oaeW/qWNLHNw2nAoQ5wg0l55562ywiFssU2N5KGTN8ro62jbzBzZHRx0lo8p
VbSsLiM7RjdIZfem/3nqNV/TPy+FJnkkHHIQzuQNMa1dvVGkjX4tIuIJQCSCzlExaqR6oVo3OtOUSvzInsj1wvIC4yONTwAKQTZI
u8zMyUh4lXgZy2j/8cN/8zef+0e5i2CFo19H15lVadPcuqLcOxuzBbqpDYXla5LCwd9MGIoxtouSdMYbLrvrB9dZ8GfEmlD1gLth
EVNqk7bow1HEgaMzX5O5ARIUC9L9s5nmsxqHNmMucojn/Av1MyxtCA0cBRUOcU8ulLnX606//Ia7v2Wdk3y9pfvKaOQGToavwtEf
Mkz9IpS/5uSLf3LfjeWVgDCrouxezMxBgKbKsAorTBDNZY6jZh560fRpT8089PF1m71pox8hw5z/BkFSZIwT5itaFFwsaGMAE81v
/qXpHAba4KiBhk3lx03bDiVv+N28zEGtk7zxmpMv5v8NY4wtfbMtYvggX0RvF+Z601iTECDEHHj4qJmHiueurxF10yC2uVQaLkpG
zIGm7uYSbVjKG6pXFoZakF/09BB1hISpulrUyKUNRKmONggQ54WvtvJGZamFarvDSO910mI1BLvXVlTwWTxKNVvtaKBu128a5Sf3
3WipcGCk8K5QOpnhPEqgzFcDA5A2Ur9LJPWSAICAdt4CJWxKJdEXHTZWIRpiyinrzMGyc+SMQ6Urj5xx6BPrNw+8nlEaUufKJPy2
3oKKmLEiqsz5J76Cndz6wE06kYPSzsYZhv7EYEL4BKKcz/QUBu95ch+mN13ZbduqjLU9aMDPDBninHKrMW/uMexk5apH62DjOIJg
Vt5Iywy4+3Wst5VS4C9zo6EUCeWMaMwwHroXiqYcdFYuuR1/7AkPPfJgPYDDNr3srX/GTn557X86I4X83pD5S27AYX0TQ/Vx6o5j
+22ogYNiopJtk1wGx93cqphDCRzinyjCSV7hBGeO6bMO37D2qXSZdG5yxhsu4x9eNL0TiGnEiDH79+9m5zdv6IWDZEtXSkMNilrd
lzU0SLBiiR2U0mmve+3GH/24fODgtGFmDgBok3bBMSslEm2003Dc+Sux7GaleBuKaAjlBTuneYVz9NFHi/+MxxyhFsdK9zn26Pls
F/hHHlthRg2LHCLXzMQokXwfjuOPPcHMHOU5clr/0Mve+ifi+S+v/S8noKYaLggRH119T1psQUU5rqBm2gBhIUnqTzTbYVN9yaPe
F1BCM6+898304AahxLsAC6kaGE+fcViHOdY/LXQHFAAwRaJz6FPd+RTWibBzpcJRnDM4TPSaesYHfKhrPLIXa2uaC5rY3zYs9OTK
GJRShNC0170WADhzuIofust0K4w8Vx6xFSuaFRlWCrlYlygFmtbegLC6mp3XUM+wSLWIqoSVssiDOi9rYBWyArymCIAgyHY1Xf7L
1otjj54vnkvMwWUPQpnHCtGBRfExf0BMyQ9LxTgjuMJR76SiDYQj3LVQf1o5bXg8NQVKjQXR6/gQs9zOP5c7L06Eal+QNgCAcYZI
G70fSmMk8xIVU5Y2inswUNTilr6FMD90tBHxzTvSCT8CkoehMB//8U8OS0ZyhYN2kw1nGC7T3YR97vpyE4YEcUbetEsbmteHYwwl
582dE260U5epRlNGKKIUAUEK1EDtDgQaaUP3CQFS30WwmhKxatvDjDbKtMWN064kb3SYQ1wpR/KkrewCH8YchkWwBDAGUtRjgxCR
OdSXpNetPLF+M/fkEGkjyNQJM9WtEKvZtTdBB9jfpE32icxhTxLilcWVD510ccT0KU8t+52lG42NtmH5XYTQrQ/clOvDkcvN+ZMp
1IU+5K7JQqV3ByFGG/Pmzlm5anUJXcqjK1cdM28uOxd+sVWSyEGRWgMSZrXEd/K603tRExef38GLRWPbcEnn8yW39kSOG+76X4D+
c+3S+3CguMqMdWdBrfSYTOKzKtn5FMidUkFFFQ71/fXzKd4KR7XyBrYsk0ybw0bgAL40n2q/IvqL5a6G1ZFHGI9pi3EgY45spNGA
qOHKGUzhaKEKkNdPXAk158JwgRX7EdOnPLlhC9RvUW6KNlQKh81kSuqZsj7pQEDlCyWihsGxI2c3t/QW0xJzBKQN+yF+Wg4JDxy9
jHQHGFQDGTYEyPUMcfqVzaoQIKCYNxHiytOYjl/2orPq8QY2DkfXV3TYuffXU8mRN4tQMQdl8V1VIkf2K3ylvU3sjTZQiTnaQBnt
hViUQnKZgyCahZ5Qjhp+0FAJauh+2gZB2MMGFDwAoA9oAxRRNZ1pw8JsZCUN4uVXlluny9E2lGgSbwqmU9qCpTfTRm6Ne+SxFdIc
yiOPreg4iubxxPHnvuah235ST1OQBg7RAbAuphpb12SHISx1W+WB8vUehMxjenBch6LLfJnxwXC+pGRvtIhBzxCaYZo5QGaOXpmg
BGXugxTDNSz+/NmXvvmO679DoLc8rF2EOdKcYQj5lX3PBtrInXqokBXKQRADf0iFY+YPilo2gGLjLppl1kwFx4CJ+SdsyCZIZA7F
76TrG+Utl7a7K78yQGzwU9H0cSh1iUfDcvYzxcghaBa7EiHvkfZQRubR2JdeSbCiStLZyN25hkrM0fEYNe2QmrDfOu6cV0dlDvsJ
jdSIkRJXgzGw6WVv+T/sKPl3ab8HVyhm9tqazsU8ehP/SiTaUA3IxJHc2Ze+GQDOuvQt2U7OMx4OIeLQ02ZEaHBjzHWZ1Ll/Dl4y
+LpKdGIuNEYbxR1RGQSYUIDgzn8J1pg6Wog2BLTlLs8zZh0hfIjsR8/iNApWURTJaw5I9Qnq2FcKMPhxMylBlKDXnP4WPY2py4Ha
zScSQATQ8sceWXLris5Mil2hPvzbnwJAbRWOtA9HtyVja1PoN13kJSaHVDh4uvCt7xH/ecu1/41UI1XXJSrI1Ugj+6gk4RUO7Med
TmWiaWYIeqtkJc0D8QGh0qUGKPtKT9VABvjv/O2sS9+i2+k7gKSHsVLnYNk31HnUNr1TPKLeq5DKSlz2MCNXm+wzlDBN8sJauE+v
dMbN6dGntEy7+KyNFJBj+qzD2QkLAMOJmVJ57Ybk5cBhwhDd3GaenlCVnS1qjnycewhx+2m2qarXcC+lcLz61Leyk5/ee22nGtDc
aAs21YmIkdled/rlP7rr23aMkl96C45ZwE6WP7rcu1rax3DovZnhoHCgPnLgqHRrAxIsAozzfQyrZKnd6+tchqwGjjragCBBf7uh
zUWpA6GcxZkG2sAjkoY2XAWeBB+Q4AP8Ow0nQyRIGlLUCtpGtF00qmn6uVI1gXGGRBuQdo0klCppA1FSkDbSZjScpEHLsEe8SFxf
CyWILWFlx0/uuRYAfnLPtcp1rf60AQK42I3nCVBi8QucNqTzUltxBRyAhrEjJyVFZiJqtMFbOGGfAgUwRQPTjUc4kVDz1wXmSHIC
vtEwnEoI6aodubWdjblF7GggI4R5PkASPHK1Dfe3jLtSAWa0wZmDqx1s8I3saFjxFEJVzF62Ye1TEiWbqy4BmrtnmwNt4LiRKu0T
xoiLHEfP6wT5eGzlahvsEEFB+ZooaSOc6EKaMuawgTIH2oBu7Hlr2ihii0v2mEaHjn1JEc3ESyOx7dDFmR3isTuJXd4ufMu72ckt
3/mqsuqhsCuES589sVu8Wr7WRcSfRubBCGS93ggvbQQEgi7P1msO2PE+PeCwcSOoj38GSQ5IaKHqR8mLNXkWy1W4knup/bYsuovz
/UzzXESTnmszzRrCTOeDsvRs+UO9m2hDmsqfE0RRniBBPaZIMi9r3lkXrLzjV3mmmkImpFic5TBDuSqIH3DQzs4M7W5tzP+SZBOx
6N9GlQpHatnL8kdXuOCQsuvORSjUl8BBPB04CnTfYqwLtyUtwZgjCHBgBxtWprUj2d9FZuDQD0MQEJfCR5ZaalKMORKQq5C962Jp
5EGS1OxDQchQGFTUBgDc3if+EG7vqw9nGJgD7GZDsitQJOuuw45cCGBflC7jSIAEt2uRNrKTg/YrX+yBAxClMYAjzRzzzrqgQw8W
zFFP4KDKfSwztEFRO1VaRhOsM4icOXRuLZw5urRRNnAMbByOAUiUtms0h1LC89qgqNHdi+ZKHV0HTjXNyN20ijnEHlkPH5KNcV0l
YekgWZwwInGGfGc8mvlQMv6Q8hCcPwJGbbfRnKWA5W2NvTfPj1gSiZIHUG9ukXpgTZ3Tyjt+ZaNwQM1m6p02eaGAgLYtx/ik2ISv
wBnVJFzp1yOmqqKGh53YpLRt2II5gupAoOyJWSwxh02hKOUN51dg0UO1zZEB0sti9Y84wrVQJAfJdoFYIQiPFg9GAAlNxKOE13z2
/EXsd484ab70iyQ5QDyK/5b3+mElF9rsbsOgpA3UYN3ZX83X5FclrKYN5shYkDaQvjIrulOKUCkoY0MbLK1avUZ5HjQpasjRi18h
ooYbbVACyh6eouC0UQdsUEypRJ5PAcsplXIcOGwMkis7h/XkgGJzK9hniByV1Ujub1mFFOBvB4jDW1A7hhWYYVGZAj6WRQi5ahtZ
M9mGJIE2Z47EIjgSwqNrRf+MNgBg9cgd7OTpZY9xwcNUqCHEjyBzK5AXFqy0whSpAEEbAdItsLLPFabt3AAHSo7PXUoWxI2j8LAt
7NsZUtLGY0tuAgCixPfME1lF45BDLeeboVw3DvWLDdCNGwofVQsc9fIYtWEOD7GuIHMcM2cmO3l09bqC2NGPwNGrJeaegr0dY9VP
vQjDewzq1eHqK6pDDZUJSdI/1K4zZ0jMcfuKpQBw2MKjGW30HgrlI1Rx8oiHHSXPWUjAUYSBbDhjAIAjNHYMZRWODm1Aoi719BNZ
xv6C1AaWdqN0H+CAMt04esBRTjAu5cKt+cccy05WPPqImns8wosF8n5AKHeZJPZ45O5jocy98Lw508VPVq7eoLy4rmtPgqUEsJID
KLR7W9Yhiwg+/CZ5VyKKlF25tKmsCBjmHVIsacNV/GeaBz/h0xDlTI6Un0QiKUgeQ5ToSltJJAbmQAhlQ05J0WZZ9bDAZkd2YeWB
DLE07HxEnPaPdeGA8pfM2u7ihghQzIsuxqJQZU7E0vP4SQ9GcUFJnxz5AV/1BonThnReo1RLpytSaayweYvOim5mgEjhzym0U7Rh
KU4g1Dly3zOiLP6/gTag67mRACpOG0VClZPkAJQkotNDG7XFo68JQ/cgBV09WGnbqx3KsOjsLQ9RQhCVCEOKM8s8Nthl2YuzV1ob
f6KjDXOc/pmLFvv3goMRU5+vrKF98ziUEhiUhAvIG6WVdw3yRv0lBJ0/l9qKaEYGyo1XCCV52BGlpjLaKIE5AOE2tM++7E05OG8T
6i8reyi/RSkFkitgYgwKB0Di0IWZUaMNCTtsOEOtD9EEABa+5sK+1jPMvKUjD0PpKSWlIUrMCEJoi9cOvisKx81cmJAkEOlwdiPV
u3a206K6kjY4c7RDD+4pEHYAAALMj0BdQU5u3XaCHVTaiGwrjzvnVf4vECEYpNDmx9ZTHXFPot8Gn08xSx1G7AjPHCuX3sH/Gzud
e9lbAUDLHE5Sh4E8MtTCNk+iKqMl+Wy0gQ4BBoKl7TN0+5Q6qRrcdrYhyR3Zl7zwJFJyzTwrFrGgnMrWRu1AGNokaRP5zpLEZY8d
/okoHSloO482AGDd0iXsv21KA9JGljOiDztRP0VSFwetrkHga6VtMNoowhzAfTh8FY5SfDgsqI3TxiPsDuHCV6RKBvkoHIYHN28Y
K+6pZrO1rNGro2/JkpJzL3vrbdddy54hNZ+i63dsKrPtjC8CwbdDGXeDQ0mL9bnGGF8enqFZ52KU3lzRYKEXvubCZT+5pR9fu43O
QZV+cek+2ryohxU1pfv1P8HrC+22siHVfeJPu6ZRg4idA/CdsSw2pC2AGqIjAu+fCaVmyIjlz5Fx8iMej8Zi0gcVe9TZoB77TCHw
iImA+DZ+4X04jjvnVQ//9mddfPIY3FF02LhzIO0uZ5nP2FujCf57VvRw7NHzHnlsZbFfRPlMhTytOL+5onFq9ytHSviwJsAB2pmv
t8sATngFNYNF4WEQSrcEM230kAInuahhOQpHSVJQCegAR4zZ94BjLzF7xtvaO6bQtnNPLaEJVz6yzEEE/4kRiALA/mwI5wzocPeO
tv51ILDNNsMPyvEj1ewV4cIwlsUR6tVAUFljbgdMEYamxA8dHJfSmAFFPU/raKH9O68uo9DoL4g6vRxW5VoG4arC5JGLMmgj0+rt
jToF6opoiFI6nDe6Syc2twIAt13/3YRaOIFSBAH1bYRmnH7G2rvuAgCMqBI1dLSRVTXEuBqRUAMQPvvY0xdPn3bg/EW3P3K3xxO3
EpRjoI1paMja5Es2jBdX93MPB1hWgE7YoVM7spGpMcUcO/Zb95gEUcIu7t4OFQBBjKGdsZKpVZGkg8iMM0hoTkBeCyLimD5hYIa8
pA42t4JIoJIRN6Slgi3JC1kb2obWYbWD1A0P8vb0MXgtyjvU+zwiShGl2P41Bd0suoa0AQDnXvrmNqLEZgBEUQCCRggQmnXGGQDA
/ksosqcNUPkkmmgDYUCYsp3FM1MG9v4ZZx97euqcEp140EqQ8ihYbK1Wojys+COdWyevFF50lFBWmHa0QdqdGbEROgkmvQTJLdIP
oYhkqiIV8oqgbS9vZJwwMKcNtoSKQ0YMzmBHJHYJkjBC2GOoVp0naWl99sVnvK3anhyz+iPUXGR5IICIB8K9o2M3nA6PH1XuCoYU
BxUOsDpee+pl+fKGgco9ZvLi1F9UyZEpGdTZNooAEOVXhDDtRKrheapS7+WycSRGFCO6/u6lALD+7qUY0ezAtIUTHW1I2MHII4F2
9kBJgpJErPiSr4Z94pE9lZ+EBQubNNSm/JA7EuskhWPXucdKBYgwYgWrLHMmaVC6H9M2pm0mbyA0IosdUmYRBUQ7Uocqq0RaH8tq
keEAAEwRzquojCG6nU+vtjPaYBsNWR6KXp1C7sHS4sv+wA9TlIfyguxrtDmy2OH99UAdpljkamtl7FfdbV+6+xAPRhsXn/G2IN2y
PSqIvWuzeVuR2mTVXb7m1EvZf39y7/WQ3lddwRy6Sk/bzp6wgt9DKNqoAv6pcgQD3Vlearc3PQOI3HlrfgGiSHLaWH/3UqWwYf7p
o049+fF77+tY+vSL6MXvQiNyizd3iC+ugF08fRo7GTFizOLzO/tDvjDrIH7BQzfdWhAgojQid/8ANtvCCsc888IKOaH7JXmJsQWf
SeHMoTGc8l5u4vSK8FsYaGeJAbYevhNEDcAhaRWoQ0uBxHP7OQiaQKacEaLKWRWhafRHVBgMCQCQvNzabOkXb9TnnX5017dfd8bb
fnTXt6u0mVPHnisVZdwXai1jFzNz/k+RkiJ0peFYSpw2bExj9uZh9owtjB0VAIfQqs+57C3s5LfXf7c7x0ScbL/TiCwrY+hunmBp
bWSCu4rUUaeezE6e+P1DuS/Ffu2JvcKx+Pz5S27t7A+5dOU9Zb46TygJ55Mo8oc8OWX3K2ySBaf1RUrVu41zC8Qtb3ZNI6aUpN8y
Vi20kaYYhkzaJ1Rg0Sld/Ma3Lvn+tVa9opj5+MHoSKD1Jvn3MTp8sDdvufjFOJvv9zjUFSOj7tkplkOjcChev9X0hwtzONBGb9gS
2r6L3V8fBg387fXftXh3BEJghz1tZAapCf8vADx+731HnXqymjYyP8GNIsKoUCANhG9/5G7Rh6Nk2qD7EaiCvncMIyYl0IYWNcTC
p8TAGUqCNHw9O8JHCEvMQRDCFltc8IjpxKEPSCpUERBOT3tmDV2/xb3FCBVklxC0MYBpIJ1GSxmKU9rH9+d+eXUOmptTAoaNJEih
pf8q1NPdU5Q3SEaIQmiEVtvQdNxM5/AJUp72ihBXptz+yN0pL4rYzW8ERSMoZ4s2JuJhqorujh2SpJEtNJMrjOaHkkyvKL5ZhITc
dioiJTqz4dsVEeREG6WmmXOOZP9NeRrx0L3qKBT9F4kOx18haEEbg7ZKsVE4fEWOeFJE2U8b2NUjNmpgwDYCIAWS3nLYljYMixU7
zIGs5uUTpzAt+pzmqB363N7+yN0vzDpo2SN3Q/4a16JJwTGY5ugZ2fwXw1+DJwcrXoXaoZE6EsBZnQOk6RVKGG0YzQWmiADtVenc
lfRtp72xS1/7OHP2Efx8xqwj1q990r11W8OHuy7iuSy2SY3CUTlzVE8SnU0pk+FU7ja7ohD7P7utN7N54wgDCKuhNPJGDm2kXTd0
tJG/HNTIiAwyylmK4rOqVtQ2RM2ggMhhLjQnqUP5BtlbbiPKDgDAGjroSWLUdlDLl+a6dFNE2YAMWkMo2uDMYduyaNI5BkKcsKfo
JqUVDr93E9MKVrCTnLqCWIeG7Wb4mDkz2Ym4H0r6jg5b1fcy4VMegas8UhcbTlsQYlfYWHu9lck3XcMGNwQAC4thaW/UjfR3xa59
Rguh7DSKGjU0dzOgRpHOrJzFrh55SAkhXF3gJx1fuwDTfDq1w0nq4K9S5ACCEoygTdsAMISgRTu1WdrZGPEVs4hb3E4PQACwwAJt
RBWNzBzLUvgK7ckcCWTUEZrfTeRcctalb5E+uWj6tBEjxvy0+8/DF/b+dMf13ylE81nzpE1DxmFajznMQcnMc68YIe3mONSvm/Jg
QOT9FYTso7Z7GXTLeA3iGpCp487zebhhABxOgUEpQpw2DMxhDuGlZI7eVxyyEx6wdcBBSdleIIbhiySlIqwuhyx2eNAGxi3LYbG6
dsVBDcnSH/+K8wuugNWlRb/44tKXf9DpK4pplzguRJZeLzZbsWSBo/dht7dtUc4lbaV56lk1am3t0jXZtJw7VZmdyxO7mECuZxy+
8CVPLfsdO/eZVQmchvQll8Mcuc5eeuDI+yLJ55QSPEZpXF9Au4aWGqQZul3bmwQmNTFcP3UXp3w2eVF6svcWPmltwLy5HchYuWpd
xqo5WwukrBwonUkUrqCLm3lKbemwWMRPFlcUAzZHK8epWJBIV7a8nbO1J1K1R5lOmMvm/EKiAm4FbSBsH7zLGzUMeoYTbSz6xRdd
mcPyytsv/PPSUEM3paJTOzL5spU6EpSgNLIkTGPI9Pi9uo8AE9q28QAS42NntvWx7MYsYcK+w9yw9qnpsw5nIsfVywAANq59HPca
KTbcCkVcRIPNdGiIZMoybPD50GmiBGFzHbbRN2xK3gNK0vvd2He8HlvfYbsK1lsi3jiNWvVjSubgtCGdm4i4+OQe7R/PZUVbJU7q
ixS/nADBvg9PEcryXDYIW3b5q/iLnVaD5FwYhA1xGB1P1fCTKOK+/J29TUkWX3+V9Nclb/iLXG5g/7UUM9iVfCYl+0WDS6l6hsUP
iTJflIicYAR1cml0HZ5x5mC0YX8rCgmqa/gvj0WwmKIaL/DrpZe+5V2//s7X6pOfWgMH7Svfm5Wr1hkEj5DGg8aUMgJkj9ogc3Yz
FBzZhTnLHAwvOH3jTOBdBd8gDACIUNqlB8tpFGfasK4tfKoi13WjTMgwp8U/+LwBPjg9ZPlAV1wieZixw9axQ8Uc4uoVpIuokTv2
zcTniDPqz7egfjt+b1j71M0bNkq0QaG/fduLB95ItwQcNZRWrt1EdY130CgchUSOLHOUW7McmOOcS9/MTmwiaPkShqd0IX7IsYNE
aLFsnoVhh6xtIMwndFFnNyyUCwHKaRSVDUIxUCPVkjW0ERsyPGjDAB+/vfTPLSUNHUDwYOcSduQ6diCMFMwBiumV/LUkCAMlwtRJ
VvaIwhwIsH0EGhRivNLvnFGEOTDCRP8SEaDhFtTLHjiwT92O9hU++45Kj2suWxPjr6xctX7e3Bld1FgPNjHRXZ8k1znXTu3gtMHO
XZkj5cBBhW7UscBJZ0M1ZxbJ1o2C2JEoX27X0tMOY1LoTMxnBzBIq21k5s7UtAEjQtVTJWqUxhlOtEF27TVfcPb//As7uf2P/tKh
oap0C9GfQ6l25Hp1dPgjo1gw5qAYZUWOIUQQ3+DEyC7xmEPqGPRXFvp1D9Tw+IrPLAx/0XrEpAq3ccUgJIfeKMKQEI2fMKh3A1V3
3sGNWXpyIJ4Sbk9UeFAVjlKnGVauWm8a9Je53IZGe3oV9RP+nzJfLQ61VQpuA03sHPHYckeMWxkPQWNm9C47HcsX4k1lUaNkzrBE
jVzO8CYPBg1K2jCoHcb3RnWKhUHnYADK1q0ovYWUkyw5zIHq5e3RLynBtM2itHYamioQnGa3udCmKIjI4R/c7Zh5cy+aPu2po+c+
+tiqWikcTRqURAUw93MZ0eLFwBBpd8UBsmUOtgKWCsNfqyiiXC8RbFiLuYkE8uYZalPGHOVzhn3yoA0DeYg7zrBzdmJYDSRih7i7
LP8nJdT2bUr7p0j77aGkTd1G5OX4cwRPdwaflo3YJSb2zFEOiARACTva6J3XhjncgOOYo49+9LHHhoPhRkFMQrWxz4WO7Lbrrj33
srd2zq//bifaknI7N5SvBA4AbdgnZbyN1PJIO6fRluiRGi6cfLWoYZY3CqKGjjx+946PipTATjh85GJHVurQRgNTvVZKCNEvUEhQ
QsjQcGCOsgZQIda2uDBHyTQRiTlE2qgVc6DDx71UeAE5tMFOHn3ssag+HPxCFPVXigIHcrqdbzbK8skyPm/5wPHKha9mJz9f9tOe
7UeoiA8HX1LPtgiX5Y1MCShRQzYwdk6jLdQKQj8963vLl2phD/TA4Uobe7btsLxy1OSDOXboq7O4mJmKH7qtj1VBvE0AcgV2GKlC
zRwFplSyS74VLaIftEsP4GgrN75TvnHKg3JS6ROwCAvWedeSGwfpfR8UgTSo6mXlvUyL9I9/eWX2w5e89fjfXdvZP/LmDRv557/+
ztf9fsXvK7wioyPGXSASn/lrRx999GMdhSOJWsVqABwo/xK3UKSuOUggkCd5cSTC5e658/KFrxT/+YtlP+9mkmpeOc6r7nKAMpTZ
sCM79S4BB6ZYUWZ6aOA2T+E34Igaoq9GfWZPgsgb9pyhTPd8+DNqo5522hXnXMxuHFaTLFSxmkGSPcw6B6IqY0YV0JBDDN0WQVIm
lgqV1rL55/6QXGgkM3mE80ZHhPpoFRJw2Hie6jwnsoDVQxMBRyhFOlPohCPs4gxKUlfT/erTLmUnP73nOstCmzdvNju54pLLr77h
Gnb+2GOrQ/cBti+Ul5tbx/fY8JhPsaa76qPGlkAb/fAiiGFLeqoMh6p0LRcuK0gbzCqpo166CxtDbUr3o0W/+GJNaIPu3G/WNsqh
DQA47XN/e9rn/ra3/ZtIHt1/SvQgbl4vfWgZEx2QIu6uVEPM8hhFKkpGgVpD0IRRggPprEHug6DNDyflpuZyDsqjDQB49WmX2Vrq
lasztnt1HR4T903B1zKX9syBfPSqWgXmI5mjpuQh0YaTIsKYw4o2cmWJcNMoZ9/ypTN//YUBEzaK00YPOz7/sdM+/zHFTIceO4bo
EIcMy6jnuXXAiTnAQpnLvYBQj4WWg5MsZ1swEB1tJCoJCCE668xzLX691nEpReaoCW14A0cCTSpF52C7oJfyGNR0KJprxMbWm0Ox
mE+RR44dGVMIKC5NpvCca7ZXikUbXruun33Ll2rirlH/tOjzHzdjByWUH5A3bxKbORgqyEbLd7iFMY1BGwZNQvoTRtUYBR1zMMgw
oIYhMdpQMgdCUXv7KMwRkzacX3qzLDYMc9g4WyCKqFd9RUBpZ1V+HP2nfsv9Reawfgokqhrsv1raUAkbAJBI3agXbSCcoUQv1Gha
lh92AMDSv/gUf4PMuwITRRwX89oWRexRFXNIrYf/ImeOHH8OKTxo0HULBFm7cbjQRnjDhVX77RErAQNBu0jAUyZyiDsZr73ztlln
nrv2ztvqUJ9/es/1Hj4ctU2t8qQLO0cBFJf51P2KOwEgP0Jluz5S6wBWImHQeKVRJ49RQ7+s5yWqfDu5S42kNS+5tJFbWzrCRkMb
+hRwJsWMHYw5OrRBMUEEd8LTKLCDL2CRdoNjVWmIDpmqQWaBSZY5WNS4tmY4ntU5uKdh/rQLoRSTdP+Tbg4W1U894sjrbzyIRPkV
XfeT4IRSIO7AxPjDSXtOUGpty9o7bgdIct1CxbfTu7jXb1Be/oLrKMrJu4o5XA0icre8vsNOyzrQ3a+qGRKFVDosawNplt07p4tO
ekWWM1jyHcFhZ9oAOOLIA3NoQzJLjrRR8zkU7w1TKpE6mNrBsYP9l6paH1MypGjopjebW7nS9YeqRBQ2Adg5uo7PuiPd0Qh/wgE6
E1TdNplma1iaOztpTGE5rzu9LBZXU63qp3AgH4XDOcO5UkdJy2L7QeF4+cJX/mLZz9kUiRkyWKHlVGaMwWUmhaUjp41lJ08+8YIV
bQyWsJFLG7keo8XljRe3bTP8dfTkydkP+fSK9H6VkfIlqUNcZKTQOTqwojX5Tmtl5TCm1tHA2OJYYWUszQxCbUSOjE6DUdV9D4D1
xIpq/OcwFFHOnVEX/4+swiFmwPJthvMIpM7jYIg4t84fv/HhCC5yOLRSJnVQPLzh2lzL0x2SpZ5hQxs6bcOQntj43JHTxsagjcZj
owhnKC/j8CF5dXAO0Hl1IIyY1MEXsDDssHHpyCEDsz9HOvhvE4G0KMoAgtjBC5rkmFrliGn2vpKoqIjm/nWlDSsxNEVnhgUp/RNp
gYKwnmGlgUs0FEQjSHlfWuo9UpVW1HCB/rPrCMyOog1t9BejiNhx1wc/2X3rCBFKsNqrQ3TpSIEpTQApdA6pqxAruDyxQtu9zYe7
MEFSzS/lQMqYA1v0npj24hBOm3UoO9mw5mlzExbXXPh1vIoANzRwD6r0J7UXQmxXqWBFfNLc8F+pCyiW3r64SoD3QmaI1HRxHlYA
eXS5FODoo+ew87BrW/jjoyPHv8zVrkQNAFo+cKgfp1AuEr930lmMklfd8x4Hm1pVVFpMVd4A/Q1/NTNnHcpC5q1bt9lZ3kCmqBvm
yZTsCFha0ZDAiCIP2EeoEWRXWI8pFUttw5zEqRYudbAdXxPo+dnIL5cmKdWhey7F7cjKHrpJFj7DIu483DYHk7ATORJKmBWcNmuK
+PmG9U8DACLYxo46gUU2HTnj0CfWbw4OHH4DGY+oplktJF/QSscnNWSJ35zGjCCuKRnbr8+bN0v858qVazwKjafz3/xHt373f6SH
aDxlYqS2f4uJu0I1cvAu0QsuXJrZHbEBwMyZh4aiDchz3UB5U13Dhzas6lbQrdqCqx3sYFJHd81Id2MUIVCHaGbaqN3Z5pDbfoQh
Lzi6Tc1J16LyVp8iRP2GMbnd0pEzDuX/bVKTgg55mzRAZiIAdkSADCVt5DKHE22YA3wZPAqHIW0Udxf1BoUY5HHGF69Mawykgx3d
+RSZOTJ6Q3azWSfmkPe1NzCH3fRc2+KyqEGrnli/mf+3SU3SpcZptIa9e6Wb2ruiRoQkbt62+Pz57GTR2DZccjk7X3LrCn7Bzfff
5NFTe9BGykLQxHvSbcBQwz6VE4HDEjvO+OKVAHDXBz/JbX8bSMJERoJB8OSQ9rKX/mnWOQwLWJgficgcbQiwlcHGtVv4rAqbTwEA
igmm0fuThjb6Pa1cuYbv+mYzn+KRGh+OGD4c4B9CLa4Ph9b+Gu9Iy6QN6dVwhUPc9lDpyRFb3oD0/ubeu6L0Gf2GcN3wpo3gCoeU
Rk+eLDIH8BWkCEvSBYcMvm5F9OTQTfZLwCGtkkXSrnI64LBz48BE9IXOxiIr2lpdw0c1Phx958Ph8UO6xzl63pyD//DyHd+6prel
y8D4cMydO5MdffwMCHWOoha6lBcabQIlW5vXrn1a+jA4bWQHpjnahm9qVqPULeVOr4jChlgBLPeVleqSORpYQWcO0ud7PhdMR81s
3Efqko6eN0d5DgCYmzoEtgf4HH5aRf4hcsbcuTPtnyLvcXIFDPMRgDMQYNcDPA9H2igNwwAhQOvWbhZpQ/PgAmqkaSOBRDyy2oZo
BnJoA0Z07j88opWHkjdqzhwnfOy9hAxJ2JFlDl5FeDRSdmJmUISxWKmyzCEeahS2rnIEIXYggqWDUmQ4EPUNf97rybqp+zDC7mnC
EScxZ1WROZzCrs9YdBbvbVKmIdd60IQfFJB46MxZOAtVmc3lx7x5s4+eN+foeXPE3EqEwZiDFyY6avxFvMbEtR3OF1p9Ze7cGeI/
V6/aECRv5iB7VtuaSNuGCXbacgs3rxApuKw3h9xVuEKzXS9b+PJf3n+za0FJ/Q5CObbhyJMXPHHf8vSH/o6iraTz3UW/+OKAcYYT
cHh7b8SeUhHTsr//cgsh0q0hmGKEUnMrBrBgwTnEqiKTihxFVLLlWr1Emhowxb6knGmovktR/wlRTBGxwQ6UiNEzFWE8aBspL85+
xdLuWM4IsEW5Yglbzqow2gCA9UvvyCqsOdSlzxsFQn12gaGWH5pt4qpV63sVwiXUqMOvCGtoT7zij7Y+0Jk6efG4aexk9rTj12x8
iJ2Pfnhj53U3wFEacLhuFVsZcEh7oQWrGFGAw1xKTsBx1KnHsxORObgV6URlqII2Vn/kX3V/mnPV+8qHDFd5oyoHjr1btmc/HDll
opk5AIBhh4k50lFBs8wRCjgcmMMCOHTMwYCDnVg1zISGAg5zD+O9U5I9cDDmyNJGnwIHN4irVq0rDTgAYNXKtdLnzIeD/5W9yr5f
pbJq1XqhiNeXtPmII23YqxpVj237Mgww74IlFxZXeeOJ+5ZnFY4ebbhrG0VQwwAZustCwcdgJCVtiJ9nyWPhxz4AAA/9w1cwbROU
EEQwxQgIINzZ3Q13I51nHDlbqCUGIZXjoMthy9MhKVFiYA4MiLhYAoKQgTkoRQZvdCfsyG+YbZRlDiVVKJmDltUdKWkjSI9UlUFc
tWp9ZRlYuVbHIoOgcBjGxFUqHCEKM6TCkW26yhw6jj+qVzjkvf60wJFLG/o/odS41po2zvjeZ/2Kac2n/6tIKc/+uz8urXOJp3AU
kTd0qGGvdjz0D19R6hyQ3t0ti6FDdCj8xAolEnCo7VkqpLqzyJHVPJwUDt5RiApHVuQojSG8t3xzkDf0IzT2gqqaUpErRByFAwBe
ddqlq3Yuk5CC6xxM4eB/Yq/eDzhiokk3G8jf7SVILgLvmow8XNADIqDF9qrGbNCw9BBENIJA3htmR9HUViman0sEbzg0glZIGyUz
R78DhwE7Hvz7f4PuQhJMO46fTLeQGTSNERxE2EoWe+awn1jJBQYCxIwdGLISLLEXNgy6hQQckN5umiZtr97Lfbmm6hvEvMwV5cgS
2jkSHXZQJS5Qd2vvFRy2BxxRIG/uvJlZAUNM5775Hbd99xvSS2wijQ6P5LvmlgKFum63GMpXNGSWCtDGmk//VxDaYLdCH/teTWij
/mnvlu1ZRjnhY+9FiGDaBgCCCIuoweOQ8o1klUEyen91q8+JTuFg/58+YxI7ii8UU87RUBRlIoAAYYfvWClu/zN99mFWT+FIG8XE
iT5Iq1auM9CGnnSbNKyww4+R+4o2bPtxV3nDjjYqFDbEtHrkjqjMYU8bJQcYdZU3DF8cYmMyFXNwsMjeJ6GJqGrIgc/lrYxtmWP6
jEk9Gymcm96Rsb3rmIMdkciDUmoAiPNOeHmQH7JHFEYbucxB4s8E9SOYMOYYEOAYYDasP3NQoP1b/vZL8N1ow4g4nDY85I3gtMGZ
I9KdY6cyV8MapI6FH/uAyBzQjRyqDAgm1Rx75oiacplD547KyUMJH7SNslMnTqIFT4GtBtVOpijnUzaseZr/Nzja2Hehwbva2vbe
jcIRXSfou/zXHzVKmExxog2evF03+iiRXXvtXTf6Rd7Q3YQzB3AfC11AMCfm6JpGlTO37/SfxtjmRiDNXQKjEzyKMEf4ASrVWn+z
60YubfhNprBSfcWpr2PHgGkbNkl04OhV72njX9E9DdDdZ9PB445gJzt2PWl1cyh7LxXLZxTXtaLsJGqEUYvv8hDHPQ8kBLFbz1LS
8mPhp7EGjuVSkiXrxFPPyHuzoRxFSxAhAvqQljOT4q1wBAEOnrgz6YOf/grCQFCCCEUosQ8IJiZx0ayiOWq2eRM9SY+aPoGdPL5+
O5cK8u0fayB5WgLOM3zZbRPExTLcjVSkkGyb1TmNonYCAOcuvPC2ZbdIF/upIJTmuYgqMuE2kUQMjAMAABed8lrxn7+498e+o7ti
e6mEQ5o5c6ezEx7vilJin4/oCgenDem8jxKP/5uiDR5s2DfQdU11DtrntK2nDTc9w+k3iy1LaVJtE8eXE/7u/ZQApm2KEcmYJTNJ
BKljHc7Y8OzjG57ltGE7JmF2sfBWTRSIa3gJe0dRmrQPnzVp8fnzD581iSZtdtStPkyfdTg7IJBXR39NW3PakM6dEh58ZcenVFCW
M7TaRjzWiW3++3+3J0OHK9FG7o7zldBGOT4W/eXJUZUDRy5zQNeZo7PTCiV80qTnyYE8fZAd6meR4U3hJq/DDt30Cl+iYoaPI6ZP
UZ779pzu8oYFbSjPhwltFH/aDHA0ie8Flm2nFLFj0B7ZPJlSfTV1yRLCAXpz4z2T9O5TobSNOXsPZkfTBOuscxz/f98/RGmPOQA4
c/TcNaj/+g7bWpr+CeeJ1+qGGQSIkkuyhFGcOSrsnWaddTY7EedQpPmUYbskIm5o8x27nnT14aiGM5QNkw6P7Z77VuewlzcoIZEU
juJJ5Iw5ew9ePXIHNKkYGcS4sxgcDNM2pbiNSSIM2IbokM2kiRQB3d3I+QINm1URm3yBAQYFonDpsPMhZZedv/Ai/sni8+ezk0Vj
23DJ5ex8ya0r+AW3PnCTEwMElzdcaWPWWWevveN2KOS3UXpHNHe6eSey1as2ZH04nDvtaRNe4Wp7osYAFa0/9fihIDHFIckL5leS
9UKl0AACbOp9KiUS0XtXDo+IsA1tFA8kKsobUrCNgvLGmk//lyRsRAKOIH6jTpG+yt+wLR5wsMSYQ9rgLQEsRj2XHUh5jRJAwR44
RE9SOQ6pHLGUFuxhqGmPWXUPgIkyDrd6Y6MeqWSilHI944pLLr/6hs52X09u2GLglZxyy/jZWCGI0WmUAJ45qxOuY90a0+B51pmL
1965xEB0zvtqub9cJDCNzaPPmTvNjyRs4an7CM2UiowaPjHIs3Vu1mFNYUZ+VQGqbkE/vuHjKGq/FLYIbfSFgiIulBVtP49Amqqf
KkHCvtYxVqa0rYh6HshRnXGGmVe0fzX6dRq8PaTjibVbpWueWLs1e5l38I+CtEEAE8AAsG7t0+vWPGmmDQBgtKGHoTrKG6tXbSyi
W9inBjh6nBEENTht2DMHUqWSS8DUDOrh24H9NvPTyxuukTbamASnjdl/98eipFFneaNJEnNwZ47Olhk6Zw52kq5dtsxBCbXbY71I
j2GjjpiYgx1peSMXO7KEoTwvRMmE6uJ92d6hixqclQa4bpdAGw1wdGgj7A3Xrn2a/xcQlQ5Ltuj+EbOjHOYoh77PesMb4skbUbdN
aWNC94dnwdUjd7CjaYwFUaBI2rPpGfHI/SHGHIhQStttOsSnP4bokMdGKkraAACME49WEKV/SAcGxWhIQR5GtcNMHk+s3brk1hUB
aaPQ1yXUaFIo4OAmDSHMV2mYD4Qo6izrdjrA5ihqibrLSXIXlRRZeKLNfJcq1q7b1DkXswQY+VZi8TWZEcT89i466RXZD8VvqWsJ
pdnDC28xiwXETmwOVor28kaqztnLG/qUECweAeWNcuSHgvd3nUyBAt4bFcb7yhKGATv2btm+8GMf6NY3ghBBhKZUDYkJPCZWhK8g
lIiHdHseBkgrcvCYppnDMOZBmtRpyC7mXOpqlH2CoWfwNGwYZQ+XnooojmwvbBSWEFDxUFoom6PwiNrycLfpiFozQ5cx6kZAofR7
83i94FvkqM7DdWR/LvZKWg/x42UnXcT/a7LYdZek9HHNcRm7wg4r143h8JgGPcPwp4Uf+8AQabdJOvB5hxY0EyueLd3QW2Kr72tu
oQtvml8xXIw3lzeUCocUqEP8p8Mes5gAJuad54IvXSGU2of/olBNv1q3WAfp+kqx7RGTtPj0gx08YSVBa4GR+WrkBQnV3r+n12h+
JXtl+itRyMM4huDpl/ffzP/r1MORzjguddirFAUHK/KALpVTzeDPGP5V4b1hEb+8tiJEhfJJKHmj73CEayoU9aw+pT2wkL1HVb1N
C7XYqOG8BWcrNnizW4TFBEdH6a93sFkSDx8yQlvQTuTDUd4IZ/wxEIxo51DZXaSSJwTBWGXmzrz0zToLSKzLnNmyYhKFsx3kNtRB
4PDBGWdgGKhpqhwXBN8Y5DoNQ92Yqxn029aZfNqIrHNMmznpounTps2c5PBwlqu1PRdra6uEkjYW/fBf+oUMik+mDHN5Q7wme9ne
LdsX/t0HgZI2tLnIQWmeyJGpb+ceu5j/t2Dd9nMd9V5SSzDih5+8IaVbl90c8M2K4rPH18+87I38v2lJxiHAO23id5sUjkGlDVfU
QMgAGZ2JEiNkLH7DZeyogDzCKScxaEN57ptBnwmUIkthI9EG54NQ2BHwVk0yJMYciAJQglAPLI48eYEscmimVBKa3PbIEgD4zfLb
Y9d8U+dJSMHN4p0mWcowB4Xnsu+87vv8vyJtNGm4A4dRe7BGDQkgqDbAee6dRM6ohjlCtf2gzJElDBvmiCtv6FM5kykxpI7id/Bw
FB0mWohSDqFA2qizayal7SNPOR4Ajjx5gaXIQQm1oY2oIkdnME57yVPwAESgSvLouHEE8pwTaYO400Yjbyjq5/SDXyWYqqh1Bble
mDvtl7O5mi1qUDV4ddeYuHYAEmQs+cF1BSx+MbMXpMaLQZFTrJqft0VvuISfXzS9E8xuxIgx+/fvZuc3b9jIL1j6gxtyOlDD1vMI
bN67Wt5QXZ8FjqjyRjZ57LhWBDVCEYa3D0clS1Rs5lOyadTUFCiPnDJx2ae/CAi3EKIUI5QcderxT9y3XF3lVOtWTLFHKVEaMEPg
UR9ckL6Sbu/2EJP1QsXxw3hnvUQ9gMOwzbqeM9q1pY3eBBZ1+VLE/NAecPRsqsNriogmRa2s4+xJ2LECQvis16fiTNzxwx8Ueteo
QAlYe6HzMtc1vOIun1zPEAMYb1z3TP6ITXihOjFZt95K8sVLRZ528d44/RufrrD7WPelq3V/mvnnV1jeZGyIwD4jjjh6/5OPxXjG
je19/QIcaub4+y8nkPAqyiqkHOxcrHJCQ5PidlDNegrdopIUfFASapdp1w7Q8LssmjktZUaCeBnObL9XMK/qmN+07DkZGvcXqeuF
LRieKbQEz6YwE4oYYXDmsKINkSrCUiYzwy6L3xDCkeroxnXPSHMoVrRhxVdWMCTvc9E/SaQKmRtKiQ/IUyTaAIBpyQF+X1xVxRvZ
s+kZkTn2btkOlLQRJJBQ2kYoYfsFUkLbuN2peMyTQymn0cQmVhjC2GYhK+quPSlsq6iuGfK1LZa36kQk745scc12L5N6vMZRI15q
+Ua+iqlwmKtjfi1H7n9H7plMBaOSNiSy5QyLjPgsJ6OZYT51+Eq8BWwic+TSRmpY4CV6tVBLW5XsplHKlDfGrtpAEoTbzcSvW5o7
1WoPgVWbno7KHAv/7oP3f/rL0NmHtc2luB7mdrw8um4caU/StBACnjvKdm/oJE7kKhPi9AAbWSnvn9DcPqZ2dVs5uCrS/RGziUQ+
WSxqTiPqG8556zeFo7gygQr+ftm+hL35LlroJjXZM2jjumdu3rDRhjbCyhtW4zBMovqKmic1SILYfxvmKI9Luh8+1HW58E57t2yn
QAgFjBIRlIfokGIXWe/+x07kCNYikAwTLMZoL/KhEGqv3TU/iaqTpTUTDiTUmD67UxM2rPEE00YXGTjgKEgb/YYaSvJAjTEK0W3b
X+sqb3i7SuA2bWijqnT8yQt0fzKwiCRyzP/jtz/yX//LOIPSNkCCkOxFJLKIYbls3VJbo+YiIsRX7fawbWHgm8RftCI7jeo1e91k
MacNdu7BHA1teAEHrd6sekGG0+hBOaGCTFeGDG4hF++M6Z0Oa/2GZ+xalyd21IpXrNQLC19RU822i7eRK2lM3D1K+XkMb4aGNvqI
RRiISMwBAG2UUjOYB6iNJ4dUe+1nVXjroBLTBGyMonFFQClWTaAolrO10x2QK3/Y6CJSaFGDzh/JurnQhrvQ5bERYFkrZCwn30XO
63en0cSyYHzAIf56ck4b7NySOaDAFEnfyCR2XYPPfIpLp/OK//hsPLxo0oCByKpNTx/7x3/wyH/9L0AHKSghCGkXp/T4w63+2s2q
RJZPmOYhYwel5nFjW0UDOgrJpQ31r5UbB6TRNtxq74wJry6BAf11DRN9W9CGNWooRA6P2HmOpScCh73IkQF8KO1blcgbBpFDBxwm
eUO4s1LeuOBj7x7Ipj7iiKNdv7J9zB7DX8c8PWb3YbvZyfbWk3654uE3vFep1Dz97NNfZlWu58kh1W09FuhEDiVwyJE5INYiTLWT
aYRRNfK6J3Xv2iglrj4cJXKGv8JRk8hjosLRv8BhSRvW25r3JlCQLSy7lxVNP87MaRPFf67buN2v4XnQwwAAh+fu82ng6C+88ICG
sGnPLgwAuw/bPebpMSk0cQeOcdspAGwmnpEwxPAblgtVapJu/sx/p2ZV3IFDyRwNcPjRBrgHqyhX1WiAozTgKEIb4OZk2gEO6Sso
DGfogENkDh1tRMKOGaefsuGu39cUOFQlHAY4EL7ob9/TkEQR2lBrIXbAMW473TURMdRgKQhwWKZ6ckmHP2IARxzmqBtw0MKDJ3vg
qGICZbCAY+bBr/W10UWEC9vLKSSev+SKBe5sQcvaGzYRbG2bautfi9jmfNppJ7GTjXffVxFRYusXmdhARs0Joy94YuCBI/Usqhij
hrUqdeYPCT4otTZRZa2R4YySuJhAnQ+HcbuWWvhUtCMU7EUnv7JTQ+77eTxGifP2oR8UDrU5DzyTkvPgOHxpBMEUHfvbs/6M009Z
f/fvLb8ybeYkhzhdxUUOTSVMbZ6ifzWv+tj7GqookzacgEP6xA84YtCGOVXFIj/7+3+1ETm0kNHPCkc59GAjb1RHMe0ubbwmRaX3
/aRPFY5arlJBukCm9l6irr8Y7lblvEKElMxhv3qF0YbNV1hs0ODMETaVCRmDDRYetGGZsrTRR0kXjSM2iIgV2wAfRdAhQFjSvqWN
/shEbbSK4qmPlsVG2AgDweCl4EFFWTzy8mjDWmMrATKGIVsE54wBoA17EGExOSI5i/jAh8XiWA/sGA6pWe8apXev3ZQKQp/6yF9e
+bl/KSZvOG+nkophgpyNn6g9lF1ghadXoIpFK9oOzjif8uqPfyBeln71919lJzz8RkMblkk5pZL12Mgm1ymVgpMpnUfbFJGeeRyw
Ff/1TUA4oQgQfs2VH7Iycl6hZn/6qS+D+6yKbgsVM3kMnsJR753beu+Uz6pYzqdAs0qlAHA4BfgyAofpL1i+wKU0aHVDhOLMUWfg
sOysvfFCSg1teAgbWeCwlDTKB46otJFlDgQYAwKEMU4AYdTZVjq56P/+SZY22EmRgLM/+eQXCgKHuXkOMHDUUtIo5P7ZBz4clJIq
maNby2kqSG64yRTXjWZ99ykt+40ilMUOihALdtyn268E54ybP/PfnfpEMDSpSWV3u4CAUNJhjpv/4T/FMOcX/e17gmymw1uNgjzc
ckttBI/BSGRA61vdaAOUPhz22/rF28fcl/KS3kPoaUZd5zBSfisxz4CyAMbh2qROq/D4CX6r+mwVmztUeu0nPxKSMP7hP5WqSRsL
24I38OGrahRP3mti+6fTJ4CAAMaUUGGZVRu1E5qIG9Z3aLjb22T1jyK8/uMrrwrTTj2NWDWTIzWDjLbfI9W0YvuWnzylYiUDRAIO
hADg7De+5Yrzjrz6N08sue47jl9PbLQTI3CoEEbcezCjdsSbRlHJFZ6wIlzg/9eoKRRn/Pwz/ya8uCSLhvLLzdDGef/8uQY+PBKb
UvHwDC15SqWE+RSWpFkVAMAowTgBAJQk6vqZtpdtYdeuV/7te4Pkqgh5FLCFNQKOyhe4lkYbUVnFATjS2ajXKpWz3/gWfr74src4
MEcx2si7OTbY+EjMwW+LwlUcs9RRvhBSnDNEX32EGzf7KlP916GEpQ369BYAQIdNsRE5EkgAgJA2xgklFGHUETmsSZrtOsuS9/os
3uICkAfv93I6qIrnK5rFJvHS7LnT1qza6PSV2gAHQiJt+DBHaNToaBtV+3CEBZo6TK8U5AybBYGKrrxP3HEa2ognb4RFDTN29Lat
Z74bQLG5BmZG5wlN2pqtycUm4AcfIcmjHonJGwOJFzPnHLlu9RM1pA0P5kDTD35VdyTNdy9z+HrBTH/6o3/Nzw+f2aktsxeduGbp
A+z8qXW9Jvrxz13lRhWIWk76EOvBMUa1jlyinIhx00iIp9ewDcd4owZb+Kf4UadI5+nnauZTAqahXT4d4t6t5NlJO0oDjlAKhwgc
nZql0jmk9bGIAkYJQgnfsL5TS/WhMpx2i4UCi8a9sYPkmvh05xME+YkeOGqBPkoPQt/szZpzBDtZu9ptf8TIBUJtaYNyY0SrBw7R
kr/ksreyU+bDwc5v//538mUGJXBY08YAA4cPc0QADm/OYJ72SD9f1gBHAxx1AA4zcyz/z6sRwgkkCAOlnfWxYN7T2As4oBuNw3uF
lyt5uAJHbIVjwGiDM4crbZQDHE4XMuCokfn83XXXcuZI0UaOoUMaFBp2tAGmkOfIljkwhnBdhAdq/OQTn8tHTA/agGZWpV5p71YC
ABOeORgAnp20Y8IzB5vho4bzKY62mWKCAPXW/Oe6cbRQS8kcCGMDc3BSZ3buNZ/4sGuDHZh5lsFI9aONAkNirnCkrXXcTWMNH7zk
jW9jCsfvrrs2pVboKcAJRJQCgG4Q3KcUYsUWhhqZ922EsMJLmQLuQp4HZ/z4yqtSK/4L7N9m2DnWkIEL/vEL0KQSFQ4GHGIyAEd9
AowagCMrcvBZleX/eTXCLUQhwYigJOnEGMQIIzNz2IgcNjFGKaV+rTJHyYggYFC/EU95K0jbtciFuuiIqwABEHOf2MzNa2csf/f9
b180/a9F2qh5InSo/sqH2vr6UjBzvFdQI3VGjWYs1dAGT1ztiJHJEhbE0qe3SMzRcx3tmH8MAIhQwD38dVquUiTxtmbfSHMEj/pE
iagHbTQpN7X6OO+Fl0HSAQ2i5zCBomYRAISBuOHIxZ/4yyKcYSNvNGmAaUPEjkjMEVXe0DFHt6/qNEhKStwzUhhUIIR4CC9X8mCX
3Xjlv5QyRqdNm2qAo3ILSk2zKk0KX+IOtGGPGgX1DISS5s30ezLTRglSR8mJiRyk6z5EgCaIUJowwGYxOeRBtKPmgVCinVUJp3lc
/Mm/LA07muTFan2wKLg1mGXfbLXsOADyqN2AykMNhwrtNb3VOHCUlkYegm2YY8CwY8Gf/tHy/7waMGaLuQgiCe22wQxkiLSh8xsN
m1jzdMMO2kgRmU6xKZJcmzP94FfNXXwu+8eqJbd1Po2u+iHDv5TEoFA4DFMqFsChnk/xEvPr6cMR1XWU9TsBOcPVY7R7IbYFjsZj
NE5ynVKxpA0xbW6vKS4zhLEodktUpFkV5sbxyH/9D4UEEG4hJC6O5fvHaks4AxzZJSqWfqOWj2k51XLjx/85wjDd3WiXauf7wWMU
7D1BaeQsZZxGOW0AwNzF53aYA9lHSseeOTHyRu/N8f1jM3EeolCR18rJyv1G1WwhwoTyoXzlDRvacJVesVCREOTlPN3zitghBmcs
xxdvOCe8w20vZw/aGLQRHoU2pQkmAJ3N2/j+saLIkYoxSk2oYQ8ZxFpyZ403t5lf/Km/MjCHlzdGXdChYqXEa3IEdUsvOvc44AHf
/r3zlZaG1BBCjTzUpDJQo0l9TBuRtY0gqbQN2wwZGDV1UptSBARQJ0RQG0gCtXaOtsGOiz/1V0qpo/H9bBJVuV2iC1+Tqisrb79V
khYswMpDaUAy9sspyc+F8WdtHAwDzqp4dtmCLkLsZmotpRRE2vkPZVQ4KCVi8LSoqKGLbYrTL1H3Tq0CcuhfazOfUoQ29iVWUypF
aKPIlMqELc8/3d4brA+1jvqlnFVhIUfZrIoYjQMyEyuuMUalKRWimWGhUUVNATt8gcPnW7S0mQyv0qOopEkirnCQmEE4HN6s6ilw
jzBE2hjWYFZr1ZfE9yDz6G5u/MS/3PiJuMKGK200KR5q4B3DsmPwjTGqLkbaljpkSqhut7bc2h57AdeNV/5L7nCCqR2lD6Ot7N/Z
l72pmjpT1kQB6hNJqdXHnEHzdY6clxRtc/lqkyxvgMo3hRq2YyDdAiYIsJk2YnOGFSCq1AtLeaNJTSqxxyIIMFAyBEzkSM2qtFCr
3XUs0C5OqXQ4lDvJwrw6ypQ3mtRfqVVZ07MjBb7vQJPKT5d88q8Nf73hyn8CcTak6S6GgbYhpZrPpwBAqPkUV3lDigCWCjna54lN
nej0DPb5DR//p4GjxbJQr9gMEalHUHNtH1KPd1kZU2jXd5RSvWLMjyjkDa/GY0MbFabzjz+nJsO+YYIa3tMozcqUtDUhoNlaOXc+
pVb13Lwm9pJP/XXzrpuUTS0t5VBqOVtBgXptaE6NsNVrWqh3CVLfRqWB0K44mbttLFKpKBQhdfMOLc57MIfhK4kB3dKPo3Ufozn9
hdTR9PZVSb9BJ1divgwMyy+LKCvIS084nzHHrQ/9VggZrffn0D1sM9Xirmr0EW1M2PL80zXDDYwpBaBAKEkQooAhuzg2W+OtfEWF
Si4BTW9BLHUa/1Lz+PuGv/tHALjk03+jYw52QczitFraOmvOERdNn/bU7Kke2646cWQgEaHgd+Svz5k7nZ2sXrUh1mNaP0RtO1xF
ft38YlyuJZSS4RQlzlxvcmkj3po3y1ABtz70W/7fgqlZolJE1TigfWSdaSNYewnhLjphy/PH/em7yi8HEjnitYEqdCxSZpo15wjl
+TBJnDak88p6lZKfOZL9DCQ20OFAHtQYXdRe2/AZHoVLQWijSRJeiEfBNDC0ERZTCAHExVdU38kmp/ZbW+bIEsYwZI5apehOo4w2
5syd7q7ndBxLCfXdF5YyVYTkzqpgSI0CCKWoD11VEwtXGD9tIwc1CqJF4xXcpGGTKOp2a0ATKL3mI1RoeKb/rmF65ZJP/03BuZXF
l71xyXXfz+RFPZ9y9hvfws8vmj6NnYwYMeaKSy5n5zdv2MgvuP3736kd6ZWFiZUkNG38K/R/tK/G2MwcvrNHnRxw4DD5lejsFsp3
4wCQZUer6A418wDIBY4c2tB4id7w8X8SHTLs67StG4fw4kQfDt3uKpYBOax2cUP4ZX/ZTKkUSrqFKqEUDo9VKqK8EWSViveUirhQ
5bBk5LNTDnr4P76GUIIQRoATjBAawasiwkjcPJam1xu4unFog5rbAUeuA4erpOHNHIsveyM7kZjDxoGD6xlXXHL51Tdcw86De3LQ
kM684YGjVj4crWzYduQ+z2LOx6qV62wQwWCfSC/72KhnqL1KPRbBUELymYM/dT3Io20IMkMJNpaCLn7ODz/+jzYErXx3FKhrFFox
j+JvYbtXJmLHEB3K2Rar8RiNk5rJFMuqTikmiGCK+Vb1Wc4Ay/1T5H4yPVx0tGLeA2UK9Id/95nXf/pvA97z9uu+d/Zlb7r9uu95
fHft6ielORQ/2jDH79KsZiizFVBDIa9atd6PHQPlLFUOWHlF56AEgFofPrwkHpQSKn0EJHPztuFAQJVH52buzCEeLGnJgx8h3xUx
HdYXI9JGlPLXqvyp13/qb8z9CDu0tKKpKtTikMiVHcZa0+aH7q3xMSIlTXiQhjaqkTek1NFaEMJd68V9OChV2yexMts3AXNrsmuS
qras6J9NbVnuYVQUYs8c3t9lhMGmUdaseYIi6nwAyXtui/7ZAR1yjleeenG6j+29F7sel/rShi0MUEp05mZYDPI6y1uKMV306VbX
KiteoLkYU2SzSb1uMkWSN8pUCGkTWqNJ/Z8kWClTfaGFbF6h9MO/+0xw5iiiHzDmiLcmNrhQYUivPPUS/t9+TDUDjox17FAzDXf/
gnHcSARDWISI9d9lqoZ/r2FJG5TviVySljD9tRexo7FnjbxRiS0P1eqH+mdBnGvr1jHHADJluS/x5/fewP+baz0b4PCjPmr97tuW
1/lux+clVOQeoTG/IwRqy5PYyBt+gBhjwCTRhvK8SU3qFwNFaJ2XZcU1WiFFjorGwJUnNW00CkfdX7AXdtR8BacZNULJG7MXLeqj
Kp4fMbpJIVLlIczr7MAxDFNEkaO0beIHaDTeH8DhoheFe3LdxIrVV9saUKABsWM4J0YbsxctUrympiSHXzqgfaQ53mi1qHFYMrJ5
R4X7475v1/WLtxHTgFaaPXNtwbWt47mPMWfOdB1z2M6t6H/OiNc19We01zbYrAqlVDmfYpY31ixdCgBr7ryzkra04cc3K8/NqRE5
Yqfaem+E2i12mKBF2NspRY7+m1XpCxTrEyhsOUVWiFNfkeXdKKKIYpE25syZvnr1BkupQxcwin+BIGXmsAdzWMUNC8QTFCEn2nBs
KtknxYw5dLfVBGm18imxiQFjzxndl0UBYAiGEEbamBxNalK25sSZT6FAMFAKCQBg2mbdDqYYAQGEO/MFQYPEpN22InUUHtnynRnx
MU0+kw+5u3fRcHbQd3KElvIVCPVENXYaVUa6665cZ5yhow2/hKlVpsonyVzPDBSrUyB9TdNNKic9t31jPeWNJjVpsJG473Lcqnt5
IgVzMJ3DlTYobeeIHAJzEG2c9A5zBPce5bFNJfkEG7YaoRT8csK2yAb8p+TF7B//9BMfBICLPvF5G9r46r/+BTt59/s+nydyVF2b
CIVm25YmVZrOvvTNt/9ADmOF6lozRXkj29LN6eZPfggAQNXD/BBKDsQZZzQW0GsRhssQTgsctLd9idMqrtATMWLActIRGikiQDEE
/iU161AgBh2I6unBjzmyhZi/ey2l2N7AFxQn7OqC02/oZ9R6ZShOjyXgPy3SRu1mVqWRNypMt1//XXlLB8Ij2fT2VrNv0O1U4yBh
22ZElPFaM0L9FWYPw9SmPvesoIDju5JQh+uQ6UutPmijrCFWoq/k1VUUrqKhckoyzegxaKPKV9ak4UEbJaBGJQti6+WQHs2MUWic
uIdpwuXXtjBVH5EyuwEbARCpjoJXWiZi87JK0Tbqn5oVK02qU8fW7CBYOf/0a3n049vCOd9h26pZ7wkDnof1A4gBOlH3cCiFtufR
w47OQS2OGGzh8sbbqUOVQ62jBsDNn/gLcRs/Cm3x4JfxCV0+xSu8L6I6tNUMhB3mLIOy63axEnfdS39OKaFDdKiN2uE322vSoMgb
8ZQSqWIL+7cpKrBNVdebI6Ep5ezapWqnea5aTKjQHR0HDlV62ZVXlTzE8D1yzX12r0risn9ado9SGne3VAA/A+0AAN3TyRNmuAOH
O0vFdX6hVD0gKFXtKPzGy+IMy17J6nkVH3vrBLWw8c0usn2RNrfXFKQNv8BfwynAqGd7HLBpkTlzprOjD4WfuF0ZdTH/LDHaUDJH
TQQ9+0eioGMO1N+jVaeRvaLboNQn4pkx/fITH7G5TC9yNG4cTRq+2kY/d0YoV94w9Ruf/Ej4HMW0qiJn9CNzhLezxdK2Z9fz/9YT
OFzLjS1WIeVhh9KQ5y4fsZwXSHOGK3MUJJWXfeIq38qrKBOZOWoscjSpSZWpCoJFR1WOlPJ/WtmiveWNKuZTSjLcJUbu6oOkpI2+
BQ7GHDp/qzqpHZauHkXuGdWMWw5WtEMfrcgRfo/cJg22tuEnb9Q/tHkhv9FCbYE4tdlBlTeaVGayrus1ceOQpqwMza2fJ1kkCrEB
FEQR8p3CMIschh7Eynu0SQOaKozAEbf1BXXgQIdNsRtA1XH+Uecr6kcbtZU3xBiSYaNXx6fV2jlwBAKOEoysN6aXgx3qpStlSCPa
h6OIHwV/zps5lGOgFHM0IkeTqtA26kAbENX/NLK8EdZ1o3TacEurV29gRzxLVWcLe/TZF5STCXTEONtfQigynViHikLKf7lFmkKh
8pN/EbIIbZn1EUGeATF1u+6ZNyKiFG7Jo4oL7bqMr//bR/n5O9/7WUNBIhYzVPNnMT66WPfEDd6wvpR0YezFffUQRu846q8aox4j
bd63qeRffHrnyoB327F/V+41Q0OKNtVqperzwSPGif+889mfsZqJACOEWexkFjwXoUTcfsHgAE6EP6XcvyjJH/tSalAp2JeyTTg3
heo9gnDV3MXnrFry20ibqNHqh0DUB370WsgxL7mQnTz6u1sKaC1WJdCXPhxUV6Bh9SVpjXFAaUQpluQiiDfIATXQBn+43B7hFjud
Q+yhWM+l7fqMmqfYY6Z6UtFthTZRvJoET+9cWT5tZNminFSINoztro604Z7mLj6H/3ewUyhrxzijCG3YJwfgoLEhrttIXnPaZezw
p4RI2VMdtHa1kLqihn2/4M0cfugdvayaaBxNUiVJloiRogvGXm2tdrThbnRWLfktAKxaclt58kYfsAm1YY7Y8gY4TalAKbMqEmf8
5J7rNKN2/b+Eu+WM/IPlOs5Ap9isCtIrQcWpwqYTkVDjXe/7rCa3SYxZFZspFQC4YvpfN/Y1RipzSiWsvOEkckizKlnNQzelglEL
ABJI2og6TakUnE/RyRtf+9eP6sYMsTuKsMBRhA2G4XxKIJ6xLYGBjuSfo3bUO2Io+M6q0DalQ0rasFR/bPoIm77mne/9rNhtST2a
8BqqnBa5esM/NXDQpHKUkiXP/qxDvcw3E+E2oglFpS1RsaENqdkOH9poUgmpX4HDDe7yyaMg2JRRv+fOPpIdugvmnXn2vDPPnnfW
uc4F4Mscltgh9ms67GhSk4ZhStJruJCvqOmdpCapRI2//8hfeTT8C+u9LKU/5Y2+Ryq3KRUod1ZFN5/SudDwr7yfsL2rwy2jjVFQ
wmhD/GzVmickVUPijNV33g6FhbRbrGP4FJxhQQgr2beEKRVoZlXipNKmVGLMp4D1lAp0Z1WUDqRZhSMBDAjxJSoJRYAwxQgRKtXY
CFMqRLzGfg7l7z/yVx+76p+DdwiWCse8SzvmYOX110W1xc18iu9426EEWnY5F9uSvQCe+GX/J3d/X/zg6KPnPPbYasWFyBcT+AtQ
wJNrafRaeCzm8FrDQkm7gI9KIvYaNr3MLZ/8SG4Xw3o0jh2svxOwg9da7NErad5mk5oUPdmvVcGaCowIFiFDzcr+ho1kVQ1L1PAY
fmT6Ad8JUwoAMO/SN/IP5l162crrv1+cG/wwJbSMXdjFJLrEYf/ikP1ztaxLp5pAeEcfPUfLHMUz1SMP5FhXhtG2ZBdeeZUlc9iM
bN753s8i1Ovy+Mm73/+50NzdVnbclJCsyNGkJlWSmA9HVtKgEdZ7f/UrH5Y+edf7PmtjRheNa/vSRtmJDhPvDdqv2UJHjHupE8Ug
5PSsAaYkdQqHhFbIEwIy37KCD8U1EWdVAABgbncbw1VCODzxbcxd3JlV6S0JKyxyuI5vLPsdVlRZf453v/9z4jhQKlLtrEov+BtO
X98sVKkm9ft8CrhMqRiSYolKekoFulG/pHorA0dX3iDdPv3KD37gE1/8ogAoRD8cJ0rUAMsFa8jWmqhafSF5Q1I4ACBX4SgAHGUq
HIMkbwClyD5bzsDhyByRfaBiAIcDf6CSmUMijOIP5/rubnHcmUlHHmI5Kd1I3/3+L2SLNB840szRuHEMNnDEo40gwCHRxu07f5JQ
rAszagIOKm7QmA8c3DR+9SsfyuZK9J3S2dBeM0dWhlLTzAuINMIPceZo5lNqCByUIqfnQofbAoefWY1vgHuZKWuaQ//4Cugp4lgQ
opb7M5DeYf5Xn3DDjgtUG7VIZfX1f/2IEjt0wGEoZN6DN8DRAEd95A0OHBShThVFGAAoQglKMMVE2PUJdUPStUEtdXzigx80AIcS
Nd75vqtybXOqaaN8W3mBYQ8m31mhKoIp5rqL0kj9s0cmSykfGullteLnG5X4Pkr5LVbEloZc4erVJ/4ftK1jjgs+cZUTc/CLxe6J
AhWZ413v7wy8vvaVnuDB+83/84EvusB5O4EEmjTQaWjXo5MRbKNR3HEOHjEuCHOkmn03q5hVfIuhSNtRJPh/X/6gQtJ4/2ezPY9k
QXvNObdzEi644MrwtFFJT9dksrTfQoePO8/6YmwxyA8lciCPC1Hs37JSFOI5JKrzOW/uDHayctX6wCJHLkl80mfnM44dWPsecXbW
maX3/PmXcxWOrNTRaUZCeCVMxS3ccKNw9Je2wYCDnwfHjuAKx2REbtxxEwZAKBHnU1gtzQb+ImTIMICZMeOQKy65/Oobrlm/fisA
/PeXPqC89t3v/1xqr2nBjhClpGHT31CGGv8cbTQXywmjQJbCLnwtcz6FRs1h+l1ZlVL/A4dwLfJHh4BhzksFDk4bBuaI7Vnihx2M
PLAGOHhlU4rDCviwYA4DcEAzq9IAR1DgkOZT7tj+Y4STrMeoEjhyaQMAvvbdf1qz9AENZ3yB30kJHMR+VjTjwxEPNYYHcBSOEUJL
+Lm6AEePOeIDRyNyWOXTBjigFG9Wb+wABC+78qoMcHQrW9dL9qtf/gsTeTTAMWyAQ0QNMQXEjrDAMRmRG579mdJj1BU4uJgxe9GJ
EnC8+wOf716GuAGQgOOXn/yIsw3qZu2Cj/9z7DfbyBs1kDf8gMN687b4wAHNrMpwAA5/7BCy9rLubIuSOQAAo5ZOQO7Axwf/tQGO
AQYOHW2ExY54wMEqtgQcUuWUgONXS/+f4Yd+d+1D4j8//vnPZWnjl6Ke4W6Glj6X/N+rPlNC5WmAowbA4RfCNDJwQDOrUj/m0NFG
yczhgx2qrF30ic93qlwaOMRrcuFDBxzQuHH0IXDk0kYo5igIHBJtAIDZgQMRKgHHf3/xfYb7f+YL1zIfDvbPteuEMqeI9f43f+Iv
itsgNoHyDx/52xKAo6GNfODo8/mUmgNHI3KEzGeZwOFDHvrcXfTJL+iAw5I8AOBPP/gfjcgxTICjOHOEBQ7L+ZT//PyfmG/LnJaY
DwcHjvXrtxLaU0RuvvJDxQ2Q5KjRAIcuHT1vNjt5bOWagZA3ogOH67JYYt7q4rWnv4Wd/Pju76SfYRjFAo/dMP0KU9rtZe6c6WLE
0kiJ9VxW2KF/LLEPfcWnvqLti7uduHJ0+B9f/FPxn3/yF//Z1KQBTpMRKcIcoZbFTkamjtgsY3QqNp8i7Bq/9eu3MuZg5zmQ4WhH
YvuE9hFt5CZOG+zcjjnqb1w8koMO5KpwmMbxnDZUzBF9NI94XBRfdSGsNGIRj7XsWBH8fSmjpFcveDgW/8s/+aVUDVS9d5s+HQD+
7EP/3cyq1FnhsNc2gugcRWgjO5/SUTj0i721kJGyBamNYX9x5Z8HNCVVcYa9lhAh5e1/SZG5KI+eN0f89LGVq22FCqdOu1syFFCw
913d+0JTiwBH+p+vO+Nt4j9/dNe3hUujG9dKpgwMpg7VUtThwTfnzZm+slza4OnXBuwoUGav+PS/abAuUYoc5nTPlyc39OCUJu7d
8giKEu7JjzaKMEcQ4Hj3pxfYf+v/fOjfAKBFsS7Y101/994YA9eXVo0aEGenuhCDfWrGvmPmzRX/8ujKVZFLKb6WY/0ivLOCpo47
7+Iz3najCAcxgCM+c9QNOOrPHJUnNXkEKjORP5Suo7lT5g2C5BJG9sPgzFGENjhzuM6weADHR//pTKfrmYxBEUKUshMAQIJRKUQY
ecahDpzRf7QBcuRozhyxaaMM4HB5EdUAh4E5fpS9YSNyNMBhSR4Riu3Vn/5PCTgg7Tf67194j8dthxWFKAlDmUJhR3Ha8FM7zMDh
yhYdweMDn5c8RilCXNKgCP3iY38Ww3LWkzP6Xd4ovZQGQd4IDxzGS4cdcDTM4Uke8cvsVf/wX1nmYGtV/uKwd7J/zv6opwfAms8S
GPapIHOERQ0n4BBpw48tAOCGjz8EADc8+zNEMe62OAk4gmkYecahhpwxAPJGAxz1Bo7BZo4GOMLmDTnvSVswvebv/58EHNnkjSDD
k0X6hTmcnC2U6bN/fScI3ht8cQoDjgQlYLmWJFy64BNXMctAa7yPWgMcfUcbhYFj7Ln/8jf/cPUN16x4ZEVdbTx2yYw/DhX7VpHC
qQBKxPUdE5Kpz7Y3VVVEuhJDAIBaAHDLJz4c+jesms6t/5PfsoojyMDjiAd2BEeNSz51fMC7MbyQkkQbH/jAceVVWtT78MJPfA4A
gA7RksyV/82LrEw5uHXEjqEnI2WYldgxR3f9Mx5bVUURUSE/Tl+M24cUrE7ogtP/lMeQ8WOOUkQFbJ2ZIHaxZOaoEjgmJFPZSU2Y
QywuJIT5YsuMf3llINkDKfqBpc8li8bmWEcbCgkOIv3OJa7MYQ8cYUnCBiyy6SsfWWSoVPbJVP2Q3oQh+NOblgLAqjuXCFZhqJTx
caE7+wHHwa0j+LkXc1An2ijMHAHii7i8wOg9Q8HqlAr8Nf/Y+d46R00SpYD6L8ZYBYHRKCVi061ruVA+J0UpQoi+7JPdzVZQcvPH
P1SoyDPdvQ1znP9HyAZEdEwQBET8blJzTHnNR0YI/zq+zJ/+6t8tlz5ROo32wCKC/TVVP6Tgj4s++QU+HzFn0dkp2qguFlZU2gjR
X/VByWQt2iAl9K3P3L5obJtVdwBYcmsPOG5cek08kWPSATOf2bcuuMIB9ZtVqafIwTRJ3obHJBN3t7f3hcjBgUPIB/7Fx/+8yC9+
7kePLT5/Pv9nrs7hlCxFkdi6yHBOzIVTmSSvjk/9+fzys6eofkhtLpUd9U3LfixGqaq/vBGENliX5ShyWMkbNVA4BnM+BaQpFShx
VmXSATPZiTV2+DFHv8yqlMocUusdk0xkJ0/tW14tmSmKCyVc5NABB/R2lwUAcIWPz/3oMXbCOv2wtGFTbLd+3a0ZN1xiQxLK9IE/
P65uI15z9Xv5p7500Umv4BdwzvjF/T8TPS45cFCgkPo80hOWOpmi668AYFxryiMv/CpUnsXiCuHDUXQ+pVa0ER44SvMb5bTBKNWO
ORqRIzBqiO2WNd2n9z5aB5FDAg4QFvsYRA7hcyx+/nPj4sOPf2nF+Jm9+1TFHFZKydeLtvbakspPrtpf0FFUJonoRjNMkqrfh193
9Cs//W/j0CE76WbRNjPm4MBhog2AmgOHE22Y+yt2Ego4IpTVQMkbYYDjsHHnfPavP1NklYrSyBvS5ANmbtu3jp2wOsRM3bY87ED2
zFGpH4d6KayVxhHXHkxMLFrv7l87PmyEPEvAKIKFUES4exlFCFPpK1hXwjd97L1id89OeKcfb2KlOsgMAythk+hGylHDBxoqGJ+H
pA0A2Pbirl1DnYhq+2EP/+tOulm0zRed9AoGHL+4/2cAQChVmnB5oWkE4KDFDJuli4nYWWVVDeniFbvzmMOGcqh/buNZ+HJeStjM
aG+AKDp07Etev+gPb7jrf316S3Hi0LrrPOSAWYYK9PBzPw/fk9cj7ETc5Tx5sMIbsA41esbAkTkKvylsZo7U7IlQhIl+VgUZSqP7
p1mtUwBg8uhxOuYoAzjKxY4m1QE1XvH3/8arH09Z5pCAgwJ5+UmvYrQBAG0RLMQNzFOf02osU1DayO2vAGDFC7+sfOweqIDaMarq
5ANmiiWpLENWA3e3t7N/bt23NmPuU+jgV8gtfuZhDimiiLp9i9GGoQIdN/aVYclj2PSkRMccrq332DEvLZM5KBAHmURY0NOm7cQX
JXl3v+3FXayxjVsxhTU5Dhw2q2RDWsEGOwYRNS761BdY9e5AMMJZ2mAtkTNHh4DRoc9S9fymjjZqMQ4unTYAYGLrqO1Djzd1vKT3
6EsbIC2LLTRIow4ih1SNsunpvY9yNNvmsJhFaZhq8568qK5g0rVeXdOtIXNQ2rYJjSrehFJiEDmU3T0//9cv/ZCNMhPaevHI17MP
dathG+xoUIOnL3/5YehGFwUAFtE8RRua6iemETCKixwT8NRnySZ7UDAH7qyWNqL2V4eNPKYIcND6rT2tW4ZQoAy1Ss43E2qmj55o
rkZjkonTRk/k8k7ht9eGGgfzjidy2E+jiEkaaVXDHIaAKnqRw0YsmQxH7RraoiyB7Cjzs5v++6NT3wOqpa2xEIT/TkMe9e6zGV5I
6YZnfwYG/3aEbaqfyBxZULCVN9JGtHLasJE3LGkjaUF7aBBFjhoHoQ+VWgDww6XfgnJnVRhJ5OocjcgRfKBQT9qwx4XcV8tvohQ5
JqPpTlma0D5E9ydddI1gINIIHvVAjfdftVT6ZO4BBxnHgp1ax+UNEXZ5K7NE3gl46g7SCTXBHThcH3PAaENijoJdViNvuFr8IoWM
Dh37kl5T8bKFrq6jWadRqVbxCsQVDj/ggGHoOgoACPvJktmm++S+hysoH95H69eqiG9X6caR1bHHo0PZ2NFcGpLvXkJbAPB/uhMr
BZM/izTYEbmrluSKVfueV15mRo0bt/+Y4iShGITtYXk99KuBANBO9u/av0VWOGi2T1evT6nDTEoucDh1WZw2pP5qd3u7h8gx2O6i
fNAOBZxGg7iLdhQOMbCBX8lT8Bm1725vH5NMtMR8sb667b+aKipfwSooqcQWOYJMowSbzPLSOfhZCjLE18c+pwAI2rSNM1zSuQmV
bfZ+2CP2+NmBpiRrt9FQQoNNO5pDjppwpJlnKcwZyhkQXWJgIWGHmTaOoM9RnAAAUU2pMNrI1kBD7zcCRu1Jnut8OGLKzn2bgEda
oDl9Wq12YbXJzPahxye2jrIcILWHgvVX4WnD38qkrHpY9ahgo+LZodTz1zhmoMPGnZ1+AV4ih6MFnT76NHOV2jW0xbQ+x6XfRb4v
Mh5zRAIO1mLD0saO9lOVqkGJdpDP/5SWrQ0RSCfgqZwkdtLNk9H0bLEwBGEFEkPkCCaTNOTR7RKdSMIpMeAwcwanjX/f8ZuevAEY
EOJ1T1Q4bEQOsUly5gCAnfs2ET1t0FoCh01OeMdlKceaacNJ5AgMHOmHXfCmdyz/3jdcaYOGpg2+MtRR4VgTqrhEE1y20+ghB8zO
9u/KK1kQUlZeWebo734ygsihow3XaRRe4apFDd5bcYDQum2kXT9yl7Rsoxsmo+nMmUOpcPDzGCJHbJnERCrvrDWkXP/FO+0vfhKN
LSFLNqjBaAMAEMWYKmYD+bzeTrqZMYcochg6QJZGtcdy5hh/wNQdezflSjy0r3wPA9KG63xK1MmUBW96hxtzRE6WHpPRx5CiD0cJ
w3cOHEWDkLgM8TgyRgmL6V9QwTIzSdVoiwgb29tP1qCA5PLB6deXG4G0+/Z7/5yIDpdGmeYhJhc5TjlxwSu2HDxspYQtySFT2lul
/7I/iefmtH3X0hh5Kwc+zLTB5A1xNSyrdZiiXvgNSgDh8XCIUw0UdQ6RNiSqIFlHDVoD1w2LPEyynkmRykTsr57xcd2IXj7HvfEP
H/7+t+yECpJROsLIG5BxmjTXN1aqorwRFsvCA4clczgBR5Y5/ICjVswRBDgmhZ5G4U0XoRoUlJE50hFIsVghROag6drImMMJOADg
9BNOBIDhzBwF06MvrIl6//Kxg6GGjjYwRQSjJNX1dKouYw6niRUQ5lYYdojA0e+0YWMOdbTxjO9SWErrEpVE9OoNDhyW8yk64Agu
AtV620mDCuTku4JqucyoYI2f1Dpqkn4apSBt1KaMiP2VVPv2qX1RSIlZhWfRtoYY6kwbzPyzo2TaAADmK8ppg7EFQbRHGyp2FyNt
6CqhshUfPHJqsFZTadLpsk7aRr/ThredcrKAuSUs1UDJ86HuwGHGIkZP5kqT63kQBCf7N0moYe+0sWtoi9R0dbRRlzaZzoY4mMvO
VfNqR/LAXOzulT3+uNaUXsBHOvnuBx8AgJum7GjooeapBOwQ7/9vO38HQuwNYFsJEpqCjHREPr4TrFQJzT3hqPZYZc2X5Y16NFv7
3sOm7wo4k1K7YWe59shsHSSjHMPHpaV84BDzDqZy3NfaP4Eemv38XR98GTv52hflzXgOOWCW5DdLHV8s19yJ7zsOPh1DKbGaG0pP
CiiFjQ995HJd0XkLG5SSEL6thQtNv01M6lVSghEWakWiFDm2w1Pck2M/7HmWbIKhXjvkNfALV10jLV/85YO3YNz6FcBnp7wemlR7
7IAI8ywSyvz7jt8ATgCAIpIIzEEQxSTdbLsGmFniZ+kmtmaKp9X77pxzwJm6/vALV10jfj4BH/os2RxN2yCFuzW3IZO5B3OjDYvf
jrGO1JsbcDczxDlbNvMps+0tLLPLHSbevb5j8UIXC5oydnEMy4r08tD4MTMAQASOca0pvCDExJqZcaGOQ4mIk/zEtyiDM4crcGRp
gzdUMWXrk/c0Sh2YAwHirhiS66joooHTXKLb2m3ciCnP7d82AU8VkUJZjKwG8pHoc3gHNMDhmPbsWQcA69tVjryDkEdWOOHyBu60
lJ6vKGi8oPjQfwKe2k72M+liC1kzBc8WB6C6/nBP8hzZ17EKjDlIz9+QhjClpdJGbg/mrG1UARzFaYMBRyTasC/kZ9FmETgoDQ8c
OJLOk5tX/mzDXAGzqv2qVmS/zMl+GiVaClBoXKUwCFTEboS3a/8WNr600bRT9ydDAPDRLT9sMMI1zUjwjKQyj7GC8yzKr//7jt9A
OpA5R41c2gAAtivbrv1bOG2ARZRucWJFoo2atFP75LRQc/Boow6FLNY3ySLHoA2oxGm0K9codB4pSVCm8mRxqD0iQuI6hau3ZA7R
SzQ7k6IrUoOwYUkbdYj8y4pI2asautq2PiAB35/CXIzS5+PhkIY5POSNmiQPx1Ld9dLKlE4tRYgg2lsKm9cds4Dl40ZMEaN77Rra
YtkfTsCHik2A1qBP85hMMfRg2T0u6kYbRVI58kZu/5Zl3KyBDvrUEStfmEBDIqPF856tM9JOGjFt0ohpftqGjjaC9yPlDJ4QpS99
49vtRQ4SIuvmWNRN0qFGljYqFDkkjCgoirCVKbjbgfKlsFjf6Sn9KMeN6MyhiMzhNGZFwQYEFUymBNM2ho0tsEnZYFe5ickbHDVC
2e5sahmKMnbIimfRZqXrqLKN6Ve1OGwKSwTXURaIpz4ih86Zw4Aa9mtfizdaw3bxLj0ajlFEiFKKtGFICcVY9dcd5MmD8RFbidUQ
fCdsHQ+H7IStAEDIEMatj275YePM4ZEYc1Tr0mHJHLokrUzhkykpeYNF+tLQBjdUu/ZvEZlDmjGx4e9AY/cyaMNjyGTbcTXyRoFC
5pMp48fMCCVv6FCsmgGH9FSSDzZPX/viL7M2dViJHLm0cfW/qtekiEXqMY1Sf53DyZNDp3PsIE8egmcegmcaaiAA7Ic9PEBk54bN
xIqjtjEwSUkb8mRKmjbMvYe4E2xufyh9cnByeL9oG6BamTKuNUX3sNLnNVwBW3N5Qyxk3dJFqZCDT6a8/G3vzSgc+spCwXvjO9wb
FmtGpXho3/a9m/DIfQfhqXmyxBAAjMLjduFnOiDWmvbsCxs8oA8A2lQMhEoLrPzxr23K4Xh2BD95xHQlbYgQxrZpthkibNu/IQya
V9e70a4vHgUKNPXukF6BYf1Cm3a+y9WOzsjSoo6zTVUAgIscjDkoQn+x+brPH3pZAxnDJInrYMXYG50qgShAO4GkTfcnwqps1oPp
+zf67L7NEw441D4bouJ7cHJ45cbYKWaPvUwryhsFwwLp5I1iE1Le3+09DKX0uGOPY+cPP1J0G8IJB07fB/sBYByZZK51vGY+TzYJ
G1GhblnRTE7D0CiactBZ4Sug4DNlWPY5sRsyjzPHhz/6DiXLP7u/s5EYZ440cDjmLmWZ/OcJUIHv6qYA+D1taENM2SX7YnMNRBus
9Kqchl9w2eULTjtu+T0Pr7j+WgDAIEY3R+l8JrrMM+bgUjbXscXl2bwGSjHOOXDwl9gAhyRvWF5Z+axKcXkj6cob/AKRMyxpg1lT
Hj/UXBtBmCqtSYBgJxSYPGK6Lsa21IMF7L5i0EaxCZredxccs0D8Q0HmmHDgdEYbvU9GHK4s5M999hsA8Dzp7c6zvbtTT+rRigHH
yy9/3y+u+df4wOHIHKLIIRWQxBwcOOrAHIbnWnDOK5f/9ufewOFKG1JPFEHYqAVzLLjscgBgwAEAK66/lhVXz9kotUtnYsi/yBxi
F68rVSVwNMzhTRv9yBw62uAuRIw22tDm2EEpoaa5Pypaa8YcbHvYHXs3TW3Ns9n2olrmcBUeWM/G+jTp6ZKuP+GOPVvC9mA1Aw5x
J/qevCEBx+sX/SE7+eHSb1nel9GGCBxmYyoCRwzaUAJHLZzGRc7iZaFMKXY7cHq12dbVuQXnvJL/V2vzNHWdAvWjjaf3PpqljZr0
MgFpQ0zzL30rewXKPt2wSXfA/LP3+Bebr2tQw8NvoyaLVjxoA2sGD5w2KCVm2lDWwx17N20aWjmqPXZqax7kheXgncMzQ49n3SNq
ThvZxGaHGW2U0EtXJ2/kJ04b0rkTbehSljYipRPOu3jSyXNPOO9i8cNWtMrYC0dtWF+wfe8mJnI8TzaZnTkmjDicldQ4MknUOXyb
Cg3kyaFIy3/781yFQ5cOGTHDlTZYr8SmdaXlPHxwMP/oo9nJisceC9XXlKBzXPDmd/LzSSfPZScjD5u34LTOh4clV/ALfvO9b0lr
aSht63SONmknOAnFHI0zh3eakeD66xxZ2kCqyRSRNiDPqbBN2lnaYCLH7n3bzUsMxrWmiK2+L2jDJnGPtNhDpipHqYINYpJGQB8O
w2SKYZAfQ94QOeOE8y5+8Dc3RgYO68SZQ0QwZWFx5hCxrsjEShB8VrKUDW1kF3N60wb/ipk22Hko5igh/eq7X+8pHO2OwrHgNGBT
KgDAPDn4K3BayJ3t8Rvm8JY3Bpg5LGnD3gxLMylK5hAbeLb5sw8l/WNS66gB2MxMSgPnvaFIQXxFs7bSLG9kaSOstpH9hDFHTOAQ
l6FbxHAQRQ4dc3CO44A2ceRUvyKjlKY3fMEF6p+vQEJ7vDL5gJlFaAOieYlWK3L0GO66a6RZlRXXX9Pr8DvvggBNVzZKRJEDB9lJ
rtNp4WwX9uGnv/+5w97YcMbAMAdflpLtI/iAAVMECNrQFqN+SfIGn+CjqhoorvFmW6UwtVLHHOI/jTGK+knecOx18zOAqLpfpoUW
+BehDZLq+PXph0u/dfy5r2HnD932E/NNJ46cCkP7IO0KaaYNUd5IlWSBgnn55e/rsa+gRh/32s6HU484qkSFwxg36pm9T04aeQS4
TKwchKeGYA5k2GSubJbft44xhwdtlIwadWAOgTaAQhul94bVAS4BgkP5LWn2sB1WzDHYicUv5/IGDyoqXsNib9jQBkcNyVpLEWW2
k00T8VSJOdTjrozI0dBGXySbOJ65nNGjDQCwW3iRpY1n9j4ZhDYAQHQOPeHJjsJx3Gvh4R//mp0zhaMuTlupJ9eIP1JpikUsTcoU
xM8ysZcJdJMPmFmcNrbt36CkDXEOJfh8Ssm9z/LrrnnmvlXLr7tGah2GmDGS9ygJ2FvR/u74imgbAxzaq/d6jbTBoTYgbbCLt/t6
85XgzEH7pM7rBpKhlrOWa19yaENpH3PtadbmhkrcYyP7SYk+HHbBse0nVoLoHGmRg1RCYHwypaC2YUhR/TZK1jlsKpQkchi8R2Po
HB9++vvfmHwW9FXa1jqiVyGHnmSfsBPxgslDT4pXBkx1m1URXTd0tME4A+cNWKldr2JYV6X05OCptFmVOtCG5WRKzZLtZIofbfhN
psidaWjm4J4cIn+0okeYTwXkyBE5XCdWROZ4Zu9TvlnEYRpCsVSQNrbuX19lL0DbZTKHUGnFkWU75TRKKWiyVGRiRYyywJmDZha8
vP2ZO7856cw+Ag6RLZSf8H9OHnoSWgc8MbRvgJlDchSlgDFCYsgN1rMRJKtckjdim9JU92KUN7LJY1YlXn9eCW1kHod6fSt64dib
mFDzQc/sfWrSyMMhyGQKyH5vQXL4wG9umHrEUQ/85gbxw/gKR2p9rC1ziGiWLUQpXBpnjkkjD/fAjqoG6CxNyYS+51sJZwPg62lj
HVS9EV0lxZhe3pyLRInY10s1Tapaut0HlMyBSHsAmKMOqXLmmJHgj26/TaQNpKGNbNcs0gahmTGjxWQKT9vbT05MtEqSoZZObk3b
NrSxv2jD8DiHjJghDKWoZV5rRhvhi5Fbutwg3WAxmUL1tTS8/nDIQfH7RGuRAwC4GVCCG6+aYvrcZ7+RZjdn5qgKOKak9xHmqCEm
Kca2hjYA6rHzbfklKQGHvDJWWksiMAeraTzMqK7wWbHvSZ5L2iMAYDvt1C6JOag+qsegYkcMkYOlqphDEjZE2gBpni6zPVtA2mAX
M+CQhE9lByjFAg8OHKHMJFv2L4Y2t3kcN+AwbQ02IMDBhA1uIjlqKK2GcjLl3IUXspMfLP1GVOB4xeXvv+mar6ilnrgiR/fILXEO
X05x0EQ6mTTycNcJDhYTkB8l10KbfYTzaINVm+JHrUdCOpEj3a24ZWDW2DnsyL2ynezntMF0jk40SVar2/sRaSNKs8c7tt0xkMBx
ZOuAeDJD+cLGv+/4Ta8WIdIFDtKBCTKUogpK2MvtEsQQR43u1sQkfXimykNgBWrRFICyzsr9iRx6JwpUd1RTeoJZcS9JUy+d67ch
JiVtAMAbFr2DCta5BC/4OoYW1q1YUeIwR7w0cxwBQKHeSZpMUY6w2VNb0Ea4BtL/zGEYWfKhJJM3zlxwKvvnxX98hq7wO8C3X7H+
kKSd06i+0Q4qc0QlgDJ/66PbbxPXpIi+oqByOpZ8Ndhfu6iRod509bSRNwBge/tJXW2UktR1TG5Nqx9tKMZXlo9zyIiZte154rKK
Wt44Imv7dB1XmStTlEmSN6oBDvtqYb/HikrnOML7/ZYgckw5YPaWfWss5Y2yaKNuoyL/UYUNcwDAznW2wUbZNm/jW4fkMweAEjsG
kjniiRzlMMeMBHOnDZD8NrokIdIGn1uR/ikIG2FowyM59SSVtGJ7dPB4nBrSRjqmVoAbKv0NdKm0PVP6XuHgIPbM3iddC4u/iWf2
Pun8ksvVRKYcMLuWtFF3ZchG5LBnDpu0J3lOuBOxYg4VdjTMUUMRhbuIpl03CEIJ4wwzbVBCiFD3AtIGv1WfbyxCDf3YcEk05Bec
JlOYKeT2FLp+Gyxdf+f/lFwSpTiNKn/YzruQMV3WF1dMzEFGlECeJ5vYghdnB1IknsaiMclXFLrL25SzKpILVVnaBirtFQetVEj7
+oTMTMRT8QEjAGBUeyz33lDOqrDC58Dx7L7N3ZvJj5YNxpB6fOG870J05Ka+8x7l2gmnDYqIFHJDmkbR0YYJc/XA0YlTJy/5VNxt
UnKU2FGYXZtTEYeLuY7GmEzhIofH45g7vYGTN6iNvMHWUugWUojyhnImpZJCq/X20LyIbXQOafUs+y536PV40bEnViR5wxB7o4qZ
lL505rAXOci+/Wx9ytrnVq99bvW2F3e53TxP55AfX1A73rHtjgGTOvrFe5RNoHBh46Pbb+PChoE2qLBKRfxnJNo4Zu5s784n1KxK
JNoo8jiG6ZiS+5njz3l1HWjDJnG76exgEG9MOPmg073GvwHiNtoMgCcdcFRWSrJZc8zL2tlNBoVZX2oQSCaMmQYAE+ihStTgxJrV
Npjbh/X+L0k9qljI9bq5slNmlayCsKUFh2L5iyEB+ILYXu3qKhyde2UeLZs9guVrEopY1R8kqSOeyBFE6pDAhTtt9F4clTUrcUvY
7OaibZqKMpflAyLLFenZExlYOW10dr16ZNWqTgeYHCVZX3E1qdgBsuq6Ye99h7RmbB1aXwQ3DH9ccPSxyx97xPvenBssHwdS62NX
qzIbKxyAkvlOOKezF9mDv/1xkPJ0GnsbYnxJsamkUfoz+x4Hk5rmXUTOG27XHThE5uDFveHFe08c9zrd9Yw5DFHVqmUORhsG4JCa
HG9vjDb6DzhqxhwTVT24ofw5cOzYtyn76/7MAQAIDwxz1BM4lALJR7ffdvQZ57Dzx+76LQAkFEMNaIMzB6cNAKCUslUnNtW1Z5u9
gSOPNthJceawCaysmlhZXQ5wGBSmE855bSW0AZnJFJ3ty6WN/gMOPlgsxxJNGtkx0mPx1HUv3jNz9GkAMH6EWlzaub9T1s/5MgcK
aSDlWx08ZrpIG7r2xgH/WdQZVe/YvcG14FA9ooFBuf4c8gpGqS6lJ8Vzy18Cjmy1RymGxvZwnXT7ym8ccnbDHAHJQzcRw4QNThsA
MGfvwTct+zEAUMAICNv0hHmMirSRdgvNJuJAG9lV3GnXUXmmhbYPac2wr7FFmMNmbuK4o+c//NiKIm9wyohZW/avnTJiln0bFJlj
8/41Yc252pKGupFLDpXBQiaPPJLbPv6h0vZpDN/GOBQEftFlcF/0ZazUntm7kdOGWL5S4i9jLJ5aQi1xTSluMLpuiLThV2VobZac
UEpKm2qlxh5cSubyF+dTdM2MpsYNhB02A4p2V6l6x9bboUnWokXuYaANETXm7D1YVKoYbWCEOG2wFSjV0gY/j7q4w755FqQNAGC0
YfNEvG2qfVNo3dfTBbQjubTBUy5tVJuKAAcJ8UrcmGPyyCPFAs1ljqwqVXpdoW4kYYcp/cgcUKJ7l445+Iy4Mybu22TJHJw8FMyR
eXyROfodO45sHVDPJbIf3X7b/xvfcbVmzqEianRBgWKEWBRzpU+oB23k9yp2tFHIIaNOrVJkDp2YkTseOHTE7Mi0QQOVqmO0a6O8
kUsbWVOoo40K5Y2+UTi60DAtC3E65siC4cFjplWU8dQbzk6pAEDS6hzm5uf78w1zpIog15k/W/4ZW+LFHCqpo41oI3VEpY15M6cB
APsvAKxc2ivkX9z/MwqYbQYLwp6ZQWhDkje8tY0Bow0xiSKHudMT22yHOWpMG0HS5JFHbtv7BFhI9crJlHqmgsBRgchhWbLZiRXc
bjtmrKTKl7TU5/kqCO3TIF2darNg3jHV5sRpPkXFHCSXOTymVxrsCIUabBpl1donAGDluo1sKQoGuGnZj29a9uNf3P8zNl0i0oby
lVFFvxeSNgae/g0ih8fEyr7W/tp3cQHkDcYcY/FUbuyKT6ZUK28AQDLmgCMAACgC8DsCJATY8udeHNo1pjWefWsk6uzzuZc8PyoZ
m73tqGTsXvI8AOyjz3eqbGvci0M7HTYzozSQ32XvPR+IxyDSHoEOZDv6jErGSo6GlMCL7Z0UyP72TkTaiLS3v/i4oWojQGW8pNAt
8rij5wPAlEmTt27bGuimSFk4vdbb3WNiBB7dqUL4QOWN9pIXAGDf0Au0TWibPLP/SQCKAbGOJL0pFGF2SjzkOkOpXL8pRZRiihAF
fnS+ixAA3LB74+sPnAZ9mMbhZBep3pqmPDYQfebZnQCAANFuLSEAFCgGCoA6O2Kx9ym3WyK9XELb8q5glCDFleL7H8p0LCZ7k+WA
A5MJufWWVdr99MWuId/hRBvHHbNgy7YtZb6jF9o7Dkwmis+1l7ygfLSR+ED2dC8ku9qYAMDoERP27Hu2nvIGpcR118xsjz151FHc
zDFLN37E1J37N2UtHZc3uJl7Zs/jWlMQhjh8aQHVY0rFCbSf2fN4FujsJ1YmjTqqqqccvGFKkfTwo8uh2Po6mxLmhTO5NW3b0MZt
Qxs95lO6VE8IkOwiSdXoNrtOUpU31UCBZ7h/pY5qPTm4sAHi3igUc3mDD9AQYGrsAHPXuwLbSAUI0Y/5KB0y19Nc2iih0zjumAX8
v+Un+4mVcWQSPz/4wBl90T8XSdJkSlbhcJpMqYOlwLzd9FGPpmQOZQqxYoXErtPtIfX5MGGO0L0GNTDHtJEn7W5vf3zvA6CaT9Ht
yithhzdzEPUAWvE2+x07KmGOLGqwgOXS1q8EAAHOHWvZ04axYRanDRrcFmZ/hbXECO0xJ7HYQvta+3Onj8e1phA6JDFHDWkjUlfs
MJmy5/GadgqIAkCrJpmhlDiFanhmz+OSVrFz/ybxrbz7gxexk69+8WZJ/5g06qi6vZUr3qeItTcckut7l9JxL3nlw7/7uar7SE1q
iBt2j0kmjkkmKuMbsh1tpHttz0AtAQJUjvZBKMHpB6FAFEHAKJVihTHDRhGSdmNhPRcrHMYc1YbrGLNn4+5R08bssV1oN084X9k6
LDZqCN0apojwvVE4alDA7I3YzDDa0AalbZpTt91oQ2cIlVG9ldE5i1jE8mmDM8eE1jSJ+3XBl3kYTS5y7Hhh/eD1ilkZXjRnNkPx
2g5K04G/aJXT/a6Gh78VaY0yfzdiYjWVk6ArcASMW2WzHR3LrRCd/amSM1nzV89po9NXKpijc2P2v0NGzADrLaO4vLGdbJqIp27X
q2gYME3TA1Y9SBY7sCZuG7ubeR+4ErDDnipcU1jymDf09MW7HstKGsILAjZpwgDCZgZZqTlJtJErbPjRRtok9P7qt+GZctOlekqh
2eDL0BUgdTuT7cLP8H8WZo56yRtsPDxp1FHMrikNBMOO7HxKfYGjO4XSEmXeanCj25lSR97Ztmfj5FHTWHG7zphQx1iiUu9QxJO0
nSSWlbxzZbZv0pkrIGWHFg0UkrVrD9zu9tDvfnb8S1710O9+ZnrP7l5KvMs20waTOqQY/1mdo/t0qQ/blPLmNnfRWauW3sF7BYRx
bx+43q16FeAPtv0OAH5w0PR+JMt5Q0/7IUj2ixfvegxReWYEpYKUY8JfVAc7eh0d1b3SPNqAzC7zVkYsdzZNv20kW9Axw2Jjtt42
CJlAF50+JFT3EHR93I7dG1iwgGfRZilegC6NI5MYc1DarnDZv2XPrP8+0TGH2aKJcr44n6IrCirmrQry4Mt20MQDT1UOCp1NT5gN
zV2/gRlzjDUKBpyLxXezzXEYJ+aNFnC2nTzySJIk4+mU3NzuRFuENrnROp/I9o0NitRhTiysIR8jKgeILEm75W1rPw4AGLXsC5Lz
h0rqUDzavEWdvVR6zNEhDZwL6Cz1KXkUSVlVQ0UboCx/pEFAJW1w1Eitcc2zbkShbeTQhv3o80sf+0Ju7VXQRk19vFLFMumAwyG9
P1mM7jGHGJytHgnLYMyccYtmKIFP/PM/bduzfuaYM7lR27ZnfVQ+LFBW1NQJVvLmfMvFrSFxLuHqiF/eULEAJJYRQRiUeLOk6xis
Fj1QtJ7Re+duhf3QFySFNjNOqqCTJFtdVy69g25ZL9EG6AJ48AGKcPM3PL/hDc9vGCacwQ7mB8p9NaC7CMWIGhh1hA2iog2iow3+
QkujjeNf8qosMU8ZMWvGqFNnjDrVkrA5ZBdsU2844w/jtfXjjzmeHeKnz1uHrhK7R7+gjnWjjaydMl/DaGPbnvUG1KgBbeSMuvoy
lpR9hDX2Ll1pIyBzsOBxUUPCNczhnZSLU6yYI4MdmkDX8oer1j6lew2u2DGQ5HHJzlXs4JzBVQ3xk1zUEIQNnDtoIZQoUKMs2sgy
h3ftra22IXIGO39m31NlMkdtacPV6k0eNWPyqBlm5qj2XZuBo89EDrGgnyOb3vfJP1Ne9rnPfiO7ssgPO4LoHIx7JKdrnrKuyNHi
sg84c4hDPZZ0Xv1Mke7Vq/bjbswBWa/Adpvub9P9NlKHwZzlY4cAHwNDHpwz1E1PhowsRmBpDoUqujvFi2CvTN50zaKVBJlJYQ5J
oluSVIGlWqr7nM2q9MVMipg4c/BOW9c98s7cUwYORxsBU9Ye6dakSCVT48kUObU0FaLKCX5KnZ05tu3ZuA02zhxzxtgxajFKpA0x
WGwJeZNrVWY/HjPCi1OVTiKHtTMHraE/h7gotHjymU/JvGlCh/L9OVRl2ab7MU4yNlLhRkA73ZkaO8Ds25G2Lpw5+svJQ0cYRg1D
Uim6wb5MqoZC2KCIEGWM1LJoQ2SOghW4xoF5rEzX82TTQdbrABhz7ERbDh4zzduZAwAuW3TFdUuvjj1CthyLhrKkdXvdWadR0Hd6
lvRXgffo5FEzpLfF3W0kSGRLiRhwHDGrE0PmgRXLvLPn6kDKgYNnVVzKK+aWZZUDh0dbQg7liOrZPxVhDsldFNLBvsRIBtKSQgDY
NrRRWRHzmUNTnBgn+tG52/swYYcpS7ie8PGGnavAeXsGzP1thc3YsFhuGs9Q+ae4z6mCNuz666heoqwOZyuwFIdDrMCb960O8l6O
P+a4Ky65/Oobrnno0YdjmB8+q/LQow+Jn0864HC2QI+rF+bOHADWv3ivqAGbu0rdeN0SOOJNpkgLIMaPmNpqoaEhCqqwUukFEOvr
Km/YAgdUu1zFmznEt6W8jL8tThsezCHlzY85LLO6E21h7ceP34ctc4haNOuvWVyvbIDRp/c+unVo/fSRJ/fWpwxtNFREb+bQYwf2
eCWe2NFNPxg7s1IlY43ZiOvFDEAAc7u00WWOO+xQI3VnE2rUgzbEyszrsPICBhzr99w7YfRRO3YHmFA7/pjjAIABBwCEYA5bu0Up
ZfQgTpfkdpKSGKzrKg3m0wY4kPwqA7cLkTkmjT6cfciYQzlmjk0bEGhxCk+t8HFzC0j0AcNISIFHVbLVPtd7njh/IeMSSW4vOKWn
y+pzZNO2vU/MHH0aHtkGAGibVpzris5xbiUkJwSrUayD9prKkrRoZTjzMcnE6cnE3e3t24bWAcDk1ky54WbnVpT2TAIjVTsgpM2Y
g1s7bgWVzo/dSRbVn7qOHX7k8Ybn1pWGIK/fuYbmtREEOO8aoqumSGHaFTMm6pta0oaKEhQBORTdfFusBW2vyQ7zlAoPWDdh9FEA
cPCY6QWZg9GG9ImkQ0RKosM7wwhzJ9n5cD8wQOFmWNlVIiDIhSfysur6cMRpzDw0RLnCkRV1KoSGgsBhuLrsIS8Vdtr085bIDQLG
9tzzyNuJ8xcamMMj5Wb1yJEnSxdMHnkkW+RiLroCzBH0ZYatPy4lfuiI2dIn5p3on0WboQWTYSYAbBtaB+lwXgrmAKJgDkoUzJFB
L2bhuNQhWUQNdpgCZea7d/giiBVXdvtdYuyA1cwk6g3G7jgXRwx/LYoaxWgDCtMGAKzbcw8AnHjQq3PqcJG3L6yAXXz+fHayaGwb
LunErVly64oem971zai0sWP3RiZyiMzh1KsbukplOuHYhYvPn79q58IHH1lm2RtFTQykJNoQbYd99ioKjKb+0Va0Hyvbwm3bs557
ctiIHLvWHzBuRkfkeGDF7wHAvGbngRXLOG0UTM/s3Thp5DQnPcZqM8A0c1y66B3XL/3GsGUOsHC140PDA4ZG7Gvt39fav2vPE107
kc8cACBjR5Y59FJHDOwIQh5u7wQhhh0YIZLXDVPrESR/zM5eM8IXEeBVS++Yq/DhKIYa1rShjjQagTYYN1vKGzz5yRs/uOtb/HzV
zq7C0Z1SgYynRVRtQ2QOnu7f9aOTxr3OfBOxq5SYw6BenHDsQvHckjmiyhvKlB0qR14NG55UWuw1a6xR9SKH6+4uW/ds3AobDxk1
zfDmOA7fv2LZIaOmbd2z0XJ58P1p2ggicpgrmbcec+mid2SZw+VlBouBjIIzB+RPr+xr7QeAMdRB3sj0Cm05551fTiTbI32ibqWd
76Ks5ZOCo6fYAivIo2t6tTWWkwcukTw62IEQ/3Wq6HDzI4Ea0QSLd1659A5dJ05RNwaK+lW0c61duilIm+q1M99tK/ux9DU+2oZU
jZW/wpxIxL1FivfADz760AnpeFwPetIGLX4hEznWvXgPt7i6uRX2V83wjOh+4USBNjhzPGBkDi95I1hjFJ9OWatQXeUNSmkr2gjY
H1ZE5kAuzLFlz/opFpzI0yGjiga38GaObXs3Th45DdwXQZmlQl501y/9hkgb7u8kGGvS4MwBcPzRC9CUGQDw4O9+mv3rwaM9X+uO
FzeKDqqsrUqZp7QtEUb2E8MYLtvKmP1TYwcBCoTlSLWqNqcjI0L0jlDwwXjCqw/DFt0useumiUHPoESbPyVqgEOgPCvayNuVzTbl
VmOlLSnovcHvKTJHVbTBRI7tuzdshw0AMHP0aXygb2aOTG8pl/9li97Jz9XzR+N7FHLd0q8Xpo0oaYtK3ghHG6GdO6nV9vS0tosX
bJJ5qoJjx9YC22MW1zlssmqQCg3MURUyRmUO5tFGt6wHgBNe8molc0B650llymrRzDYgeZd5asMcWfHD0OpcsQNA2IlMho988ggI
HwhjSggK2SdZQgZAnpeGwazHQI2otGGuxpGGrdJtH3z0oSW3rohOG8a0XeAn0enNsbeUu3eRIVbt7LKFMH+kUzhoXwbiroW8wVLL
PPwqVnUKiRy977rfxnX/WEm/RRBFiz5RpdRJWc02JI1USPJeONb9zUXKKtS8TjynM+H6wG9/RE1BrQpU7S3rc6/Jn0/JsxAUAGcJ
AynMD1YRA2RARNfWdHaRW1PVChfZHiOaM4ogRKrt/smLPEiRC5TPrvXJsIC/zKdtVYas3EsJbUO0xKtxljZ2oi3ssx0vPh7BSMS1
sUbmI4JWYbUxeN7EiiI98MgyaVblgXA+HBSiRmCjRmasnbwB0ZxGKxNItuxZN2WUenWfMrgWS1NGzdhSwPvGRuRgdVpkDj6rwhtS
ljZ4nqVYtpNHTstie6atYt27L8GBlNMGO3/gtz9iP37pGe+4PqiLuxSTVClES1GSlGnHi6byJLSdIJzyglGuQAEVc9C2kjnALUpK
yrJmvU0FkzxkSR7mrsUpZyhaV6tz/PTmDJORs6QNmn182g4a3NNcjaUezDsecTlIUZw2lEnqLbOhsex7S5E5DLRRvrxhsFlVSRQF
Ezp4zMmpf4c3RSjMdy1us3D+qctW3MuAQxnHU0zMhHMKloDDQ+SwYQ6pNrOWMHlkysWVtSJdnp8jm1jjsWAOMEWUiswcInAwkQMA
Lj2jEzGwIHMoZ5cZc7CemgvRys3oeWhRUeEwAwdLCcJMJMqt4JZSR8F3YcCO1P1p8XFFeaGyDYRRPWpkemMEFAqsdzUDh7kai5a1
F4/YWeQwWZdLz3jH9Xd9I9aLdqQNPjyTekub7t2iq4TLFr1TctcoSBtOzC15Hyo3ps/YrHX6N1lHeQOCuM6+6aw/jpZ7B31o4fxT
2X+37Fm3Zc+6NbvvWLP7zjW777QQRdZn5Q2P8VlujcyyMxc5LNW/dS/eNRZPnTxy2uSRln6RxKu1x0qs8yrehT346EPskKQO1/ly
19AFbUralCCgKK9mamxVG9SuANTvdRDSZkeeCR8SD+WmZd7kWhwvpKP48+oqvHYOxYs2WDVgVSJqq8ndOLCAvEFtGmxNtA0ODVG3
2q6ENkKrEjWijZx+hPatV8yyFffy/wLA7DFnzR5z5uwxZyr5lyEkq7hT0tE7Sk5Z9N65f5Muz//68X9XIn8NmaM7hyKfd7uwKD99
8OijRD8+5bgQBGmaJxt5Q8QObm865EGVy0DbWuxwsojhyCNt4yX+UB5SXxEAO+zxIghn5BSsBjXU0ygUpPceCTXE+RRCh5SDXVCJ
oI7yRv/NpGR7S0P37t5V1iXp3rju8zon6V23yvnRAhMrDt6jjDZ0PhzZxB2LlD4cFIjrxEqRFSv2jq7uu91W488hcoa+vwv/6+PI
JAJDtjueeKU2JQniW3tQYPMsygBfOq8OUM+w+Pl2iLa5Qwd2sy2gn8JAFBeZSbGECZtniWLYNNhnEDZQ2kLHFjZYNS5hONwvtOGR
eFfJtGSbiZVG3ihV4ehrkUOy3yHeIymhdpYiFdZrbiVSFRdHeLlCdMFQ0JKW3hn1aqZXnGZYCqodkirgLwxkJjucjqqybaVq2Asb
XZYUaaOEaRRqveDFfT5lEGjDvqtkozgbhUPpwNEHtNE/8gYAJKNGHFbkjicfd8brXnnB5u3bN215wnDNpi1PdEVJr0MY8OUO/Ua3
xlOgFOgoPA4A7rzjgbMWn5S9jDng7CG72MW7h55Vj/M6TdTloJTdkx02g/jdQzsPbI0HgJForCHPX/3izXvJ8wCwjz7PPhnTGv/C
0E7zzd945juXP77MkGFKXd9I4BhxAW83esT4veiFUXAgAKy4Z8vJi2YrXz0FsgeeZ4+z48WN/NFOOOa4zds26x5cFT+DivWDvX1l
L0WBUCCqnW8N74V5peQUT64cQoUEFBdpiDEOStu97BWyWB1TTTvBv3RHxtDRIaqLVk4pMzr8IKo75P2iw3Hw6CNZJlkdNldjANiL
XujQtsVW0hECeDg8eF4/Y5XErvI5sun7v/r2q897tbJwxo+Y6tFbUiC9rpt6v0f3jqs13s9mpdWNgvUw+GiS5isc9vXy5OPOUJ5n
r9H91TrjxJXPxydHRCqyOgCvOPlSPF6qO8iTsOJnl8yKpuyu1k6JLX6RgjpLdkUVpYPqbZXCtnkMdtmRyxN2Rd2WjtIVLZ8M5D5j
bilpq7LyjWipkdpUCf9G2P1RmzrMty8vs4l5dwJhhdStezau3X3XWDx11hi1ZRFXzNrHZCreV5ccSpxqrGQt5A3lhr0TxizUjOyR
JW1cIQRou+/hu5RXKj93S8LQ0GZAPPvAxVLNk9Y079y/aWf7SfbJtj058YA9AmVSee1kjjsI5wblgl5xHTZfC8d1RXOk1Dee+c7v
3/l1qzJ2fsrAixcKBiSVgEP56lnpiUK0OBFzwjHH24RWVAkVmsxrytTbxcQyjHpx1xxl2FMnsAiux+pQw9Ng6uDPDjWgcBRR5Y/q
6rBUjVstBABDx8PGe+7PVTjiCBvxxjP5KdtbcodKKWQFa+82XaUc/tFnMsX/OSePmi6Ok6XgCNxmAYBgttYPDnAoO9A3L/4Tfi6G
oF/6XKdvErcw/u6S/wz8BI7M0cGdCZcpP+cvL5c2gjCHjf8pa0XM0Yk1JF34XqkVmRuSPXD0NXPwvSWVnbX83v3jFrgzRwTsKJM8
yu6nInOGK2pEpw3hRy3rMKvGk0YfvnbPcKQNqbfMLSjLrjK1I3G5tKEDDp3NEp5lfR/RBphXqWR3kRAZYtXOrpaVp3CEe4je3t8G
PwK2z695SkUMRcfetCV2uJkEYec5yzUvW/dshFHgumXA1j0bdTvCnDR/4eLz56/auVDa6tbcO7gYKRKWOZRbptkn7/kUdzNBstih
zbxm/RKzfH7YwS2umTwk+12cPw456Kitz6sp7dgzz3/kzlsjEUZxzgDzlFb5wobmwXPrMOu+nnnxKXMriSPvVzaNklsmlrurxKCN
MtP45AiROfqINgoNT7NsYUMbokZSeZJfWwSATe/dR3Jpg2F7rg82b1oMTXRuHCfNX6g8D91TkDKrrC5Jgzxd77P+xXvXv3jvjt0b
d+zeWGDvCZPtcfLqYFbQw7dDtMH27gs0nTxog/83Sxv8v8Hz4O2iYVXI1h4bwWhDXxls6nCn+zKuTwlCG6982/ti08aUCUcXyaF9
VxmVNgqXNt22Zz0zSQarxJ9l2571W/es31pgO46qEi5SjiJhxNU2VChH9fKGa7KUN0pwIM2qFNK+AAacl7AjSxh9xxweBb4TbTF3
xDNGnzpj9KlO/X4ucyg9SUvGDj+rTDVJWz+ff5z/V0pM2xAVDtebx+AMb9SI5R+qrwB8PqUgakfwD41LG37M4b3Ft9RP1sBRlIrq
hVmbX/PCkjUvLOk71w2eWrnLPnTfZxME9z1819zxC0uiDRVzKCVi9yUq1KU0kfO9U3t+tW3uYN6LWfLB5pj/xjPfyT/nTjYjRoy5
4pJOzM0l43vMkevY4RjHjMSpvmCpw00eeSS022aPdE5vk0Z2asi2vU9AsVhb3DSCYtFsr6Vk+2OlF4hhkuXiU9/ETm6893v5meHt
FCVej6NtEVue03b0K+74dYjBf7CFMwaA06GD1vwEANOcO+B2GyyWVPA6zK7PdNHBm2HEWERbnn1syoSjtzz7WJDBm/2sivBdWpgd
irMdBYDJ6XiVumdhiyG4CrL1xbXVgYVPTWsV+T0UbYcF77RtzzoAGH+gyfUm85X1JbycNGOYqGXLnvUs2rr9XsxKhli1s8MW4jIi
S08OX+aIlFjNDlbZlDIsLY4dGv8XXUtReoFIlpKTB6cNdp7LHDr77ccfcRtH6F3dzUKRQaXQRuOIjBq61u1Yh0k93qbb9cVpw76f
ZF2rEFSaBiaHYvIGI4lQAR1qSBsA5RLDycedsfj8+UVjclg05jUv3M6OOKhBY39piy8DiWphli1caSNQfxt+pHXisSeGwdO9T2Sr
U9HQq/qoXzr7ZzCBbDqAQnvVzmWrdi4L0V7a4lEVYYTNAw/pYZ6WMhS19gUVqwz21WnyyCOL1eHwtHHisQuvOO9Ivm97DfsK137S
tG0W9a16gWhjm7T1q2WHP3oW9FXCxUrLoZbbRAkrzhyTR82cPGrm7APPZofyeq4KMIcPL7eP4szhdgelJwdPHPC522mWMPxoo37M
QRhthGKOgnZCW15BsYNnhmHHqp3LQgXskmx/WBCJe3Mxelh+WDAv1ChQB/yqkP18itQoYtCG8rwOvYTB7pj7yTR2OGxFHps2XFO1
KkgRrxfMmqJ31FMK5DtL/kOM5K08soRx8nFn5H4r50Cod7iHZhWdgT0jMnscqUaZn19JOM02J+VyFfEXl624b8mtK5atuK9gaRPq
F+YXBT/uf+R+ALj/kfulHHq1HPMjE0KJf6FpjJwfdjy88hF+vnzVo5AJ2RlVhPA7QndziufNteseqNHtEr1bik+12br3cWW7zu0W
YjSxLGGceOxCc0snlBbtz20PkttPOhl76p/zwFH+t+5ZB3lrJ8ePmNpGQ200ZNmJlVP+tjaUkog7ar5l8Z/yc6UD41zBgfE7S/7D
vQeSw3IcotonVhmsU0yVLi7SOnNwTw7WnLbsWT97zJm6sIMSiEwZNX1LhLAiXlvL0hj7wTLmsEm5b99SP/P27aBUuX9KZ5Rg8O2A
jHuHyBzdC5Boj+W/Qu3cNZzwwlLU1BW73xCtyDqU4vsgSu4I+X3X3sdDFfir3vZ+fn7FeZ35ndmLTvzbD3U+vPo3L+EX/OzbXw77
4N6qgNhPWjb8NtBaVHAX9cLwOFNGz97y4pp+addo/OgTHK5GnlMwpxx3ZqcqCw6Mv3/4zk7HGChNGT0bAA5qHcr++ZcfeVf2mq9+
8ebtQ48DwPNDm7vAsa5IAfp8B1ndZNKoGc/sWQ8As8ecJRIur3xiYvv6cNIXZzffdOa7v3fnV0M+FHIto3h+p707HzLyKFCFOjaU
kmt/XcSl1NB2zM7Xlo3OL2+VQImfHmMdsaMvUcO+9qYr8MbQr4YCwMJjT2b//NsPvfUzX7iWnS975D6vaQEaMneafhIAJuDDc4vu
WfIUohQAtu1d331xgXGhUB0YNVO0XwAwsXWUsrf/l6u+JpowR+CIsEmbRduZOm4ulOY02mUL5ScV8GYg2vDMfKaWq2/yzJ71k0bN
mDRqxrPkqZrQt99Dx9zQiJZZf7zjZYGfG4Hwxdwm7Ze37FZqASdogtzc8rlyS8nbgSZSfSiigkRrS1THFrWlDTe8Tr8pp/d28oLT
yjFY3DZV07fHSYw2nIGjyCBAZI4sf4SSN3hSyhtcmzqodWhh1CiJOZT5zyaJ60WZ0VHeiMUcZWKHcpRj+NzP0sTAjoDkUcQQ6ljB
6SgOdqE4IxJqBBvajjzKo/YGlDeyzVMkjD6iDfuG70EbJy84LarBzpokXW8vWTfJ9pWcnFoQjnr3LHMsuXWFijaCvUVRj7LRr5Ru
H7ViDqdkvxFzAPGg9P2N6pa87br3WNyJPKBwIPPyS9IynzYlYENvtZI0gjbeAK1y2SP3Xf2bJ7xog9ZN2yhCGwBw3/J7AOC+5XfX
qtXYG7uYJenWiOoTuavU3jCCbEWj1nv7WZXQLlENc8Qa7xbEDifyUNr1qhDEOxu2Gk801Ig1tLX2JVr74l1b925kR1TaKNDqS+x/
Skxl0kacWZUqS3LTrlX+wEFrFrwdVJqSzq+budv0mnqwiZUgzKG4gzSrwh3HDM/LmGOK17YyPsxRr+kVUynpPq9Q8CgyI5C1xK5t
s/h2J7Fvbv9olnNS9ZE0pPQc2cT8M3R91+c++41Zo88I11u5N0Nad9qI1vBLstaSPZKslcG6VTKr4tSaNu1atWnXqhbUKBVdQuku
MdVkfAyp5Y3FCmECPvxZ8lQbaBJybUhernx2mKExV69ULHiwE/uVI7qlsKI17VyQu+Gi0At4Lyurdv7FqSOzobGaP760RCXv4mld
XWRjgfYcY8+QwdQ26pwOah1qJ4fUpTDdlsWmv6r7uIJpmimj54jAMbHVc8ISVzBLC2IBYOseaUFRZXNMBuM0eWRHq+BLtMXFsSLt
soAcPHTMtr1ho3EEXi5b8GtyHRg5Xey1WcwSqZRY+cRbVah5s7iEr1iUcu12PnLihtjg4v2VEMAxLVt1QRVrR1yissWzdUfamaEy
2mDdo9g36hp+b8+zkMK2TXKoVIeMmi2Nnye2jnrHeztRs7/xb739OiRztuXF1aU2TK8XjsaNPj6CjSxiQpy/e+joOdk3pLxSfkN7
1sSxf+GDcxyialTZJLUrANi6d33o0FvI8UFKYg4lcKjLB55m/3zmxQ1QcnIsHRx3r7UKFaaIQy7iGuS0Ujln0ujpnRoLh+VW3V6g
nbJog9Ze2LDpG3fu39RGQ0LPv67Eiup8hymjZnuYMwDYrGYOGjzz3hJgDQc9nk+SO5/CXk89axg4LloxbxmQiVVXao/gt1x0uCio
vbDItraTRNxizXUng7rdv1hxOb6LeAkTymkj8rseNNqwTGIs8HLzE+CJzJYrz/DVq18t5MOhj3Vd0BGh0Nd1PMhS5LAqhR4hsxe8
fJPczYulDeu3dgPqhQ4xnnM3303tKQyoV4epL7coKW5EcXmby/cT/7kxWZ2WB1Og215cDwBjR5uUOQBY8+LSqodA/Uob/ZUfLh48
P7TZDBMTW0eJLKKSN6JsL1fEwwn3+9vi8ymuSTOfEjDzIXUOAR1q8kbydY7aSh2YUEwoCGp2LTQPi/JiI3hS0bbyNeQM29JwKeTS
UIN7bk4ZOZ0vUdGl2aMXzR69qDRho19o45Cuf1st7ZdHyVPQzoyUPISO0lKKAkc0d26324abT6kvc0jJZiPmTGsM3kfEmF6JTqvM
z4NjR71kDzu7yG3tcIMPhwevH2RkUQME3yPDKhXe2KeMnM6OqoWNemkbobdrr5I2XO0Xt32ZsXeUal/Q4reK58o4sVL2W3eYT8kv
uCAKv2ebT69T6N0kd1Ylr/8IPm1BLZ4F+d7W4Yts30g2TNT13XzKaYscM75+UznCizMXIKFDwpVhNMsgK5ZDRVtximxWb14qlL2U
BJLzpL6kX0EBBvvFNhoy9/+djqKMvVXDPFTurErmZ+OusSpePTD0czp0zDy/L1qvIKqs/8p2sn5LuVSx22npz+IdOsntW1v2rDeP
FAFgze471+y+UzNoq6m58thbpODyTprSBzyPgvW/zL1j4pufkLUrg8tBBjm072hD7Nxs3ELL2sadFv0OJZt3ryzTIJaWwgT+0osc
ZaQI8ylRJQGHPtd7wDo+OUJcHFuHh/KtJLZShxRZdef+TUr/u9ljzhQHi5m+21lZKb8YZTVCU6qSqY4R2yMqYfenhlEt3PeRsBGs
cMYnR5hpg/f/LBznlNGzY5JHANrwsIAlLIYIUklwrXLjmiQMrMf6lIi9MBM5GEnoeEK0slv3rNPrIrSKxykidVh9MdDm3f20TNcy
drioGRSXQIpXbJvM1GTzl36oQrSvhI0w/Q/r3zht9Gn/T/XWbfPulWt2/Y4dymtsppBqZd9b0P9JmuhSBmUTk3tEtiqXa4o6B5MQ
mQ8H9+RQhxxtP8muN07EVDOaL6CHmV4E8+FQ/klZRFwX0QvUdVc7nHqHbJnrzHxALWSA3C9KNaWGGtsIG1Ja93xnwfDECUfZFF3d
5A0wyhuzx70ke5XOxhFoHzJm9tbda2rbNtC4UceHvF25EytsyorTxof+/K3Za77wpWslwvUNAVul4WE2gAHHQa1DE9oCgA9/9B3Z
K/k2RYw57Dw/UEUP5f276i8y4BCDjfLeJ1tE+lmVOlaAGr+Lmpu3uttRqdIaGrWqxtJ+exchf5f3h+yff/mRd2Wv4fufCf3/mvo8
mmEyRbJukI5xnrVxzw9tJtAGgODAEbC2tOy3MLDZi4FSGqtbVo26WPnapF1DT2FIut/y2zaMxnsQi9+mYo4Nc5bjR0zdPvQ4b120
9F5AqDDIoragAm1b/u7mPesPzVuoIl5c7cis/qJIk2qMNrTIy7bpcAaJ8MT5FCr1OdXNLcqFnM4Ys267hp4a1zrc5m5P735sypg5
W3avrqSYLUEiGdma4vLL+YfRghQMP5o6pozpbHIzEo/VyRsAcOai45fe9fBe8hzznN/cxVvfrARZKOt57G7vOLA1cR954QB8kBLn
AeDkRbOX3LHsAHzQPvLClj1ray/h5NYZt6YwujVhPD58JBoLAO/78KXKr521+KRv3fIfAYCqSY3dL5xGtyZQgFForE7eYDX2zjse
eJE+xzqC3UM7CmDlIGgbAHRKd5OzA/BBOnkDABafdfKSO5btIy90hhkvro4QZZ8G+A4lUsZe2L/9wBETuYEDgD95/6sNNq6VjACA
F/ZvD/sI1NY82SkcMYZKZU6sWNKfsoBRmd8LkaRNfSyunwUA1thR4XqcIl4dPds/WePDkU1zxpz1LHmKnW9zljqkJtqQR8MZJSVU
QIiqVMSKFSjMLUxFbR5NRRuBbERQkSN4nYniNBptj5VU2rJ79ZQxVnHNV+/6rdBk+zv0iGXydcmuzE2S1ewg2PEseWoCPrzMvDfY
0aBGnWljgFDD54a8M9wcZwP3wg+UQxv2syphizRGtcH9Xv92DT21a+gp0K9J+cKXrp0z7hzl26V1aUI+iTtDmT93nFWp+AGLVXG6
Le0hy/1npSR9bq+L5BXasNnzdthxRklv1rLGOm0gMpC0wedTeNKtSfmXq74WUwWJG3VD0ir4AoisjesXjI4FHMZaHuYJmbwxrnW4
Df1NGTOHHYPEHAM5mCsYGABRajkQjKaCNOTRcEaU5LpjSNWRS6Lv3ORKEt47fVZCG9W+o0g1B40dtSDe0+gV8gD6MwcO9k8eAkVc
o8xizDEJRGZGYW6lOgdS8GgwvJmxR5bWnbNH7q0B81E4KntA6/pje4NTxl8KqqX5bEeV1bvvmDxqhq8PR98UY5NqjtpcY5uAD2eB
+/Q1dkntVY1ItJF6OmVPyJJYdFJnCCFnVUqiDaWZk+JwSGbOxYeDllx/4gIHRFzfj3TAISb7N+Gbz1BPl38fjufKZiY9sgAca0rI
W7zb+r2WOWM6DVIZ3Zx13zxU69a9sYGjgY8GMnJr7GJzjf39zu9bCxvVPjUNfTsq/duyJ8x2hptfXFUlbXhZcQ8zBwBbdvs/aVRa
bTV9BC9l350+UKDHsbpPFV7ZkVavWPlasspv/2YOGTlTAgtdD863mzlk5IwSmaNZ29JwhlRjZ9jUWMbQAiWvqx9qlEEb9j1hsS20
akEbTmlc63CROeqZogNHtfu6DRJzMDHwoLE5UC+mEPJGVOawvbMrduxsP+k64V2ptWvgY3hBRvAa62LO+p42Nr+4WvTGKHcLlbJp
g6nyW6CjzZ8+8fLsNRNbR3G6KqJtlABGDpFGlalw+FH/rpa4X6kMnycGxCzgQ4rKqc2rn+ssxjn94Lea6GTP6kNHzaHhW1o8qcOq
V80lwi171x0yahbkbVfN/sojjk3O2XRmmFrBJpXw6n1r7KytXfesgfPYUNwz+4yMJGwUXxayc8uLa+vwmH4hXOeOOzf3mmeHngKA
yWPmbs1nDlrk+YowQ6tw8RFUaKkLrXx4R8VI54WCbcd9kMNGz81tYJxzDx01BwAOHTV78541oXuBKt9XsXAdchqbTHmuvaUxek3q
FyMt1dh6BKQvmzacekL77S9iPaaQeQ/aOGTMXOm5dIrOhNbhjDkOyWEOWqwUCikUrfLqJGqYo6QUeSPmGrwvI3awkd9W6AxoJo5X
tE9RhKxU22hSgxqwdc/aQ0bNYiQxNlHvNcFrLKvetdn7pgJtwz6F82mohjZE9WJCmNhftNQ3GQM4bEUO2j9T1f3PHCxt3sNX5aAI
PUKtsWPWgYvMX1/7wtL0B40jRZOqtM061JBq7PBBjYAPW2w+JQBteKetu1dJIkeFL7OgvBFM4bDNB+1ss14NXOWJHFJdQdUzh2Lz
QJvEruS748bsHWIbaRt/UoYdvU+mjJwlXiCJkPfu/F6dKSp2cQ2qte7rzE8ZOUs0TroaWw/P0JJehwE1vGZJaMlPWjUXutSVEuOP
oYNGHVtqjxh3KxMUOreo6pygivJfHyOHXJ43BRziMn09Zwy88e67BxkYF1rbB8mtsY7Ga5Bpo9wc1oc2aMzSHlzgiMwcKEJuG+bo
P+xgPfhBrUOfH9q8ZW8fx1odUBxpdgZQM0e2xg431Ghoo+SSp+WGV68g8BelJBpzhBf5afVzK4XuU1YclNjTKw7zHay9b9m7thhq
SO18UMmjWZFbl8KUamzNUKOhjYY2+lPhGE46B6rJQ5UYe61ekzihn7txLG1SdJMwPFGjTrQBdQonOji0Af0c2rzC0XYlOSmqc5SF
HSUUvrPaEe65m8DkTYpoDOqHGtAnwkb1tNHXqFda+v/hRYPBjwRDkgAAAABJRU5ErkJggg==
EOF_ART_FRAME1
base64 -d > "$config_dir/art/frame2.png" <<'EOF_ART_FRAME2'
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
AABJRU5ErkJggg==
EOF_ART_FRAME2
base64 -d > "$config_dir/art/frame3.png" <<'EOF_ART_FRAME3'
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
EOF_ART_FRAME3
base64 -d > "$config_dir/art/frame4.png" <<'EOF_ART_FRAME4'
iVBORw0KGgoAAAANSUhEUgAAAtAAAAGkCAIAAACXboWBAADwkElEQVR42uydd9wkRbX3z6meZ/OybCAJSPL6qngxAmYR1CugqEiW
KBmJklEykhFkQZAclCwoChgAEVFExCx6vZd0EUm7S9rA7j7d9f5RMzXV1VXVlTrMs1P2B3vn6enprq6u863fOXUKJ43/D2hhQYQW
FwQyEJeau87WF0Si+hBrqpzu7wxSjTndLQAAlT7NWnWNlGaNtGdqXQ9H7HIo2znrmnNb+6hZNVJK2/PgqnsijdTvYFxn/lJbUjpD
2hjSRlv5o3rUkH9hjNAGvy2KZuwgrcKOInEyS1Z1S+bn19kPJQq3Htyz2piD/WJE7EAg7bXliNyQt/o685falivyUzh+d9bl7z18
92UQOIa0UY+9qZA2TMZjUIFDV1kU1eNHwLarHbqRbwOVOLBFJIDa4CMidgx1joEWOY7Z/WunXn5KhB72d2ddzv+7rMkbA2J+hrSh
/onBGqqW2ke++VjWQVR3/O9Zfx75hKS3RSzEYqv8nRJLpS8y35bBfqyNIkebis8TZdpGhQrHUN5Yhl4HuW+qijbKmzoZmOqyNrhI
LewuVGpr2wEfaHk8aa42KmeO/OfVYkd0+GizIR+CkX3xjOGoijaGzpRlQ94w9IPLZoW41RUSsBauReZQe1gU7hUCkAWbwKzORi/c
pPGvPia/tkiXSn4IkejcHOx1q8fb4hfnMQzmiHudzV9Lu2ap1GXIfYxQayCjPRY04sAlLmoIVYQ1PMFKnkg1F2vqFlsX0h54q7T9
w4M60c0juqIiFhmbcR6quvrHPx9+y5vXb/7iaweOJ57/B9tZa6W32ED9WKaNgb62IW1YVxECIKCwVfM4Ij+RKDEKfu0Hx1bgZJXP
fTDrgzT7Yo7t/rDY0v7xz4f5f5cp+8VpQ9oHWCadT85tdEgbA0kblT+LmI8DW2PvceyRx6DfUbQI05bEUsQN7GgtczBtw6BwjMng
D4kwpE867XxUg9TIWnDNDnXXsugtG9pwrDessg4xLs2QZqwgyZxqhNLBdrfQ0g/8GgmGnSwQQZQ3mlm8ccTJo1H29mVhr38vA0rv
ksyXRyvrWivybhhoI/zK3a65ykiOY3b/muUBrYnhcAGOWmkj3vi7eeAYKNrwqi50emToc36MQDe9a7x/1U0B4CPP3OXT3VBE9OxB
fDpXOgiJOsrKA6ttDgAf+tcdfqSA2n/JJ/vDn+9lO+9ab+N64SqzazzWT5NiFa3J79poo/Xm8bbRinnUjTlqieQoKhwgRHI0BxwD
Ma1oEC6ytVPOzDUW2T1sXQnoCQkYfqo9zjvr8kMO4/+8f9VN19zs/QDw5J0PAsCH//Vjb0RzDe6jfqTSvkzJ3Te01HwieWDVTQGA
V/iHBMgzWDj9I0aDQfzDn+8RP33XeptUItQEHl1WaTljRmvQ4jKbK6fVgG/47XlfGK1RJMs/06p+V2IOMW60eZfKcBLzGKMNmwca
jzYcJA0M0COi0AYA7H7u2SJzsMKs4C/v7P6zSB6l1YWIlNJlobmX4KbU6fc4g1ey7iUiAJlDBRoohFb4YrlgB5aSR9nkavYid00U
I9RqsYNABS6h6GBRwXPF2iiknum7a630Ft0slYYUjqG8MeZow7KKIqEGlligCLSBUU4oej1E2uDyRrEwwQMAPvLMT1wGWA491IAp
HO5tppQznrzzQZ0ny0geVlfyhz/fLf7z3et9PGxUSkOkjnL9w8J+y1aqQvLIlJcqoRylGQJKNYOxge/3Z32r+wQP369SkaNOFcRb
5FCmKnc9vmGFw9WQb7TzCfddc8JQ2Bg4zrChjYuP6ybL3+ek3ZtWNSLQRjHAoqhtKAu3kfff6YAdvG4rlDrqzCDkC6ai68RzoI2o
wQ7bS3rXeh/nzPGu9TbByOPqCGY1p5ZY5JGT17eT2naVygeqax81r2E05uC0wfYtmaM2FcQbQZrNUdYEcAzEzPihvBEPE51og+1r
mKPStArxooPL9AODvFEkj/t7rhYn8jBjB1KkSFv+3sWVNIp1e/+dpnDdPHaga4t593of1xvFEGOTAQCNNEGmfxbr3LU5P4vQnuJh
h6VjxeBDxKYmVQW6e0IQxI8/PvjZQ3/1g3MGBDjQe/4hqb8htP0KXYfRbU7JGgeP0PuWQ6458H4RWXeZaP6eAcD9q/6X0/i7IHj8
zO5KSkMCqf+rROO0rSjFW9IoZQ6GHZT2pXtHesAK7B8Rag4l20z1ywaXPwck9toYQqI4J8ZS1yyds0BpWk3bomE9gHCiJvij9NVm
vdwHtji4yxy3f8PHkno96453vQ4MbQxCYc2FNRR0D1BoeVUHiTG1cEYk1CjtLoN+oiB4/CxkpEiAZN7KqmRDxQBF1PfeUSHZVdLw
MTu9IbuXSoFKKSEGplHdU0agGviwugDH0GPFObvqGmS1zGoBxISZvcg+AiQA8O4j9v/9mRewD959xP4OOQVEyNB9q0oQ4c3VTB6/
vv28D2xx8K9vP8/mnL8787LxCWx55mXvPWIPkfgMX1EGfHgGjSImFQ7fNWXfCy6i678HH37kov33bal1jEfZxhTUg5Q0ka1ualMu
Ou6y7oM+aU995aFvQ0Knv9q3T6cw2F+s+olYBpLFlhqxwyIYcADntvxytU9F5AxD9KiZQjze3Ih2EaEaBculSVAnSYDGv0cAyEyn
zaoYM1tWoveDqE0Usb+wh8+8BADGJ7A4BQBY/4i9epeaOj9TD+AIpw0P4Nj3gosAgAEHAFTHHG0AjjFDGwRJ1EaBsTkDQqa8us64
iUgbEnboycMyDdQAYAfjjCokDVfm0GGH9rWVw2WyEKBxssd+5BGlPWh/l0LcGyxnjvr7zADgqI0/LC+M0YYIHCHM0cwsFT/akD6p
gjmCaaPilj0gtMGer/MMWCz/WwUB/z5tsopFrf693hpv+PNTrt+SIjzAOsijeDs2Zub3f1ac/N3rfWIQOUNiY3s+g15ccN/ngk5O
E5O3yxxxLOIIBWJjki0Fdqk9hDNHcdpq/52zO7flDQIxxKs21GHmVq5H2sqgEMOFHf2lo/n++J68kE6eOX7B3OIBTnNlcfKEtzTz
PMrKRjsdz/ff+uXNiwf8/cI7+mPHa0+OrEi0cA6I3bSCGKEbGOMJWysQNsup0Og0ELICFgVqkKAy/lex4/7Fqh83m8x/r7eG+E8P
+BA1D44drunPlZbmkT/9lO0s2EwR0z75zkPZznve8cmIL8L9q/5XLM4ohbkn73zwo//+ae3D4CjCUlUj4CyGbSvxItFoVEBbmHo/
p3M4fTGrrR5KYciscDh3ng0Ah/uckX1+85vi5xe/732xLX3zwGF0ptCgrwfTxj+f+R3befOq741g8u1q2B41quYMCAvsuO8NmzgB
RyB8FF0t9uQhGcJH/vRTJWcoySOcORhnhKOGE8A1AhwQ35kV2ejWwRzRqrLpCzACh/OFeydKryDDui6GYwwCB7egEnOMSdpogbxR
ThulzGE0/A45u4idP9taSmkMNWxowwwcIfDBBQ9E+t3TLv/i0bsXeijtrT3ypx/rVA0DcwDAe97xKQ+jGC5phEBbU8wBlcTQRDOx
Y4A5Gsxz5Td3lNYrcthgx8NnXsKAI4Q2Bgk4ROaIThttlzda4EyxBI68ufXJpUEsDGFtnAExpqvY0IYffNjzBxc8/nXAtjsctYfN
Vx7504+dUKMgdXzKWtL4RIikERHUGmSOCuCjRcxRn8lvG3OEPM1Ikad+/FH8xaO/dPRpV5wWWB+1B40GLEN/8fve99Gdjo0SrjFI
tFHL1820Yf1sSchDJxbD7hr8Jpa0IV4JpTRuGKloHc0GVfyrwab2bfnsG5mBN8eWhtAGE0Ue+dOPzczhzRnRaaxVxdCQHFmExGIO
giSQOdT5SevtXaP8OnF5AhlGWw0gJLU565adsOOoLx11+hWnQwVryHVgWJqmDVOIO0WzvHHELoeeefU5NdDGm1d9r30MhxNtEEXH
iq1CDZvFWnV/8pA3zFbTYG5t4MMvb2ncwlDDqVrqgYw1N3v/L+6ExkUOS8atkzkijqmqxY4YaV2L3Sl68RahctfKn5pVZJoRVlxT
m4ujQTN8HPWlozhzeExxKgEOrHHiUJQUFxjxKIW1iAocSL2buHA5mnuhcPguhzDmOOuab7J2FPXNlX/3/626vmHcX3y4vmN+Uvgi
CXjSPhdBSHvz4VqKH6XwIeUt/egz/QVOf/enu0LkDZ3I4SppVBTUYtHyk0j23rfQzPX11K+Mk6iUktT9nYy2SkjcDMhO6dhFq+lm
+DAB90ozNCG0vSOf1bC7NGOAFUxkhhB2T7/idK5wSOePsDDQlAlvHSDg+MhOx95f7lJBv0YQgTa8FsQyzkwpMbqH73zQWdd8E31f
wlLI8HiyYb4FYg9/NjNhXJtBXM/Iz1fZuOLsEdHMMwvy+Ogzd0ehDV5YMIe9pNEUZEhVsdG/77FpDBVih5/f3WEiko/5pOWLyipS
OziNxb19B6XPQlw+wvehpFB78W5j9ndKZfaoMu16bcBR1+qm3rQRBhwBa2/mgQPtJQIMfAMR5dN4NW7+ZIONNbF8ClFQo2hOBpc2
YpntJ+98cPKdh8YFjgWbneM9H7g2yCjWw8eevTfQJCRCa8q81hahARauFD48T96CpLQ0IJO6E3BIHUIQX0aCFadrcLpZmotRrYo5
lukYjiDaQAq9EIowyEDdxQVSlZ35RPWPUreIpBiWmsSQNEoO1NUJDlTCeCfbbOl2Yd9ac7P3vxj7YpS00ULICOlGSFnPTpB6YAdi
UhAVrF9MimbmQEx8mCNSFGQdA09qq8FY9gBBCVhjO2Xiq2sRVxhsXOEYI/JG/gU+YpdugsVS5tA7TZwXoMeaq4ua+ywSyVKTsECN
8mMNHUoVtNGgvBGiJYx8ZNWI8gYXOVa44NcDN7XESeToNeLy3tpD6tA4MqwF8yqkjqaZw1/kCH7X/S19lR4Z3VW5iRziasPVZG6t
EDhyVtY1uWhFl2EtIeggQypH7HLoWVefG/8uEC1Oh6EV4yzoiL1YrBXOSlWNsEV3MUIyD10Uoa7cu8pHW0gbNvxREXAsvf+ZQVQy
PJjDvmt3Ku/81E5//PG1QRalZz+U/EFLxhWoQJOamaP4qlpcAKsc77gQdecTcONZLlaiKv6Qnubhux121pVnW4Cp9EXqJ3iY3TG1
uFQaog2sPiajQBtYxavVBrlfGpghRMkBShrhDIdjIIGxW+yzfVT608tiKW16NEcbBubITU+wsA9KV4u4ep9RCxS8MDX4VoKlR103
UnSsOHQ4ATdOciF6XeOb0dHY1dZ3uxy+22GWzIG0Xy202FAjPeqqFI5m5Y1y1NA1ZcfYz0oMEqJFXdQqb7gCQVOoUZ4wg/+u1cI0
Pg93UOQNZXlx/w9Up3AMImS4ihy8zVCIOX59539pFQ6HsbsgklPfIPfKRQ4nyOAXgJGlCNvfraBE54/Ddj3URuFQth+5Oanu+7/e
82W285NHLgxVOKLMma4r1QdxOVSMyCWCCUa3O/M36Rj2utF6Kkp/kdTv5FgSq4E+7csKcTAWahguksIgxNM1KqWMKZ2CLQucb3uk
+68EAKiF8cgs2vwff3JtdxmirLTpYu+0mb7PoUhRt/J7VuKFTACAMIuLkNI0gtThrWSYv+geAl/5BVtcCcFOXP44+6pz7MNdJcFM
7uuwK5wUaYPt/+SRC81JXSt3qdQV/+9CG+I80LzKFYOu/I+qpapI4G15P9AKUINdDjpUtYY2DITxwDcvYjsfOmhf7Xs4JuSNYSmW
NTd7/8/vhKLI0W0waOpbAACxU8ocBGhm3fgpV+iy0vecZNp+HwEoBaJkDkJpVvaO8wOSXj2kxoiEBE0En1YzCXOkP8bApS1ZvB7R
FYBi8YfoNbNXCgwzevyCZztx8741ZA4dKTMnacTgh5qEnCiVEyTh6GYboe81BKQaQ9P0V+Wf3FGJ0wbbL2WOTZ69/547YcgcY6Y8
eeeDGz/7C4YXZW5EDcti+aAuAcgce29K0lLyUL6t/DIzyCgkGqnSdDVEZWkYUkh3QexeuKTQsxURJNH3fvxg6RgzYrALJgGS5FKa
jeRr2BZr0D/1EQmL/LAZLookoWvzFEyrRxmgoloD7zgaroM2EAlgqYVEsDiIPQ++RWHf3gRR5SZemHKLQhvaE6r7r3ppA3tF+bOm
ZxFbPqJAlfi/ybP386VZB66scMGv2frysQqbEzvQtFHTSMv5LeppBkh0K0BJCIQ09wnpdynFL6KSM9hWehcEu5t3SYBIm83BZryQ
th6U+F/lSKHaR5CUbrH6JYIdvtVvtXlP+7Pf94dkLIajROFYtgYsJWBQq55RgbZkXrkoFpF4CxsRaEMrvbhnNPF7ZJJ7Uil1DHWO
MaNtxHrZ7ZnDXupASPj4GAkFAJqhmTkKIzzmdjH1G8R5CN6WJyipF0q2ILUHXRWZYynvUrwnv2AHKog2tSycOWwiRdQ275GLb2Lb
GJE3ejKE6pLQRc9gm7+egX36J+6m216f8OCAki9K8gYG0IZHBWLu2WGRtcNpQxSrEJA9ow8f1A+JYvv8wfHnqJM6BtTKDsQ5axqe
WIuXiNEagJvBjgbTWkljsB4ZAco3A1vojmmk9BGE9z1hmkc9IofyfSFI2KY9ZuqEdYu0If7zPftsM8DAkb+G/CWh77sYO2oydjRJ
d+xt9XXL5F0k+P49FxsstCIXjcQ2rxcGPlkQJoPxs92zykcGSORgWLDRkz8EgIcfvS/K5NjJdx66/ts2AoD71vwMAAxWbWzy7P0u
rTSy6bLVObqZM/oBm0WRo+SHcoqdlJqiRUvbm+GAqRdkYLm/JPjDF/tCNI/w1OkUaPEknfI+tqI5S5GsuIOtQjeyQauP0eUBlBq8
iMjZV7f03yXuVWpshZREufgumRXTEzklxjDP7qMAUdPts2ujkNHe9W/y3AMD4VgRUYOV9d+2UThzcNrgJ7/vThgI7Hjyzgc3ee6B
bvMwWgJfzmDNWDGtY6ezT7r2sOMcdI5uI+/PhWG+FbCOTpBGQfkVvIjHorU2GT48hBOb25GOUfKHzTFNihxlNseEJoVaZWoHRS1D
iA8Ls0zXafvBB/amEIoCcFUxHN7yxifftfdP//DtCn4doyoJEcMCqqCN/rfybYWE1SqtriUUfEyV0Eb3rEiqc8qLN9Jm5uCeDhE1
Ki0idrSWPLq00X+cCqNL0c9QJWbs2Onsk0TmcHzLOjSGC192w3NDGDyttDbvjPnRENKBbCkMbGFoosYOTd4R1ulRVMRYsOhghh2U
ECV5QPCKcczGddPMLzfx7cUjfnfRjWznvftu68cN6LUK8MfftQ/bufsPF1M/66hZhAQR/U8Qx2BjgBUnQS9gMGRg6YpT2umy6C4h
UZ1+EMJwQj1XmK1c+SzvWflDrTKuRUlDWUJEDlHe0JUW+lmevPPBj4u0kSvlmUPDVzL84lknfvfw47tj8WALnWWyw6WekmX+6FMJ
EJCR/PUNMHBIJaIvJiv2XsGrvRQBRQ0cgbbNjzY4c3jShnEFErupPtUZ7yFtNEkbvXupY2GUNjNHETUefvQ+w/GTZkwFgBffd4L9
T6zwmxMAYOG81wzHiCzSHuww0oYDdsSCj74l8HbhNwQcHsxBSCcyE0iQIV/f2GGOcvgIwY7YzBEROELljV5/HRk1zMCBXjfoeE0U
kSjFKAvgILEeSiW0UTFqRNI2ak1t107gYKjhlGNj5JBblp67FcMOS+ZY4TcnMNTg37UsTEppvIosgKOEOUg12YL9mCPLaCO04cQc
MmrYAAEZ0R5g5gzz+S2/226IiYIdffIYY8ARShtoBQ8YZ/1V4qeP6MWVzOK0RP/FauWN8i/Hog09ddnTBlonRW0EOJpiDh6o4ZrO
a+SQW7r9V4852D+V5MFUDS5sSN91xY5GyMOaNkzYQSpem8AVO2hDiRlsgEPNGa5MwI/xYAX23UDIaKtqEg07gptQKXCEdtNO88ip
98+5vNtiCgcjDBFXnrALDSGl2gal2J7GigHWumf40RZE3PtoxexitAPPRoGDAP5s5Q/WZko9JA0lcEjcwMlDLKIDRfdFpyHEgk1r
FTzcacOWet17tbTMAJBSlcUAHCzPeiZMui3+ojiPI3ASR5opzF5CmlxMY5zQsy0pWOVxYaOUJd6htfXCytLMR7eIklhsAIEDwSWF
RrcTCA4F9V69TDdTlKo6iOaxA8uXQ7PpcNGqI45NG22gNtp/8KT4cQ3MEYgaEjS4ckPId6VHWA92PHnng5947leFh0h9W36Md9CI
HSHMIQGH7ocywFjzRUXmaAo1dBixhGbjqtdBrSikZuCgmV9uj3DmiAwc1dKGi2XhXYDeqFkn5MDIYZvm0I0GsQMdZ/TYyBv10EZL
BCICCS1bDas65ghHjSIxOHFDyHd1b3al2NGlDUoNrdEGPqLnPrdgDlvgKK4eV2cwKQeO+mljHLZqXdIyBKmfOaABD4sEHPXJG260
4SKZY06N8OeMvpzi75p1kDeaxQ6Bz2qhDXfgaJw22AXQQgANyQeaqOxT7pOlr8+7b83PRLSg3oEalsRgyQ0h3y19uRl2xCWPJ+98
cKMnfzgyYYbLGInWAxwWzOGvQDQbTBq3JL23L+0RWGs5owRBGgGOnrGpjTmaWbzNlzYcUCNE0vB1oBC7fqR1tOF1s+W0Yf6lINRo
iDZ0kGE5Gl76+rwWShr2LGLgBgNtRCmT7+re45OxBQ/2UCyxQ+xhql5Ah9LEgAUE0Zs5xgZtJPl3MIEkwUFNbT4OCSTju/CRLq7j
dUbSZw7Wl9aSmQ2nTfzP4JMQe1PabRsV0EbxiFxyVptZF2orGJmXe0Elhgy17hnH+z0g+l+SJ3AYFjdxmJ9s/5TFk7iMLDG4lZOi
XGGSMvjw5fU5xQ8DRY4qUMMGGpTM4f1F76cU7mdh8obiXlTk4eRUpSXZ0In3eTr5DjaFLFP0FanFmZucvWIJEADQQoBILDT8NIt2
2fXAR4n+4aiCKA+kMBoLOIjL2N0x85L1IBbLAMIMHEYrGHfFjeJKcJkBOGwW/MUyg9cEbfhN6qmONvyBg0iLTVjWMQIALFk0x3CI
H3NUpGpYShTewGHLHC5PyRs7dLRhwA4zKPCej6KWOVxDwWyAA/oxpEz2yGxkjxYCRyO0welBiQgJ8ewxIgJHs+Th7XZRHs6Yo07g
8BA2vNODEvF6DLRRZgKrkTcMzJGnDf70qNXto5tRHEDa4Odx95qjS5tWe4hKKrZ3uJkzeGG5w+3tZXUOFCeHiMQNId+NgoWu2PHk
nQ/aZF6XyMMGF8T+jwAdlRZfXbaBI4Ek1agvsnOkYtQokkSaUW+8WBbIA3xn0oqNMTJwGGnDQ9hAr35JTT9UPVXEM4VGXNror4vD
3kZKFJenAQ7U/8s1tN5jNVrVebyzlcSnjS/vsMuF113t9BPEiE3aKhUOtEENKZt4KXNEjAmNAhwiN3h/MTooWkaVMtoQP7Ehj5EJ
M1xxAWk/iQUjj4qAQ2SOgQOOOoWNKpCiEQrJTXKxCzU9YKf9Z197QSPMIZIHhdFA4LCRN1xpw0/VIIXT0ADaCFuCRGP7Vdkw80dS
qpQ3eucxV0I5cGBQ+jJP4GiENpyAg1iEnoj1+YF1t/z1o7fmugBrSUNtLDXMUU9MaCA01MEcLg3HIHgUacMJOwBg3MRZ3tjByMMS
O5ROGR1wMOYgyASP1gGHSBWcORKVXYhFGy1hi6r5w5I8Dthpf7YTyBx+M2lF5qAw2ok3lA9eGQtLVQ1ifyra98oQV6DxliuUxxhS
j83+6uwDvn5AmW3uu5cM7KL8aSudA0nYvaN/Fbq0BPQ5FZbxMnG7ZYT3v+3zAPCBt2354KO3AcDiRS96c4bhAmubflL17BLlL0Zj
DqqoQzafRTuZBVXwLjwjM3kwsixihz7ZDGSAvI8mgADo/VamAoh0kFKaiLdFM2Js8qlw8vLJifZQkrj0/Ezn0H0l7c3O8yCPAYIM
82XbIwifALyEZv0c7QXymH3tBVEUjhHsNjA/qQMREDpM4QiljQjrVkSkDZCyT5KIqOEUOpA7GBW00SVQgTm0vaowzna6BgrUfLyz
VuxIG3qFwwE40PQIUKNw7HzhddcEcobyF97/ts/f98glIZJG8ZwLNu2KHF3UuOtQqD5C34M2QoJGq9I57NSOJ+98kM+tLb5ZUQQP
w4vWfXNprnn7TaylNGNSxyh1ijFKHX/FCjiSClZgdqWNAUWN6LKHh6vFX+3wda+0ADhsfSg+wNGljQDU8E7pY6YNpcJhpg1LgKj0
wVkaewvacAAOdCeeB75+PNv50FdP9EcN1blDJQ3dJdPu0mV9ozgEjmDgELFDpg0L7LAkD44d5hezzxzoHG4l0gaTN4q00UGqmiib
9rTnyMBRBWq40kbVqNEhHQAYzZqZ1OOKHYoEplVih6fO0SRw2HGAN210gQNjEEPgd73PVKXVqZo2PIGjbCW20hhVThucOXK+rco4
oxw1DHUmeQcGhzbawhwhpqestu0FDxvm6DfFvDu8NNtfWYaPrgHIM0c04EDsiB82rm1UQRsdzRq2InN0iFW2zIiY4kQeMnZUxhx+
IR24/KT1/PJaCq4KLyPt1vk7NO6+kfPXXdyX+ejGM5JiB4EhrpyA7G+/mn0p2/ngAXtqLtqtfojYTixvSnMYMo9eaeWj8zOSaIOV
j3z1pGK7FZKUY7WSRum90MIxFQOHX+hG9EyjVQeQRod7G/IYP3GF0jeaRZIq10hLNa+MGL0BAKMUDTGk5sIDS4nQvWSI0icNwkRc
tuCIwCDAkhiqKN4UEhRbWvFMWiepA5ef9K7ggTJ69Q6k7JDcvFbbGA6k5VdFSYR7sbbWBAg1Di8QEvUB1LYqFbRx/rfFf37wwL0D
5Y0ymsQoDcMvwvfL2+/E97dfd63uKzp5ZrJgLtu//m9P8AMuuv47cotR/ciShS9YSRp/vw8GrYwc7AUH523VyGlbWNZ/q5XgMX7y
yooWnlFqQQYGP0tCKeOSRN+rMIeLdjFYDVUQ4XWTjiEYU05IqIOJ8qaNBsGiNhzxj/ZoaOmWJh6JI20AdNwySlaBGr5iCQsawJ5C
oyMPNXNgKXNgjQ/NgTYwSvdkfZILr7+2DxynHNftp3q0oYKMUNQYRM4ILHt96NvmA65878xlpCr40zeTx+IFzxWxgxIESEqxwzDL
jEsgKSQ65lAGefh0Xxi/h7GhjXB3ycDRRlGJsaQxD+ZgS7d0nS+1kAdfuiU8esOxZSCxpw0KxHUJew/aQETTt5BAvOUHseAbQrO3
qBqiwJgLKlZ1iV54hx/52snSh8VPAICiJ208/Pf7Bpo2/HSI3X43N8oxsa6nPeRR2hgYdhS6IgRS7iZOKE30Po7EqJt2Ci6MjFK2
1cYWRdQopY2EYLgDpZQ2LjhxdsvJwx6YQmuMjPSn1FbMHCNIQl0qbsBhkx4YKOSzdVk7U1CbfEyPGtEljaK8ob6iXmchAoejY6Wk
5rlXJdyfgo6JLgJWnfWcVSQl77r/lGPNtOGKGmND0vC27pYw4S1yDKJjpVjMgofSwwJ6/zfJR/8VYzvMwFEM6TDkBCvSBjs4IoXY
oEY9qganjf2PP6DNzcnVwxI6mbYWqaNG4EAHYcODNkCX7bQh2oCySZgU0qK8Yc0cATNookVvONAGtb5oxMSxktVn3Xf7HZWelCJt
LAuoEUgbKyVWXfnz6egyzhw+2KFiDqKZkMKxIymbdWIPHEqqyCiNRRtK1JAWTvOgjQ7peEwe4cxRKW3sus2uV910Vf3M4YcddfpW
wnJ4Y7Q5KVzYoM5JmVBLG5QoacPkQ4nqQCm75cTyw4hei6ppQ4kajusMZtZtF4lj1Ui0gZQaaGPQvSexiiVtOB05hou52Sg8LAXf
CqONDAnfBONNE0o9aKORovOhiHjhJ2yIeOHkgPDWNggmxG4stOs2u/L/NlDn7U6DVm3CLkEwSADQsFEgAB0EIm2e10AJQoKaUg9q
EEy6MNRDInsQKW5iXSEQzJ3aYQujDfGRlTMoVaz/Qko2TGyeAgFCgBRakRttLFn4gmHK6xhDDW9546g/vFLp8eFX2FrsMDCHjB0k
EbFDggwRPnj/lkEnhUTcFLane15CaZJR1gkrN7DUQpxH25iwDXBE3FLaEbe9d9hT+qS45fuR8aM0GaUJ4Hi/4NAiOjCeEDfpQ91h
xe2am68FgGtuvrb4dQ+u4lt1zDEOyTgk45Lx3XiOSCEdGWBx6/int6J2ZhQRgFKrpbOo5TC6G8It5daiQvoNt2ktxGDYImoLAP55
NRAJpVnwJfjfjtROdM2GBugyBsEst7CtlOzEbjCHQLgE9vqi5/1MxZA2LL91+rum+V3nmHGs8Iak87Aw5pgwcSXQd39y/aDQ52YZ
sMmx/S6FAGYcNXJ2C6mT5hHoTFGoGqJIg303gUQS4p8KekYnp+CE4YXNX5WfJ4ipRR/OmMNwtow6p+l0msMiMYeln4UvzgLJ+PDs
HUTVov0lUGvaAAvUcLN81LBSqpNNrQ41UJ9GM2z0gNCAYhbxRxkfoGJ133LacEKNYgCHmTNgjE52HSzlYIwxRyl28DYpkkeJbCAY
j4TS/sRIzFpaBWg1YjbSRoDZ09OGpfCQVDB/h/+0N3k4hXf4zZ6tolQZr9Bfo4h40UZxBS9ETe6EnrARgTZ6cn3l1VL3W199bEp5
buYeIlDr8VaRNihkbLO/sMWLXlw2aSOkeDtHAr/r3P8mCdvajx2G8vqi5805bVlgh9JsGCT0+oM5ZHkjTxs6qtB9HmjUQ2gjQWSb
kj/4X4tbxIu0ETwqKuOS8ZWYoemT3h3fbsqrExEvbQOLVodiJGuKJL6q4YQU1HOhSP/F5HyBQ/mLWpeKQxgxKZU3qENrMdHGMosa
IfKGBA0zcYn5+Ll0nPhPP68KK/Yih8QZo2na8idSmqVUmRl9hNA0pbrBa1/5KIgcNQNHAgToUh1wSFTB/ClnHnX2OyYu+NOiyUef
cXBEm+odNhFdz0itu3oPtaPSqbNV5ER3BI6e0TItxIwm0wL96a+l69EL4YdoXmAdS01aqUX0pI2QdWgVq0uX9Q6+qphXlnE0Pmsd
cNDSR2BzbVT/XBBQXDJXuXxuhhSWmfmu1dFGKWSY4aMG5hg44LAkjwkTV7LU8EaQilaEzZs1ZT3PAElGs+6qljy8Qwz7sMSUJHiE
duZRZwMAAw4AOOL0wxJVPrQOOjxWe9RIahebS+GjdcxRGjjoOJk2TsSDPW2YzZVK0kDqtSSHPW34+1DC2iv1WM2odm+Mq6AiUhS6
1yoV5rbongvtzqCm3Q0hQyptSxa+0J75rpOmTx0s2mCo4U0b4V+HMTdpxbURlnpYAIDQjNBMsh9s3mxqvdolZwtXLSQWbZg/qUqJ
cfd9xPrdUlpy1WYq9a2Mi+2Id1E4kJTaITNwIFBLm9mbh2J3sLygObG8Ngh0o6BsXKm7gCnpHFWIHH55P8uWdMdSlnKSN6j7c9GJ
VWbUqLmL4bSx8KXXBgU4zvrji7Eu4/B3rlCbyDFA8oa92qFbe5aUDT1HgXY0QxodW3CGsIEPP+DYe/td+f6Wb+muszg+gcW9R3fr
P/rrLF5247U28gaz0EwbaDAONKLaUanOYVA49t5hz29fd2mlIocPcDj57/PAYWvq7FUNb9rwRw3VSvS9n+nOW3Mij6qZwxs4XJeH
FYHDnjaoggLL82p4rITSlA9l0vSpA0Qb7QEOGEPpR0OYo4gdxHKGvGbeSoPAodQzuEsFAI4+80gZKI3AIU73sKGNNqCGDXN4YEcg
c+y9w55sp8gc5dhhzRzRgEMbzgmkOtqQrKmTG8VbzDCTTSk6IBDxcwQiBZDGBQ7vZU3Kqgj96q30T2hRt8VnuoyHa0SkDTp7W75/
9ocvGDJHO7HDgzlKMcISOJJ4k/ikGA5X2gDH4NBW0UZ05nAK5tAxh5I2agEOlCI9UblfZn3MgYcljGIz5YEbVLWVsldKdG9RBW0U
CwmyqNDsCovSF2JsXTKABUxOidGtoFVO0rys4vy7himvAaiBQbJStWezKmxBedfFTUTgkJhj1ZGJum89s3RRLOBgC8Vd8sA+lVZU
J0l6Lhis+bmEYAdnjpGeuyTL+HTx1EnnGFV93CH9P3UCOoAEk7RnLBOJCfKvwmlHnNGdpXLmkWAXH1oDZEiBEUVbLq3kUgOC1Awf
liUHIhbYoQEOVEwN0AIHlvSzzoGHLB7ChTZAqf9bhoDUiBpihVFxTE8h632Apd2eHXAcsOPuF3z3St8rxGgRqkqwiEQbleUMxXAL
JERvzC8+wnpogxW+xEnptBGJNli5fuPLnX66CB+lzMGn4D6f9jvKHnNUUmMCcPQf96TpU2p2foVIHZw5yg2GC3NI8OENHADAmCMH
HKpOZY9td2LhGnEljSiowe237vOaZQ977IgS1VELcKjGxNpJkmXTTbzW7yDUVrBHLdaE0IZf0AMSANAlIMc8YZiBA4KZ44Add2c7
fsxRP3D0YlQdOrlqhA0r5LOnDQ1zRAeO3DBdSRtSmYlLihygBA4P5pCwo/hDZ/3xRSlvBy965ohZb0XgmDR9ivCwBkDqIE5rHaiY
Y+CAo2ptw3XGR0XAUbPOEZiE1GmBe2JDGzE6wfi0oRVRrBdLi0gbInagPoepWCmYryMSdc7r7O9cHkYbFY7CK6WNGFNeqzY2NOor
VkRDtKENZvXP+uOLdPa2jDN0tAEA29+7u+uVrToykbtgWBQq+zm2gT7Jh3HJWduF+tyfCGVQ2EPDVjj7DY25dNKsnX2t5LI5YSSY
JNhMBtgaaAPyi6vFnZ6qu36Crc6o6w4cJgvkTBQe8oZDqkqM3fU4LutalDcM2MGsKZFzoNnCmowjFlzo7U+JbBoplZtEfhlZV9p4
fdHzBtpo/RsXiza0jX+vD11s/qbS0htoI6Rw7FDOfCnN1aG/l6B3v5Mk45abVMiGThe+9FpBiGwFdig/X/T63EWvz7Vud6RO5og3
Ah2kEh07aoKzWCvaWywzizMmr+85PLWweei6YErZVBeDjffQJ0qNXA3rjwDk/CNUEz4gBZZ6qAi+XUTsxC/59mMjZ1HhfZDX9e53
yr8INueRu8O8RF9TES20Uioo2vjDfrm/zZm5V+W4p84SPz9pjcNtvm6IKlX6VoyOlTCrkBAAGLfcpCWvLgSA0bS25N+hrKnzsLjN
Xin4VkY172AHPS9YmS3UsowT+hun1BpcFWDOiFKFo0Ey8HDEiB4WjywdpT8a4lVJe+0ntVjF182ctIc2tBLFwNGGvkYaGQ/sv8Ou
+T4yo/GWY8hhEM2QUt35xbShlGaUZosXPKenjftAkk1aMPha+NJ8tjXSqRkdE57luKfOkmhD96FS6mj8+jltmD9p7QDf4F5hHpYR
QpOkdAVFEgss2jVM7/UtTWURrefuIJ5XZY/t9oh0bQ7tJ9f4vrLL/vHeLSx794JoQ0ED8RqZIQ6jmo6oDH0cRQtveYPRhsQclfW+
aOAM6XNdmg2dk3vS9Klsa4o2Gil+zhR72ihlkZH0WQ/mCHCs2EIG38YtN4ltTORgm3hA25hD8vvYRHV4MEdIuefcCyqqrEGPV6hO
XBncmvFbQ4SEvVXBuTHCtI02Fk2V1nxXF1x3Ff+vpHNEljcKT1nJGQw1DLSh/FzkDAvmGIOOZUtnCis2M1D+Y5232Pzu0f/6zkj6
rAE7nJgjlsgxmmZ8W/LqQrYBAN8XD2iVzsFooxBrom358xfMmb9gjhVzRBI5GG3EYo5xdY3yGo+0aFuoR5QwjsRiBR+C3VBJ5Gtn
aDeW0hsJCsHiys08rlV8BdW/qD+D8wxYtpxbbkPtFjhwt61P261/WoKEAIqb5hH4/9yF111t+KtfPbCSe98oSWguVpRQFDf2ILxX
RVm6y5XRe/+Bljd0tMEIwMwclrTBmQMAYjFHLJFDhI/ST9rDHGzirnKNGEP758yREP1WGCJ3kEqbzRVucsj+APDJrxzEJqR4TEvp
YMo3j6E8c6AMog/FlTmkO40ucuiait21UbaV33Wdb9SuD/z06g/9l7U4oc4N5aFnFJWSejwmbpN0kCiza7DV2A0/If21olujkNl0
lL/98/c3WO9z0FvTVSlsdChJLZqmMWKjvHDm+P6f/0f60+fuPRrGbrEXBkTbf/3GlyvnvjrRBmeO01bbkTHH0mQV5e8aYkilexGj
R2MxB3edNEEbYBls9P2NT/vcvUcbVqRjL4IyknT+gjlTJs8CgDSjOpshJgMNKZ/8ykEwLE0Ugknm+wR//sgPJ02f+sXDP/ux93ym
VtaeOXmDrqk48+x08sxkwdwNjjhMdSDaRQZoU4vu8sBP2I7MHIhFwtCYalSgiJ28UZ1JxvLcZ4RapuixmYeiOIa66j1xx/q8Bh76
821sZ8P1Pi+1nf61IpbOTLHL6GU6iWGGyPc3PlX3rc/de8wYUDiKwKEUD5RKg8QcHrTBymmr7dgnPxVzgGbeSnHGCgeO6HNVSmnD
5hi/YmiEHmTslApdLN25CWzeimVgB2blGoZLX9LBjmBBneEyYjrRZovr1BU2b8Uv8ejPH/khCItKmpnDcgJLKvTqhukqXeD47Zln
AwADDgCQmKNroW0su9EG7/LAT/S0UQocqNh1p41YwNFPvZo/W5Et+AFW2OHDHDSYNvyBQ3pSD/35Nok2wGKBPRvaKAgb8UXUwWUR
A204AYfoCmHOEe9SyhyWwFERc5TCRIgKYsMTn7v3mLgp5konzWqZwwk4bPz9Q+BoMXAw2oD8KtYG5ogPHIw2RODoMgeL2eh6MRyM
FvosJWpNG9CftmF3TZHljdyyMpqzcbYQD4imcxhEjqaBQymNmfnPBjhqoA1v+9EGFokib4i0seK4lXZ//JyQS7p87UNfWPJ8FOZo
BDh0x1iLE5atonLmGALHEDh23WZXtvOhj775rf+1QfGAS4/pjy4uu+EyG+AoLi1rk5ADT9nv6m02eG/xDzf99nd8/7xrLgqXN6IB
R0O0obwv8wkpzUr1j5jA0T7aCJc3VBEbLQoQawmLxAWOcNooMsdAAEdsmLAskdNgFLFDWuytYLrSBoEjkDm8w0VbxRwhqcDsRY61
Nt4WAK44+4vsn+OWmxSicHgCh1bhOPKwnHmIDhyI1l/3lDeqpg2/c0Znjusv+Trb2X7vrwYJN17VIoasFmvJSd6wo40mgWPS9Cn2
ibxqc9C4+lNqkDdCRI7qvCrWno6aS/y8W07M0Q8dtWOOqoFj5613uubma4fAYUMbHsDBmYMDh18MhwE4DMyBM6dsCAC/PeMsETg2
OPJwBKS5sannSFdpY4pRgyivZWZszei81pcfHOgCNay/nwAA2DUI2QuTZb3eiBqYg9NGjzm+5t7BVSpvEMvjVbTxC2hTiZiqPC6L
hMsbVdCGJXPEEjkaEicaKVaAUmSOCRNXIj1DRUhmMCqZ8KqSws9VChy7brM92+HMkdFOUfkYM56UQNrIPbUyQ8OBgzEHA47SWSp+
wKE4D6TAp8VucOThjDnYvqvh+dXsSz94wJ6WtKE3XRWOXENoIxQvXLBjEIdTdnVODc9Xoo22oQbnDCeFw8PsfX/jU6vWRcwpxlcc
t1L0eltx3EoicxSvx3KK7LIBE9FKcdLs64uenzRhxa5xyojEHGIhQDP922qYautpcekoZ46rbrp+1222v+qm66VfyGjHI8KjaNrb
xhycNr641Y7fvcU/TNtG53ji3hs5c3z4nZvtsd0eUriGE21s+Za1QGAOG9oAMQ/HBkcefsjO+517zbe4rUVqFYr4q9mXsv9+6IC9
rCxeQFtFxGJSzg+vu/Uv/3azibDlhVvD3hbzrDBM2BIhuQoEACBSvk5J3exfFc3dhC4Ph/JDw60ps4V6r81mV4cmuCFAMsj0bhQa
YehUAXNUen6DybQcwXsUcz7y6L+lmyU7pI2KsENkjoWvvzBl0izdwTmMECxNRLxgYDFKRyVho98t4Og1N18r/iDB0d6qbLlRvr3I
0eYVXNm1bbvldvbMIa5R51qeuPdGe0HFQBtFnYNl/UrLrLvC3rxvh0Psb4AAYZxhSRsmE2Z1lII2+H9taMNjdJ4bqdvld2PJTL2s
OxYhzxCvuv1e/biNHfY+tkVvUtnzHDjaaLboDKo5gMNViqjo4sPPzO8uVsrRwSw+KxRKgVDzF86x+ZYIGc5LibZsMTiPkMyay423
3gAA3gpHVqN8LtKG7hOuavCt34mzGA5WDtl5vwdHx7P9h647TzRuOtpwNTtKAMLylOg9E6u6EknhCJc3mC1XTG21pA0je4pKQ17k
oPLlC+dRixyqybc1KBxoGWpj/CG76a9D4CgpEQM4GBZEDOBg5fK1DwUAw3SVZjOADRRt+BcppKOoczCq0HGGs8iB5QqHUuRQ+k24
mCEN68eGyOFHRd4L1vMfKnWp8AYgIsWWb1mL7YxPYHHvZ2/9xxP8gG999zIOHKoGICVuuu68DXc4+KHrzvMV29FsydH6K/ZRFyJt
SAxE0dlS8t/1EDZ6P4pIKdW+DIngqwIhnXkxkhY5c2hEjoQxB/+rMQl66Box9gfvu8OOF13/XVdCHcNRoi0p5nDRekrRqxIxjGNM
lyAnpuRbmb9wjsG3wiEjy/gLGyfjKgvXUDpTerazo/qwu3QIs6wjJBXs7rher9rDazo+Z+GSdDQbZVa2tdgRqMGIlWPPXqUBHJwy
c8GhPfjY8i1rcc5QRnIo13LLGYDzrrlI1jbAsHA8ur0SLnHFatrAUv9QcFIv9e86L5NDjZdKIy41hGg/EyRseEXZ5v9WCE9n4aJn
B4U2pP2xWqrzp9Rz/mEpLTa+FZ33RCCPGuQYJYikYLliGS4eIHmDw5C3vFED4oj6ljQzRfqkdP22SmMGPWkjmo10lDcUtIEJxF6U
r/ATRL3vW2/YuOuh7JrbTxvDMixjUgVxjecwzGRpsCzNEpUNHqdkjtE0iSUktETYqJk2ikUkjCJ/+ACHWX4fCNpoecmJHGbnUaH2
fnZSY8GhxUfPlQ9aNidFRxvDMizD0ojOIXpVsl4vlGbUOUrUydpRT2undBkkQqCSPXN87/Szxxht+K3iZvWLqvbw7esuvfUfT7jS
hr/C4YAaWJYzrCVDA6W8URtzcOwoi1xhtMGZAxuFOQkyKFBA+P0Td+156o6/f+Ku7mdAAWgGWQYZAEyauMqkiau0X94Q4zbGTAzH
sAxFDs4cT+5nNdGaixwRvSrezAE9r4oocmiZI3cx/cAORhsNMoefGyVeGd9g6ySMCRCJuHVnjSAb0qK4EUjYnE/VJp8n913pT91N
/XkRB5AkmjN0N4JJ/krzl40lX+96T8TN1OjRdgPT1q1qKDhWpI30b+0Tx58CAJ84/pTe0yHdyTvijXcrNldyz9S3qH4ot/3+iR/z
+/j9E3dRRIoIvcqnCGybOGkV1t+12Zmy8KX5bGvKbthsy6ZFNW/f3/jUZVtTLW8sT+536rpXzhb/OEJokiDf1N9Dt43Fhyo3V8hg
m/jPlI5TRIwytmBbvnRIh21fOOowAGD/baTwK5E2m+8miGzTVZFUV6pfT+1/DgDEk9pdoUke65S13EhvrnYgjpHeMGzvu09tb8Ey
JJMxR3eKC1JCscabMZWeqtEvf3j8rnetvany4LdeNfvJ/U59cTgi1Vf0bRuf+vlhPiuvclvrF/htsKww+9frXjkbAGg2gmRpub1P
siwlAJClhCQOUR1iCtGQktG0NFw0wSWMP1KgAJAYO6sGaSO82MRwVJGZI4qjLWr47jBWw8e0EIoZ9qDh7CO/ftgZtmuwMacMYw7a
ULadfbf/ovmA/bbrH/DtG26QmOPvAC8e8MFl7aFXlzZ0WABAojRaqPza1tULKRXNyua00a0cO+boWzJH5ohVdMyR0nFc3uDMwbBD
Yo7RNOkkaTtbrEP2z0i0Ee7T8Qjg6AKHvTzgmcshEERq4BjHcI2MUmJ/Vajq9or3SOnZR35dyxxIQL/MbIYUqf3l+NWn+ltivo09
T91RccAN1wMA0XxdxxyxVi1pJ0n8x+Q3rfvDbWyruJbywpLnK525alhOpXqmz718ZqT4fjukEWlWdqx3gdPGnttvd+mNN0JW+Sgl
lsghMYe4b2COUqljjKFGbbTh/zLOmvp+41qv1suL6wywyTDbLmRfmgTMZ8prAHCwomGOBDQr85YwB6UAcNaRp2gVjgJwIGAmgEaB
OQoRnRUAhyC3AAD84fGcV+Vda2/K2wzRn+Hvux4gMkcLM27ZaxI2NqmTkNE0i0Ibey57mUYv9co0SqtvAxFxREr9EuVFWGH2r952
xXmIyZ7bb9etyetv6A1nykUO5lUBAA+FIxZzQD7Jlah5JPnWLkaP9pkDF7cnJ4eT1Y9KG6zSFjtdrZM/xbCiSuuBg61EHwYcVdCG
D3DYMYfJOSIwB79lzhw2wBEQ7GIFHCJziLRhBg4lc9RDG3FJwrb/LQCH91PZ07iWSpE5SoEjLnMw2nAFjrmquQaBwAEVL/ERF0ei
AwejDQBATPoKB3QXaUsh65DUEjgGnTmguVRgVSfeqAI4PEI3TMCxwtQPFAwLkUxI/0lTd6pQ/8n2PJYJzmUwqoYw9MzhcsLSNtFr
XmbywN5d9A+jmUV/W43AmK/wfbfbnnlScnVV9tMScwwiSfgBR+AjcRI5zNnNo4sckrzhDRzhtFEDc3i3RmULjKjzrTD7V+tefQEA
ZJQCAKHdzkswKqnYbSa4tGc5RggVeyZhFS6pFyUIAAhLqgMOKYaDG1dzPKmTS6WKII8Q/0VK6c5b73TNzdc6fUvEjlGaWLwAi4Vf
ND4mutT6ytXVXjHoOYVf+MZq4DI4PVCdgp2UMYdb+fm5537skENquyfLGNI2k4QlbYxbbhK8upAxR+Ntd2mySm0rqlS0Nr1LX9EM
czQYOMJpo2+QEAhVjnQyxhwpHeHMoTu4aOXAOG0yPJhDFzdqznouRY8Wg0lzF9lLERaFPAJRw7uW1LRBbX40Dg8YFI7KgGPZmLHi
Fj3K9RWzyNFbs80wUbaiOAyJNuIyRwa0VOR469UX2DDH4E5r7CRE3E/TEED0aQPPLF1UFDl4qSJ01Bwu6r5sGwaqFdi65dNN7dk8
p6b0XZBogyBmBUvG5A21PIBLUzpi3xuaJxXEZQ6CiWhcDVNni8xRqnyIyUlrntsSBTVcaGNxnXfXKZiu/j+LDhRjXst+WyudMoFK
k0mVy6U6s0t5wIe47LvLyUltFCUwR6GWMvYgaO9RISA1LDnbb3Ju7fhjhxxiSRsI/VVtc5WMznOaCMC6V1/wNyNzxKKN+ok4SUjx
ExfmcL7kuXScMnTUIHK8sOT5y9c+NIpX5fK1DzU7U3TX7FUbtM2Pvlgm9jwmi/QeE2onjSgRCgFmcdoQ5AeCKE1OKXaYhPbriMsb
SJYiAM36/OE0n7Y6ncPsUtl56+50sGtuvomldMwPACrwoXBYQR+Fo5jUi31SCiLSmrEdTHtCS2JJG4n+gp3EjwSpTuTAFad+UPcy
cmv3wGmnfOjor1kCh80ETZaosrwfYD/nBRxi6GLhZ0hs4HAPCuE0qhM8qDmAg4AQlEEtPCkUsop6WrXcgsSvr2eV/Ldd9q8uP0f0
WjBwgwgZ45abVDxgyasL+2+14iRWF7vnhy5iO95zVSAfPRodOJS04T4/ZV/Lt8ve6i9qYibUxHxMqJk5/DSbFUTagFzEhvhJpuln
CO3zBIcMJEtF4PDGjigBpKLCoWMOThucOYDFlhaWsI8GGbmqCRUPbj/ua0yU2vzEkz10DiNqOGgbfdoIjuEgfcVBkyv5gdNO4f/V
owYRhAu02SKmaS6mRRcnZ/7h8bukFOws33Y367Zt4+4Q7AAkms3jooUE6sWs6tjPH6+x5aRPeCBkQ6/CzhrzsyMm6j+VtBbDBgCw
7tUXrDD7VyvM/lV01KiCNpTqBWcIvi15dSHbGGewTTwgf5mN5S5nIkdceaPeYlWBzOpLtn8QCy2ghuhJQUzk6Arhn6zTVNgtBJqN
sK37FYIUxhVPRWGcuAGA9ElxW0o91/CSUneb03gXnSasb03puDRfZ6NpUrrV/1hvP+5rfP+O420X7BzNEr6VYoTlJrxYI4AjOsIQ
txJZwjBsZdoG+2/bZcploxgnJxMPR0YJbUTuHLMyQkfOHG+7+qLozBG9MFCw8YwUj8l/UglkKD0USmlBFCHCWaHUmWIpb8SDD7kw
XWFRu/PLoeNhDDX6tKEz7RbrYmQ2v50V5+KPM8xVAYC7jj/KuzYymton7U6N8lAKlG1RHpNaI6H+y6SJtOHKHBXj7VJ7PUPRUFec
+kFlq1bq5BqXCnEFDrTsWK1dKpIbUko/9e61N8/VmFcoBsFap25jlumMdH/ecpnxFieteOY+D0655gZMwsCJ9qSjR3fZN9y90h4e
ThIybrlJTNuIeHVRvCqQnyV79L++43cxp622o5k2oEJ/iq0cwEWpsNBdz2ITw6EUMAxFChEVaYNiKehrfSsSo2SUyvNWiJSuaQkj
DwNtbHri6QAwgp41L6YcBWMYB/eqfPfmm80sUjqB1ux5CfeqfHGr/luz/bprdS918sxkwVy2f/3fnuAH6ObKLrH2DqV+660UgCN1
WcyrqbRr9nnBffrid629KWcOiTaquRvavc54HRclRGQOSSRgNhuBlDCHMFHWfnE4R3D0ETmccuS/7eqLHgWAgFVXWqW+Md9Kmma1
XZcydFQ3XSXuLNlA2qiy56FpmiWhE4X8y6LIK6T8CgCk6a+OJhyVzFGcFksQM6A5FlHNiUVYUmSOTU88/a7jj2K0EVIkzjBgB4vb
sEEKkUKUR5odKxqIcSjfveU7PRNOt31bV89IFszlz6U0IUdG0w4pDd3oXRsmafAab6nj0qFNKRzW9obYJf7ShigqPvdVOFDbfjhw
dB97ZJFDSRXs1qoVOSqQN+zbQPGZPrrLvq7Y0U5HX5KQNI0Mf1zhsBc5DDoHlzo8RA4mbxjmpOimwhrkjXgKh5920HCh7qghOVOo
nZZg0jkEpOCH5ViEoCRy6HQOuaVhTOYrX1cW0MOTUqp/qIHDYo6YyopT6PlQOAiWxo1yZ9PnTz/+5iNOqUrkEBSO1H2hclxx6oeU
BgYdjQS6WXG0FTMQ7fGieJ0ebOHjOiH5qus9BpoF8WNR4aCQIaI4f9gWOJB4MkftwFH6cC09LMora2pWgnRFSYLRgQOMXpXamCMi
bUB8f8qg8gfV08a611yk6jpK7oVa2/g+WyDquKSYutS1uDKHSBXKqA4b7HDmAK8WUmSOVK/k9aSabrO/4/hjGXBsesJpwq3Jk1eX
CJW39Rnd4A9L5gBf30rqldaMtOmtorYfRi1/eOxHbIt2H3xxExIU20x16g62omcMTPCqlm0sYlRtIkl1tAHNzEqoe76JKAyYLToY
U28tTVZZmqwiBmSU0gb7SlzaGKuPKWx85k8bKdDMfWyaUaqED+DhpQFrz7rOWykNHS09IErQ6E8e+q6FOR8nbcqrLcbDZrSz6Qmn
Xf+3Jwy0sSTL0QYA3HzkKVXTRpqNpr5JVHGlqR8uygnoDigRFA7BhvHXAXuf5c1b2W+hQuFAqkh388hjPxQ/fM86n/FeaUXCC0ne
IAGDK55mo6twCGgjtk8bOMns/T3lMlIErrUZZ1DVyOlvO8vuFZvrqVfhaMB6mUUOP52Dl+OeOkv3p5PWOLz06060Ubu8MUiCx6zZ
vwKA815/EQAuvemWIm3wXoJKnR7NslhjTANeWEsdJN8bJe5rwkn5Ri2lDqVXxVXzuPOhrvK32YY7GiQQnVdlqT7SQqQK+7VU+uSh
fzJ7bLcT27nshmu9tY0QtYO06kWi2N3KxtBlfQHNgGa0ufTqRWdKFjOiVKCJPlCoH2UGWYbAt7YV7xHGutdctO41fanD8s7qoo3m
x8qu8oBNivGT1ji8CBbKD/3O36i8MTCCx6zZv2KNHwAuu+FmpZ7BOUMaB47W0yVaSx0S/aQpcf+pcqmjeIyy2+Gah6XywTiD04aV
kJMlfDNes5tbX9Y5sIQ2pP06S6ehN7mqIaJBKaSIGMVBw218/sdoljKRwxC6kbkgXjE+HFuzQk3E6zAvp8QGbVQzZlr3mov+FjB7
ZWyoGmK59IF9ucjxfDpa1DkMyc7Ny6w4iRn2tFHqTGlI3pAeaFvUjlmCG+XSm25hIYX8BRHhg1LKugtEZPzBjGhGkUTxyRI0gUUx
vameOUi8odh6ux7Adv581ewilxAX9dpGAjHQBqecjFaYNGxJ5jwYz6svoRNVXH0ruNLUDysCM7HE5aH6BK37W+NBwk+TvofF8rxS
YDYW9Bwh7gm666498r9dr8p73vQZ9TwUpObKQcdko0gzioTt9BqlwoeZ9YSLfroGZU+Rmd5XWk0QTET0YbXncT5e7X/deS8AmFMH
dgxGejtvxworNtgRRThpqzPFo1ROJMyN8vZrv616xzMAIFSWMMXhStpvwWkLq88QNPr504+67ajTe5CTGKw7p41ut3D1t7yvRzcE
Ck8UltGq6n+Ujprbo6RqRPGqpAbhXmWYoiocUXpjmpti6uQWKT04yz8Httbre970GecrzNteafkYLAvIov0QE4I0y5ACQpZ1cYlz
hogdY77kH7sDbQDA279zCQD8FaBi7BgI2kDJciuZw7yoG6OEQOwo9aGU0kYLBQZjtVd1kV3U+M4lJrmBQpE5uESaIVtxqb3Vx4JG
i9jx+dOPEpnDsCRs3FKak6MlkKGmDU257IZrpRiO4Fpyo42oCoeDubDNMYquebW92mI+4tpC4VCcItGLGagaDaWivaTSmCMz1MqY
VThcG1H/W/kkKH/dca/KmKO1wIEqkaM/vPPTObzVDptwDRvauPSB/RrRElolcsya/ascahReZx5RzvUMQ6gWpS1VOAxSh6hw6HSO
6ApH3FKTquHVGD3nxJoHwnqTFAQcuX8OLHDkscMdOBAdFhzp5/10Bg6iW4nXDByafqqFtOHUjrpfRIUw8tcdq/CwtJA2Si7Jhjks
saMUPuxjQg3pRC1oo+XkEfOStMIGpUXakKQOzhy00FAGkTk0PXZiYA4ew1GDIrLF3Tfc/vHtagaOEkmjKeDISp6dCjj0XX6dwIF+
y4aFNS911q9S4OjuEDNkKA2tvbzhBBzUMMZpN3DYNCWdvFEldrQEONwuIzpzBJZ4tNFO+IhzGSU+FNoPWqcqdODMQXXthrYaOPyY
w2DUDZEf4Tiyxd03sJ0ic1QkbNh4T+wbYzTgyKweWbwYDlsnfMUdN02haqTV3SbN+sxBMxt7STVDjX222YrtXCxMsqfWseUDk7E5
tCmZbpQHdsRgjjbQRug16OI5oCyko2baCKgc2oJnFHoNsg9F+5Jo2wML3aCFPmGA1vPWhXT4EQM3/NLBYg4Pe/KQMOL7m2z9uXtu
/v4mW9dQLbaoUf+rkFkmzkdcebmP9MbPVj2bKQEXAnol9vji2d1srNcd9nVu1MUXyvm06PMVP3+KeYoKqshDmqIilb22/oL4z0s4
cyCa9QnkE7EEspGZhkbodiyn1VEIVJsSq0ZYttrOX3bcXSN1tL8HjrKKbM6TbdA5qpM6zKuySbThLm8MKHVTpbDxn9+53L5z161U
QL2cJuqUHnxqa/W6COn1GAkude0ZJA6oJ7bUhkjqRhD3ht8XOXT5Xh0TzxvmypLY71BGHedVcNoAgB3O/mo177KxSw9J8EOpWXig
SKTNACKhDb2i9GIq2tj63hsrf28hzVT9phy5XAbX//mdy//zO5fPmv2rWbmE6MsEbRTtt1lLmEvHxV2ytfSE1dDGgD1f1jhZQ3Ua
Shaj+CmkBtrY+p7rTJ2VKm1Gn0KqN+GZHSfZWHRlsvAxU0bpKNuiYTYlUWijNOt5VOCgfewIPhX1lze6J8icrtm300CgGUXKt/If
9IxNKZE3aI2vFqMNM3MEyhu8I80gfeh/v2foYbu9sAV2vOPaK3rY0XJrFC3HZZI4MwenhBDysDxDZbQRuRqre9BuqJFlZv42CxuM
NkqZo4gdLLdYTfKANXNYShpjjDnUnBFgy9KMgmEhmzxtXHvxqX7CRv98ri4VKCb70pgKS1AQFQ7IeVW6eTUsz7PvdttfdMP1BTNN
HHonvykq/X2S/x5KvQCxdmdwr0qpP6WPOOrOKL5LhSscN2+8bVW0IbSih//3+2xnwzd9oXy5OFL+uAnFP+30JQCYc8CHxqqqIQJH
Kjx/J/eKVEq9LU6AUjFqRB9YxC+zZj8ANg4U/dudt9NW3v2t77nu5k12sGqISvcK1pcVKG7cKJQ5YiK6YNo8J0VGjbJGoKSNnfY5
xo82qgGO/Mc2uKCI4XAEjn23257tXHRjgTksBRIn4AiYplGOHZTaKxwG4FDQRjzgKOvdA97ewgU+/L/fX/9NnwOAxDLGeSCxo5Kx
uAQcgcwRq9ROG+3CjrioAb1IDhp7smuROeoEDkvmsAcO0CfwKB4WMoGlVuDwiNiwFKtUlX/txaeG0AYDjo0Kpi3CZBODtGC7rHnp
dFOlwoEukCH/oh44DHXi4iLRJSFVh3SIhJFbJJbqsAPL1mejYbEjStqIoGfkf0PFB0TRfsw1L8/1Vs2/zbJGsaNywb8IHEXmqBM7
it6cGmmjefhgqLHed6/SvJupwwXSDPRBo6q79bSC0nJOPJGg7HkJs7JYUPUpZkTVsXRUt4yEFi092i2BhiRyS6gjr6jX6vBpXL+Y
ikhGM3N/NyoDB8ZLp6FjDrRO/OVn1N2mqPR/x2cVFY8rRDuNAWmWUdqXnuyAo5Q5Bhc4eCRH17diU+Foog1X7Jg4ffKilxYMCmoA
wMTpk9jOopcWFv9aM3a0CTUawA4zaiiYw+K6XMO2QiQQbpTFzMVxmUPCDq6m2GMHxdHCCcubdAhw1B8g0grU0ADHaJltaQY4rJgj
BDhcU5SiNXB4YAc38EjYvuVKb+KSs0T6xRDgEDsdd/dK5cBRRhucOYAAWi7DiCXAIWKHjjkmTp/cM97hzFErbTgxRxXYoYxRbQdt
1MQcs2Y/UIoayhc/lrwRkTmKSyVUJHVI7psidhSZAwktEkApc3gARyOBqH6oIdHG/b//3kfe/YVGaCMUOGxUBP3Z3GHFOc25Y7eu
lNzL4hUspZS7zzrt44cf7dg32PpTnPrPYlbjzAU71AEc7s5O1/V1i8DBmTVKtBfthX38+Yu76qSOYIWjvhkTEm1w5lBewR4fUi85
EUgeurkwl6lQox0hnfGvQhI2MAuNgRBNnQdw9FP1YImSYS67b7vV5TcKOQmpT4QpaiZHdK1GAbw6FrFZRZHDzBx+8kbbZr5YssjP
f9d9ZKHM4RjKw1kEYbTT0GtN0bX/ZVKBw6olZbEXEQaqBACyMii598zTfZhDNw+W35Hyr1X23LFoI0bNo/Tyh2AHFToyZhv+DFDE
Dj/a6GFKHeEa9geInTkjgCJ2iMRgCR/mCbeX6VUNbAV5xFzxVelDoYR4M0cGVMpfjICuzEExYdghLbnS/xUsZ44iXiCi4kNKzMxB
MVMyB6VUOVIdzTIb5lBSiI45aIYezCGmKB0I1GDlY+/d6ue/u6Vm2pC/zRQO6QFjrPwcqF97xVLhQBL3GkIUDnO1GBJs3HPm1zc5
wjanmRxAqkv0HQk47KM6CAl6FhjmecnFcGjwghhWMxZ7VUEEJtqZVvjHHXYGn3hSLCoNSo9GzQrH63bXoBM8vMtlLt6TVuYHdbso
hhrvvO4anRiZCSckPbnbgA6Z4QJ6Ly/1qjmkqVLqKDXBksLBKUSyI/0IU42VIo59QqeaBhI9bpRmqNRaakaNLCOaBh2DlqzJI0tJ
D2czXHm5jYo4iRETggknrxU4KnOpeCYiQ4I0M2f9UqCG7l50jpWxCxz552I6lcgQ5iaXEVQDh1DhjtiBRdtfM22wK5iQZ47X3a8h
kDwu843SGFzm6KNG6XuqXnCROqBGHjggwMPiwRw64OCCR/FPSuZoCXBEZ45K9Q97VaMIHDHnTjsCR4YZ6BZvo5Bh7Kznju+3yedi
/quPGwWdri3zII8qcplrb2TQV28LfNuBmqQLoyJSbD/v+u53AeAPvX8ayUNxttpoAwt6BmeO172uQSQGS/i4LEYoKLax/ZouinEG
byr5xaY0jlHG7nr3SlZLHVBMmHslc+kA3/OWTddZ4+3vecuCR/5xl2YMk1M7ujuUFLEjg5RAAsNSAW1UJWyElY7BrMZhDtulP0uo
woHfPX5Rv5aizSqLSt3CkjC0hxmCQ0vjRsc0dqBduAbrspPe08sIEmlumFKwkZyAvYkwXVvSI4/2ZCk1NM7XX1pIEshidDKX1TKp
hPbuCAek8TLU4G2DtxmKaTlzKB4lgnLhb+PAHGKMZIohHbpgjve8ZVNxX8ccoHGyYAE7hsxRA2o0SxuZ8Lg75qF848wBNFV6VYoi
R45IKHWcGaueE0uNhluYjJpCwWVgs2aKCUp4P1Wsuu6Ioe4+mVonJanSvrr9Kuu+kSTQC93oYgdRMiKCsLCActrtu6+/HgB+rxA8
sN56GIso2faro5KkwRqDqiElAMCwAzPWsjQ6hyBypJA1e4cSdhSZQ6QNG+YAzQQWKZ5UxxzF6NFRwCq8KtFjONoTVVohbVBi9qoo
J8riKtM+JqUiL7xnxO51RIu+xDJ+k4R0RWibpj3RUYCtRS1c5z5f2JLtXPy9W2VLVlEvqAv7cB1XxrAGBIkpt4d9xRagjWRofyUG
CYRYeOI4Z6AEJSqC/P122wLAnAM+3E6rHEvhaK6jbJuk8UsAePcNqmUL828i7ZFEX+2wiCEV3uM0ch1Rq6gR+YWluMc2n+cfrLPG
29nO9CnjX5q/mO0/9tRf+QGX9tZ+kix4kV2KTpxAo28GkehIYVHfhYV8Kw4jTUd7q3eRpVbCgxDhUQWRpFTu+K2AIypz+AKHS0cr
X23JF/XYYWMXhUvltKFkjirIQyGQcFHEnjziAkf+DWsbcGixo0Ab+YdMim0yAcK/9fC2W/UEjwrJw6PpVAccE6ZPer2u8JTGsYNx
BgCszyMlKVUIEjSjymhQDXMYAjXqAQ5g3g3rTum9/++TbOcLW2z4vdsf6jb+/77LUjIBVaJ0MW/YWGIOCTiqpg1X4JDiSWsDjo4M
ClTTLCMI6NZTVHI5r0hAf2tVLWrmoIhAadldb7DTXt237ppLo7MF4wnK/AHC5XJKqlOBRa8bKJIHUmKNOKrEH8G0IXb0XfKwmbyd
TwOT5KGW26GHA7CjivbtRBsTVJNpoxwfiCaoN6/2leZnbRhqrJ+fkcHbQJ85aKZrPDkVAREzoEhLY0IRE1vmsAx40UR7dL0bdp3V
7/77p5w5WHnkH3eVDkZzKUqldw0RrR8M44nRfA1beljqVzikX6zUAc5Rw2EoQjLdmxQrD3oirPHKOdw28Rd3xfmTR2AmLu+vl4d9
pjqdA/vzyBWn2GDnffomZ+c9YeGcitSLVHXF0aa91BChhzW97eiY/isDKqkyCtoQMzfTDAAS7OiaIrNMD/f+aUkejcQuuOJF3N+y
QRCqrxzeZql1BToFUiskjUJTA0oTIKm0jCdByKjcooQwUkoAKBDAmMxhbQPDI0xF5jBHbxRuBymlykhSy+IdwFE/bdRZzLSxx3Y7
XXbDtbanyiqvqE6r61KxNIl7/Knl4UgVGodLufiWW/bZqiutf/uW2xqoLm+KxuCR4GAWmTaK/pTC2i5d2gB1lhRGPBvc1H36v7XA
jjppo07IsL8SHXwUEQE11UWtK7OUrhlq8CfIHmjO8OffsgQ7pcyhhBVLgKb1xB4itXes/O6/f/rOpyY70UasMur+urSENuoMI8Vs
xDKMoz/0ykg901g6jo1Nm3e2XEwIc8r0V2AvV9U9fyB8LH7xLbcYr8t2/E0hxdiW6OH//X530Pamz1UBH4gEBqoQzeynfhsz0Iaq
VRf1lQ1v/gEAPKQRPOpBjfZAhh98iFnPaRk62AgeSqmDSxrskZkMfwEXdMwhOlOKc2UJtUq2EZk5DCKHkxkIHRlF8dHb/VaGY17k
CCm6bKRVAQehhDe2iEvF+qMGknwQK9pyhh328F5Cix3E8v6Th6+5dP2d9+ya82sujZlJE5LSd5+lLtXWc77OH/6f20TyKGGOwkNG
K34qk4jZfNOoXIK+S6gotQ00plKVacPYqkX84jbsIQE7qu5u288Z5svmCdOw90JLhEGDsYMKqCFxBnt8YhLecuaALGfLCebSCGVZ
CHOU2W8XIim8gH6DLKq/KtRcTxTI6JR30Gmxnze7kjokTSF+dvNCk+tEDx1NU03yQqPIoYQMhKQGkaN6lwq6L9KGCdMz/LOABMRt
9EMxLX68GCtaZxFTfVSayZT2J3E0vbpWBdqG1TL3UjddXA0g3/8yWyWpPpLgMbeCKS0DyhnFIi1DQ/UvOhj/pGsyM42ShjLfv4E5
utGjZUES3sxR1jYTOtCznyOXJB9b7/F9TIHynIHpALqZGW2cduQZ79t6nXXWePvRZxzZkgvrZJhxkSP+sMsPaWkWIauUFXOYGiV2
lwBA44+kmuF+A/ARxBzmRWhjkUcL3C7etMGnJCQFFEX1QjxEabTed8uP2P5v4mHHmOGMUvLw6AYk7GCowZ+C0meBSMrXGEIEgNTR
31ERcwQCi2sw6eU3fb8Zc+UwBPXvkEXaACFbsXhA+1+c0448Q9xvCXPgKtM+RnhuRVJiojfc45CHLjvXarAZQAwIyCZnR8hzip5N
U5ytZRk92ixzlNIG96qo/Sm6e9RPDupreXbhL0hJKHAo0me41bmZNtQulfxXxPQbTrShu9TfbPVpCNA8xjBq6IoHefAQDRE1Ci09
tdE5iofJzKH8Vj4/R445ALJgeTJU4XC/AEPSMKwsOtIaONJS4OiQ1MwQSfmAlZZVKqrGbBV4VQpt9NSjT+m29q3X+c3Nj7F9zhzV
riKrKrz546rLbSL2x2baYDsPXXZuiSUP0yfaBhxO2BGRPEpXl3UCDpkhgh8ZcRTEnIDjohNOZDv7nnC8+JNA/YHDmTaUyb6gJFBU
J2zYXKE9fCyDnOGKHSJkcL+J+UEogyGK2CEfpkkCVidzDIHDCTgk2vADjlLsqBk4dt9+W/7hFw/7bN8C9i7wu2f3vYeXXPfdtgOH
qHCUoEAgcCDxPom8oIlFcLI6Q1fZr9NavANE8yvaHKMOHYZTJK9NNZqbhEN1cdqQmCOfAs0NhtAYrqTNJWpsEnFpAwDIuBG+/+st
/kuJHUPUKMUOKQ6UO01sHoQncxRewFIEKeYklRCk+EZbel4ws6IH7dlsV53UXgy3s3JeUcGe2Y/KEhBjZTBRXnZCINVediex6Oto
/Eygo+4MqcSRO88+h+1sdtihVgoHwKlHnVxUOI457Wu9aowDFvaA4pz4S9A2BqlghnQZmRDllM4cIs+CK6GNVlSOkTYU3VwE2rBH
DewgktzL+IHbfwIAvxY+WXDcfw0JQyoswmPRSwtFPUPIokFEOLDBDkXiDVVIhyLyI/8C5vKQalqdxByly8zapAtrVWHkwTvgeuZB
mOGj7b04lWeycNpg+0rmKJZjTvsa96pItNFsaV3ir36v7bvGrL9NcuBQAst8aS1kkODg5zppAzssT4D6TWTY8cnvnQIAJ5z0Exjy
R69MFmpjMsB+66/z8GFnSDWvnCtEaVr6aIo8UQVzxB9FxHmxrWJIKaJO5CiuOgvB66SYRI6kpCMaTamVyCGUT5922I+OPnugXxCR
OVpCG+DqUumBKil/T8KBw+s8RaWuVOHoulRaCRwOLhVOaU7FUuQouFScacOxxrhXZb+TTgoFDkTQz0bpyxuadVKq1jYg70mRCkMN
ZTnh6l8uU/wxOc9b+62/jvKwInZ4PyObMFIH34pFMCnEcKxYulRyp6KZ/IZaR3WYJ6xl8gKOztP6JJdK8cM+cDBhQ6NwlDCH4FL5
9GmHsZ1A5hDDO5TxHJouWatwgMqronSp8Gaz+w7bXX7dDYULi6YzWUpWnjEcAwccDjEcQ+BoE3Dwx+mf2iu/MJt2Gdi20oYBNZYR
/rAkjFLsECUNJlSIj8w1jDQuc5SsLlsncEjvqWMYqQ47woFDxAsFcCjljQJwlCsc+RiOKAqHFE8azhz2MRxJkrE1VloNHPZBeT7A
gZZr3NuCi7rJYpxrbonThDheBmapD+1lJUY/GkC4PpOwBpnASImqAapZrwG04eRG6f1+J5w2xgZ/hBCGvdTBn5p9MKmEFBFiSJ3m
sNiNIkQQsWcOE8REyiWonM8S6GFxAo4cbfAZoSTG3RlDTUcjRZIw/kDa0fyK6Wd2337bInBkAejgByWeQaO1FmvDKcoYSBGW5eKl
LdGEYBvCrIwLen7pC5tf8b07GqxJZpZ22OJD193+AAQHbehoIxw1usCxS256ixT/IZXacGSy8TIMhIELXi9vxpMniP9c/+wjGXZw
quBSh0QMpVEdUrhGSeJz3n4M8RwxFm6NObBRhqO24CKVkSKJS+SsVfQGoxAS+WY7JBpzMOxQMkeHkNGsvUGyEsfUpXDY55Owt52q
yQX+wDEmFA5VhdjEfxVsp8Af9SkcqnXjeJt0BQ6CpDxuQ6dw6GmD/fP6H/66zbQRKIeYi0QnZoawR4oQ1DCTx8OHnt73rBkDOwLd
K4E6h1bkcFc4GhQ5cssf6kUOncIhEgbtRl9RN3lDVDgS0l/RXsx2RTIoJr/yAA6LybThzCF5WJylDoVXzgoOItJG7S4VV+Aw04Z+
ka0hcHjAh+FmMc2aAY5eg/UDDlZvInAwyGB9OiYdhdNaDxyiHdphiw9504YBOJpCjXA6OezTHyj9ysLnn/dsESraWPDaayYRZepU
JXyI2CE9tYghHcWcYLIprIw5KgEOd+bIrZErLl+XP7+NSyUUOBICAF3gsFkTtRrgCGcOs0tFCRxJkgEP72gncCBJotiQTJ0Gm1hX
LjMYxhVMMHYS8cLPkdgGNTrB6OiBhbaUNh0UI5jM14ZCe/EGDqO7RAccYu9vAA7ltBQlcOQunmZgXHE+MGd5kTN0c18HiDZYmT/X
rWOqEziU5MGw4zeHnpoID8ugdhieqXMYaQzmQOkbykR8vS/uunU3X+2VN//QAziktymLkTY0fNFHbb4vXUkzwAScggYqA46KlA+z
ENKviVHbQXgK6RlHn8b2jzzt6Fi0kWsJqy3/SbARFezooUxfKLdSJLeISRhY2N2REgWSeunByo7aDU2K39KNXYjtFJV+C/KnCgzK
+P6lL2y+5VvWuvUfT1x1612OHVWHyIHyprVRLDI0EPORooaR/9lKgkOXNeCwpI0idvSljsPOKPKiR/CvkE8sszySwUdpAKmIHfIs
WT3HdGnjC5uJ/7QXBQ2KiGW2sd233uLym2+PGPZBMAEAgmma0qQYipGhSSfpZf/oZFhKEh1IAGC0YCA7Qpc1Gj76z9NJfcCR2lor
np+UlaNO/1opbRvKe/c46HeXfdOZAKKWqmJbKFK2OdEGRTIGUngRQLa5gkuGlG0OKgXq5wFh/rB45Utf2Lzfn265aRiD6uekuNCG
WcmwLMsIbfg/q2DaYF9h38IFr7Nt/bOPFJdbY30opRnb+If2fWt5q8i3q8LUa2LUBpKBaBW7b70F/29E2ujWmC7wM0NQzTXtiB/a
0UZp6UDSaWh5ThxDybLbZG6RAjrULIcMWWBEtFkJpWbUoATNW6WKSIlY4vrjaEEVkbBDpA1n5kg6LaGN9sSHLlO0IWEHJ4/3n/SV
lKapkPJcKVc0yByiB1DNHHbyLYFqOxZeLr/5dv7fei0YNfypY9RmPBiCfcXhW3S0v0mnIt0tnv3stL8DieZSoZbtX4caqiOKLhVa
ugZ6GUJZckZ0l4oNUmBGq+gvBH2Jlnco1B1HaNkx1M2lIkLGlm9Zi+2MJLg07V7crf94gh+gdbL0aKPrUjGszYboShvq8A474BhQ
1PAGDj9/igQcIbRRLNzP8uBx30jkSA7Zw2Ifz1HuW8lyVsc+mMPJscK9Kld9706ItOSbwxoukVwqXOEgynvXLRDXUzhG7YBD/KfS
aaJjC1sPS4xpLCxZnd0gXPFz9i6VDOjpR3V7p6I/BWK4VOIAhwVtlKOGdJwygMMAHKUJQ50oIel3CsqXoRLgMJBHXAQpDfvIwUck
5vGL4eDwwWI4SiBDI2+QDAFNK7TpwjntacPAHGOGNpyB47UUABYunNOsvFHOHPk4HvaILR+6E3N4A4eWObxmzI5t4GD+lC5w9A/L
7GGiHBGc4jmCmaNO4Cg5vzVw/Oc2X3rbBis/+tvn/nLTFRYcUIe24uNAUf5p76233nvrrffaZisdZ3g4UNLe1kgxOFkyoOLm+TIb
Yz5y2kbTedSKUW9XfO+OrLRTMzpTikARhTYAgI6ansig08ZYKtzD8v6TvpJCltJUNN6UpmJIh7F5lKzYYmhpZseKtIjxoARzRC+Z
3Y3vstXnlOQRjRt6X3H+FnaWtUf2n9t8SbnvABwECN/c5Y0S1EBI+EaxuxUFDHkDgkD23nprfkyROWw4gyBx3UoDMqKEaNicNiXA
Nz/s8JNMxEdmuUVhjstvu7N740hTJYAmHYIjJMP+VuiwEiBsKw33cZ28QMaNIOlI25jRNmoL4KgZO95/0le6eoPX7E175kBMkHS6
rQ4REBNM+q3RgjmkTTyV2Dfq3nTDRgmh+vxGyq/oxuOmzZc52NaNEi3IG4w2dtnqc0hHUqWBz4h6AwCAYw49xvJKeAyHWyQHdvqb
ZoRU2ETNyLaLRtrhWyUqASbittcOX2SbjjaKn+AbuUvF9DvGUZ21P4WoLASFxHq0yX+xf9BeW39B/NNlN99qf660BxyxZIm4TzfR
zSHPRiM3o94jsE/8grUHbH/pC5uXelLYKNB2qZReCxENxrEH7HPy7It1lkM2LXkHisEvMwa0DWfaeK17fDtdKlKZPHXqg8d9A/LT
pKV4Dqe5soXPy/ODqdd4y3tX5ZSddhI3tdGSsww06564wYH5DFTp2shn/ii8d0QnNQn+lF22+tx3b/pBCS6oumhOG6eec6r3XTvI
HtXnCttl262vvvFm4VTW5yoDbpF89tx+O76/zhpvv/nF57r7b5ncPdn678GHH2H7j/1jQe9ZB1pZayNrQxsRScwMGdFLdNowVmVH
hx0e6FD8OoUBHsgi8cfHYw/YR2IOe9owlHDaeHK/a3V/WvNbO7WRNnolCm3UI3Wsd/iefz7z2ykCUEi6S66kiAlfXdZypbfYLzuK
zIGAOSbABGictzUjSLIBnn559S3f7xjF2o6miz71nFOPOfSYENpgysdo1G7Tex2WXbbdusgcVZfHnvrrI9d3l4hbvPUubOdt8Mij
v+1SCI/kCFI4LGemEA1fK2mjVOGghSO4yHHJzd8zyBWp9o32MVE1EEZigYMpjCaZSXiwoQeDXKH7emsVDld5Q6dwlDpTisARd+6r
ATLqhA9P1PANF21E3lBLHf3E5/7zVuKIHHmdw0PksFE4mDKBwcuANaVwgEXQRqfiTltmDimfOgtctU5O6i1y1K9wAMCl1/fXpH37
1rsAAAsaFWnDDjgMb5eFM8VV2DADB9X82YMzPICjVhkDckvGJBZrAaQwyhhFOcnFQB6l9FD87sABh442wHfR+VLg8KYND9SoDjt8
gCPAmVIpcJBX02y58narc6/YMIc5jL+UOWyAQ2aOZRk48uTROHBYMUf1wFE4TyXAAQB3nXg0mzko0gZnDuUsFXzj8p+y1RYU7ZgY
DTm1IQzJjqGGLUyxjcKREdN5xcWLUrkihVEPhcO5Nx9Y1bScC5MO8KwbUJLCPIQ2bEI3mqKN6MwxBoCDvKq4hVLy+PNZl0o6R3SR
A4yrrqRsRpqNyKH4JV8K0Rin8NgOA44Y+nZmEChQkTkoJuZQ94QiwNJGgCNv6VWVZr1iy2hKrUfNZsZDlblJAx8fVziKtAEUKKSR
U5vb04Z1T6M/m3rBUrRJKurBGbFSf7oSCd+q+xXlrdV/s5UXpTNFxe/U3QUuzn2NSBtP7ndtFNpgp1r+27c2QxuBzy12AAejjdHX
5ktb9swr2TOvKFmElfUO3xMA8tlIc0lIKY1dOeZJswDrvekDbEMYcy+s4XVzZJ3EcUG1bbfaop033kla/ZQZZyhpw/Q+VjASpc60
oc/3oJ5/NYY4wwAfdWJH3CTrTVRZR1+ZxrUqjHMazRGC5nRh9QsbYvnjnxZ4MwebARsSvdE22tAOIl+bb8IOmhWZozT3uVNUqXyw
vltb700fEPfHJHPstvVntGPr3ovJMiZkkRQXRhutYw5NNvR2MkcONSj7/zQycOjkjZqEDVXxztMVzcoSYtpaOHTQEMbgkYdTmq8Y
tEFHacS15qPTBmeOis5sU1z9KTra8PanlNJGKXasd8TeReYAi/VWgpjDqyUPi1BG7A+98Zbb+X9bhBqtLGXROXayTZO0gYaf0GWV
wSJnNFPI2O8LOHMMUuSHeWaKqd930TY0c2IHN99GHO/Ja5Ffxzrnp4y+Nh9eg87UKWJ4x3pH7P3nM78NSLr+OEQ2V9YGIzx9Log5
3x8SXbJweYrssHiVSmnje8cdzHa+cNJ5Y9pUKFSNYgAHiEGjaOOkIAgASInOMhXLmzfuroXxz3vv8Oj3hZ+oalqE8uIr9Wj4ME2W
NX45InbwSkucEs16ZHJURnoKyUPlxBsScCgnmKg/tAIOjhpFheMDl5zoUatzjr2u6gc36+Qd6mgfedqIonAEyhuWCoc8CMszBwAw
5uglA+0mi3NKCAYWq670D5CiR3tD3p0//3G2c81td/e6BbtI0uBwE3t4CmGg3bb+zJU3/1DnLSrNiWzoizqkAdng1uMOXCoEbJYz
Rz6elAeNdkivMWe6lmacG2WdqLQ0knT37bdlO5dff6OpKRtu0fpABHeNndOGtK+XPBIlatRMG55wELg5nb8hwaNYXSzFeGopbsWI
vDEtKmFBG+HyhrL40cawtLAwD4v4CfOtdOes9miAd7OWxthh1RUperSXD/ua2+5m25is9ne9eeN11nj7u968cWuvcNuttmBbM81S
TRvRlvyyp43cvuMYkgiYQs3CRqU2W73cBmJFqGEIU7AK2KwiRMPpnIbDKoYSXb3ZkgfvTC3hw9igDXlFEyCWL0ODtFGDvFHTr4Q5
UxrJLmouUlTHekfsDUJiLjZLxZU5XGpkGZqHwmiD77/zzR9rJ20o96MV4qFhN50SmlIAcLpuYWa5dqJIHbTBhq79Rd0QAZHGjpnS
cYZ5SmpKMmlr16vQEHloX4JS7HBlDi95ww/APUq4tvHOd0xm26Cai9falQs/xJ8iSR055jh8z67OkVtXNlpvYCDdZEyvOFpUNZTM
kQ1IwMqnTj2A7Wx50vn8wzEYw+FOGxRox4QawbTxz3vvKI3hQEhyi8dWg/aGS9XpGa0DCxvyMHxebxQIYw6tV1ViDjMW9OL13OQN
u249XN4Ipw1x/49/WgDLWIkrbxhSa/gxRwfyIR00SxESSgCAQnexFY/2E5FUBrGIM2DXWePtbOcdExfAFht234Wn+u/FVTf/aFDu
i9HGp0494MfHzA7hDCHrF4DanxKznaeQ7r79trnIjEK5/Pob+zEc193gbIJZKtvVZ2wudNNiyk79++DeKVO0WAYdEQJShbppLZqs
4RwyogeN0kSfzT1NS79lOKbuwsDFOqDVLarUXPLTX4kYDGWM3jCYAcv0kdALF5ViRQPljTnHXicJGxUBR4Vxoyp5wz5i1EwbrkGj
Im3YyxuLX839yvjlpkoHiGGk3UkrvWYWvqKsjjwoTRW5RwXuyb+VNHDGCsUUAHS9vlNa0lKro1M4vrDFht+7/aHui/DPnwMAAeTC
RkjQaP9RBkSPck+KeWILp43RWJP7SCbxhxVC9FtKebXsuv1WnCrcrIFlq6PdR9+OuZ29RF7eRtWWNjRehui+klMPPMyJKqTNfEzz
OopUgUbfTYqVCKFE/xYVY0V1Lna0z9ihmgc7DBRtmzPFtSx+9TWJNpQfir4VnpxDQw8WayVaRI92z1NXJIcPbcQrjC3Mn7Sh3HjL
7WwzH8ZoY4BKCvTy62/2oA0P0FS1dcxM8oZPa0Yb1Kg2bZfBIuY5wxw0miY0TagNbRSZw0kOMbBFi+BDrxtJzBEBO/S5RP3yI9k7
U6qjjVkn7yBKGoMnb4zd4sQcUgbSioopqcyAr04gEkY7aWOslrSHAtXRRq6duqEGJq7+lBLakNSfelGj8D4rUIMRBt9sVIqjLzwX
AI6+8NxS3SICzLWNPCykjl233LRCeUPTKZuHng6u9yz+hP4//mkB24bdn1hC/ClV6B8ic2SEAs1SmqY0BUp5BlJKs9JlVop/ldg3
d0DT01W08kbsmLA//vPnjz311yFtNEIb9dmHpAsRmJTHWLhZNUSCSNhiKLL7TVgMhSIhwqbBIhQ3A2qI8026W0b4Zv6K+q8pFjfF
zaapuB1z/tnSJx5BGE5fKfpllBRy0TFfjTfeStimxI6EYnHz/i2kCY5SK3nDroP2dqawGI6IzpSq5Yeqzv9aqvOnxArgCKGNwPkp
OqmDM8c7D9uH4Sf0QisYJfB2FTJRFjHhm5qnVWoKEoL9BS3d3jXMtP4UpKjcpD5ZvehV8WzCFeouVTqhzclLu5cOGWVbnca1Q5Bt
EU6VoLjF68NR2BJTl65VLNC8Sc/dWot2pw2tqiGgRmmIaLGppV5hJ8UQjSqWZlVafW8RgiYJCiX8ehhtRGQOTh6KCq9sqUMPeQNK
4kat84PFpo1BLdWHbjjJG37aRjF6w4k5WGaOwmIrnr6VNkRytK1kYyJx+2jsdSGcAkjt04wKskda3RPMu7HFNUOFzUwbLGdXblNi
BCIlCYMMP9Qo0kZRz1COtoEQqyOD2aLShosWxXyGfc44HQD2PfXrBrlCSbjSX4vHqA8oRl0kHVMohk7b6OXeIBnKtKGXN8RhokOS
R6O8MWAiRLujNwzyRp1LqIQwBxXdCj3HioeAcdvJB0JPElYeKVO1OIa01hLiVojYk/NNeukM76Cutxf7fAIlqZjCpVNzuf03l0fU
OfzVjozwzZo2ErZx54HTmE6zuQ8OC+oUrjnj0yUNy1hHqvSgVE0bjpF9pcKGVT7QuO9Y7aESnsKGRbYryV9ThAyRc51EtgIwj4rA
setnP7HOGm9/7Km/XnXrXfbM0aMLUtQc+ueOPRW2ameKVKLnA63QmaIvlv6U6mbDciaIqHDwIs6YZXNl/3T6RV2/cWGWrOUUWUYb
APD5Y88HwyxZIXjIPD9W+1tVLrZi1y+llr29iDWoV4zsUcPDmcJpY4v37d4etWPU60lRl4AbTWBHUMhORvWzVBzMoTVteGBRqbBR
ghqRaMNPwPj5Ly5gWzNjRwu1o/SOXJ15+hP1n9Sun/1Efz84dNQ0vLOjDZefqtyZMuvkHWIhQsRTDYuZUd5x1L6Q0a7V74kcnzju
SBY9aqN2MM5g/7V9pcR+2649D+i6spQ2Nu+accag0wbNssZpQxJPTNqGTt7QLH1CFagR7IAUaaM21PD2kiCiyBk//8UFgX6QQOww
n78m7Eg6kHSKhGHDHKZc5uIv5AnDbz0tg7xRWwkHhWpRY8ATb0Rkjr5jpddHs6znm5/wxRH8v08ef7R9O7ShjeLqxJoOEGFYojLH
QGsbbqa2YtoAg0slgiclb+rsXSpc3nB1o6QkixKc4WTUix/ee18u8cvGGx3gzvXUcP7yCqQkw0x3TmXpVNOYRUmDJzCePmX8S/MX
s/3HnvorP0DpZLFcid5yGXq/3BuNxIp6eFgqVzUsaKN+l4qfPwW8XCq8cN+K0rHy6RN3vuOE70I3LMMt96gh5lTrVYG8Y0Vl2xr3
p4CXS6V8pGHnVWlkefo20EawvBGHNrhLJQcciGgT02pDGyGrvLLGlxKX/OJhqoY9ZNgQQDhw+FcdNdVDpk+ywr5YaQJ1Dh8shqML
GT/4WUmFj1J1xFPZSvSoRhDP6I1mZ6YY4MMeMqY+/scINmP99+DDj1Rxjy/AdA/gaIQ2lMzx5zO/zdpKAgQQEROnSA7Vh5niMNWw
QQ7pcAWO5hBEMCB6zBLf2d5h4YGijSCIN3nUABwpMQUA6UyKpaZAs+71d/IGyR01YtOGTttonDbsxYaNNzqAM0edtMGQwsAc7E8G
7KBJUh1zXPWDn4mChw1t2I5y0PIJ+kdvNFtEqpC5IQZGONRGNbQBACvCSwIcWX9tKjz1jLPtCacNCXE6MIVmGSPjFDLmhaQ0QySU
pqXMgZhYBnxQamEmCULIkJou616ztpXRep5IFrgWj1Xv2lc4ysMMhdcGDcu8IZbAilP/QOqYimJaWS1ejIWIApl18nizaKE8oeVX
tLdcsc7RnaViQRvalBtl8gaU+VNaKG9MffyP1ekHw/LYPxZEBw5Z5Dj9YhZCkWBHFDlKmxwY3Q2i1GFIdJtC1nesuBiPnPgR27Yh
zbgpwuDs71FmwDblXomSkCMEPqhXclhjNlLnE3ZszCrVvypxV11xow1S7cpz0cM5RfmhyARZWE2Wqheu+FURdlz1g5/t+llbbSMj
FIyZvgZL3ig6NTafOv6O17rhLHT990CVPotlvKzzFnFV3snSXx/97XMe51z86muMOboiB1AEBCSSyGHXPu1EDtKxSq4fKHLEow3O
HFj9WjMhZdNpm7Cdu165p7W0EdSrx6cNryax5oxPe9AGUzgUtBFR3qiFNurRNjy0B44OgXJFC6WOXT/7CVdniiHfV2KXQtQyXDQ8
VjQkVGJIGy0spSzCmKMzdQoA/PFblwJBMZJDbH6Vixyiw8XawlWncFQBGVVEb3DaqIg5YtFGDUk4HIHDXeFARFqSSBT17Ym4QQBq
KESqoNKZXV60URqr4UoYShQY7VDj85H/uuenum39yh/d64cmFUJxocYiIohSt2CShuEAYHq1BWEY5A2bOL5SbWNqBcETQ9poYXnb
BiubQYTpHKOvze9M7YkcLo1TeYBJ7WDdFI029OQXTIHaLmFhZ/mkeE/X3I+cV/gXO1G8ElmnTq9KNNoAiwVGVM/FkGY0BSRZSJfu
bKRqDIizo40qUKOUNrzFDDNelBZOGwCw26c3vvTHXbLujLZ0Mn3EqNKM0CJSkAzVbhQkygWr5KnXdgF62j8J8gbNRsXojan1xmYO
yyCCyGP/mP+u/fb647cuBZKlCAklFPoN0qZx6hst4SIHYqIUOeSJsu3wqkRRRzxgpQ0lohulnI/cxY9S2qhiLVlca+ZnDAqHQwZ+
Mwq40IZJ4XAHjuiTULr2MsbiZCJwAAAHjjZjR9Uih4JFMLdCZk7hKDy18Nmwnzpm6zFpIF9b4T8rPX9pBg5z7o3cLJUxVH50/DU8
37k9cBQVDrNXpU8bZQk5TD9qaWC8hH1XaJDcMey7nXgmXBI5osdwxBQ2KngcjdBGicKB2vz2LBSI+HGAP23EFjacB+VJrQQgyift
gY+IIaVKkUPfbgjQLDc/RcWIxXGkOWpv0+O2GUJD5ZBqsQz9CzDdJv2GcmHYNVZt71D+0yfuLH1y10k3udJG4VWwCx2tgjaqETNs
WKQTVbAZzToidsSN26iJNnwDbpqiDZPCYaaNHHBECt1oStsolTcq5Qwuckjyhvati0Qel5+1z+6HX9y41GEFHLwz6gFHdy0J/VPT
hYsiJu0kjAElCUt5wwY4wC7fl2El+tKUX/mJKm0pRf7QAYdO5PBby80fOGIrHEzMkP5aVDg6lXmIood0xJkBW42wAQBN0QYA4Jqz
Pgd2rhNKqJob7MeoBdSojTDsPSZStGZglIZti9djxGiHRpc3Lj9rH7YTyBy6khjflQxTQj2Vp0QbFqrNurHZ8dsPeWIIHLwYknDo
4kMb4Y8Sr4r413wAaS4hhxd8eAoksXN4dOqKQakohpSJKNKveLPIuSeexHYOOP646ETolgHd1TILt4xrzfwMCHNfDeQhTYLtKhw1
yBvNxW3U7EMx4EiRewIpxEnh2PK43W496cqKRA4wh4iqRkVszqHubEURe0gV7QeOUtowoIY9cDil/Fry8st8/52ffEsjFXvnidcr
gcNW5LAwb87OFHd7ptQwJCWj+FdJ5IiS9ase2ghROJRXM7tHG13mOO6rA6dtsOZoO0tFneCrHmdKRdoODtKyihwvOHkEKh9OtKFj
jliTVtyCOZqGjGUZLFpbLOUN7/LHn/5D+XnVICLqc2xBuPjKRMW0UQoirn+qTododo03sAkRdS9pzww3TRsAtU6LNbThqI6VMYYa
BrWD7VQdT3rrSVfqFI5qSJD0RQ6N05dlcqwBMoZsEeF52vlTAuWNpgoDkXHLL88/Gb/c1IqCRTY/4Yvl8EHbOzlWCuNwRYoUaUUi
hxNtVJTGY7QawmsVbYClS0UpbyAlJhpA5WdWmb52//xml992ZwhtRMm60RJ/iqRw9Bto3snS4DSWyNGjxnj1z560W3U38uNTb2Y7
H/v6GcsyIiyZtBgAxi0cz/dLi8GlEiWAwwwcFa0QK7pUSovEHADw5+9cizRhy9Zbttv9Nn7nt+79o+vz+tFxV4NX6IbPzBTfiNGe
KTGtq1KKI9UBRylDOAkhri4VG9qYfdLX2Y69P6VttAGQBQAHGtUR3apbFnGjXeAI0DbCo0dbRRs6qmgJc1QNHBVBRnF2AMvDsYzT
hj2OiCyycOGcGfNH5k1Zyv4bkTZstI12Akdn6pQ/fOuSbp7HwrL1xVjm/TZ+J9vxYA5efnDs5ZbA4TkP1jeAQ0QKm8XodcdUwRwc
IEbtYgwiAkdFE19F4DDQRlr3XOhC/RpS81ZR6gzdsPektJM2oBC3IQWTVjGfxRLvqlh1JTpnKPMfYAfp6AAnZByWtnDYyy9z5uDJ
zimmCL20dT1TylZ0k1rjpsdt8617/+incOTempN315LHsFioF8GnioQawaV9tAGgjOGQyRd1gJwapAtx0RAirmUPaekF9E7RI9xY
67QJk8fM8EFS2lr4ME/TrZM54kIGy2j++RP3iHhO7uc2rKUi0gYdpdLa9MOiGMovHC/uLJm0eMILr0yAEQCYMb/733lTlg566IaT
vGFq2HQpwRGhD+omppMy1DH+4HNSwudyc/IAgB989TJFJx8p/NMpFKP0YJuzpYJJEgUPjyCPiNEYTm6UiiI2cu9OtW6UzOtdoLJL
RdkElHKB/IEEHKgGjkKtyMDxm79fx3be99Yd/IAj1iJtrdU5yt+i2pkjUOSIxRk/Ov4aJVVYpjYHgI3POHOIFA6d2vwXDH99CW1d
GDqXiiVwRJ8Q6w0cXORgXhUA+Ms11yJ2gCCwrPyCV6XYGnUpv2LlkmHkETdnRp3rznOe4MwR6GHRAcdoRjt26nsV4RoRRtf6vBqR
hA1P4IgjJRlow9hdaWmD7feZIx5tDEtFxYM5wjlDJIxhGdBSA23UX5hXBQAoUoqjBEbyYJFh38NSvqjbnSdeLybhEKeruMkeX+++
cd8/5uJhwzPjAvuTDjs8Mm3Ugxq10Ea33HHiUZsff7obKjCFQytyuMsbRdrQKhx54BBpg5f3rbtjXNoY8/JGIyKH0wIrgZzRhQzm
IMPypcCd1qYfKhyxFI709XEA8OrEuX7AEZ02vFN+BYocf772GkBkXpXuuoN5kUNqlq55zT990i4hTzCcPBpROKDgQPGdNLu0Dqwx
Ga3ydr7LtltefeOtgbQRO2Iju+PEo7r4a8ccGaUAgGvM+oxSpbABDo8lg6Uo0b0+vwXf3/NUBVtcesx3+P7lP/hxREkjEzK1I1mG
dBEli2TCRCQpubsrfFSBGj84LpcFJMHEGzgM2DGkjXDgYJzBSylwhNAGtGN+ig44OHP85ZprARM2XYV7VXjjREw4ZIj7UEgtqgQO
Mceod5x1dYKHYSE6g6s9A0piz13Q4Eh84LCKCrFWNXbZdku2IzJHqqocKWjDmzDsse3OE47Y7IQzywAoH+upBQ6dW0To4sOBo98a
oOOncAyBo/3A4c0Ztx1/GQAUF14JBw4lcwyBYwgc4cBRLnLkgUNqk67AITEHpCkIrpPGycO88q2SKtiEA1LZZElGHj1FJDJwxKWN
osJhgxohwBF90nEYcOT7dw/gUDJH0purIjGHjT/FDziWWdoAvbeFM4c3cBSZwwM1GGTkXicdcFjQxhA4aqANCTICgSM6bUCN/pRS
4BATcvgDB03FBduKwCEWD/iIiB3UwrhKbFE1cAjkUWPCUIiWM3SAaMMEHIXumJQCR1zsYOXhv3enp6+/7nZFIjE9j6QYO9IRwUJc
rSMj6uexjMCHOO9X8VcNcOiIpDhXJQpnGICjjx2+8kYROIa04fwKz3k5mbDEQBstAY6a5Q0Dc7DEo0zk4C1Q10SLtNE13lR+eVPR
cKqCGdm0lM+duo83eegCNbIqczkEMgelo3Wu3FEdahjNeXjERuZhxy0Dd7JCW3V5IvFow1DWX3e7vT776Ut+8KPqWsYyThsRKhAz
HZS4ooaBMyotpfMChsVq1GWkDQBYbtFMm7hRD9oYxMLCONhKQGXGMtP9wc0gCYaH04M9ebAjdYJHVnHmKPtIDkpHxczXtEdgo56m
LhJnVEkbEYNDXY14SJhwx0HeGJZh0Rcn1LDnDJ28MSzNahv2BxuYQ5I32kAbsfJ98cSjfH4sMxLdTOeUAiKbECtOkS2hDasXRrNa
Gybc8rmSBzvsB0d/q4GxjQtzAABih2ocJaNRmaNSzkgBEz03aFGDgOtCfRQBoFZb34rVYi0ewGgyIJc6hgUMQkmmWlXHHjUi6hkJ
DJl4sEsgbVTkT6kW1Fimc/0yyEaDmurkjQQ7qVc4ghN5fPa0/ZrCDpdaqjZjeNV6RmqkKxNqgB9t1F2aseJ1LqEyLNVByZbH2U7D
q811YhnAIZVhAEelxdWxMvbKejvtzMI4+iKHqQ2TXNYNbsMQXV0qTuThhB1ZXStxRJwiO+pr86qYe+KEGjraSH2HXbQhC9wBgKsv
PIb9Y5cvn9rwe0kIAFQawDEsUcpWx+7ePGfoJ6rYQ8mwONe6iz9lWS7icm4F66II4yj6Vmou9oIHw47bjr5wEFUNnW/FUxsJDtGo
GTUapA0AwPtufFD8t4E5aKFzJ2Wvhy4aRatwWCybIvpWijNTCid0MC3LTtCoeZZK95ieV0V0o7AF8LY+rtyH4oQaKaS6MDpCkwxT
vl9oDKQ78nNUO4ZTVOqnDUnk4C4Vv9CNNk9R4UWcq/Lnq6+CJAEAMSGHrpWqFQ4A7WxYfnxeV3cyxlIwIKOKktdczxxUJYGYlyJH
2u6Q4boub7T3ZJNM2Vvqem+r0B/RKPuFfzqIW1SlcLSoZFmstWGHJfRRqCI5oqPGsCzjpVXTUuLShnIwDoiQUbaWG6MHvn5sjJfW
381RtD0sXMOMHZ8/7ctK7KBNLH0+loojalgKG/XaVmqhcOzcUzjQQuEovQeDBBIicgiPpexFHSocvgqHVGx8KDefdBmmfa0iBVtb
UjpLUKdwdL/ulZCD/3Uob9SvcNQjb0DtKb8MCgfks3F0M4ABFBOPUppp82UZFA6BNnL2XswkZlhWM8tKwcJcbj36AjfEKRgZCpT0
uCfrvbCkxrVaAsUMpXOEzzcZtV9h1RMcnTNq0Co1G6qKNyI7Cz6UnRuP4XB+wmN51n57Silt3HzSZTefVK2w4Uobw9Iq2ohYKqKN
2iQTylyEKjtKaWaaE5vvwWNO1MpKbOFtR19YyhNbnrZ/wGCYirQRveyyzWetIINvUWljFLJRqBqbsoHoQzoDyRnD0hraKHKGISCj
zlI6XcVmWfBhGZYohWXjoFmKSac7hGUSrz78SBe6UWjHwZamjDa4XsKYwwAWW562v6vOwU8u0QahWVadC6D2aIxh6QOHbQ9OadGr
gjSjYyVLGM3SYbLRENQYvCc+ZI6GtA3v0A17eSOKGlFFmwPEDEcJjPB/MrbwaYqBtJGVf70YjWHGDva5DXaUxnkwBMmQNONVaapk
NQVq0CZCdMd6hGaWOr6/Y99HYxnA0XLauOTcfWBYBrMoV4itQlRoeT2kkIXYgDRk9JxlfrQhYYdB6ojWX0WnDTp0xDdWcI2Zm+Vb
mChEK5tg8Ry2S8j6xJCCSxip08qxdmLG4GoeNmBBNVKtYTbKLcd/OzYU9qcmGXwx/RgOml1yXjdyfq9DLs55soWmiNpIUrk5bXLm
OcOOoB5tg8WNLnjttRoUjmYnxIqFhY6OX27qX665jNJOd3Is7QDBhK8AgsjcKLzdSmvQ5zhDaYNtgkZdbK3lTBMDW3z/qPMrbp1W
t7PLtluus8bbH3vqr3yR9+glakBoEGAV10vbc4fuMqiXXndDff1GrvFk/goHBtXF0KHVJlvSEtrIdaZlPQjNGGfw/waWIW3UWZZb
NHPRMy+3cIW2Gvwpi1997T933oO9eEEqRct6UYPU8bnTD2z88nbZdkvlft0lo92t3sJpQ9pvbBgcxXCZ/37moce2sfOz854MqJPF
Y+JrA7QRUCTaSIfBWa2XNyKMIwdnfkp594Ojmt5U2+GkkIW0c6csT0V5g9BM590IZ460GooqEkbdzNEQZ7S2dAoCRkrLphggmLQ2
KYyU0caZhx57xDkn+w+CLb0qaermVclSG8cKY44B8q14O1N0tFEVajB5w95lpuqVeBdss+r3sAxLsyUlWQJEmZXf7O/wRI3eORlt
EEBzmkgKVEyPIRGGYdqIIZL0c6cfaPatMNpIaZZozv/T317xyQ2+pPqWYlVVESnWWePtbGf6lPF8f5dt+wdX52QJzKVh+3iRiCiZ
0RaSTe6OcPUZm5N8NhgOHIZ1KuTbKr48eebgtFF5GAdUEsnRvcsBYY5S4HCiDZbOqx7gMCQ47wOHpglJCTksYziGLpWa5Y3n5z3W
QoWjUpeKmP7rD9de0V2cAZHgCGvM/Qz9lPI8YFIMhzqRud7IdSUKNv9FOF4HHJKkoRQzzPNUM6BAs61OP0j5VwNzFOUNkTx++tsr
2I7EHNK3lOu5c/hgMRxmyDCsaWJYLD4XvRFBybAFDmWGciVwNB3DkckKR1YQMHpmKf9v+Yap8BVTaIeobUhhHJhUYMKddA47kYNL
HQPBHFmCojbT7UEytnCDWxAOm41CVfVZBYWIMRwifLDlVIh50SHWXns3yMeLfuvHDvFicGmj7a8n0P64K79UPZIOa7eUph5rw8p+
kN4rIEKGZSioki1sFtG45ahvKpljVP9dNCLIJuvves/DV22y/q5lXYeic7jixtu+tO3npU88AhFLYkJFzgtdF434tSjDX5Wc0VTu
eVJEKgop3xBSpOot/5WM5s8jnsT0hqSpuJmGwnyL3wG4RG5naeNRHYZrYH/im1LbcJI3GFiIbMH+6Ukb4nPkj9Lu4TJgMvY4WQoZ
UGroplkmx5J8jsMyLFFLTj6hgFnWXUUlyyT1ok8bUIiNo1l/k6ydMlCAphQp20rNlbzRlEVsiFtG0+KB8gaAmrdvq9MP6l2OvJVW
YCltGMoVN97G9y+/8RbRMNlvCsIQNorAt8CCNNNtlKZsu/jk0/k+20SMsNx81RePLX+Dq8/YVAtWSA24lRXcHCicJMu3crR2rpdr
HjbuFQ/hxFG6aETqkBhCugYdhZSaahtnCk2SCJJGKS/yh5tlCRlR34JmdChII6Q4P7aYW4mpHRsf0cqI5jFavBUOJ3mjVf4UVvjM
2D9ccwWhiCQRF1WRG63KBqe6dV81s2GpuNy68N6Jx6hHxgLQdAQxYNTaSiGlXzjjYOWfvnfkeY00vC9t+/krbryNQkAPpneXxFrt
XRfVKz6mb59yFtvZ+2uHK8eT1WpzMRQOg31D44izxWNED9PoniLMICTUqWoE0oauSKEb/pKGPW3YHbnFXRewzSB15F/ClA5T/Swz
pf3zU2oZmqQ2qkY55/UXHnOzZE2BRTV2ltZAG5aPiXFGE7QRp1Tl0iYURY+7PVrSWJEBfszhRQ+VYocNaoT8us2K80F6hvjf4LLF
j7+l3B+WYRkY+0WMhiHQbFisPWZCjcIgexSoK21QfaCYTvnwv12oeCzRxIxW7qNS/lVJG4NSSES1hBpPEq1l2Jsuz0G553VGFzwC
UYNkGEvekMqV3zjQ7TEF0kY6OrRSwzIGSrn6Ek4bFsashjuliNWJHFJ0hTlSUDxsAGDUTnkaA8ChZo4szKsiTSuwfOQ04vSHepmj
NtQof65ZVUofow01c2TDSMxhGbBS05ptxre9pt/xjxb0ZI5aa9EY73n5jbe0vB1SmrYbNeK00lCXisQcNNJl2TDHXp/9dLXMUS92
RAwKsacNpT/lluO/bZA3dvvK+fy/OdSIJWkYv3v7p/ZT7g9L+0s9EaMDVCimMeWNMtqoH32UIkd0r0qjT7A9vDIYukhHTzHEt2Xn
M23QHOoWRQ5xAktuBlfe5uVmr2TZXp/fgjHHJT/4kS1zeExdYbbfcUJK4/NmuZO4Ip2jSxtKMnBEDcxoLuGb8HWWkyNJcxMIZc4Q
u0hxxgp//RBhWJaZ0sL5KcWBOELSzZ6MCBkFgkCzFLL+Qm79V8A6wVexC9XMTIlOFehr6mr1cVSV95OoKiSzOG+DfNCkDh0haLTU
sWLfIlGMM5Xyn+b545Lbbu/+t+qQDq52DNqiKgbaqGOCqx1tmA9I0uEaBMt6GavyRl18QykMX6JWFDFjyTJbCZ0yDrIiEpJlGYkz
4QUpctSgSFEvWjHm6Bs/mwtwXWxFKXi4ax7tQQ1OG5imNEn2Wqy4kb2O2Q8APnnqt2xo48rzDu7KHgefF5c2IvW4dChyDEt7yrt3
3vMP115RVWOXF6mI+YpdeeER3Tf9y2faHP+TEw8BAHhd8afvDUgIZ1lt25q8bMh8HDjKaiJLqV0+7MISa9Su3zcnwhP/SrNRQjr2
F1AJc7SNPCSnT5ZCqWTWv2TT7I80Ubu3kiwOWZqWzinIG7SDym5Uh1aiFi2mSKc05bm/hslG6yx+ARxjT974/TWXitnnpMXSoLsG
YegrlgHF0gRfdgJJ6Yd1xjH4Ryp4XiRxv8J+t1VjgG5bgKa0S+1U99toyRyafJFet2vNHAAQZRkXyc9SJ38UXTxVOH3SZgYimOVb
SzoKSQeGZVj0Zcym/LIjY4op63Bjjaer88WMAXnDeHdtLg2PsjqV2nu01jni1afLWvaxsENp8quDj3pQo0AbsbQNK9qocDCQ6haS
HZZWyRtVl+YnxEpvW1HbcBThxrZ039qJGCmI65gOi6mQbrPWrMTTBwV7e1/WatQIr1yXSHH6Ub6ZrsEpkrSqtddTz630bPF4YpMz
LtT98Z4jvywfTrLitvNXvsH+yoM5UhjtbuwY/k8YTWEUMypt1lc72t3EWiHUoxUNk50P5Y22mq4MessQpvrBaG4hLkwpphRGgVLM
Mr7FlTeuuvBItrPrl8/oG1eqXdrzZyccojvzJ48/ewDgpthPSRtNs94mLrFW4yWm/c13KbXqyvvW/RyV1riDjELWsWt8gL7iBLqq
TLEUF3upoyK1oyIxI656EQxbkuyRSnEh+Y4vyXrTAvtNK5X8ek7yRnX5zYal8VJpAEfb5A3/DrChcT+OLWTfY7ut2c5lN9xsaROH
RTZWAm0AwPvX3fLBv92qUjjitmwbkcN8qlic6LqcfXVqh7c6UhFq2N3mPcccaEMbfH4KFzl0tFF4aQtJWVxoA0epW+ulw15iWNo8
rHbs9yyWTalO3jCUn554WPxLqvLl5bQh7Q+LX/nN374PAEXaKAOO4gtg2WsXLD264otN7pTMbokNP+xokDwqVTUK97XJqef781yh
XHNeeV+jXdogc1gzxYE2hqgxLG1DC+Az/1OaZc5pqapEDR1tRJE3BsWfUkaGTfcn7ZaXKGRK2gDPxF/2Uodgk7CIHfXoHHrrODCC
RxRI8roXrciRr8+dDz7bKITI8kYIbeAoddM2hmUAy1jO90VzsUfoFGhoXCo9LmpIZazKG8NSZyHWzdGLOVTYEZE5MpcxsbPUIdny
FsKH5YWVHWMWORTM0atGFrHB/suZQxI5ktiBSvIKFMOyzJdBihhV9njEjjlqRw1drKgfbbRW3hDjNixjOIZFbptxgMNg8nmgtL2x
V9r7YObwwQ6/KO6WwIcTZ9hdqgNz5KtOjBJVMofVVL3MbQH6IXMMUPGYE1u1vNGWiFGHYVslwoZZ1YgbutFyZ8plN9zMtmXTn7LN
L75Xz7Xjqst/wuIoBLP0J4RVU6So4xgDx5cGZotzZHynsZgSleaP86xO73kuLZBPZCWjgHqbfL0k2oOFfF59/uH8k10OPMtIuwg0
1yrECSz5EaD6iSBNhEZBxDXeUHyIwtdzqQ4Qt1z1a0MmaH/575EfxzrVhKcXmfAodWBfbq2zpPv+kjQp9pMrJZ3XV5/I9n/3z58g
JUAIICTQ6XatNMFin5NR0GXfoilPwSwCvTgbNtMs2MZOqFMp2KfXfOuY/ihiv1Nzb6IGkn520uHmuvrEcWd5do3uM0LOPPKkI844
rqpJqjH9O1nD3wcAgO16tHHDR79QaOHWv2DHYSROFQv5D5Ci9niqn05Es5IcuaKa4tuSbOUQbxVElECctmZLlkGWbXLKebmnWSSS
rx5oQA0+wUSEDBE+VI80LTSQVNOYs1Kpg2bDVOVD2ggTY9JRn7cnScV9CRFWSjoy5RACFjO6tfKD8Na40kYP0z1pQ1eqow2PcuaR
J/H/ju0Sq79jnFGkjSqK9VCe2q06aJF2qYsdVMmyCAA/PfYItpVgh795HbU/NLeNwTabu69NTjnP/PiUzFGcy2rDHP3xxzAgbFiM
5f8t/VQ9P7RSjPT5SiWYKxzlw0QL74l5/SkbSUZXzLShlDcqpQ0PeeOIM44DgCNPr0a5HKPhq0raiC5vgK1LhR9t78tgR9rkCssd
kvz0uFzz/eTJZ+ouJTA/mK17pfC1MUUb1lQhFe5eMWTOkFBDpBBR7URIYnlV8g1w6FIZOwrH2i/A4ysGncTsSfETOZj9FhUOAEjS
jhJiGHP87p8/QewAAKGIJOm6VDJgH4rNXafYUSFqysOfopM3rhRQQ6dtSMBRihrh2kbqOxwZ+lMi3GsFwEEEwYE283hyv+ziXLDL
Yz0sWtmmDCbMUkdpYvJdDjxLKXVIfUHOjULrfv9vfeaUYYtoc1n60o/XfgEAgP13IEQOXXn4v+8qNmDMAKTFfUik/LmF7tGGNnbe
79QhbQxLRQVXXf7jNsqDs8KRH1baSx0/Pe4oK4VDPGfVMaTtEDn2+uyn2c4lP/iR8oBrvvGVbpfRW9/ERs8wIIXNYR8/+Zulx0hS
x64HnFF4kgnvWxATHtshrrImKxy0/wWlyGGpcADAjqt9ddgRiGUhbUXC+KUvaUM37NUOS2HDT+SgQCV5QwoaFfHl9dUnPvzfdyES
xE4HsowmSBJkVY35UFOCoItJEsJFdQpHBlQ7DKOjHsLGXttudcmNt3DgsEENiBG3MabljVCFokXyBri5VD5eTgF+zCEdabkUC/aZ
45MnnW7iCemEAR4WT/KoET44beiYg9OGgjl8o08smSMQOzBDXTUqgSOjGcn5YLpx/kPgGEvkYaANJ+bwAA575kgT+bBy4IAEAYEQ
5lJxAw6aQj6AQwKO/j9VFlfyp9igBgcOlp3CEjUgUpQoA45tf34D++eNH9uuYXlj6E8Jow0A6JQlcaOIuRyh0nWgIeyUytklqUoq
lM9Ae5zRK/tsvfXFN91YzhO6dmYBIpZhpAouqSGSVGmMS3/X8cJE5wh7TJhRhhF3H3tQ6dfvPvagjU86Vy1FdM+f7rr/6QBw1QVd
mrxq9pEAsOv+p1PMOdUKS7tZtWo2XUUXzyG2jRRzjS2BMRSUE7tM6tm2msmjlDYAgEV16GI7/DhDBAUb5iBpIikc5WlDkVKQEwdQ
TIEKzFFs66IrJJdHUQ0fUr8LbGVXDWrsuu/XwWL6QG3CRq8OUgTY5r6b+Cfb/vyGmzbaprGXQWso2+6+oV5XSKzlJaezdyzqmXbT
cGhuBq27bGbVJOxQnIH2tZV9ttmW/ffim26U6YG1gFLhhBub4EVoOZf4KyJev1rduZVBGNKHHz/5mzbMce9xhyilDswvDbPr/qcD
IqMNkT+KfpbQ1yzLUMlqsZYjHpJH04XHdkjMEUgb9sxR9KeYr/ZhBShT7FUpBcqZg1YQUSdxBgDstt+pNlnDt9ngvdu+bc06aWNw
SrYM/WoUi/OGaZtYHcf7aE2HY48dVjoH5JijSxsG0QKt+8EYxqZW4OiVvT6/Bdu55LbblQfw/J7mlU0MqGHWMOwPFrEDi2vRUQSk
Im30ceSAM3KzVPJqRM7DUvCq9AaQuVRgpW0gAbLj6sOJKm6lUuywkTeKRVQ7ogBHKW0UAzggP0VFij99w/iJN750F+tIExgBACQJ
sMRFmCCgFjgEeYOHN+269aevvPmHWnkjPzOluADbbvudChZrlPzspMPplFndl2b+nNpoI+vdpqhwAED7FI62A0fV8obriNgeOATH
SjBzuJEH2nEDOnaCjcyqrfMFSVNUZT7FgNS8TtgBAJ848RsK2gAAwQ9dxA4A2O2As/tPX4gnrQI4AGDIHC3BDj/a4OXfixdFvJhS
5ijGcBiA45cL72O0gZQQTBhtdPtWGhU4erRx5YWKVEa7CbEatCxtKKcNM3NEFzYy4ZY5cwz9KS0EDlf93RY48t212VSjg2lHa3Ap
xQ706v6iquuNU0gxGEV5STQstynzntgXFt4hBXOR/BMtwY4CcOROlX+InDmGwDFYzBFIG9GBw8wcTrTB5A1gUjEiQoKYdF8BATgU
ryqmorWjPb1wt60/c/ktt4uGRYQS5Zryu3z51FIbeo+wHopEG0rm2Pi4M6M3qhZOas3AfRWw6uDHzd3mc5H2y/O6pqDzAg5ECwNv
jR1OeokZO5pmjujAYRM1Yo54ZV+ksbOnuzIHK5uceI6WOXrPjod3FMnDEjg4c9gABwy9Ku3AjnDaqJ85JOyw9KewHF82wNHN3G8N
HFdecFgpZyhtJecMJWRoX+evHFFFcxoCRzzgqJY2agIOzhyl/QwCKlakV6oaLlZfe7DlBNqG9A8DOmTZqPcJz/rKcWzn8G+cZNE+
NMG/qoaDZQ/YEztOOLv4XCRoUGIHAOx24Nm9ppUYgKP3+YjpyQrRxLusftyQGyzLxGzhIjJpYrYw8DxzcXJ02oB6vSqWtFEEDkKR
EsKBQ6RkpbAhAcduW3/mQx998wO/+Cdjjitnq5dp3fXLZ2gXJ+pJ4feepIUGg8JRhbDRFG1kpU6HFqQz9/OM0IqvXDQaGVpdYRBw
WDOHLE3ovoWOBr4+8qiMPwILpw0zczhxBjuedVW6ROPh2NElj94TIfn5R0i7/1T6oVn50oHnBjFH/rEOmcMGNaKfcy5OjkgbNTOH
g7wx70eAiQgcUgwHxZQDh5i8XEkbALDLUVuOjqYA8NTDfy9yhmCoUiVtGDjDwBw4f051qDEEjiFwlANHKXbkJ6bXix1mRMBgHbgF
/OEHHKbFn6RcyGXAwTuIe44/1PsuNjnxnC4xCG9Ilzl6bhHdMI6RRzhw7LPqYUOkqL889/Ivo5+zNq8Km6iiWzxFkjdAE8DBtQ3O
HAbguPuhy9h+p5Mw4ODMsduXz+RXpQOOu09wbuScOSpyoAxpY0BpQwQOS9qIBhwuzCGTRzh2WB1ZEXk0zRxOwFGyyKTqbScUqXbV
NNUS9gHYAYVZLRJzsIZz5fmmTnOPg76pAA42MUe3RMUQOMYWcNQvcjj5UyAfwMGAw6Bw/OzBb/P9Tqd7zLjlJi15dSEAPPbgXx/4
xT/5AZfddFuRNjw4Qyw3Pvrkt2+4qYbGMASOIXA4MIeOHozZ97SuGZTnMQQzhxkRWjDJJZA5tDEc7DVG65ywAm0AAFWEZGbml/Oe
EyIYbwYfSIkEHKL6csX5h5jhA8UEjoY1sZAMgWOocNgDR5qMMsjwAI5iAIcIHCx647LzD1ZeyRrrvxUAvnv2D1gMB/vw8pu+L4ou
XUw54ZDwG2cOlL2326YG4BjSxmABh4c/JT5waNCh1JajljkAbLADPQy/lS5Sa26P2O00M12b/vUmtChfkfIeQdW+o5DHJ086Xwcc
fN9MHgCw14EXDkWOZUTeqE3hsKUNXQBHvnu57JslSW523/8c6MVwcOC4/JbbxWQIPz3h4FicwcsQOHRlgz26j+y3l32zootsv7zR
JHD8/LxuvW90yEGOzNG7CywAh8rYNAAfECPsw5tOxLfRXavIfZFmAPDWjTb/+313mDnDvnWb/x4FO7rwcfL5+RahmKtS2nEDwF4H
f2sIHEPgCBQ52A4HDuXS9jngQERIOHDoZAyx7HHgeb03ux+NIc1S+elxB8a6TWVMaA3A0UbaKOvZOG1UyhxjyZ8CALjKtI+5/Yw+
neh938wZg40OOtAkYpt+gvtZMBAp0E9y8EGWFq0xoX1tehf51o02ZzuMORSo0fsKD/vAGLkWIpIHgw+SCTlGiSK+1aZP5/yxz2pH
wLAMPm1UARxQNkVWRxsAwIFDmd3OABn5oYSwkCHSn5x5Ummu8UDO8DHiMYbL8bmhmnGUE3BQ3+vkST/T6t07tPrEqbjychtJEkKZ
GoE6yeEX580W//nRgw/wN/kWVt/vzM7f8r/+phFE+cIIzCEpHFglFItRq/cef3gVP/FfJ18ovKWKlGI2ygcvvz97ypAJBpQ2KgIO
M3MUgWOPsz5gf+Z+sDNVLwD7k2O/nHu5p8yKAhzxprn62ypK27gYWelVbbhHbjDz0GXnlVjz0OupnDhqUFNw5eU22n/H3S74zpUa
okATc1gAR5DSAICAtMxyY1jkxMC4YGJQuXhVWGdIVJYBIZjlKkTMoxy9bHryt5QPgs8FuPT8/Z1OOESQQaGN+kWOlZKOE150ZQxE
w/t717H7yYNdxIxLj2HAUUE6DU9oGFDakJijatqoATjq8d2ogANUecl16TQ0zCHSRu9Ah1knyt+tmjzi6zFVA4dXE/S8JhaYRojn
F7s/rc7qUSl5dPnjlIsk4IB87vNLztvP47RDCmktcFTHHF/9xkc8vshWQmZTVICJcPn+4a6v7Ws+QzhwVJa2a5mTN5yt+VDeMAFH
CXmgh/nqB3+4zvxQJEcvP0VNDhdXzcMbSgIbXD4CA+1dpsXVAC2ZQ7WMYGkasRrIg5XNTr6kyBys8EiOdx823+/kQwppHDViAYer
bsHLZYf/WpqfAoiICcl6wIGklDAMwNEOzhjSxhA43C6sY1VRKH5Aob+MMjrdT5c5aOBYu+sLoBXoB5Rm2IaprVHxIl9Y6JnFPWZe
b53xWxRSA3NQSDc+/gy2QhsGZysylzvOOEYaIG7+9ctKucESQQyHDVmkhcWbKkS8kD5h4aIi4//suEPqvKmPn3A260XaadSXpTKk
DVHhmPrRe79+8q3/eOKCa6/wG4ijteHXLAAbyg36jCBo8esVPsVa2cV11T5hf2Zntbmj/4p3JUF1SkT1BROogDx4tmazKP3Dq2eE
sMVQGpHKCulzf3ntfxpROMKRwowXUpmJS/Y//AO1NVrRvfJxtjIiTTPKQ7VaChwZ9V/CetbImnOWPllZV0oBYN8ddmT/vOi674Rw
QzguOE3hcZqk6nM7WdD58ZT9rt7yLWvd+o8nAKCEOTRwEAocEC3WobDCC7pdRjUgEhk7IsEuCrTBduIwR/Ds2SJwiCUWfChd4Dc+
+uS2b1vT/EUbCokOIu3nkhXS515MVl4hfc58WHTg2OyUd1V3U6VgwcrxR7y313Q9XR6lza+4iJr4p8cXUADY+/ij+1ZHDJwaW8Ax
a6RfRVUwh0QbAnNUvtR7OHBUTRuRgcOKOQp8gC64oDP2FKkVB1jbUpvpLQ78EUAkPsBRy/SRWT3UiAYcMXJ1MOBg4zNEgvqldn52
/Fci1saNj3Y7r1LmaC2IRMcUhhFsJ8o1GICjUnSICxZVFEPzUy4T/8nDj+G+km+feJpIG5Tm3CjtBA4P2hBRo3bguHYob8QBjkfP
v398Aot7T5+TRzl8iFMN3UWO5Ufe8PLSf1dCHvlpvR6hHtHQpyKRI7TJUACYNbL6nKVPzxpZnX02Eacvoi95MocDZ4iNVbsmnLh6
C9HEqHYTRbPV3ZD89PigZIu8uw9hDl35zRVLLI9c/chhhEcl5bYj7gOAuXRcs1Rh3/xE0E4nzyx+5abf/o7vX3rTLbl3LFsmaGNi
Mn1R+lJc5uAr0QyBowra8FU4CtjhIXIsP/IG9k8ldoSSRz9RiJWTpWrmKAWOfkRtlZAhvL2r515dnM52/rX0L47ntL9mZUslEmr0
HhMRq0750HLAAblZQq7wUSltxCWSIZdI5c6v/cHw18VLXpE+iR5aUQVt5JSME8+/+4SDOHkkC+ay/U1OOEcZDTom5Q2JNiYm0/n+
lGTG3xfcEx04IBfDMaSNaoDDmTb4WVzSMyAQThtTklnz0zk65uDk4UwA5bnLSuAjvvnH8mqpFDKKqME5g7+6L44+Vi5y5E5rc83m
NkqKfaIEHKAJ8pFEDuGaUHz6dx1vSvB19PV/e+c7Jksf1s8cVXDJAJGKmRtsyp4HrTuIwCQ1v23ftuamJ14whUx/LZvXe3koADDm
4MBhoA2AtgOHE22IqCFyBuuv2E4s4KBaT/YwXDQecNjOUrGTOkotKwJOH1ntpaXPAMD0kVWnJLMAYFpn5WcW/5V9aPUT5deCpcDh
p3z4qyOVTofp/aJ5CtwKI2800Eb37X39F5bsUsPtFPUhRMXnSImcB0U4TFwpBkkiJnA8+vq/sZ0ic7QWO5qClSjFHDQ6oNAQQhsA
8MqTr81Pu3gxmr2+FLsza16hc0VLd/cJBzHg2OSEc6Q3XXw7pR6gktUxAiHGrjMxqxrSwY8uuLsq4Gh0hXrqwDrVU1GUANiVpn74
gJ32CKWNIg3o7euMkdWZtsE/mdZZme//df6Py1UCLP8ZDGcIbHckh+PT57ShQ43+2/v6zyHSam1WfZaqWpTQJrlXpPpEMamMBjhA
WONtrc67AWDamlN1zDGWgGNY2lPYoj/rdN4jfsiZYxF9SQkcFEb32HrLy26+tQgWkhulhDYa1Twsk4KIFmFa5w3m/soOOGjVakSk
Tt07Q7zp+meMy9lcsXp5eWX0OQCYn3YnQM1b8nR04KCQdfheZElfk91rRj56oHjzb5/yqXLy6KcjoxXKCDTzDgGpoiV6FxthQyxv
m/Cxvy+6r3LOED+0QzFKM4A+c1hmacuQFpfDZbTBxpesu3/lyRms0998y7exP9nMkh3zJdYiYcts+cRJ53aT3SGwNKMEkDc/8U3k
zNHtGHHmK3RuqdnW0UYl4kQraYN9hdnL+L3nsERlqU7E1qR2eVAFCYjyhrI8s/ivbGf6yGovLf2XcC5UtyKUP6KURp8bUrramZlI
DAaSv4rRIzl0tKF7dVl568SNHJijlBhKOxoX5tA+VvEk1ASfyu6e799x66Oj2etsf43Vuv3d+740bthlDIu5XPrNv0FvMXpgChwi
QgIIQIH0Vi4sNj+xsPliXTtKZr6Sze217SAr3jhtWBYdbZj7q1XHv90IHEHywADY8hquP9JPdOqqku7/z1v6dKm2ww5g8aSeAgDK
r6IffNB+EncPIkEd5ZkxMCJz2LtRxCKNtKz6Lx0xOPWGwhkM9SCSrcgfFDOk5Y6wFXDN+ek8ZQ0UR5knP3vNsavsDKoYiCGCLOPl
grPk7B3jx027cd6P1L0TAlCghKyEa5U2P5E52KtBMdPJG+YBZXtowwaMLGlj2ppTmTBpJ3IMDExUEnDTstIBgNnXXgY1zMzsVeqM
caszkijVOcpFjlL+QLfvVV2QlietcH0QYjPlX3R1ozjQhq7jyAkMXm+Onc4hOVa0JxGeOPeqrJis4zbeSrV1pQvDHILIGCsnnvk7
6ZOZqHj048dN672EWnljJVyLv2WWyDuNzHwlfZHt8wAOThu28sbYog2JOYxdFrW4tqG8UR9L4UpTP1w0VwEWtdyqSwEsxdbGQZUr
HAJwgBs45ObHEsNfjefwRhWVyIE2XyPe5IsUVuis2aeNxNaNUnx1n17y5wb6LD73RN8axbmycuioOEtWqOppOBMsnErifAH+4YGr
fTrKnQ0ci1guOjP25ApdijAlasjyhgQc0I3emIGrAkCHTLBsgaLI8XL2vGS8Sxdm63caLfCklAKHkyeF04bUX70y+u+CyDEwwFFR
uKjS5joHjcYIF+0rHOH3LNgG2zPMT+dMSWYp77wojomzg9DxRgVLn7njb84ERsAN1dTq4twnCrl4VadbnpasvIQuAut4KyVqdDu7
Rroqnv4LpHANUnjTAFGO6ug95UwxVxZgEX1JZI7iQJMPMTtkgsgcUYp5bmrbcETMqD0GQkeLHhBD4WAxl44zQIZC3pCGXtjtZKaS
GUthEesgReYwiByiY2V5shJjDpE2CiVzUhRaJW+8MvocswU2cRviRGKOGo59elW0EcUt0g4GyoqmLPzucgqH/1lEY2CRrOSNE99j
QC3W/vqotfTpaMKD7zQTb3UkoEqdf2Ba4hzdbaINAACYs+SpBpu8ATj6STjQFKCD2CmKHIvoS69l81ZM1ilWC0MQViFViByDIpMo
1+9oJ3OwUE1WiqlF6ylmeQOgq3AsxUUjdGKpyGHQOSjtLw9XMORtBA4nZ4pllKieNtg/n23KtEv2+Iv33/7dj2zROG0wecNd4XiK
j+Ei4lSn5vY3Y9waSrBVkX43aHTGyOpK5uDCADYSnRHYKsojOdziVXW04epGeWX03+OSiY2jBu+tBJjIlIlNKQWAzD4o+IX0sRWT
dZinSalw9N+NCkSOqmWSEFJRQobugOjwcdt5pmSjc7C93igpeqMob3R7cPrMVJzBQJYzhy6YgxdJ55intaYtlTfqpA0n1KhaSPji
/bd7M0cVxTJisuoSBzgoZFw8sDGSzJ/icn5qEADKySM4fwaNHupMY6QmK9AGq9WULjELSCLSig+F7SxJF72cPd/PstaUvFdgCNSw
CKXd/Pc9JURoG3SUjzVfoXOn4cypZIbkWFG9nHLs3oYHvuGh8/8Ng1wsSCX+DT776t+inGcWXdJO5mC0IU5OEZplij0EoYRQSF+F
l2fCRCi49swtkDOHSBuFjKLCPutY2oAd1hZ9SjLLptcSuyxxDuPLjqhRA5Z99yNb2NNG375U39majYIsb4DQtcbgs/jTUqj1ndiX
mSNvRIpsMz+24tYOQaMqypmWrCzRhmXD0tHGK+lzr6TPIaVIgW3N9VaZgmsturZMERPTXb5Bl0mptDzy/OsbHvgGGJbmyiy6ZBY1
MVMj/pRZdEnRmQIAiAmnDdYCGfXOxWfNQ3blKJ/RyYzOKjM6q6jHe2XvTjtpo9hHudLGy6PPetBGVR12gTmaGc0KhftTWmL2SJu7
GKUK0sUOalsZFCilWWz+iPI+0pC2KKIGFFLFe9LG6HPdim1JPdGMWj9mbQdHqcgclt09K0z6fok8P7T3DcobRewokkcjtLHqyMRe
r5RzpiAmVFiirBvM0StstRQxOMOGOfomRMUcuR5jQFwqvI+yUbt12oZv39vKKqqs1y2tYckiSJEPrQQOobu3ETnMjcZG9umZGXCy
kQHM0SJYkVBDtzCNsmFJr26ONhwHKPXrHNTsq+5dc6Z6WCJz5BIrqXr8KckMHsAxPVvpG+dcAwBDkaNZ2miVtsHKhS/9tA8WuVUG
FfJG90XryWxSIzQzh+iCyeX+almCL9few6bviuhJaRss1DwGNlsHySjTCsxBRylTeybkEK+pLEBByVxfOvDjbOeK8+8uSkMFdwwx
P3TRrw+UYu+fND/gUBZNOEhIpaNS5CiN5Ci2yOWTVYrVeMhXdtRVXamwoX1vLS7P78Ydm1Uqdt86hgAKiAnQntdNvPJedlIK6cv0
heVxRd7jv0Lnrgxv4t06b4Hnn3uTNH1xs6NOZjvHv2H3IU+YBjEL/gIAqyYAAM+kVWmoXORoKrZj1ZGJXdooNE6xxZIMM0IppCz3
V4YUeuFE4lf+Z+mD/zHyfl1/eP65N4mfzxxZda5qbW3qsvJ7dSMrG+12+YJOo+vBnGjDahoFjX/jEbjB+QTld1oUKgwWtigKREy/
0TcGK079YDTgEM+gN1SsFiSw5RUhlnO/8R1QTtTxU2jYFXXzNCQ+NxVkO9G1otQvaoE2+IsqlmJ7cqYN3yusgjkQUJsQTMBK3stj
YcQp8sfyuCLr8cVR44GHbFP8XdbRc6mD+VaGwGFGDalUxxz9n1i6qH7a6MobvMn1ojfEdshog+10rUSvuXLgmIjTn83+exXy/0Q9
Q9kfnn/uTaIowphDTPAVY7hcK22U9mCu2kYjwBFHpXA7hwNt2FeyZGppBcBB/B9bWLML98P5XhkBSuTQUuuGFd0jwyuK0sywWUpE
OmFD50apS5OM8kJmpY2Tj/CoUX57mb7AunsbTbtYTvz35UO24GX6kif5prbNyVhbIaJPG32a7ceKKjisQBvQc6y8TF/gtAEWCwtI
c1tipxOtVd53mqg4xmmjoUo2RMZUQRtahaNmkUMJX1zkECsijsjheBtRdY6Anr2zarEZGaquOERwEjbaKHJAd66sjcjBflIncjCd
g/fgSnmDDyvFbBw8gHTZ1Dl0VNHtv5a+phUhKtY5ahM5crThK2+A4A0U2yEr5taYy8vHEhSx9KNjSN7gnX/LaWOg5Q1dJVcnb0Cl
ib9onAgAEJeNnTFujXk1J6SixTmWxpRcHrdctrCciBqu2kY4bUR6lJFWz6PZBrsf+NsrLtCvJSskPwBAiiDOI/e6i3ZmAKuTJCzL
tJGpOuZYNcmqY46aaaP3picGecNMGxL1gkVmDlHkkNaSjdXT1U8bsbSNpko75Q2JNuwred6Sp9h3q0uJ1jHgSdWLx9qn/zIuVZ85
iBw1rBlb/qjQ6cKUwka3f++sDADvWWnCI8+/bqaN8Je2ceYwcZ5IFXLjSAlNlH9l0aPPZf9r8+svkeenZyuJ82NP/Pfl583aBIbF
Qt7gzFGR1ME4oCLsmLlUcHOMrAqa0A02FVbM9AW9QNEibXB5QwphtmSOIm0EW746aMNjyGTZcTUlbzRBell1lRxxPK97Is3k4ZDu
iqs6Urni/LuL03iqmyLcQrAtpY3v3f4QYw7pi2KVxkqSEwN7I9UbzWwiOXJEosLBl+kLK5M3rUzeJM0CEFsgAIxmr0/PVir+9eA5
9ww5Q5Q3po1MLYeDakI6Xl/4DCODHB8EQAbf+IcTJmlpA/LSGkKiy/sChZQw4kqwrJhbo1hmxekMa6KN4syUaZ2VdZ2/9HnbtI32
yxtiJevmpEiVHN17sP72B8gKh6GtUEh9B7XYHxbrB7VzFz8J48FD5Jgxbo25i58U/pg6SOVUuiBSe2uj2gvL38X0kdWUtCFCGFum
WalwSLTxkmoenXsJJ1TqHQRDgc9upUDTfKpzrYiUsf6d8gUuurewPFnJ8ne5S2V6tpKYKZIgOXjOPUOdw1mQqMy9omOOuSMzZi6d
N3dkhpueIRRGG7Nf+ikBAEa0DC9EPx3tNj6OvF1hI8vnhZHUDpq9lD47PVnF/jYn4nS+hshyyYqFNdnrtppOebTsEyKL8obxJwZm
DfqiSkEBDtixGw02+zuXl95GSesdv2aIhkS7ORJpIIyKtS3VPK4w5QMmcAgDDjCGWBZrp3QqNq+dPHC4RU5EAY6KCq9wG9oQC59H
p4y0ikQbvVFd+El8mWP7X9zKdq7f6AugmRTQo4GO6uL7t8CBg+vYU5IZxXnq0sqxEnAAwBA4+u9pmVdFLBGZ4/WFz1R6X1PHk6XJ
KmCMFWXCRrdd5xIAjSIlAm5nRVNNaT9/qLk1gjCThTOHN3DUTxvTR1bVrVn6pQM/Pn3K+JfmL5ayIZR1XwNHGzng2H/HXOx5CXPY
AYfBXkhmQqxkblIjAscGOxz42+vOrwE43JjDPtmcsoJayBw3XHradnse7Q0crrRR7HdiCxutYA5OG5w5xKkrNsDBW4rIHGIXrxoB
aIFjyBwhwBGLOZqkDaHb6S9GL3XRWZ4wMJcqV7QgjDlYTOi80WdXHXmbefH6/EKpzsxRP20w4OB9mtSbTVuz64/7v//9H5cebIzI
GxJw/PL8i9jOhw/c11veKM3cWhzAh9OGGThIGx6ViBHmN0e0vrx+21ZuuPQ0/l+PR+VHG88s/quyPqsoUVYicO3vJNoAgO3v+173
JKrryeio7zjBpfOgGQyDOXxLYDzHSPrsSFqta3/q+G4PGZ02lO1w3uizzyx9dCJOX3XkbVCWloOv5/7K6HO2a0G0hjYUVvDJ1zht
ONzH4Mkb5YXThrTvRBul49KKzASv8F1+9ZO3fnnzXX71EweFozaRI5DL2iZyeCsc4uJ+lrQhVos0nYcPDnY85zi2851DTxognWPD
PQ7m+2vv9JHiAY9fez/f/+0VFzjpHISQcIVjqHOEKBwhOoeIGq8tjh+IylFjabKKH22YnSlZprhmpWPFIHKkdIl2LaSW0UYROJR9
WlHJ1isc1O462ytvsFKM4ZAg48MH7hvuTDHUcBXyhsQZV3/wv2yBAyqO5ICIjpUBj+QIoY0itBZpIy5zRAEOsPatFBUO4JEc/AyF
SzIABwgidiBwDJkjBDg8mEMSNqIDB6cNADjv1b8YaMNH3qCY6Rc9kdqkslnOT+dNSWbMT+eJwGHJHLHmVtQDHGM4eoPaKRw2wBFr
0B4rekOiDZE5OvZn8fh1Tio2rVxMy2EWCcVx/Mzxa/arzOU6aQ6kAjusCKY3Nm38y+JFxcAeJwpzWPaA13308zv84rY8bWwp3wjr
BIWryugoFm2De2FLigMA9qwIJYp7X5YnrXjTBtjNW6nae2KijQJrF6mZ0tySsJSOqhPuqOx0cQ6tmJOD4UW+A5zB5A2pM6xtomaN
y7tT/06jksrIIlWg6eI+fMA+v5x9Md+30TbA15mizC/gYfE32OFAmwM6beiq5ix+fNb4tcEiFdi0zsqs1rTM4fjUo+RCjVLmLXma
MYcHbVijhgK62sAclkVkDoE2CknqaAaoWyQo9WYO2cRkmcgcGc2YyDGcKBu32HDG1PEklsihpg3NtBTozUxR0IbeSEuduUQbc5Y+
PWtkdbDIA8Y7w5pLjbRRrUjT2PVbmPNSzjDQhv0a9HMWPx7rpsTg0Ld+eXPdAaTxmtXdue5d4rXZpgDS0DdwxrjVw2njpaX/UtLG
dw49UbkfZRRQc+9z3Uc///i191/30c9LTcuYB4yaR5NuT5pQkTlyf6JjbZUyp2KT9cssckAhjNRe1RBBwRs11CfR04ZW2/ClDdZW
uyukuJdiZq2xRxthykgr5I1YRWn1Sp0ppbQR7ofiERvFTzptayf2jpUoOkcbRA7uTAnUNgylwBkDrHNYPbu8yBH3KWeE8pTVSp1j
2RQ5QlwqEnO8sOR5P2Lw0zmUnKEO3ZBgAxOw8NNZGmm5o8+An7joVdF1g2OeNppzptQ9CLenjcZnpiiZg0dyiPxBaqhfXixFjtJK
EY0xr+s5i5+g8qrzdlv+En23zHuLQhsunpRKeiLPynffWKfD90WRI/9Y0/wX+w8rCxE5aJc5+CYNUocTZQOLH22Ab+iokja+8epf
ACAjhKUKpb2EcUXaoDSlkPI2IMkbGc0ymvXbnkwUab4PERp5BgCwKO0u0sbCNWyGsxW+eoNCGwAUNVtAL00h87cOORMTZ5uz+Akn
wwFGZ4q9mXZijr9feIekdnTqNUslA00ezCHa12IlSunSOODPGr8WfwxOjbg/zcF3QVF/UC2kvtelWzXQxrylT2OQShFjUbvaqw6E
yAlXGSaDdFZnteJhytyOpbUlhYYsyzpHg8VV4dB5Yc579S8EICMEAAhFikgAdbTR/SckStowDLsz2ZmSO/jF0SdX6Kypu3JDK53e
ecNLQkKwiH13dQ/OdDsjq/GhlC1taP/QEDCJeb4jaS/c0pUm6QYLZ0qdc3mspsXG/L0ym8SBQwluvGmK5dxvfCfPbs7MkbPWNVrN
mfl1hHmjEQtvQAbagIBk4blqiPGAa36dC8CRv4D8X0XmYMDB4/IOPGQbZeWzabF8QfBX6Fz17xR0dX5hywh2hLtUAhUOS6nDEO3x
jVf/QgAoJgiQIdXRBvTWhq2INphpZMAxMZnO5Y1pnZV1HaDYJ8QHjjgGqZvSUJy6aXU7LsBhOmKsAMes8Wt5WA3RZNzx8Gy2s+F6
m1cKHMVMox1wk5eT4MovFzlmjl8NAF5L/z01eYPlaUUv5qzxa81Z/LiT+ZRFjnotrs1COzramLv0/xS34PtwsF06h9V5MprlWxRF
F0fh5lu+zf7gl+kLYqMRV3Jhorqkc3RR5sWfXTnz/S3HhdfIlL5JzuZLn4wBqaM0qvQbPWGD0C5tAECfNvINW1yRmEJahQCwhC4C
gCWji+wX4rI3vjXTBjO085Y+PWNk9dKpiMrv2prqKmxnpHO60wYNtBr9tzvtM+idD3+b7z/05zs2+M/NYtxcavkn0sL+Yu7ifynN
rRKHOeKJD2DW+LWh9VOnJGeKElTZXZfSRix8jqP4RXvnqfUPUsthDR9KMnnjyK/szf65zQbvfc9KE5SV30WN7HnV76aFK06Vs2B2
m/tg2410Np9vxU+kjUNJdHkjInNIm/n48/q0gZw2+nqYI0aHyxsA8Er6vK41KjtAXqZ33tBC2ihaSsvbmTGyepO00VihGnljbUur
ASpnStG2Vlp+e9250ieuwJHGaMO2zULkMpsZ5wXmqN3WWjf6mePWmLvkKVdQNdBG5LsYNObIfyezYQ4AeOypv1qekyVBXx5XLGUO
HXa0nzmc6EQiktWSOLJWuD/Fo5zXCxHtqhoUKWI/o2gpbeRbexTa8Ci+Qkh99nvGyOoV3k5FtNGYvGGiDSdRXDSj1RQHKmijwsFB
bO7if7lWljBp5XFXc1U/c8Sljfa8GDWQvpli7ZnDpvAADuXDpZo01UXsGEvMMWbKea/+JSMEMGG00esWka0p3GWOJmiDt+HapjLW
058M0u0MvjOFmVFuT6EXt8FKJH+KQ/EAjppEDi7+cOZgwUTFcsX5dysnyrqKHLWV4syUaZ2VdXcnhVCV0saYc6xAb3JZhEbFygoj
b2Q7d9z6KNs55tJfPPL868Ujzz/3JvGfXccKpZihDXMUsWMMM0cskaN+2mBuFPYJIukm+CprTpghzVITbQSXl/N5zwwdoPTJ9M6q
bXh/pZ5kXj6hmf3tzOy9sHXLG20qRXM2rbOybjIdr9vX0n+zmEjRmbLheptvuN7m1UdvDI7C0W1n41ezh2Jp9ix7PDygt4UihwSq
hinUrtrGWGQOcNerSsRqNj/ljlsfvePWR9nS2A4nxwwzFLHDwBwSduw298Gxih2BzFGnP+W8V/9y3qt/YcKGHLRR5kZhjz6D0dxE
6yJteMkb+27/RTBmzo049q2TNgJvx8Qc9TpTdnrgzvrlDSdnCi98rM4taeMFV5iyYb2/KMxzseidZo3vu/34pBWbOce8rkPCZLAa
IJNWx5VQQ8oykqONJU8BgGVWT0pDR5wxptpCzUlIpZ+TboFlcJo2YVUAWD5bsfcOzyhWfnFCLADMy57L07osuYvzVvS12j2m/VNX
PMq/Uv/evzbg4MIGAABNWTpRuaFqk9hShgtUPKDM0UbzECzRBva+vu/23Z7tW9dfy3aWT1aRLI04m1TsAFnX9/TiP03vrPrS6DMB
dtbEOvt/cbcLvnult5Xl3GB5O2IHOG/0KcUPZbXKHpw2rv3QZg6jnUhjb3Haps5qfOOca7r1JnRWcxY/baSatLb+oe3AITIHr+4n
F/72HcttoTuetVQx+KNVzOG6lHB/HeEl3fetNuAYk8yx3MQu7CuBIy8s5YBjHtO383aI8JP3Ph8yhzd21AAcK45b6ah59156wuns
n3sff7S6iSIaDJgHbYgWSEcbnDk4bbCDmX/EprsQUnF4AkcpbbAdM3OYx/SMOWzyY0odoJI5tNdbmZNlpwfubIQ2RAuoq7GXl/7b
ijYaBI6ZvsCBNeaJWmF8j4vJyk8uenjNiesDwLQR9UpFryx91rbSLW6NhmWVKNbSrHFr2rxvRcCfs+Qpodrq9JdHYY76Llgy+UQF
HFPT5bv8i+OUwMFoQwSOudm/lQBKLLLGmSnkqpkfGjJH1bSx4riVjppzNxDCaYMzB3vHCWAGFMTcGyrrlRWsqWRgaJaVHGAEDun8
lKYzOqvZ9xiCHuA8yrKJgjrgi7vNLlE4Sk4yc+SNc5f+38yRN3r0gZD3KesvOIg2Ap1BGDXTFx9vTyH9KlLaPqXhe3Hx/1VEY363
Rgai82K19uLi/+O0IdavVPjDEJ+Qd1VibFKes+TJ3NVaZ7937RrilRitM2qW/rLfSg09OC7JZYQ0rIkF0vwUzfAld/7+yi2mS5LK
rnMfgGGpEjWYsAFE0d2xXKIESZc2xCVhC0/TlTbExZL8aKO0K4j0yti+noG0wYiBiRz2a2YpAxdoKwNFsYJE5ja00W8npbTRaCHe
5qTmuEJWd7PGry5WaClzFDmxZubQ1ZJr9yHKG21+38KHUJUyx7Rk5SJz2BQmb1gxh6ZhU5oasGPXuQ+MMexwDSBdcdxKVQkb8+59
YpOZAEAokoKfkQkbbPmbXJr8whP00DYKbcCHNjy0ina+lUqVQhIzdMwhCiRl19yYvIHxs5ivXmradKZQSxuNRgQPhsLBCnes2DBH
EQxXGL9OM1Y2/2yKLhUAWCnpsM38+jWICmOGOcAi0pv7UwwjVw/mWNakjgYnyjJVg9HG3ltvDQB7b711hjRDyuM2AGCfE7/WFzaM
z65+T8oAjgGcTyWOu8ydnu2MlUadKXHLrPGrs0iAUqle6UxpZ8GZUzZgO57fr3fFL84c4mOwD+ZwiuSAeMEc4nkk4JjWWZlzBivP
p6PFaKmiwtGruQEL5hAv+wN7HPbry86u8HILwRxM4SiNvyvOT5kz+i8AwIImL4V0EGUVqZb+Ml/5GIvqsIzniBXGwcSSo+bd230o
FPfcZqtv33wzSyEKwvQiNpfVLGwoaKCAm4G0UQocUhhHrBiOZmlDOWNF3ZMbA9oijotaKG9MISvPz55jxs5s6aycKQ1PeKbJpJFV
g9uZzyZaSgRquS0cfXk8WZ75VSf0FpdanM2fkEwtXtmEZOribD4ALErns69MTKa9nr7qYRqZsfXexDdhUmc6AIwjk7oXSaZMyZux
BTRjl72ELuxx0hPamqQUqeBsNmxx+pRIG6Uf3PMIAFj93R94+pFfRaIhlKudUvGyl+90Y7zFyleeiq2bNQrdVGBzeMIiNvMnV7FZ
jkqBUihZnhAQe6+AVl/8/qL/+9ykN8KYKPbRo5OTKQvSBSGcMTmZMjmZAgDHzLmbIhKKCAg0/f2j/2CPqds2ECnNgFKCBGh/zUJK
s34HBQQAM8hoEQXyb5bSk9LLVNq9AKllqhLjim9HJh0/MVmutN1Kncai9JUy2sj96Hlf/caP7/9xwEvtXBalr0xKlhfva3E2X3lr
E8gU6e4mJcsvHH0p/BqkKgnr5GNi3PRxq3MzNw6nMNp4ZemzRUvHx9XczM1b/KTOgIpXKjWASp+1oHBM3qAxdUXocNHlNqaPW7NI
xObAXVGve2mJy4yVmBICQi8XmZPCMWfxE3F0JmxXLsgP7nXkry89K6oCoxUYeHKC1ce/o99mVCOq4vyUOfkMiWihWJDSmcCINlLH
D6e/rdlnNJfMqBk7nKSOYuTHMXPu7ufY0PQ5ot7AeyH+IZ+0nBWmCyqW6yuzLtKy9VCehl9xwuLC7uUKx9Kny2ijX877aneRrYO/
fkidrYvnXPabsVLaMVaq0FSqG00ft3qAgXtSc4eoawC1lUGK4ShWaGmsA39I5skgzaqOz6ejyv34GlfL4kx/dckZcU/Ihpy6u57e
WXX18e+Yn8751+K/KJsEa04pXQKq+SmGJlG0Q+VZrruD45LH/ZmXHv3MS482+IxmZvPEzfs8qyVoH9LBIzDMf5UOOGbO3UfNu5ev
isKzlXOwYGzBHw3/hNKstbShbtKhFlFunIwzaqYNEHILBc5YGWO0YTBkymJDGy0pTSocISIHQGJmwN0P/ATbufz8nzEMbInIUVQ4
IJ/gsjhYsQF5h2CalukcIWnBdrz/h9/5yGdKa4MNEMElv+ESWKCUNyLrHP3vdkofYONqRxQVJCQVqa4cNe9ekmXQq3+eqlxsYxnz
P+qFjeZpowAcDDX4Iqvm1mupcDQ1tDVUk5R5GVySL0cSOdoob4j18JVDd+bmrKhw8F7LQBttkDcGGji0jhWOGmJhCV+FB+MYPRrP
SLOs+Pzt4mnaxSK9V5Yv1bLGHDve/0O2o2QOsUIkRVpZ51ecf7ck276azZk1svocvTSNdtGgbtgBJbG5bcaOmdk8S/iIgh2rJbjz
8z8Do1uqG+utQg2wc6M0QhuiqsGAw7L1moGjhbQBquTLxZGY1D1GZY7W0cZLS56ePm51VgMcNcTCsKPoT2k/cJCm21vWj74DoID2
27yeHFfDJFJKbcIyrbb+jQtCrqJa3NsEG8FZbUBpzBDQ0C2jWUYz129d+5HPAMC1H/mM9rRA2eZUjbwvmzWy+otL/8/wKIvXnKlm
M2Y041cibuyvdx57qGyljLFZjTtZdIU5XETni8EFwzwsHvNm+RePmnfvji/ekxGS9aYHsFmv7J8sKJfTBgjB6qzmc00OMcMsw0xJ
GxlNi8219DWXH3fZV6RGIv7c3KVPz136tFPTnbv06SivWMVbt7/iuRDtsxPFcqxQyGJ17B60wfLCSRtjDnMMgJgMQjR/OluZ9Xxz
zI/b5NhyxuT1PUfJ1Qx13Q4HnDFuDaX0pBQ5xGczTzPR1ObaQmpp1vjVEcZNJjNKr3aB0F+/uPix/I0T/ZDOtupiPbOozz9+85Nm
3ykHiEph6aX0WQAg2PGQZ0on0LLy42MPYzubnXyO5YsgiSitFTx0KkgIzbCy6dw/9AdMwsryAIC0+7+SvqVoGxBtJrvajA6zgrah
iszI9CNjk90675hvlLbeYlot2ui6zYYBkvjPFcatJZGE4VU1d4/1DZilLMPBZUYvitYgb7By/Blnzl3y5NqT3seN2lxD9Eaj0Xti
LXVap7C5mBzXcKppnZXZ45m35KkZ49ZwYw7h2ijQEINNYYnNYZPJjAWaMSKFTMccSK2YI/AW8r0Pxnv+tKLMIt5DooyOmpmD0qzI
HDTLJOZgNkZ6ap86+ewfH3uYTBu8g1BVBZP3OXYwtWNQsCMk7FTiDC5pQJYBIRwyFLRhRg0ANrO8BbRBAeDqUy/c5ZgvF4nZvgGz
4zl2hNDGgTvufv53Lq+INg7acU+2/83vXCqKNJZ3KnaPK4xfp37miE4bop2yOYaZM8YZM3sBBm2jDamQQBPekmLvVWHPkoOkMw8F
VxRLPhaeEs6wJiFS9xemBSOeakZjbkUp6iqsSMEOFU2R2mIVntqnTj5b6/TRJ1CREqUzP0s7XS2BZdO5f2AbS0zOtoymGVJkXhNM
UIfY2F+GjQCqhQ3V26JI5GXh5QygDcppg/83SuttrbbBaQMA2P6LS54wvIM65ugLJPUmkq6ONlyt3sxxa84ct+bctk5OkaxM+6bF
Oj48saJfGX3ugJO/rDzsG+dcU5xZ5IkdMQw2yxzHQlmLRQpFru51GvPMUcyCLM5JEQtTpHlh/hR75lAOf2mWKXNQKjOj+2OHMD4f
M+Sx+Zw/so1DRjcWASkFkCEDC+u7FlCjOFGZIlW6UZS0YaOEBdBGtzBtQ1Q4pAYstVLd50zeGAhPilg4c/BOW9c98s58cqQ8MQ11
myX2qGgIlDXTWmdKucLRCpHDvY7mLXnqiYUPTeusvNakDdXChkAb3jk5ojw/p2XkzK9TuMjRZuaI2F36+FOKyae9mKM7XC5LfR2E
HZBSEMiDAtBBJQ/OGaDJbiiLGQwsxMqxQA21sKFCjYppQ+HKkfwpfg24gsWZK6cNSaqxj22cTGawfjJwVHbQTns3YhFkUxVinlpG
G8XHLQeNdj+FpqdNOjryZxamyNpMXN55u80+9NE3A8BWux/ifXmudcWBQ1wLRswaIl0q91PqnJThAaTQ1hhSCAsjNS/WIGYyKC5e
89Lov5XtsDSGtHfZRFsv+dgO3eMjhposqxM+yVP6tJ2hHpvN/ZNz54h4zQXdNdh2/vKpxWohgOrca8Xg0B5kUC/UCKMN2zZcbMCG
zD1zXMPhNeW+U04ZIXRphht97atVmB9lDAf0okfF4Za5MweAJxc9LNKGXzzHQTvt/c1rv+12F1EtujQBYtrIKisnI8+lS6EsrZRW
4RgU4Bhc5hCflvIw/rR23m4z9okPc+SvzY85LBefW5DNY++PITCqZcwBbZi6ImrRrL9mMVbFAcQzi/86b/Rfbxz/zv78lNF/G9qh
N3PosMPw+EKwQ0seAADwwxlNwkcXMpxGZsL9ctroMsf+p5WjRpE29KhRMW1kHo2Zt2F1XzH6HAA89frvZ468MQpw3HfKKQDAgAMA
wpnDXklF2l3/QdR3SztJKcTegzlsgEO+i9gWXWSO/zeh24Mx5lCOmQeLNgCgQ2mq7LgoJAHWJtb0B//yytJnDelg/WSr2cde2I0R
oWIalVC1UXep87Pn5ix+es2J69PxS8A4t8XgWwFq/zgojTZDhGLUqSvgmxxM0qKV6cynJLOmJLPmp3PYApszOquBNIjJ/3RGRzUw
QSS7opi9wplDUO+7E1hUCazUi6dLHYr+qdFeYokieXxm3qPSkT+a8Z/V4UVxfVSUW4xAA6iYbIK9dBrmtqLzSXVdTna9jCIcB+y8
LYovir+QUorhzVhJGxyyZ41bY05YCOF9p3y9+MlHv3aMv0Wwvm3RccgwwtxJdj9c2lVEzMH4pdBjQUXUu98vPbk0Zn4uXcoVjqKo
E8tQxsJEVVFktekYj06gweI13VI5hJUaqPTMHvjFP5nIUUobeebILbznca180WFdWXX8u6QDZo1fnU1ycW00luYfaTTmoFGZQ2e/
beQNG8Rk2gZbBHze6L/kK6eZxBwamMiKzFFEJaqRgKT5rnnEycCQsVQ/h7ZIHjr+QEg4glBVT2HzhHIAlLf9xXZFOWlRngwUdVBC
EUuCEvR/pTS1H9Coo3Ai0EYKuXynbuWp138PAOtN2ay0DXuXA3fcg++PENoT85Dvi/NKJCdIaa/iat5eXPwYc5GIzOHUq7t2lfd/
/YzxCWz59TM+8tUjq6AN18JASqKNImJWM1qPUtQvHU6f9G59Z9W0yOF4jpnj1gKXFfY+u9W72c6513zL5pr7tKG+PIfLXWH8G0Hw
qpReKid3+7foN6ef/r6jjvJ4IvF0jviOOUvmKKYusFyCkokc6itXqhpoleBLd9movU3tq2e5Dq3jY0oMdOJPHnmpxuTsKNRGvxGq
5rKC4FXpx3CEoYY9bah9IhXQhi6Aw9yG5wTPkOQKB3epAICfwuFBG0InuQ4IjpUnFz38juW20A41C12l1FsaBuv3f/0MABifwOIU
AEDDHDTEorvKG5Zrw85d8kR1wBFd3qC0BDigYZHD0X8/c9xaPAsKe3Jmz9/jC38jzWB2NpAYBBysMOwwXyp/i160A46HTj+d7Wwo
ModDZbaXOWxs6qyRNUp7aiisdwU8XRISbRUU7D3BxPqqHVik5E8WE9oJRpj0TnWoVJ6UorAOKqLJr5x/ptzM930rxYeuzeJlipNQ
U4V1XIUie70aU3J/8uu7S5sxBfrq6PNSGw4EDnapvzjlVBE4fP0p1rShepQr9uJAJ5MZTyx6GADWmrh+aVep6S1LaEMEDg1zVOhM
cQKOfLjoE5aV2QZ5ow8cVYgcTTEHuISOQj7oxsc6hjGHZeioiO32zCHSxlhijpsuPZPtbLPXkbpu2gM45ix9KnepOuyIzRze2GFJ
HrHgo9idYNR1GawgA7TeEz/UiE4btPB5CG0YmjE7rQQcUWiDlV+ccioDjkZogzPHC73wT0YbXr2lfP6Dd9qH72+/bndSTDp5ZrJg
Ltu//m99Q37etRcHOlMqAo620oZW3gAoB47BEznA2quiDPStjTm8vSr2zBFYme1kDk4bOuaQxoVgr0UvfUpxqUhsmKNZ7LAnj7jw
EU4eFDJFag3d+EgDGaXcUAlq6Ggj/6G3Lm1oxuI5IwJH8VIP2nFPp3AND9qwt5ErjF/dt7f8P8NpLRSOymljbAFHanh9SdmwgX3f
e4sx7nGvQff1Y/sZhjzWD9SdStoO3mmfYiojKay6GITMW14+gLR0LcYolRm0GOQuv7yLbb1azSIut2tfbMJFpQ4CUdiULVllqDKa
Wjdp51WCS1Nri6tNltnOTNy8X8yM8vVZM5cmJSyMSVULrUlrcPLjkVKkLLlqd0MaUm/RaQMgRUjFxhMxiaKSNthd8Db84pInfF8r
1nKU3Yjf6x+le++fcIXxq4PFihAeveVHvnqEdJKPfPUI3b14VGz0GotrK+sx+vy6ql68re6pLnOXPDGzlzdGKsrkWlwX0Ubf2D3m
UuXg4J32Zf8979qLetz91Arj1+DYMYWsXJz6xa9ZymW7wvg3mrHdMHGmugXSxLLLL38s7l/94U+xH//V+Zd88MC9I/6QNBOEC9Fi
kbIkKQuTN3oGBgqyRqElM3sjz5hNLXUO5QQWyz+ZBY++Y8JO89AxR6kQwg9Qn0HT91lqXX3popj9s5fCpITA3AUPW9pQfz0tfNG/
VZubsdSDGVZ5jK5GxC1ltGEcVeZ7y2JqLKG3XOPFxabcJB/56hH3f/1MgTaqNue2xWCz6pcoopS+S8UsZwaUOMBhYyMvOPai/U/e
txjGwR+bWJgJ18tTGP0KRdoQ34QVxq9RlAp11zw/e46hhgVzmO6iauYQgQMAGHD86vxL2D8DmePmS89iO1vvebhwR6QoRCtXuOap
RaHgT8kbVLvGHOZegZAADjvnCIYvmVRXV0vZ6q9qwCGWxFAhatRCG5bNWLSs/XzEzgMn04UetONe3/zOJS2hDR5oL/WWhu5diB4t
T4ZW7J+DacPhK5LZUi5Mb7ZZUeWNuA9aeInDT/eVXQ6q4epLa/OCYy9i/5275Im5S554fOGDbLMRRVTyBo1+hcXWzEUOy8Vjn1j0
2ylk5RXGv1Gc5OLX4htx9X3wwL34f0PK1nsezjbJlrjmcDSnLlDZjPjuFQjwpLC/lt616MVgjgxngKgATxUuEprKtEFIf7O43xCf
lC9tpNFpoxSSpk8ZL/4zQN4oudD20AYIoRjhS21H79sb141aSxvyqKGhkUz8sv/J+/L/AsDak97PNiX/MoTsLe+7VoOXXUTvV5Y+
q7vm2V+7QIn8LWSOng9F3u/RRiU/vUL+USrHhSBI07wU5Q2j5VAxR8EqZDStBzvsySNn6SX+UG4Sc6B9Kheq3US2UIoZeciwvLu4
qKF2o6hpw7LNOMsb/OKlwS6jjelTxhd7CUd5Y/A8KUVN19C957vKNWBwilLeMHze5iI96k4tPxonkqM0+IDRhj1AsMU1QBvD4Zw/
NCQ8ojTxKC9TyMqOjN9MPIfIGfqeJf6vTyYznNKSlpkfALAI6QBFQlJwieoQh7P+ARwWxxThQC1qUDRPQC2rOGsbT4jlyN71GI9V
Sxp0oyibcfHzl+Yvnj5l/EvzF4d0pY1aIFrbhfGukmnJNo6VobxRq8Ix0CJHTicYjSK70RqePX8NqpQK2+VbqejNFEd4pcbGKRV0
oHvFSeoAO0+KzRk83Ew2KkU5ahg8I8XN67LDq8j2MTXhRjEXkTbc/SljgTbsu0o2irNROJQBHO2njQGSNwAgmaCeNGg77vzdWee9
ba037b3RRy/56Y91xxy660G//uODQXMse6Nwm2lmkzrT2c4EMgUAHnzwT+//wDuKh7EAnMXZfPbPhaMv6VuP29Zrow7znRaMvjyB
LE9pyTVffv7P2AUvSuczzXtiMm1R+rL55AfvvO9v/vSwIbcyrWzOm/X7GW2b3JmxlC4ahxMB4NHfvfDuDdfRPHq6lC4SMKX79YN2
3OM3f35E/1ix8IfC1MG+9i59PaM0Q0CXhsStpvavhgOKR9ocHGFDkLeSy0uFy6OWB5sPcLrgjI6qv0JTKHxOISueInP8RcO2wrg1
WbNkbbisGQNvxi8sfqzlL6+h97bPgL5w9BXeVb4y+tytP79us49urqycaSOrFHrL5ReW9ZbSi1PplOCi2fKwWblaDW2HlfMlCRn1
/u6s85T7Em3w/wZcuHPaPr/1YNs/iC/eHVvR2KYY3mrq08u0rqyYX3zBtbDlqcRFqmzGzeoGqXb5g6vUAdaRkrYBHAJ8hOgfAX2Q
zwXErYTyJ6J5fMVnHbEOxVPZtOEVP/f+prs16nR0OG3wMm/JU08sfGhaZ+W1Jm2o7iGFGbMutmDAxIkCbbRK3lBUJi4/8V3qRlDm
2ueEIWaEfe/hByuZ45yrvhl6+YJP2mYq/zqTPyC1PGlO8ytLn+VulzmLH49e3YUKLLnmmb2RjXJCrzgPu7iEz7wlT5kVjvOuuUiQ
yvVzZd3vss3AoXz0rPZEIVp0xFimVtQsT4/mdpsjfUx82xWJeFh1Zwg3w/Ys4nd+LfzZoUaUeyyeSteGpWY8fvM1AeBtG6x8x1GX
CwpHSwdRcWlDHGUV55FKKSsMSaXNl1mzr3nW+LWhkGm0aLPEe5mz+PGxAxxK5hCFim02eG/xKzf99nd8PwJkhDEHK+9e/gvKz/nD
q4I2VBVYfsE8u+0ro8/ZLD4nxqkYmEMCjrHKHOJST8XOWqq6gLwF7sxRAXbUSR71SyBVA40TalRNG+J5LNswa8Yrfu79T9x6xzJI
GyJzOC2bVcYctCna0AFH6b28yJ/7INAGmGepFKcwiAyx/boKhSM+ZEjdQa/3pEB1nbv05AytUDy+CuzIV6DVnBf2MvCLL+YeFQuf
ZTNvyVMzxq2hZI7Zx144fcr42cdeeMDJXxbfcx1zuE8doa3SObz9KX52QjLnzDIpWqZqAgu3fH7YYTkhRbKL4fzx/rds8eA/blf+
aft7b75+460r1UICzbzJpVW7sKE7T2kbZt3XC99/sIk3jMY6FKMadcuu0uZiabvnTSjuZUBoA0ISfxW9J0p/ikEjabxEmsliX/W0
lDaYyFF6YfzVYmiiC+OYfeyFyv3St909pKP5Ig3ydL3PE4sefmLRwy8sfuyFxY+9GJDP3mAznKI6wGsai3QN3jEcHrTB/1ukDf7f
6NcQHnFiqmTriI1YtGF5LwYLCkH5vmzLwTvtXTVtvGuzXSvtw8112B7aYCPeV0afM9wRv5c5ix9/cfFjL9Yqa8UpxBtVJMKwoY04
IoexO2Byhd/DbsP4oCj3FZdz0+G8hB0SYSwLzMF6YXNHvNbE9fk611Ei/nSRpDVjh59VLoZwms/AtA2lwsG0DVHhcD15FZzhjRoV
xYcaTsL9KYGoPUDaBqMNP+YwB64ZCo+Wa1vfxQaQZm3+sQW/fmzBrwcudIOXjkXTMS3C9N7DD44TE+rJHOrkh22aolL0TFm1bx7G
ocQLKQabQ/HBO+/LP+f5j9eejI/D+OIB517zLaC0JBoGXTuZKtwrVudcYfzqFJaYk6dxemOLTwLAi4uf7jlHMOwppwpHShfqO4Y2
XLCOGQAQMlL80z0nHsd2Njn+JHvdxc+HYrCsv/7793V/uu5jX4gy+o/VbrJsqfNXYLQioi4dOlNYAvIyp6Y2zI6vHv2px+gDjQaF
n+73d1757s12+/2dV0YBIBevCvV7RtWUFABmjf8Pm3thkyH4jbz4+v80Zte8WlrH6rGi+vewZZMUAGDO4v8Bi0iimuUNp4SefMFb
kTnUr9DIKpL+ce413+L7Fxzb3X8c+nkJxQOsnqN7ttUKmCMyyiizBrG+Jgg7NJeZwShxTOnLLSUnD04bbL+UOXT2u4UxpNGn5npw
hok2qkcN3dvt2IYrMpYxtc6ilQqnDft+knWtuoXBG6QN+3tpyzure8xlVUj4YtY1lG8df+l7133Pt46/NOadU6Xu9Eu2NY4afq15
rm9sgagW7n/yftJfi59YsSr17wsq6vgKrmXP8uLip4uPKbTfoWpLph06l9nOLFsKUadfNpiEo6prYJ4RmnWryws1qqAN++bEJTff
Nhz/pbvlsm988bDP3nLZudXRRmBx7ScNq140ThtsqOxaVpjwHzBQhYQ0I6cGJHJGdcwxa/x/zBr/H+tM/jDblMdzVYAFfPiFfdQ2
0JGuWY3wPSjmYadFwtDRxqAxB2W0EYs5Au2E/jKjYge1yqEebvvjgkilJ+eQATRjURp+ETAm1KB1NyF7f0q0C9XThrB/bvhLH5U2
qF8/qcOONmgbTqVZFcRb3gCAZMLIypZ5T3Vq86//+JvSn7no+MvYzsRxndeXpACw+UZb/OgXtwfdN6KQO7lbJndmQi9BLABMSKYW
v8dSw4rBwAvSebU9KopiIlkCikTQCICTkuXZpYr38srSZ6U7mpBMZbczgUxZnM1n3xLT9955/x1rvGG1Y2efYGklTWlvfdwN8Z1u
v/nz797/jveee+3F0ucTyDSeG9786Hmq44XZKyUPy+yOtmqkWDhtRiEz1YzYsHvbVT//+a4f25j9fePjTwTEyhtq8Fbtu4QIiBmk
VJlMPZdVXXePqVLfDTQ/lPrc+4L0lQlkGm+9On8K77t4LZvbsF/5Xo82ll91hVf+PQcAttniUzfe/pOyu64taXZJP6mrN54UfEH6
kpjAvDHDnS8L03mTOzP5vShvhHf4/XsZndsG6cIyDXyFq8UetuvBfF8ZwCgecPZV5/koG/01VgABVhiv0JeUyTrF0uDkIgoZakSm
OUuenNXTKl4ZfW7OkifXmfQ+XdpBietnjVtzjimhnn9P6h7iUEmWjiJt6Erp07fUpbxjO3SVRiEFAFSuosx7wPwXNzruWFmfxA4s
kyWjo+Wdg6lRplXIkOGmS3Lhl7beuUv/L1aVHrLTPnx/jfXfynY6nYTvH7KTEG+eX+eswcQVYj8Z98Wvugk7qReG21lxwptfeP2f
g/Lm4rSJ/8m7L4tBha5hJZYKh7iw8r4n7hH3Zlac8GZQJbsVCzfP/UDfxSGBvj4heFI1Us1JVhi39otLHgeAN036QL85CvnOxcLW
9elnvRWA4ys77/eNQqxo3FF7gw2Y780ceWPp05dqybW/DrlxNGV3TUqG8lYN0a4ptjDxqJ2TJbOMNhtM1LBvvfkG/FQVD+R7PR/K
Guu/9amH/872v7DHIVXcuNPwTNdPur74c5b8b+/6/d7oSoKf2IBZBA7L3r5G4Eg17b+8Gjf4zL4QkvjLqRTZIjptuI4kYtCGZ8uT
Hg9qTvLiksdXGLf2CuPWriFBWc3da8xeqMZp9LRXvL+rs4IGQ9j3UZTZY7aVW3fzVgVPBPyi9X2V1JKhkgOfac2vQw29QZEtWksb
Ya+zA20cussBldJGnc+3/sJoQwKOLOAJlce/iIRRBW0weaM/rFdxLtempnVWDkaNmphDef3FIt2vKDPGlTfaxxwK7NA9fd3nEekh
EDsikkfm1zOW8oHr5vNGZXE5oyLUiNV8mbzh2norkjeKhDFAtGH/4nvQxqG7HFApbRRNkmVvL9m+FsobvBBX2xnIHL/72yOVahv2
4btMv1KGfbSKOSq6/THHHM0oPX6Gx/ytEuywJg/JcmeQtbYmna/TogbM1Rjy4Cpq+W1LwPCFPQ757tk/GGobAHDO1bMB4Jyrv9mq
B1RvgwmhjUwHHMtKqUC2yipt9+3U2YbMEW69/LHDhTyUdr0pBPG/DLv7rQ41KqoQ+1iixxc9NHfpU2xbFt562hpKrpM2xp5X5bc/
vFAHHNWKHBWVoqakC07mgVesxHOsRGAOpcgheVWk6zfcrzJ4uyW2tuqiqyXd5w0KHjbY4UAejr9etP0RQSTOya1vrbSuvJ9OPS2c
L9xl6LvWnrjhwIF1nbRR2YtfE/dI9si+t6/YqxJB3vjtDy/87Q8vHFPT6gYiKazysfF5KwgZDZOdLBZirqQnatPUleYFj+7TtK6T
0q9wO4plM8Jyhtn3oTTsf6FO64Sl0UfkNTO0NEWl7OA1errIU4206mVN22i5yRssOUScFuv4zaoMTOLxHWlCrDlfhfiEoiocYU9C
X5+zxr1JIipxupRIu/KM3yUxc7djKQkhreS0tr32GsU2INWSVD/1dNkey5dU8XJhu5N2UDpawTk9UKMBO6dsuqV9l1/r9TTkZWPZ
uHzgFNDGukenF7893X6x8LBC195ePzk2reaF9ertl5u4nvdPEtQ1vlpDQ1aa8P+KT0h5pPyEFv9T3dqbAQ65dnOtcNw6HjcIAC8u
eSz2HaHjjVg1pfDLmqXptQ31M6d2R7jreodIEotzUt8m1xiCeOOFTeZXmqWO52zSJzirp1jU0nQz9ydlUX9xpQ1XC23RNxZ6/jqB
w/mOVhz/Zr/e/vnX/zt2f6VuMJnvMx87QaOlgqRNmv0K3h/vFzvzvpdCVdTaI3iBbwbLhoLqmvabZmmp+aSAfHO1+rotFlVEOb/9
DdpUl/ezaLb7Ci7ZmKSNAXjjg4tjb9/qEjTEyaha5AgPRAh6dY3LOrfZ4yXkaud9BJEu3mnB+heXPCa0e4z6FqHLjdj3icvKtClu
59BlyF4qeIgmGSEkdeZo0/Xj0ICcJA3aMqvGtIrS4exjix4Ko43wIdCQNuqxAtSvt2+/vFGhwoF1DVi5P8W1aPwpDTd9nc4hoENL
3udynaP9UgdXs9ugedgYQjaCt7SvojBAoe0hvR5Xa18b9S0p59sO+RQVXVln4obr+ExR8RQ2BoU2mD9lzMgbjDac0KGiIXRFFjwU
OLJ2vL/x/CntZQ6POyq8jdH7iCrcK1A1c7RWhLS3i9zWungQsD0I4n0x9jfecsiQqHdaZ2VDs+Qv+6yRNdjWtLDRLm2jlW90zLlR
ht6e37v32LtOi9+xaJSk9Ao04m14cGw5D1GyNFf79v6UuhHe7Z3Pz1PIxFtwe7sUUfekzveKUr84UraYqsOlsnUj2SPWVREXIatY
TTc6fPRHG8YKpNmocCSJ8uQwBo4YLb3LxFfrmSNjOxNdvvsyZ1nN/LueukvM0YW5/2elvWurCpXP7NrL2dPLk9UdjGD/DFnwy6se
JwQ+0MF2ma842VNPa/96vsWu028qlyp3e9bAi+S3YoXjpc5Z8qR5pAgAjy38zWMLfzNY7ZwKpdQ28y2W1uK9hd2y7Y3YV86YKWZc
9p34SgeONlwXpmhzty+18xcW+PjQvQ1ibaVj1yZIWfeEWIkeYBVFWMqA7v6UtpgZ73wMZQlhmgjP9AolZb2njdQhZVZ9ZemzyuHO
OpPeB7mFqp8cuFYhqxG6XGH5LgyRtPu+Mr/bH5bBFDaijXzs/eksXdOKE97cNvIIHB4sT1Z/OXu66iFluLwRU+GozCVsugEJAwd3
fopl98pEDnYjutsRK+HFxf+j10WyRu7HW+qw7EzH5OLO9kN802q0gmYQLoGE97A2F2N5a8Ni/4K0Q9iI0/9I/duA9v+6xv/Cgsde
WPDYP1+7j22lvX0LaCOOwgFNz1cs+XXJ0aVMypZ7kK33p+h0DiYhMqLnXK9OQjf6HDve6IjJ4kJnpVIH61UNUgeL4VD+ydAkZo1b
c+BEDj8ZoCiE6Hq6iFrIMPzCr5R2YkNhg5f/XfBLtvOe5bcZe/3/m6du5NQ8Vpz8Hy8saCqPavmTxeUmvt36dOXdEFYVaKn+aeay
4rTxlUN3Lh7D17+xSAHb3sKshQgclvdrF/lBmrorz+9pLpgBhzIlcLGKBterUl0Dqx+DhkVqtIaXuthiBw01ItOGR3/Ytv7fQOSS
dSvt0LhXJTpwRHGmdBUOh14ALRaSjbc0RuHEQeXl7GmEkf4zbnClMc/BPbWcOMAmYvC3y67iMmyEOQKkji545MuLS55YYdxa5okq
4sFDazekgYF8WIETUxt61g2uxyb6U+RlYRps+eK0FM0DtZyoAgDPL/jfWZPWnrPw8bhrWVDIrBqbXTUm4zsrVmBPqWaLWRGzJq3N
guEnkeV1eAsA7//AOx588E8LspeRUMDs+YX/7La6wVvdlC5M503uzFyczZ9Apuju990brvPgg3+aQKYszua7LBlAq9hsZ1ei77tQ
KJOT6dM6K08gUwDgy4dsqWsS195zUXhLH1q+Zd3uxyiTk+kAwFqsuRNbnM1n/1yYzqv0kns2JvoWs/LZgiOuVRc9HWcV2gYrC5bO
mziyPDdw5g7t/l//JumMA4CFS1/yVZ40Ty0qkHUqqMdabfnMxDZZZEqzRHBOU5q1PG6/WKRFfSyO/w+oe6UixZimXD6hgczRi3EZ
t7bl19406QPBa+rSIXkMOWOMXfiALArfv5PBWknEnjZCxuFzFj4e7zojt/ZONbWpY46YwadzFj4+a5KVgfnv136+rHWKrQrJpjYu
GxoudSC/93q7oaBLH5YharTkwgeONlw7w/bIG05lbvqU/bjaV96ogzagiWjBLPrDmJs+BfqY5G+cc83/m/qxmjGzhsKDocyfNyhv
SH2ZVXcWlixKWnHGsorsdZGyS6fDBajGKGfU9GStW+w6bpcf6/VsDW1wfwovhv6/bSqIvd2RtApd8zjj7G+3xyI3AxxGOIpzh0ze
mJmsYUN/syatzbaxxBwD2HPbMUctVruybmhIHkPOaEeLpWPMjUIDK6Se1UZi0Uaz4/+Koshx6oR1q7sbfTBHBNDhwNFtfL0UKOIc
ZZZjjkkgSmbsXedgBHOwF0ZayVqak81uuT8HrB0Kh1zhlg0g1E2B75n2BVBNW2e19L8Lf73CuLV9YzhcbndYBokz6i5cY5vWWVn5
Ugst9lcRb2JAUEO+H0qpsifU9f+if7lZr4oHbSjNnNQ85ix5HABezV4w2Dgn4Khuzlq1wAEVzu8n7EksR7qzbGaphHH7J0Hw/7d3
NrtNxEAA9pYlqUJEBcoPXElC4Y564OcxOPCKPAUHjuUBoqScyTaXIohIBDYHJ+5ms/E6/hnbuzOnqkqbsXc88+14PNZbB3CkIvC8
dJkJOQAO80PnPuOlnvmMOx8kU8RnKVc0egM5IAzpCBllFvtObrHf7j4rR7U6T6agjUpPeOgMbdGG3tXtevesqoe533Rxz1WrG5MZ
dvf40mh9hGU2p0yHORJCGWwdjI/9SOYxTHLjV8eOfmtS8DjHnJG4bqbfGgEyB55tQc4oWOxIxWI5Q+coeRYeakDQhronLFyhVbhX
PAraOEkenQ3zzBGmOAcOd6dkHxD2z6rXDpw5OJ5fdCugPi820hv+mUMDO8APqhi6ZoSPZkGGdYsNo20bEG0s/kzz1RgqV6jESxs8
K78k29x872lJhqPXerHc7Qub5DaI+waAqeE2nspmPGOS1qj6rlaDNkoHmx8C1dQHbrlPf33hP1w9+SSjk/V02L5k8XgTFZpghFR2
Ess280FrrPGWmYFurMQRBVEAHr2uxU6yzXxnPWq9pyNrJsvkgVCxobCgDcNIvNPJNEDoBdxR923lZ37SjJCk1xnfruaaDsd96U9q
/AAMu2Iz7693e0PQbbYNIM/OX1UuMJFFHLYvCSHD9svFOpKLY9SSGLwBcGLJZsSuCgpKFJRZsFimGiJY1JNToI2TPKGt3IapZ9MN
1f3OHowuN997R47xPz4b8GrFfgVzmPUeMMtQpHD2kyBzAEnEQVRt8uXYwd/8xPvfm4uPJY774XPhkrzmNlAQNbZpOfkru7BYbthM
PWzUizZOEnGfWaS0kc9eiLpRV5gLYiapjRGoJTlYPFvV8TMHl8VaVGXHMxzleg05dkw67+V/Plt93f8FFlKg+ExpVO4OcIttDmoQ
eyUFVvZTTGhDW25X80KSw4dt2klvWMtwqOrBjnW8CKG6mh6oqh2BnNSQqucGyz7paIYT72t1ix25hzWQHlS5Pnq8sAYdymvMTKzG
yitabEg3+jrXRDJY2F0Sal3/0B4QZC+ypHv+GtQjum2xldjWNizmANQ/yiDHxyvcd/6Y/rVyG4PaBe/4bkVuGiRVWiwLK1fhkzZg
JRzaYC5nGw44oPtwxHVHq8GZXhoCc4Dc3BtQYoCv82wzEx787u+PbDOLfVwuXVUSnkoNQg0uEottGmogbcBHZMivS72M0Blz2K8T
QebwNfPm2KGLGqUetq67FXgiN5TJLFhseHELacOX/szZbEP3tofeUrn/Yod5jsSBtnr/M5RcTgJXAxtWYLY9cCwsRXEeEpqJGoEN
nAajf31og8Tc2jyKt20aCHPwldC0VIeDgWNjchSHwSDIbHyjEhv6tBE16oHJf3g8Q+1dRdo+AAAAAElFTkSuQmCC
EOF_ART_FRAME4
base64 -d > "$config_dir/art/god1.png" <<'EOF_ART_GOD1'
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
Js2amP4/Mkg98FxpV6QAAAAASUVORK5CYII=
EOF_ART_GOD1
base64 -d > "$config_dir/art/god2.png" <<'EOF_ART_GOD2'
iVBORw0KGgoAAAANSUhEUgAAAPAAAADwCAIAAACxN37FAAAJhUlEQVR42u2dS2wVVRiAhwYlIYSVMdGwENgooDEaMKI2AW1soPJK
KYJYankKpaBiS30hPiitqFCwtqXUUtHY0lTBQkqqLEAxQjRuXOiidUE0MS7ZuXFxyElj753eeZ/zn+9b/Jk2lzNzz/345z//TOdO
mj51ngcghSKmABAaICr1DdsQGgyi+VBDRJuTcBqhIbzNoZ1uamzTMV4msSiE0E7X7Wk07agQGlgUAiA0xMXlK31Mwli6ew4htN02
4/T/bNZOI7RlPLawQkfwPK+qco+OLAqBGhoAoXPy+BOPuDbdwxdP4ZxMoZXNTjmtbE7C6XNDXaicttCrK5aM/fHbb77X0RFKFq/X
MXabcTrVRaG2+XTfeSY9iQy9tLSaefDS7HKsrliCzSCn5LDF5itXB9ACoYWgbMZphBbCwgWrdIyL995/hYkVWEO7ibb55ZcOMBtk
aOtRHmMzGRqADA0IzRSAP0+WFiM0iLLZIqcR2i3WP7si0OsvDF3SkUUhGGrzqU+/ooaGgmhsqivkZR+1vZ3+sSmPBdtMhk7K5ob6
5gltvmfO7MXF65g05zL0+Qvdtsym8tjfZs/zdmx7/Z45swf6h2pqK1HQrQytbV7yZJWwqa+prTzW0oOCzpUc5y90y7MZqKHt5q/h
2+8o+Zt5oIYGI6jeVIHQcJNrHTd0tNdmK5xGaJiYrs4+HRHa++6H044LMWPmLB2tdhqhb9qM0yBE6EcfXq2jywX0+G2wteRw2WZg
UQiQgNDHPn6L2Ym33qDqyExoZTNOx8LY5obVjQ6Lha55/g0dASyCezkSrzf+l5Wvj454njd/yzTmh0UhAEIDQifE1Z/PMOMgRGhl
sztO5yyg9W9o3lkv9IIHlusIkBCTPc/b8Fz5yU/6U3PaHWaWnc39+7ne6OAy5EuCSTt3vKm2VqwsWblsq7C3d7R1/87t+1Le6T9/
fl74i2+7kycZxCr09KnzNjxXvmJlifpZktNHW/erjXScDuQxZicotNr68mw7GTorm3E6fqEhQ5XRejxrni7r/WIw6L/iwopZNic0
po0264jQFtuM0wqVm0NkaEoOc52j9ggBGdrcDEqeRmhPmGc4jdDSDMNphJbmFk7HIPTuF6rTPI6UdwduCa30Sk2ylHdnY5okSUcS
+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
6ZQ15OuoMAAAAABJRU5ErkJggg==
EOF_ART_GOD2
base64 -d > "$config_dir/art/god3.png" <<'EOF_ART_GOD3'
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
EOF_ART_GOD3
base64 -d > "$config_dir/art/god4.png" <<'EOF_ART_GOD4'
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
EOF_ART_GOD4
base64 -d > "$config_dir/art/god5.png" <<'EOF_ART_GOD5'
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
AAAAAElFTkSuQmCC
EOF_ART_GOD5
ok_msg "首页真彩主视觉原创图已写入（星云星球/巨眼开场帧/五神守护，chafa 真彩渲染带缓存）"

section "第 8 步：写入简体中文 Zsh 环境"
cat > "$HOME/.zshrc" <<'EOF'
# 神楽坂妖夢 · Yōmu Termux
# 星球是秩序，星云是浪漫，克苏鲁是深渊。

export LANG=zh_CN.UTF-8
export LANGUAGE=zh_CN:zh:en_US:en
export LC_MESSAGES=zh_CN.UTF-8
export TZ=Asia/Shanghai
# 中国大陆网络：HuggingFace 走国内镜像（用户已配置则不覆盖）
[[ -z "${HF_ENDPOINT:-}" ]] && export HF_ENDPOINT=https://hf-mirror.com
export EDITOR=nano
export VISUAL=nano
command -v nvim >/dev/null 2>&1 && export EDITOR=nvim VISUAL=nvim
export PAGER=less
export LESS='-R -i -M'
export CLICOLOR=1
export COLORTERM=truecolor
export TERM=xterm-256color

HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_REDUCE_BLANKS
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP

autoload -Uz compinit
compinit -d "$HOME/.zcompdump"
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:descriptions' format '%F{magenta}🎀 %d%f'
zstyle ':completion:*:warnings' format '%F{red}没有找到匹配项%f'

bindkey -e
bindkey '^[[A' up-line-or-history
bindkey '^[[B' down-line-or-history
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char

# 插件：补全、历史建议、语法高亮
plugin_dir="$HOME/.local/share/yomu-termux/plugins"
[[ -d "$plugin_dir/zsh-completions/src" ]] && fpath=("$plugin_dir/zsh-completions/src" $fpath)
[[ -r "$plugin_dir/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && source "$plugin_dir/zsh-autosuggestions/zsh-autosuggestions.zsh"
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#64748B'
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# 常用英文别名
alias ll='eza -lah --icons=always --group-directories-first --time-style=long-iso'
alias la='eza -a --icons=always --group-directories-first'
alias lt='eza --tree --level=3 --icons=always --group-directories-first'
alias cat='bat --paging=never --style=numbers,changes,header'
alias grep='grep --color=auto'
alias df='df -h'
alias du='du -h'
alias free='free -h'
alias ports='ss -tulpn'
alias myip='curl -s https://ifconfig.me; echo'
alias cls='clear'
alias reload='exec zsh'

# 简体中文命令
更新系统() { 全面升级; }
安装软件() { _yomu_timeout 900 "安装软件 $*" pkg install -y "$@"; }
卸载软件() { pkg uninstall -y "$@"; }
搜索软件() { pkg search "$@"; }
软件信息() { pkg show "$@"; }
清理缓存() { apt clean && echo '🎀 缓存已清理'; }
文件列表() { eza -lah --icons=always --group-directories-first --time-style=long-iso "$@"; }
树状目录() { eza --tree --level="${1:-3}" --icons=always --group-directories-first; }
查看文件() { bat --style=numbers,changes,header "$@"; }
查找文件() { fd "$@"; }
查找文字() { rg -n --hidden --glob '!.git/*' "$@"; }
系统信息() { _yomu_home; }
存储信息() { df -h; }
网络地址() { ip -brief address; }
当前时间() { date '+%Y年%m月%d日 %H:%M:%S %A'; }
回到家目录() { cd "$HOME"; }
上一级() { cd ..; }

# ===== 上限版 v2/v3：toilet / chafa / tmux / Termux:API / 动画 / TUI =====
_yomu_has() { command -v "$1" >/dev/null 2>&1; }
# v8.2.2 网络等待熔断：git 低速判死 + 长命令心跳/超时熔断，画面绝不静止挂死
export GIT_HTTP_LOW_SPEED_LIMIT=1024 GIT_HTTP_LOW_SPEED_TIME=30 GIT_TERMINAL_PROMPT=0
_yomu_timeout() {
  # $1=超时秒 $2=中文标签 其余=命令。超时杀进程树返回 124；每 10 秒心跳一行。
  local secs="$1" label="$2"; shift 2
  echo "✦ $label（心跳守护，超时熔断 ${secs} 秒）……"
  "$@" &
  local pid=$! start=$SECONDS elapsed rc=0
  while kill -0 "$pid" 2>/dev/null; do
    sleep 1
    elapsed=$((SECONDS - start))
    if (( elapsed >= secs )); then
      echo "⚠ 「$label」已等 ${elapsed} 秒达到超时上限，熔断终止并隔离处理（不是死机）。"
      pkill -TERM -P "$pid" 2>/dev/null; kill -TERM "$pid" 2>/dev/null; sleep 2
      pkill -KILL -P "$pid" 2>/dev/null; kill -KILL "$pid" 2>/dev/null
      wait "$pid" 2>/dev/null; return 124
    fi
    (( elapsed > 0 && elapsed % 10 == 0 )) && echo "✦ 心跳：$label 进行中，已等 ${elapsed} 秒（超时熔断 ${secs} 秒）"
  done
  wait "$pid" || rc=$?
  return $rc
}

# Termux:API 守卫式调用：没有同来源 Termux:API 附加应用或权限时静默跳过，
# 后台执行不阻塞、不刷权限弹窗、不让命令失败。
_yomu_toast() {
  _yomu_has termux-toast || return 0
  ( termux-toast "$1" >/dev/null 2>&1 & ) 2>/dev/null
  return 0
}
_yomu_vibrate() {
  _yomu_has termux-vibrate || return 0
  ( termux-vibrate -d "${1:-60}" >/dev/null 2>&1 & ) 2>/dev/null
  return 0
}
震动() { _yomu_vibrate "${1:-200}"; }
通知() {
  if _yomu_has termux-notification; then
    termux-notification --title '🎀 Yōmu Termux' --content "${1:-星云是浪漫}" >/dev/null 2>&1 \
      || echo '⚠ 通知发送失败：请确认已安装同来源 Termux:API 并授予通知权限。'
  else
    echo '⚠ 未检测到 Termux:API 命令；需要同来源安装 Termux:API 附加应用。'
  fi
}
朗读() {
  if _yomu_has termux-tts-speak; then
    termux-tts-speak "${1:-星球是秩序，星云是浪漫，克苏鲁是深渊。}" >/dev/null 2>&1 \
      || echo '⚠ 朗读失败：请确认 Termux:API 与系统语音引擎可用。'
  else
    echo '⚠ 未检测到 Termux:API 命令；需要同来源安装 Termux:API 附加应用。'
  fi
}
电池() {
  if _yomu_has termux-battery-status; then
    termux-battery-status 2>/dev/null | jq -r '"🔋 电量 \(.percentage)% · 状态 \(.status) · 健康 \(.health) · 温度 \(.temperature)℃"' 2>/dev/null \
      || echo '⚠ 电池信息读取失败：请确认 Termux:API 附加应用可用。'
  else
    echo '⚠ 未检测到 Termux:API 命令；需要同来源安装 Termux:API 附加应用。'
  fi
}

# ===== v8.2.3 首页仪式上限：原创星云主视觉 + 单栏系统卡，竖屏绝不折行 =====
# 学社区 dotfiles 天花板（自定义 logo/渐变大字/星轨边框/动态问候），全部第一方原创。
# 宽度分档：窄 <50 列 / 中 50-79 / 宽 >=80（横屏、tmux 同样不破版）。
_yomu_cols() {
  local c="${COLUMNS:-0}"
  (( c < 20 )) && c="$(tput cols 2>/dev/null || echo 48)"
  (( c < 20 )) && c=48
  echo "$c"
}
# 按字符数截断加省略号（值域以 ASCII 为主，CJK 已在设计时预留双宽）
_yomu_trunc() {
  local v="$1" max="$2"
  if (( ${#v} > max )); then echo "${v[1,$((max-1))]}…"; else echo "$v"; fi
}
_yomu_orbit_line() {
  # 星轨分隔线：✦ · ─ 交织，长度贴合列宽
  local cols="$1" i out=""
  for (( i=0; i<cols-2; i++ )); do
    case $(( i % 9 )) in
      0) out+="✦" ;; 4) out+="·" ;; *) out+="─" ;;
    esac
  done
  printf '\033[38;2;124;93;250m%s\033[0m\n' "$out"
}
# v8.3.0 真彩主视觉：chafa 半块真彩渲染原创图，缓存命中零渲染；
# chafa/图片不可用、窄屏、非 tty 自动回退线框字符画。
_yomu_art_cache() {
  # $1=图名 $2=宽 $3=高；输出缓存文件路径，失败返回非零
  local name="$1" w="$2" h="$3"
  local png="$HOME/.config/yomu-termux/art/${name}.png"
  local dir="$HOME/.cache/yomu-termux"
  local cache="$dir/${name}-${w}x${h}.ans"
  [[ -f "$png" ]] || return 1
  command -v chafa >/dev/null 2>&1 || return 1
  if [[ -f "$cache" && "$cache" -nt "$png" ]]; then echo "$cache"; return 0; fi
  mkdir -p "$dir" 2>/dev/null || return 1
  if chafa --format=symbols --symbols=half --colors=full --size="${w}x${h}" \
       --stretch --animate=off --work=5 "$png" > "$cache.tmp" 2>/dev/null \
     && [[ -s "$cache.tmp" ]]; then
    mv "$cache.tmp" "$cache" && { echo "$cache"; return 0; }
  fi
  rm -f "$cache.tmp" 2>/dev/null
  return 1
}
_yomu_home_art() {
  local cols="$1" w h cache pad
  if [[ -t 1 ]] && (( cols >= 40 )); then
    w=$(( cols - 2 )); (( w > 72 )) && w=72
    h=$(( w * 420 / 720 / 2 )); (( h < 8 )) && h=8
    cache="$(_yomu_art_cache home-main "$w" "$h")" && {
      pad=$(( (cols - w) / 2 )); (( pad < 0 )) && pad=0
      while IFS= read -r line; do printf '%*s%s\n' "$pad" '' "$line"; done < "$cache"
      return 0
    }
  fi
  _yomu_home_art_fallback "$cols"
}
_yomu_home_anim() {
  # 开场仪式：星云汇聚、巨眼睁开四帧真彩动画，约 0.9 秒；
  # YOMU_HOME_ANIM=0 关闭；任意键可跳过（帧间非阻塞读键）。
  local cols="$1" w h f cache pad key
  [[ -t 1 && "${YOMU_HOME_ANIM:-1}" != '0' ]] || return 0
  (( cols >= 40 )) || return 0
  w=$(( cols - 2 )); (( w > 72 )) && w=72
  h=$(( w * 420 / 720 / 2 )); (( h < 8 )) && h=8
  pad=$(( (cols - w) / 2 )); (( pad < 0 )) && pad=0
  printf '\033[2J\033[H\033[?25l'
  for f in frame1 frame2 frame3 frame4; do
    cache="$(_yomu_art_cache "$f" "$w" "$h")" || break
    printf '\033[H'
    while IFS= read -r line; do printf '%*s%s\033[K\n' "$pad" '' "$line"; done < "$cache"
    if (( cols >= 56 )); then printf '\033[38;2;216;180;254m        万物归一，一即万物 · 巨眼睁开（任意键跳过）\033[0m\033[K\n'; else printf '\033[38;2;216;180;254m  万物归一 · 巨眼睁开\033[0m\033[K\n'; fi
    if read -t 0.22 -k 1 key 2>/dev/null; then break; fi
  done
  printf '\033[?25h'
}
_yomu_god_thumb() {
  # 今日守护真彩小图（12x6 半块），不可用时静默跳过
  local gi="$1" cache
  [[ -t 1 ]] || return 0
  cache="$(_yomu_art_cache "god${gi}" 12 6)" && cat "$cache"
}
_yomu_home_art_fallback() {
  # 原创主视觉（降级线框版）：星云环绕星球、蝴蝶结徽记、巨眼半睁（蓝紫粉渐变逐行）
  local cols="$1"
  local -a lines colors
  if (( cols >= 80 )); then
    lines=(
'        ✦        ·        ╭──────────────────╮        ·        ✦'
'     ·       ✦      ╭─────╯   .-~~~~~~~~-.    ╰─────╮      ✦       ·'
'  ✦        ·       (        .~    ◉       ~.        )       ·        ✦'
'      ·      ✦      ╰─────╮   `-..____..-`    ╭─────╯      ✦      ·'
'        ✦        ·        ╰─────╮  🪐  ╭─────╯        ·        ✦'
'     ·       ✦            🎀  ╰──────────────────╯  🎀            ✦       ·'
    )
  elif (( cols >= 50 )); then
    lines=(
'      ✦      ·    ╭────────────╮    ·      ✦'
'   ·     ╭───────╯  .-~~~~~~-.  ╰───────╮     ·'
'  ✦     (       .~    ◉      ~.       )     ✦'
'   ·     ╰───────╮  `-..__..-`  ╭───────╯     ·'
'      ✦      ·    ╰──╮  🪐  ╭──╯    ·      ✦'
'            🎀    ╰────────────╯    🎀'
    )
  else
    lines=(
'    ✦    ·  ╭──────────╮  ·    ✦'
'  ·    ╭────╯ .-~~~~-. ╰────╮    ·'
' ✦    (     .~   ◉    ~.     )    ✦'
'  ·    ╰────╮ `-..__..-` ╭────╯    ·'
'    ✦    ·  ╰─╮  🪐  ╭─╯  ·    ✦'
'          🎀 ╰──────────╯ 🎀'
    )
  fi
  colors=(124 139 167 192 217 244)
  local i
  for (( i=1; i<=${#lines[@]}; i++ )); do
    printf '\033[38;2;%s;93;250m%s\033[0m\n' "${colors[$i]}" "${lines[$i]}"
  done
}
_yomu_home_wordmark() {
  # YŌMU 方块大字标，逐行蓝→紫→粉渐变（原创字形排版）
  local -a rows=(
'█   █  █▀▀█  █▀▄▀█  █   █'
' █ █   █  █  █ █ █  █   █'
'  █    █▄▄█  █   █  █▄▄▄█'
  )
  local -a cols_rgb=('103;232;249' '167;139;250' '244;114;182')
  local shift=$(( $(date +%S) % 3 ))
  local i pad=$(( ($1 - 25) / 2 )); (( pad < 0 )) && pad=0
  for (( i=1; i<=3; i++ )); do
    printf '%*s\033[1;38;2;%sm%s\033[0m\n' "$pad" '' "${cols_rgb[$(( (i + shift - 1) % 3 + 1 ))]}" "${rows[$i]}"
  done
}
_yomu_home_greeting() {
  local h=$((10#$(date +%H))) g
  if   (( h < 5 ));  then g='凌晨好，深渊与你同醒'
  elif (( h < 8 ));  then g='清晨好，星云初醒'
  elif (( h < 11 )); then g='上午好，星球运转如常'
  elif (( h < 14 )); then g='午间好，稍作休整'
  elif (( h < 18 )); then g='下午好，浪漫不散场'
  elif (( h < 22 )); then g='晚上好，星轨正亮'
  else g='夜深了，深渊守夜'; fi
  echo "$g"
}

# v8.2.4 首页数据根治（真机样本）：df 长路径折行、sysfs 电池路径差异、
# ip 输出差异、/proc/uptime 不可读，全部多路解析兜底，绝不显示假 0。
_yomu_df_store() {
  local out=''
  # df -P 强制单行；解析兼容折行（数字行 5 字段）与标准 6 字段
  out="$(df -Pk "$HOME" 2>/dev/null | awk '
    NR>1 && $2 ~ /^[0-9]+$/ && $4 ~ /^[0-9]+$/ { t=$2; a=$4 }
    NR>1 && NF==5 && $1 ~ /^[0-9]+$/ && $3 ~ /^[0-9]+$/ { t=$1; a=$3 }
    END { if (t>0) printf "剩余 %.1f GB / 共 %.1f GB", a/1048576, t/1048576 }')"
  [[ -n "$out" ]] && { echo "$out"; return 0; }
  out="$(df -k "$HOME" 2>/dev/null | awk '
    NR>1 && $2 ~ /^[0-9]+$/ && $4 ~ /^[0-9]+$/ { t=$2; a=$4 }
    NR>1 && NF==5 && $1 ~ /^[0-9]+$/ && $3 ~ /^[0-9]+$/ { t=$1; a=$3 }
    END { if (t>0) printf "剩余 %.1f GB / 共 %.1f GB", a/1048576, t/1048576 }')"
  [[ -n "$out" ]] && { echo "$out"; return 0; }
  # df -h 人类格式兜底（带 G/M/T 后缀换算）
  df -h "$HOME" 2>/dev/null | awk '
    function gb(v,   n,u) { n=v; sub(/[KMGT]$/,"",n); u=substr(v,length(v),1);
      if (u=="T") return n*1024; if (u=="G") return n; if (u=="M") return n/1024; if (u=="K") return n/1048576; return n/1073741824 }
    NR>1 && $2 ~ /^[0-9.]+[KMGT]$/ { t=gb($2); a=gb($4) }
    NR>1 && NF==5 && $1 ~ /^[0-9.]+[KMGT]$/ { t=gb($1); a=gb($3) }
    END { if (t>0) printf "剩余 %.1f GB / 共 %.1f GB", a, t }'
}
_yomu_battery() {
  setopt localoptions nullglob
  local base="${YOMU_POWER_SUPPLY_DIR:-/sys/class/power_supply}" d cap st json pct
  for d in "$base"/battery "$base"/Battery "$base"/*; do
    [[ -r "$d/capacity" ]] || continue
    cap="$(cat "$d/capacity" 2>/dev/null)"
    case "$cap" in ''|*[!0-9]*) continue ;; esac
    st="$(cat "$d/status" 2>/dev/null)"
    case "$st" in
      Charging) echo "$cap% · 充电中" ;; Full) echo "$cap% · 已充满" ;;
      Discharging) echo "$cap% · 放电中" ;; *) echo "$cap%" ;;
    esac
    return 0
  done
  if command -v termux-battery-status >/dev/null 2>&1; then
    json="$(timeout 3 termux-battery-status 2>/dev/null)"
    pct="$(printf '%s' "$json" | grep -oE '"percentage":[[:space:]]*[0-9]+' | grep -oE '[0-9]+$')"
    if [[ -n "$pct" ]]; then
      case "$json" in
        *'"status": "CHARGING"'*|*'"status":"CHARGING"'*) echo "$pct% · 充电中" ;;
        *'"status": "FULL"'*|*'"status":"FULL"'*) echo "$pct% · 已充满" ;;
        *) echo "$pct%" ;;
      esac
      return 0
    fi
  fi
  if command -v dumpsys >/dev/null 2>&1; then
    pct="$(timeout 3 dumpsys battery 2>/dev/null | awk '/level:/{print $2; exit}')"
    case "$pct" in ''|*[!0-9]*) ;; *) echo "$pct%"; return 0 ;; esac
  fi
  echo '未知'
}
_yomu_lan() {
  local all='' ipaddr
  all="$(ip -4 -o addr show scope global 2>/dev/null)"
  [[ -z "$all" ]] && all="$(ip -4 addr show 2>/dev/null)"
  [[ -z "$all" ]] && all="$(ifconfig 2>/dev/null)"
  [[ -z "$all" ]] && all="$(hostname -I 2>/dev/null)"
  for ipaddr in $(printf '%s' "$all" | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | grep -E '^(192\.168\.|10\.|172\.(1[6-9]|2[0-9]|3[01])\.)'); do
    echo "$ipaddr"; return 0
  done
  echo '未连接'
}
_yomu_uptime_sec() {
  local sec=''
  sec="$(awk '{printf "%d", $1}' /proc/uptime 2>/dev/null)"
  case "$sec" in ''|*[!0-9]*|0)
    local btime now
    btime="$(awk '/^btime /{print $2}' /proc/stat 2>/dev/null)"
    now="$(date +%s)"
    case "$btime" in ''|*[!0-9]*) sec=0 ;; *) sec=$(( now - btime )) ;; esac
    ;;
  esac
  (( sec < 0 )) && sec=0
  echo "$sec"
}
_yomu_home_syscard() {
  # 单栏紧凑中文系统卡：标签值同行、长值截断、真实剩余储存、局域网一条
  local cols="$1" vmax=$(( cols - 16 )); (( vmax < 18 )) && vmax=18
  local model android kernel up pkgs shellv term cpu mem store batt lan now
  model="$(getprop ro.product.marketname 2>/dev/null)"
  [[ -z "$model" ]] && model="$(getprop ro.product.model 2>/dev/null)"
  [[ -z "$model" ]] && model="$(uname -m)"
  android="Android $(getprop ro.build.version.release 2>/dev/null)"
  [[ "$android" == 'Android ' ]] && android="$(uname -s)"
  kernel="$(uname -r)"; kernel="${kernel%%-*}"
  local upsec; upsec="$(_yomu_uptime_sec)"
  up="$(( upsec / 86400 ))天 $(( upsec % 86400 / 3600 ))时 $(( upsec % 3600 / 60 ))分"
  pkgs="$(grep -c '^Package:' "${PREFIX:-/data/data/com.termux/files/usr}/var/lib/dpkg/status" 2>/dev/null || echo '?')"
  shellv="zsh ${ZSH_VERSION:-}"
  term="Termux ${TERMUX_VERSION:-}"
  cpu="$(getprop ro.soc.model 2>/dev/null)"
  [[ -z "$cpu" ]] && cpu="$(grep -m1 -E '^(Hardware|model name)' /proc/cpuinfo 2>/dev/null | cut -d: -f2 | sed 's/^ //')"
  [[ -z "$cpu" ]] && cpu="$(uname -m)"
  local mt ma
  mt="$(awk '/^MemTotal:/{print $2}' /proc/meminfo 2>/dev/null)"
  ma="$(awk '/^MemAvailable:/{print $2}' /proc/meminfo 2>/dev/null)"
  if [[ -n "$mt" && -n "$ma" ]]; then
    mem="$(awk -v t="$mt" -v a="$ma" 'BEGIN{printf "%.1f/%.1f GiB (%d%%)", (t-a)/1048576, t/1048576, (t-a)*100/t}')"
  else mem='未知'; fi
  store="$(_yomu_df_store)"
  [[ -z "$store" ]] && store='未知'
  batt="$(_yomu_battery)"
  lan="$(_yomu_lan)"
  now="$(date '+%Y-%m-%d %H:%M')"
  local -a labels=(设备 系统 内核 运行 软件包 终端 处理器 内存 储存 电池 局域网 时间)
  local -a values=("$model" "$android" "$kernel" "$up" "$pkgs 个" "$shellv · $term" "$cpu" "$mem" "$store" "$batt" "$lan" "$now")
  local i
  for (( i=1; i<=${#labels[@]}; i++ )); do
    printf '  \033[38;2;216;180;254m%s\033[0m ◆ %s\n' "${labels[$i]}" "$(_yomu_trunc "${values[$i]}" "$vmax")"
  done
}
_yomu_home() {
  local cols; cols="$(_yomu_cols)"
  # 开场仪式：星云汇聚、巨眼睁开四帧真彩（可关 YOMU_HOME_ANIM=0，任意键跳过）
  _yomu_home_anim "$cols"
  clear
  _yomu_orbit_line "$cols"
  _yomu_home_art "$cols"
  _yomu_home_wordmark "$cols"
  printf '\033[38;2;244;114;182m      🎀 神楽坂妖夢 · Yōmu Termux 星云终端 🎀\033[0m\n'
  if (( cols >= 50 )); then
    printf '\033[38;2;103;232;249m   🪐 星球是秩序 · 星云是浪漫 · 👁 克苏鲁是深渊\033[0m\n'
  else
    printf '\033[38;2;103;232;249m  🪐 星球秩序 · 星云浪漫 · 👁 克苏鲁深渊\033[0m\n'
  fi
  printf '\033[38;2;216;180;254m        万物归一，一即万物\033[0m\n'
  local -a gods=(克苏鲁 黄衣之王哈斯塔 克图格亚 奈亚拉托提普 犹格索托斯)
  local -a god_marks=('· 触手之主' '· 黄衣褶皱' '· 活火焰' '· 千面窃笑' '· 光球门扉')
  local gi=$(( $(date +%j) % 5 + 1 ))
  local -a wk=(星期一 星期二 星期三 星期四 星期五 星期六 星期日)
    if (( cols >= 50 )); then
    printf '  ✦ %s，妖夢 · %s %s\n' "$(_yomu_home_greeting)" "$(date '+%m月%d日')" "${wk[$(date +%u)]}"
  else
    printf '  ✦ %s · %s %s\n' "$(_yomu_home_greeting)" "$(date '+%m月%d日')" "${wk[$(date +%u)]}"
  fi
  printf '  👁 今日守护：%s %s\n' "${gods[$gi]}" "${god_marks[$gi]}"
  _yomu_god_thumb "$gi"
  if (( cols >= 80 )); then
    printf '  五神环绕：克苏鲁 · 哈斯塔 · 克图格亚 · 奈亚拉托提普 · 犹格索托斯\n'
  fi
  _yomu_orbit_line "$cols"
  _yomu_home_syscard "$cols"
  _yomu_orbit_line "$cols"
  local fail_file="$HOME/.config/yomu-termux/安装失败清单.txt" fail_n=0
  [[ -f "$fail_file" ]] && fail_n="$(grep -c '^失败' "$fail_file" 2>/dev/null || echo 0)"
  if (( fail_n > 0 )); then
    printf '\033[38;2;251;191;36m  ⚠ 失败清单还有 %s 项未清，运行「补回组件」\033[0m\n' "$fail_n"
  fi
  [[ -f "$HOME/.config/yomu-termux/ota-notice.txt" ]] && \
    printf '\033[38;2;103;232;249m  📡 OTA 有新版提示，见下方或运行「OTA更新」\033[0m\n'
  if (( cols >= 64 )); then
    printf '  🎀 中文帮助 · 仪式菜单 · 上限菜单 · 深渊 · 待机 · OTA更新\n'
  else
    printf '  🎀 中文帮助 · 仪式菜单 · 上限菜单\n'
    printf '     深渊 · 待机 · OTA更新 · 刚需体检\n'
  fi
}
_yomu_banner() { _yomu_home; }
星云() { _yomu_home; }
首页() { _yomu_home; }

# chafa 终端看图：真彩色字符网格渲染图片
看图() {
  if (( $# == 0 )); then
    echo '用法：看图 图片路径（英文：view-image 图片路径）'
    return 1
  fi
  if _yomu_has chafa; then
    chafa --format=symbols --symbols=block+border+solid --work=5 "$@" \
      || chafa "$@"
  else
    echo '⚠ chafa 未安装，可执行：pkg install chafa'
    return 1
  fi
}

# ===== v8.1 深渊日常仪式：五神图鉴 / 巨眼窥视 / 深渊升级（全部第一方原创字符画）=====
# 强特效仅用户主动触发；待机默认安稳不跳动，绝不影响正常操作。
_yomu_god_art() {
  case "$1" in
    1) printf '%s\n' '        .-~~~~-.' '       /  o  o  \' '      |   ~~~~   |   克苏鲁 · 触手之主' '   ~~~~\  ||||  /~~~~' '  ~~~~~~\/~~~~\/~~~~~~' ;;
    2) printf '%s\n' '         /\' '        /  \' '       / /\ \' '      / /  \ \   黄衣之王哈斯塔 · 黄衣褶皱' '     /_/____\_\' '    ~~~~~~~~~~~~' ;;
    3) printf '%s\n' '        (  )' '       ) )( (' '      (  \/  )   克图格亚 · 活火焰' '       \/\/\/' '      ~~~~~~~~' ;;
    4) printf '%s\n' '       .-~~~~-.' '      /  ^  ^  \' '      |  \____/  |  奈亚拉托提普 · 千面窃笑' '       \  ~~~~  /' '        `-....-`' ;;
    *) printf '%s\n' '      o   .   o' '    .   .-""-.   .' '   o   /  ✦✦  \   o  犹格索托斯 · 光球门扉' '    .   `-..-`   .' '      o   .   o' ;;
  esac
}
_yomu_eye_art() {
  local pupil="${2:-◉}"
  case "$1" in
    0) printf '%s\n' '          .-~~~~~~~~-.' '       .~   ~~~~~~~~   ~.' '        `-..________..-`   巨眼闭合' ;;
    1) printf '%s\n' '          .-~~~~~~~~-.' "       .~     ${pupil}       ~.   巨眼半睁" '        `-..________..-`' ;;
    *) printf '%s\n' '          .-~~~~~~~~-.' '       .~   .-~~~~-.   ~.' "      (     (   ${pupil}    )     )  巨眼全睁 · 深渊凝视" '       `~   `-....-`   ~`' '          `-~~~~~~~~-`' ;;
  esac
}
五神图鉴() {
  local -a whispers=('低语：沉睡之城的潮汐在字符间涨落……' '低语：黄衣之下，无人敢直视王座……' '低语：火焰不是燃烧，是它在呼吸……' '低语：千面窃笑，每一面都是谎言与真相……' '低语：门扉即是它，它即是门扉……')
  local i
  trap 'return 130' INT
  for i in 1 2 3 4 5; do
    clear
    printf '[38;2;192;132;252m👁 五神图鉴（%s/5）· 原创剪影 · Ctrl+C 退出[0m\n\n' "$i"
    _yomu_god_art "$i"
    printf '\n[38;2;167;139;250m%s[0m\n' "${whispers[$i]}"
    sleep 1
  done
  printf '\n[38;2;251;191;36m✦ 万物归一，一即万物 ✦[0m\n'
  trap - INT
}
巨眼窥视() {
  local duration="${1:-8}" i=0
  local -a pupils=('◉' '◉ ' ' ◉' '◉' '◎' '◉')
  trap 'return 130' INT
  _yomu_eye_art 0; sleep 0.6
  clear; _yomu_eye_art 1 '◉'; sleep 0.6
  local end=$(( SECONDS + duration ))
  while (( SECONDS < end )); do
    clear
    printf '[38;2;248;113;113m👁 巨眼窥视 · 瞳孔转动 · 眨眼在即 · Ctrl+C 退出[0m\n\n'
    if (( i % 7 == 6 )); then _yomu_eye_art 0; else _yomu_eye_art 2 "${pupils[$(( i % 6 + 1 ))]}"; fi
    printf '\n[38;2;192;132;252m低语：它看见你了，妖夢。🎀[0m\n'
    i=$(( i + 1 ))
    sleep 0.45
  done
  clear; _yomu_eye_art 1 '◉'; sleep 0.5
  clear; _yomu_eye_art 0
  printf '[38;2;251;191;36m✦ 巨眼闭合，深渊暂退 ✦[0m\n'
  trap - INT
}

深渊() {
  printf '[38;2;192;132;252m👁 深渊正在凝视……五神轮换 · 巨眼睁开 · 按 Ctrl+C 退出。[0m\n'
  _yomu_vibrate 80
  trap 'return 130' INT
  _yomu_eye_art 0; sleep 0.6
  clear; _yomu_eye_art 1 '◉'; sleep 0.6
  clear; _yomu_eye_art 2 '◉'; sleep 0.8
  local i
  for i in 1 2 3 4 5; do
    clear
    printf '[38;2;192;132;252m👁 深渊守护（%s/5）[0m\n\n' "$i"
    _yomu_god_art "$i"
    sleep 0.8
  done
  trap - INT
  if _yomu_has cmatrix; then
    cmatrix -b -C blue
  else
    星雨
  fi
}


# 星雨：自写 ANSI 动画。无参数持续运行，Ctrl+C 退出；带秒数自动结束。
星雨() {
  local duration="${1:-0}"
  local cols="${COLUMNS:-80}"
  (( cols < 10 )) && cols=80
  local -a colors=('167;139;250' '244;114;182' '103;232;249' '251;191;36' '192;132;252')
  local -a glyphs=('✦' '✧' '⋆' '·' '🪐')
  local i=0 pos
  trap 'return 130' INT
  local end=$(( SECONDS + duration ))
  while (( duration == 0 || SECONDS < end )); do
    pos=$(( RANDOM % cols ))
    printf '[38;2;%sm%*s%s[0m
' "${colors[$(( i % 5 + 1 ))]}" "$pos" '' "${glyphs[$(( i % 5 + 1 ))]}"
    i=$(( i + 1 ))
    sleep 0.08
  done
  trap - INT
}

管道() {
  if _yomu_has pipes.sh; then
    pipes.sh
  elif _yomu_has pipes; then
    pipes
  else
    echo '⚠ pipes.sh 未安装，可执行：pkg install pipes.sh'
    return 1
  fi
}

# 水族馆：有 asciiquarium 就用它（官方源未打包，默认走自写轻动画），Ctrl+C 退出。
水族馆() {
  if _yomu_has asciiquarium; then
    asciiquarium
    return $?
  fi
  local -a frames=(
    '  ><(((º>        🐠            <º)))><  '
    '     ><(((º>       🐠         <º)))><     '
    '        ><(((º>      🐠      <º)))><        '
    '           ><(((º>     🐠   <º)))><           '
    '        ><(((º>      🐠      <º)))><        '
    '     ><(((º>       🐠         <º)))><     '
  )
  local i=0
  trap 'return 130' INT
  clear
  printf '[38;2;103;232;249m🌊 星海水族馆 · Ctrl+C 退出[0m

'
  while true; do
    printf '
[38;2;167;139;250m%s[0m' "${frames[$(( i % 6 + 1 ))]}"
    i=$(( i + 1 ))
    sleep 0.35
  done
}

仪式() {
  星云
  星雨 2 || return 130
  printf '
[38;2;251;191;36m✦ 仪式完成：简体中文 · 蓝紫星云 · 蝴蝶结 · 深渊偶现 ✦[0m
'
  _yomu_toast '🎀 仪式完成，妖夢'
  _yomu_vibrate 60
}

# tmux 星云会话：星球 / 星云 / 深渊 三窗口
星云会话() {
  if ! _yomu_has tmux; then
    echo '⚠ tmux 未安装，可执行：pkg install tmux'
    return 1
  fi
  if tmux has-session -t yomu 2>/dev/null; then
    tmux attach-session -t yomu
  else
    tmux new-session -d -s yomu -n 星球
    tmux new-window -t yomu -n 星云
    tmux new-window -t yomu -n 深渊
    tmux select-window -t yomu:星球
    tmux attach-session -t yomu
  fi
}

# 上限 TUI 入口：未安装时给中文提示，绝不静默失败
_yomu_run() {
  local cmd="$1"; shift
  if _yomu_has "$cmd"; then
    "$cmd" "$@"
  else
    printf '⚠ %s 未安装，可执行：pkg install %s
' "$cmd" "$cmd"
    return 1
  fi
}
文件管理器() { _yomu_run yazi "$@"; }
Git界面() { _yomu_run lazygit "$@"; }
编辑器() { _yomu_run nvim "$@"; }
星云工作台() { _yomu_run zellij "$@"; }
监控() {
  if _yomu_has gotop; then gotop "$@"
  elif _yomu_has procs; then procs --tree "$@"
  else echo '⚠ gotop/procs 未安装，可执行：pkg install gotop procs'; return 1; fi
}
进程() { _yomu_run procs --tree "$@"; }
磁盘() { _yomu_run duf "$@"; }
大文件() { _yomu_run dust "$@"; }
仓库信息() { _yomu_run onefetch "$@"; }
历史搜索() { _yomu_run atuin search -i "$@"; }
补全引擎() {
  if _yomu_has carapace; then
    source <(carapace _carapace zsh)
    echo '🎀 carapace 补全引擎已在本会话启用。'
  else
    echo '⚠ carapace 未安装，可执行：pkg install carapace'
    return 1
  fi
}
播放() { _yomu_run mpv "$@"; }
看视频() {
  if _yomu_has mpv; then mpv --vo=tct "$@"
  else echo '⚠ mpv 未安装，可执行：pkg install mpv'; return 1; fi
}
听音乐() {
  if _yomu_has mpv; then mpv --no-video "$@"
  else echo '⚠ mpv 未安装，可执行：pkg install mpv'; return 1; fi
}
读文档() {
  if (( $# == 0 )); then echo '用法：读文档 文件.md（英文：read-md 文件.md）'; return 1; fi
  _yomu_run glow -p "$@"
}
仪式菜单() {
  if _yomu_has gum; then
    local choice
    choice="$(printf '刚需体检
星云
仪式
五神图鉴
巨眼窥视
待机
待机设置
全面升级
检查更新
OTA更新
OTA检查
深渊
星雨
水族馆
系统信息
中文帮助
' \
      | gum choose --header '🎀 Yōmu 仪式菜单')" || return 130
    case "$choice" in
      刚需体检) 刚需体检 ;; 星云) 星云 ;; 仪式) 仪式 ;; 五神图鉴) 五神图鉴 ;; 巨眼窥视) 巨眼窥视 ;; 待机) 待机 ;; 待机设置) 待机设置 ;; 全面升级) 全面升级 ;; 检查更新) 检查更新 ;; OTA更新) OTA更新 ;; OTA检查) OTA检查 ;; 深渊) 深渊 ;; 星雨) 星雨 ;;
      水族馆) 水族馆 ;; 系统信息) 系统信息 ;; 中文帮助) 中文帮助 ;;
    esac
  else
    中文帮助
  fi
}


# 最上限外层入口：桌面 / Debian / GUI / 频谱 / 动画扩展
桌面() {
  if _yomu_has termux-x11; then
    echo '🪐 正在启动 XFCE 桌面；请切到 Termux:X11 应用查看（APK 需同来源手动安装）。Ctrl+C 停止。'
    termux-x11 :1 -xstartup "dbus-launch --exit-with-session xfce4-session"
  else
    echo '⚠ termux-x11 未安装，可运行：bash ~/.config/yomu-termux/安装图形外层.sh'
    return 1
  fi
}
VNC桌面() {
  if _yomu_has vncserver; then
    vncserver -localhost :1 && echo '🪐 VNC 已启动：127.0.0.1:5901（首次需 vncpasswd 设密码）。'
  else
    echo '⚠ tigervnc 未安装，可运行：bash ~/.config/yomu-termux/安装图形外层.sh'
    return 1
  fi
}
_yomu_distro_exec() {
  local _alias="$1"; shift
  local _dest="${PREFIX:-/data/data/com.termux/files/usr}/var/lib/proot-distro/installed-rootfs/$_alias"
  if [ -f "$HOME/.config/yomu-termux/$_alias-manual-login" ] && [ -d "$_dest" ]; then
    HOME=/root proot --link2symlink -0 -r "$_dest" -b /dev -b /proc -b /sys -b "$HOME:/root/home-termux" -w /root "$@"
  else
    proot-distro login "$_alias" -- "$@"
  fi
}
Debian() {
  local _dest="${PREFIX:-/data/data/com.termux/files/usr}/var/lib/proot-distro/installed-rootfs/debian"
  if [ -f "$HOME/.config/yomu-termux/debian-manual-login" ] && [ -x "$_dest/bin/bash" ]; then
    HOME=/root proot --link2symlink -0 -r "$_dest" -b /dev -b /proc -b /sys -b "$HOME:/root/home-termux" -w /root /bin/bash -l "$@"
  elif _yomu_has proot-distro; then
    proot-distro login debian "$@"
  else
    echo '⚠ proot-distro 未安装，可运行：bash ~/.config/yomu-termux/安装Debian简体中文.sh'
    return 1
  fi
}
GUI包管理() { _yomu_run termux-gui-pkg "$@"; }
频谱() { _yomu_run cava "$@"; }
音乐播放器() { _yomu_run cmus "$@"; }
盆栽() { _yomu_run cbonsai -i -l "$@"; }
彩虹猫() { _yomu_run nyancat "$@"; }
好莱坞() { _yomu_run hollywood "$@"; }
时钟() { _yomu_run peaclock "$@"; }
下载器() { _yomu_run aria2c "$@"; }
同步文件() { _yomu_run rclone "$@"; }
录终端() { _yomu_run asciinema rec "$@"; }
幸运语() { _yomu_has fortune && fortune | { _yomu_has cowsay && cowsay || command cat; }; }


# ===== v6 星云待机模式：挂机仪式屏（原创实现）=====
# 待机 = 场景轮换屏保：星云时钟/深渊矩阵/星雨/管道/水族馆/盆景/时钟/
# 仪表盘/彩虹猫/好莱坞/大字时钟/频谱。任意键退出，空格或 n 切场景。
# 配置：~/.config/yomu-termux/standby.conf（待机设置 菜单修改）
typeset -g _YOMU_STANDBY_ACTIVE=0
_yomu_standby_conf_file() { printf '%s' "$HOME/.config/yomu-termux/standby.conf"; }
_yomu_standby_defaults() {
  _sb_auto=1; _sb_idle_min=5; _sb_rotate_sec=600; _sb_wakelock=1
  _sb_low_batt=15; _sb_tmux_lock=0
  # 防烧屏安稳优先（v8.0.1 降噪）：严格模式=降亮+小步慢位移，布局骨架不抖
  _sb_strict=1; _sb_shift_sec=60; _sb_cap_min=10
  # v8.2.3 安稳默认：黑屏呼吸/棋盘刷新/系统亮度跳变默认关（可见跳变源），
  # 严格模式只保留低亮配色+小步慢位移；高闪场景移出默认轮换。
  _sb_black_every_min=0; _sb_black_sec=20; _sb_max_hours=2
  _sb_brightness=0; _sb_brightness_low=25; _sb_brightness_restore=160
  _sb_exposure_min=60; _sb_temp_max=45; _sb_refresh=0; _sb_refresh_every_min=60
  _sb_calm=1
  _sb_scenes='nebula,peaclock,ttyclock,dashboard'
}
_yomu_standby_load() {
  _yomu_standby_defaults
  local conf; conf="$(_yomu_standby_conf_file)"
  [[ -r "$conf" ]] || return 0
  local line key val
  while IFS= read -r line || [[ -n "$line" ]]; do
    case "$line" in ''|'#'*) continue ;; esac
    key="${line%%=*}"; val="${line#*=}"
    case "$key" in
      auto) [[ "$val" == 0 || "$val" == 1 ]] && _sb_auto="$val" ;;
      idle_min) [[ "$val" == <-> ]] && (( val >= 1 && val <= 240 )) && _sb_idle_min="$val" ;;
      rotate_sec) [[ "$val" == <-> ]] && (( val >= 5 && val <= 3600 )) && _sb_rotate_sec="$val" ;;
      wakelock) [[ "$val" == 0 || "$val" == 1 ]] && _sb_wakelock="$val" ;;
      low_batt) [[ "$val" == <-> ]] && (( val >= 0 && val <= 95 )) && _sb_low_batt="$val" ;;
      tmux_lock) [[ "$val" == 0 || "$val" == 1 ]] && _sb_tmux_lock="$val" ;;
      scenes) [[ -n "$val" ]] && _sb_scenes="$val" ;;
      strict) [[ "$val" == 0 || "$val" == 1 ]] && _sb_strict="$val" ;;
      shift_sec) [[ "$val" == <-> ]] && (( val >= 10 && val <= 600 )) && _sb_shift_sec="$val" ;;
      cap_min) [[ "$val" == <-> ]] && (( val >= 1 && val <= 60 )) && _sb_cap_min="$val" ;;
      black_every_min) [[ "$val" == <-> ]] && (( val >= 0 && val <= 240 )) && _sb_black_every_min="$val" ;;
      black_sec) [[ "$val" == <-> ]] && (( val >= 5 && val <= 300 )) && _sb_black_sec="$val" ;;
      max_hours) [[ "$val" == <-> ]] && (( val >= 0 && val <= 24 )) && _sb_max_hours="$val" ;;
      brightness) [[ "$val" == 0 || "$val" == 1 ]] && _sb_brightness="$val" ;;
      brightness_low) [[ "$val" == <-> ]] && (( val >= 0 && val <= 255 )) && _sb_brightness_low="$val" ;;
      brightness_restore) [[ "$val" == <-> ]] && (( val >= 0 && val <= 255 )) && _sb_brightness_restore="$val" ;;
      exposure_min) [[ "$val" == <-> ]] && (( val >= 0 && val <= 1440 )) && _sb_exposure_min="$val" ;;
      temp_max) [[ "$val" == <-> ]] && (( val >= 30 && val <= 60 )) && _sb_temp_max="$val" ;;
      refresh) [[ "$val" == 0 || "$val" == 1 ]] && _sb_refresh="$val" ;;
      refresh_every_min) [[ "$val" == <-> ]] && (( val >= 0 && val <= 240 )) && _sb_refresh_every_min="$val" ;;
      calm) [[ "$val" == 0 || "$val" == 1 ]] && _sb_calm="$val" ;;
    esac
  done < "$conf"
  # v8.2.3 安稳生效下限：无论旧配置/手改如何，默认路径绝不跳闪。
  # 旧默认组合（轮换60/300、位移45、含高闪场景、黑屏30、刷新/亮度开）在此统一收敛；
  # 待机设置 显示的是收敛后的生效值。用户显式 calm=0 才恢复旧行为。
  if (( _sb_calm )); then
    (( _sb_rotate_sec < 600 )) && _sb_rotate_sec=600
    (( _sb_shift_sec < 60 )) && _sb_shift_sec=60
    (( _sb_cap_min < 10 )) && _sb_cap_min=10
    _sb_black_every_min=0; _sb_refresh=0; _sb_brightness=0
    case ",$_sb_scenes," in
      *,matrix,*|*,starrain,*|*,pipes,*|*,aquarium,*|*,bonsai,*|*,nyan,*|*,hollywood,*|*,cava,*)
        _sb_scenes='nebula,peaclock,ttyclock,dashboard' ;;
    esac
  fi
}
_yomu_standby_save() {
  local conf; conf="$(_yomu_standby_conf_file)"
  mkdir -p "${conf:h}"
  {
    printf '# Yōmu 星云待机配置（待机设置 菜单修改，也可手改）\n'
    printf 'auto=%s\n' "$_sb_auto"
    printf 'idle_min=%s\n' "$_sb_idle_min"
    printf 'rotate_sec=%s\n' "$_sb_rotate_sec"
    printf 'wakelock=%s\n' "$_sb_wakelock"
    printf 'low_batt=%s\n' "$_sb_low_batt"
    printf 'tmux_lock=%s\n' "$_sb_tmux_lock"
    printf 'scenes=%s\n' "$_sb_scenes"
    printf 'strict=%s\n' "$_sb_strict"
    printf 'shift_sec=%s\n' "$_sb_shift_sec"
    printf 'cap_min=%s\n' "$_sb_cap_min"
    printf 'black_every_min=%s\n' "$_sb_black_every_min"
    printf 'black_sec=%s\n' "$_sb_black_sec"
    printf 'max_hours=%s\n' "$_sb_max_hours"
    printf 'brightness=%s\n' "$_sb_brightness"
    printf 'brightness_low=%s\n' "$_sb_brightness_low"
    printf 'brightness_restore=%s\n' "$_sb_brightness_restore"
    printf 'exposure_min=%s\n' "$_sb_exposure_min"
    printf 'temp_max=%s\n' "$_sb_temp_max"
    printf 'refresh=%s\n' "$_sb_refresh"
    printf 'refresh_every_min=%s\n' "$_sb_refresh_every_min"
    printf 'calm=%s\n' "${_sb_calm:-1}"
  } > "$conf"
}
# 电量读取：守卫式，API 缺失/失败返回空，绝不报错刷屏。输出 "百分比 状态"
_yomu_standby_battery() {
  _yomu_has termux-battery-status || return 1
  local json pct bstatus temp=''
  json="$(termux-battery-status 2>/dev/null)" || return 1
  [[ -n "$json" ]] || return 1
  if _yomu_has jq; then
    pct="$(printf '%s' "$json" | jq -r '.percentage // empty' 2>/dev/null)"
    bstatus="$(printf '%s' "$json" | jq -r '.status // empty' 2>/dev/null)"
    temp="$(printf '%s' "$json" | jq -r '.temperature // empty' 2>/dev/null)"
  else
    pct="$(printf '%s' "$json" | sed -n 's/.*"percentage"[[:space:]]*:[[:space:]]*\([0-9][0-9]*\).*/\1/p' | head -n 1)"
    bstatus="$(printf '%s' "$json" | sed -n 's/.*"status"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
    temp="$(printf '%s' "$json" | sed -n 's/.*"temperature"[[:space:]]*:[[:space:]]*\([0-9][0-9.]*\).*/\1/p' | head -n 1)"
  fi
  [[ "$pct" == <-> ]] || return 1
  printf '%s %s %s' "$pct" "${bstatus:-未知}" "${temp:-}"
}
# 防烧屏位移落点（v8.0.1 降噪）：整屏同步小步平移 dx -2..2/dy -1..1，相邻周期只挪 1 格，
# 间隔默认 60 秒、两次位移之间布局完全静止。输出 "dx dy"
_yomu_standby_offset() {
  local elapsed="$1" shift_sec="${2:-45}"
  (( shift_sec < 1 )) && shift_sec=60
  local idx=$(( elapsed / shift_sec ))
  local -a _dxs=(-2 -1 0 1 2 1 0 -1) _dys=(-1 0 1 0)
  local dx="${_dxs[$(( idx % 8 + 1 ))]}" dy="${_dys[$(( idx % 4 + 1 ))]}"
  printf '%s %s' "$dx" "$dy"
}
# 渐进调光档位：待机越久档位越低（0 最亮档→3 最暗档），步长可经环境变量调（测试用）
_yomu_standby_dim_level() {
  local elapsed="$1" step="${YOMU_STANDBY_DIM_STEP_SEC:-600}"
  [[ "$step" == <-> ]] || step=600
  (( step < 1 )) && step=600
  local lvl=$(( elapsed / step ))
  (( lvl > 3 )) && lvl=3
  printf '%s' "$lvl"
}
# 占空比：严格模式大字时钟/铭文周期浮现后消隐，屏幕绝大多数时间接近纯黑。
# 输出 1=浮现 0=消隐；周期/浮现秒数可经环境变量调（测试用）
_yomu_standby_duty_visible() {
  local elapsed="$1" cycle="${YOMU_STANDBY_DUTY_CYCLE_SEC:-600}" vis="${YOMU_STANDBY_DUTY_VISIBLE_SEC:-540}"
  [[ "$cycle" == <-> ]] || cycle=600
  [[ "$vis" == <-> ]] || vis=540
  (( cycle < 1 )) && cycle=600
  if (( elapsed % cycle < vis )); then printf '1'; else printf '0'; fi
}
# 低亮移动棋盘刷新：短时、低亮、移动，禁止高亮白闪；均衡像素使用
_yomu_standby_refresh() {
  local dur="${1:-3}" cols="${COLUMNS:-80}" rows="${LINES:-24}"
  (( cols < 20 )) && cols=80
  (( rows < 10 )) && rows=24
  local start=$SECONDS frame r c
  while (( SECONDS - start < dur )); do
    local phase=$(( SECONDS - start ))
    frame=$'\033[48;2;0;0;0m\033[H\033[2J'
    for r in $(seq 1 2 $rows); do
      for c in $(seq 1 4 $cols); do
        if (( (r / 2 + c / 4 + phase) % 2 == 0 )); then
          frame+=$'\033['"${r};${c}H"$'\033[38;2;45;40;70m▓▓\033[0m'
        fi
      done
    done
    printf '%s' "$frame"
    sleep 1
  done
  printf '\033[48;2;0;0;0m\033[H\033[2J'
}
_yomu_standby_scene_name() {
  case "$1" in
    nebula) echo '星云时钟' ;; matrix) echo '深渊矩阵' ;; starrain) echo '星雨' ;;
    pipes) echo '管道' ;; aquarium) echo '星海水族馆' ;; bonsai) echo '盆景' ;;
    peaclock) echo '时钟' ;; ttyclock) echo '大字时钟' ;; dashboard) echo '系统仪表盘' ;;
    nyan) echo '彩虹猫' ;; hollywood) echo '好莱坞黑客屏' ;; cava) echo '频谱' ;;
    *) echo "$1" ;;
  esac
}
_yomu_standby_scene_cmd() {
  case "$1" in
    matrix) echo 'cmatrix' ;; pipes) echo 'pipes.sh' ;; bonsai) echo 'cbonsai' ;;
    peaclock) echo 'peaclock' ;; ttyclock) echo 'tty-clock' ;; nyan) echo 'nyancat' ;;
    hollywood) echo 'hollywood' ;; cava) echo 'cava' ;; *) echo '' ;;
  esac
}
# 原创星云时钟主场景（v8.2.3 安稳重构）：增量重绘、绝不整屏清屏。
# 根因修复：旧版每秒 [2J 整屏清屏+重画、星点漂移生灭、流星、秒级日期行，
# 在 OLED/终端上就是持续跳闪。现：首帧清屏一次，之后只重写变化行；
# 星点静态低亮、时钟分钟级、铭文 5 分钟轮换、电量分钟级、位移 60 秒 1 格。
_yomu_standby_nebula() {
  local cols="${COLUMNS:-80}" rows="${LINES:-24}"
  (( cols < 40 )) && cols=80
  (( rows < 15 )) && rows=24
  local strict="${YOMU_STANDBY_STRICT:-1}" shift_sec="${YOMU_STANDBY_SHIFT_SEC:-60}"
  (( shift_sec < 60 )) && shift_sec=60
  local -a mottos=('星球是秩序' '星云是浪漫' '克苏鲁是深渊' '万物归一，一即万物' '神楽坂妖夢 🎀')
  local -a weekdays=('星期一' '星期二' '星期三' '星期四' '星期五' '星期六' '星期日')
  # 静态稀疏星点：位置/颜色固定，整场不漂移不生灭（防烧屏靠整屏小步位移+低亮）
  local -a star_rows
  local i sx sy
  for i in {1..36}; do
    sx=$(( (i * 37) % cols + 1 )); sy=$(( (i * 11) % rows + 1 ))
    star_rows[sy]+=$'['"${sy};${sx}H"$'[38;2;70;64;110m·[0m'
  done
  local start=$SECONDS elapsed=0 last_key='' batt_text='🔋 电量未知（Termux:API 未就绪）' batt_at=-999
  local -a prev_lines cur_lines art_lines
  local first=1 hm batt off dx dy motto key clock_art wd date_line pad2 hint_row hint_pad out r line_no art_line pad art_h top
  local -a bf
  while true; do
    elapsed=$(( SECONDS - start ))
    hm="$(date '+%H:%M')"
    if (( elapsed - batt_at >= 60 )); then
      batt_at=$elapsed
      batt="$(_yomu_standby_battery 2>/dev/null)"
      if [[ -n "$batt" ]]; then
        bf=(${=batt}); local pct="${bf[1]}" st="${bf[2]:-未知}"
        case "$st" in
          CHARGING) batt_text="🔋 电量 ${pct}% · 充电中 ⚡" ;;
          FULL) batt_text="🔋 电量 ${pct}% · 已充满 ⚡" ;;
          DISCHARGING) batt_text="🔋 电量 ${pct}% · 放电中" ;;
          *) batt_text="🔋 电量 ${pct}% · ${st}" ;;
        esac
      fi
    fi
    off="$(_yomu_standby_offset "$elapsed" "$shift_sec")"
    dx="${off%% *}"; dy="${off#* }"
    motto="${mottos[$(( (elapsed / 300) % 5 + 1 ))]}"
    key="${hm}|${dx}|${dy}|${motto}|${batt_text}"
    if [[ "$key" != "$last_key" ]]; then
      last_key="$key"
      if _yomu_has toilet; then
        clock_art="$(toilet -f future "$hm" 2>/dev/null || toilet "$hm" 2>/dev/null || printf '%s' "$hm")"
      elif _yomu_has figlet; then
        clock_art="$(figlet -f slant "$hm" 2>/dev/null || printf '%s' "$hm")"
      else
        clock_art="$hm"
      fi
      art_lines=("${(@f)clock_art}")
      art_h=${#art_lines}; top=$(( (rows - art_h) / 2 - 2 + dy ))
      (( top < 2 )) && top=2
      cur_lines=()
      for r in {1..$rows}; do cur_lines[r]="${star_rows[r]:-}"; done
      line_no=$top
      for art_line in "${art_lines[@]}"; do
        pad=$(( (cols - ${#art_line}) / 2 + dx )); (( pad < 0 )) && pad=0
        cur_lines[line_no]=$(printf '%*s' "$pad" '')$'[38;2;90;82;150m'"$art_line"$'[0m'
        line_no=$(( line_no + 1 ))
      done
      wd="$(date '+%u')"
      date_line="$(date '+%Y年%m月%d日') ${weekdays[$wd]}"
      pad2=$(( (cols - 34) / 2 + dx )); (( pad2 < 0 )) && pad2=0
      cur_lines[line_no+1]=$(printf '%*s' "$pad2" '')$'[38;2;80;110;130m'"🪐🎀 神楽坂妖夢 · 星云待机"$'[0m'
      cur_lines[line_no+2]=$(printf '%*s' "$pad2" '')$'[38;2;140;140;160m'"$date_line"$'[0m'
      cur_lines[line_no+3]=$(printf '%*s' "$pad2" '')$'[38;2;150;90;120m'"$batt_text"$'[0m'
      cur_lines[line_no+4]=$(printf '%*s' "$pad2" '')$'[38;2;110;100;170m'"✦ $motto ✦"$'[0m'
      hint_row=$(( rows - 1 + dy ))
      (( hint_row > rows )) && hint_row=$rows
      (( hint_row < rows - 2 )) && hint_row=$(( rows - 2 ))
      hint_pad=$(( dx + 6 )); (( hint_pad < 0 )) && hint_pad=0
      cur_lines[hint_row]=$(printf '%*s' "$hint_pad" '')$'[38;2;80;90;110m'"任意键唤醒 · 空格/n 切场景"$'[0m'
      # 增量输出：首帧清屏一次；之后只重写变化行，绝不 [2J
      out=''
      (( first )) && out+=$'[48;2;0;0;0m[H[2J'
      for r in {1..$rows}; do
        if (( first )) || [[ "${cur_lines[r]}" != "${prev_lines[r]:-}" ]]; then
          out+=$'['"${r};1H"$'[2K'"${cur_lines[r]}"
        fi
      done
      printf '%s' "$out"
      prev_lines=("${cur_lines[@]}")
      first=0
    fi
    sleep 1
  done
}
# 系统仪表盘场景（v8.2.3 安稳）：增量重绘、30 秒低频、无秒级跳动
_yomu_standby_dashboard() {
  local start=$SECONDS shift_sec="${YOMU_STANDBY_SHIFT_SEC:-60}"
  (( shift_sec < 60 )) && shift_sec=60
  local -a prev_lines cur_lines
  local first=1 batt off dx dy pad top out r
  while true; do
    batt="$(_yomu_standby_battery 2>/dev/null)"
    off="$(_yomu_standby_offset $(( SECONDS - start )) "$shift_sec")"
    dx="${off%% *}"; dy="${off#* }"
    pad=$(( dx + 6 )); (( pad < 0 )) && pad=0
    top=$(( dy + 3 )); (( top < 1 )) && top=1
    cur_lines=()
    cur_lines[top]=$(printf '%*s' "$pad" '')$'[38;2;160;100;140m🪐🎀 神楽坂妖夢 · 星云仪表盘[0m'
    cur_lines[top+2]=$(printf '%*s' "$pad" '')$'[38;2;90;130;150m🕰 '"$(date '+%Y年%m月%d日 %H:%M %A')"$'[0m'
    [[ -n "$batt" ]] && cur_lines[top+3]=$(printf '%*s' "$pad" '')"🔋 电量 ${batt%% *}% · $(printf '%s' "$batt" | awk '{print $2}')"
    cur_lines[top+4]=$(printf '%*s' "$pad" '')"💾 存储 $(df -h "$HOME" 2>/dev/null | awk 'NR==2 {print "已用 "$3" / 共 "$2"（"$5"）"}')"
    cur_lines[top+6]=$(printf '%*s' "$pad" '')$'[38;2;110;100;170m✦ 星球是秩序 · 星云是浪漫 · 克苏鲁是深渊 ✦[0m'
    cur_lines[top+7]=$(printf '%*s' "$pad" '')$'[38;2;80;90;110m任意键唤醒 · 空格/n 切场景[0m'
    out=''
    (( first )) && out+=$'[48;2;0;0;0m[H[2J'
    for r in {1..40}; do
      if (( first )) || [[ "${cur_lines[r]:-}" != "${prev_lines[r]:-}" ]]; then
        [[ -n "${cur_lines[r]:-}${prev_lines[r]:-}" ]] && out+=$'['"${r};1H"$'[2K'"${cur_lines[r]:-}"
      fi
    done
    printf '%s' "$out"
    prev_lines=("${cur_lines[@]}")
    first=0
    sleep 30
  done
}
# 启动单个场景子进程，输出 PID；外部命令 exec 直达，函数场景子 shell 陷阱清理
_yomu_standby_launch() {
  local scene="$1"
  (
    trap 'kill $(jobs -p) 2>/dev/null; exit 0' TERM INT
    case "$scene" in
      nebula) _yomu_standby_nebula ;;
      dashboard) _yomu_standby_dashboard ;;
      starrain) 星雨 ;;
      aquarium) 水族馆 ;;
      matrix) exec cmatrix -b -C blue ;;
      pipes) if _yomu_has pipes.sh; then exec pipes.sh; else exec pipes; fi ;;
      bonsai) exec cbonsai -l -t 0.05 -w 8 ;;
      peaclock) exec peaclock ;;
      ttyclock) exec tty-clock -S -c -C 5 ;;
      nyan) exec nyancat ;;
      hollywood) exec hollywood ;;
      cava) exec cava ;;
    esac
  ) >/dev/tty 2>&1 &
  printf '%s' "$!"
}
_yomu_standby_kill_tree() {
  local pid="$1" child
  [[ -n "$pid" ]] || return 0
  if _yomu_has pgrep; then
    for child in $(pgrep -P "$pid" 2>/dev/null); do
      _yomu_standby_kill_tree "$child"
    done
  fi
  kill -TERM "$pid" 2>/dev/null
}
_yomu_standby_stop_scene() {
  local pid="$1" i
  [[ -n "$pid" ]] || return 0
  _yomu_standby_kill_tree "$pid"
  for i in {1..15}; do
    kill -0 "$pid" 2>/dev/null || break
    sleep 0.1
  done
  kill -KILL "$pid" 2>/dev/null
  wait "$pid" 2>/dev/null
  return 0
}
待机() {
  if (( _YOMU_STANDBY_ACTIVE )); then
    echo '🎀 已经在星云待机中。'
    return 0
  fi
  _yomu_standby_load
  local rotate_sec="$_sb_rotate_sec"
  [[ "${YOMU_STANDBY_SCENE_SEC:-}" == <-> ]] && rotate_sec="$YOMU_STANDBY_SCENE_SEC"
  local test_sec=0
  [[ "${YOMU_STANDBY_TEST_SEC:-}" == <-> ]] && test_sec="$YOMU_STANDBY_TEST_SEC"
  # 防烧屏生效参数（v8.0.1）：小步慢位移+慢轮换，画面安稳；充电不放宽降亮
  local eff_shift="$_sb_shift_sec" eff_cap=$(( _sb_cap_min * 60 ))
  # v8.0.1 降噪：严格模式只降亮/护屏，不再加速位移与轮换；安稳下限强制生效
  (( eff_shift < 60 )) && eff_shift=60
  (( rotate_sec < 600 )) && rotate_sec=600
  (( eff_cap < 600 )) && eff_cap=600
  [[ "${YOMU_STANDBY_SHIFT_SEC:-}" == <-> ]] && eff_shift="$YOMU_STANDBY_SHIFT_SEC"
  [[ "${YOMU_STANDBY_CAP_SEC:-}" == <-> ]] && eff_cap="$YOMU_STANDBY_CAP_SEC"
  local black_every=$(( _sb_black_every_min * 60 )) black_sec="$_sb_black_sec"
  [[ "${YOMU_STANDBY_BLACK_EVERY_SEC:-}" == <-> ]] && black_every="$YOMU_STANDBY_BLACK_EVERY_SEC"
  [[ "${YOMU_STANDBY_BLACK_SEC:-}" == <-> ]] && black_sec="$YOMU_STANDBY_BLACK_SEC"
  local max_sec=$(( _sb_max_hours * 3600 ))
  [[ "${YOMU_STANDBY_MAX_SEC:-}" == <-> ]] && max_sec="$YOMU_STANDBY_MAX_SEC"
  local exposure_sec=$(( _sb_exposure_min * 60 ))
  [[ "${YOMU_STANDBY_EXPOSURE_SEC:-}" == <-> ]] && exposure_sec="$YOMU_STANDBY_EXPOSURE_SEC"
  local refresh_every=$(( _sb_refresh_every_min * 60 )) refresh_sec=3
  [[ "${YOMU_STANDBY_REFRESH_EVERY_SEC:-}" == <-> ]] && refresh_every="$YOMU_STANDBY_REFRESH_EVERY_SEC"
  [[ "${YOMU_STANDBY_REFRESH_SEC:-}" == <-> ]] && refresh_sec="$YOMU_STANDBY_REFRESH_SEC"
  export YOMU_STANDBY_STRICT="$_sb_strict" YOMU_STANDBY_SHIFT_SEC="$eff_shift"
  local -a scenes
  if [[ -n "${1:-}" && "$1" != '轮换' && "$1" != 'rotate' ]]; then
    case "$1" in
      星云时钟|星云) scenes=(nebula) ;; 深渊矩阵|深渊|matrix) scenes=(matrix) ;;
      星雨) scenes=(starrain) ;; 管道) scenes=(pipes) ;; 水族馆) scenes=(aquarium) ;;
      盆景|盆栽) scenes=(bonsai) ;; 时钟) scenes=(peaclock) ;; 大字时钟) scenes=(ttyclock) ;;
      仪表盘) scenes=(dashboard) ;; 彩虹猫) scenes=(nyan) ;; 好莱坞) scenes=(hollywood) ;;
      频谱) scenes=(cava) ;; *) scenes=("$1") ;;
    esac
  else
    scenes=("${(@s:,:)${_sb_scenes}}")
  fi
  # 场景可用性过滤：包缺失跳过+中文提示，不崩待机；星云时钟为原创场景恒可用
  local -a usable
  local scene cmd
  for scene in "${scenes[@]}"; do
    cmd="$(_yomu_standby_scene_cmd "$scene")"
    if [[ -z "$cmd" ]] || _yomu_has "$cmd" || { [[ "$scene" == 'pipes' ]] && _yomu_has pipes; }; then
      usable+=("$scene")
    else
      printf '⚠ 待机场景「%s」跳过：%s 未安装（pkg install %s 或「补回组件」）。\n' \
        "$(_yomu_standby_scene_name "$scene")" "$cmd" "$cmd"
    fi
  done
  (( ${#usable} == 0 )) && usable=(nebula)
  _YOMU_STANDBY_ACTIVE=1
  local wake_held=0
  if (( _sb_wakelock )) && _yomu_has termux-wake-lock; then
    termux-wake-lock >/dev/null 2>&1 && wake_held=1
  fi
  local start=$SECONDS idx=1 pid='' key='' esc='' reason='按键唤醒' batt_check=0
  local rotations=0 black_breaths=0 last_black=$SECONDS in_black=0 black_until=0
  local lit_sec=0 last_tick=$SECONDS refreshes=0 last_refresh=$SECONDS in_refresh=0 refresh_until=0
  batt_check=$(( SECONDS - 10 ))  # 低电量守护进入即首检，不等 10 秒
  # 静态 UI 物理边界提示：扩展键行/安卓状态栏在字符层之外，管不到，如实告知隐藏法
  printf '\033[38;2;251;191;36m🛡 防烧屏提示：扩展键行与安卓状态栏是待机画面外的静态元素，字符层管不到。\033[0m\n'
  printf '   隐藏扩展键行：音量上+Q 或音量上+K 切换，或左侧抽屉长按键盘按钮；键盘本身请收起。\n'
  printf '   状态栏图标长期静止同理，长时间挂机建议纯黑场景或直接熄屏——熄屏才是零风险。\n'
  # 系统亮度压低（严格模式默认尝试）：API 无读取原值接口，退出恢复到配置恢复值
  local bright_held=0
  if (( _sb_strict && _sb_brightness )); then
    if _yomu_has termux-brightness; then
      if termux-brightness "$_sb_brightness_low" >/dev/null 2>&1; then
        bright_held=1
        printf '🔅 系统亮度已压低到 %s，退出恢复到配置值 %s（API 无读取原值接口，可在待机设置改恢复值）。\n' \
          "$_sb_brightness_low" "$_sb_brightness_restore"
      else
        printf '⚠ termux-brightness 调用失败（权限/API 未就绪），跳过系统亮度压低，画面内降亮仍生效。\n'
      fi
    else
      printf '⚠ 未检测到 termux-brightness（需同来源 Termux:API），跳过系统亮度压低，画面内降亮仍生效。\n'
    fi
  fi
  printf '\033[?1049h\033[?25l'
  printf '\033[H\033[2J\033[38;2;244;114;182m🪐🎀 进入星云待机……任意键唤醒，空格/n 切场景。\033[0m\n'
  sleep 1
  pid="$(_yomu_standby_launch "${usable[$idx]}")"
  local scene_start=$SECONDS
  while true; do
    if (( test_sec > 0 && SECONDS - start >= test_sec )); then
      reason='限时测试结束'
      break
    fi
    # 曝光预算：累计点亮时长（黑屏呼吸不计），达预算自动退出护屏
    if (( ! in_black )); then
      lit_sec=$(( lit_sec + SECONDS - last_tick ))
    fi
    last_tick=$SECONDS
    if (( exposure_sec > 0 && lit_sec >= exposure_sec )); then
      reason="曝光预算已满（点亮约 $(( lit_sec / 60 )) 分钟）护屏退出"
      break
    fi
    # 低亮移动棋盘刷新：长时间待机后短暂均衡像素（严格模式默认开）
    if (( in_refresh )); then
      if (( SECONDS >= refresh_until )); then
        _yomu_standby_stop_scene "$pid"
        in_refresh=0; last_refresh=$SECONDS
        pid="$(_yomu_standby_launch "${usable[$idx]}")"
        scene_start=$SECONDS
      else
        key=''
        if read -t 0.5 -k 1 key 2>/dev/null; then
          if [[ "$key" == ' ' || "$key" == 'n' || "$key" == 'N' ]]; then
            _yomu_standby_stop_scene "$pid"
            in_refresh=0; last_refresh=$SECONDS
            pid="$(_yomu_standby_launch "${usable[$idx]}")"
            scene_start=$SECONDS
          else
            break
          fi
        fi
        continue
      fi
    elif (( _sb_strict && _sb_refresh && refresh_every > 0 && ! in_black && SECONDS - last_refresh >= refresh_every )); then
      _yomu_standby_stop_scene "$pid"
      in_refresh=1; refresh_until=$(( SECONDS + refresh_sec )); refreshes=$(( refreshes + 1 ))
      ( _yomu_standby_refresh "$refresh_sec" ) &
      pid="$!"
      continue
    fi
    if (( max_sec > 0 && SECONDS - start >= max_sec )); then
      reason="待机总时长上限（${_sb_max_hours} 小时）护屏退出"
      break
    fi
    # 黑屏呼吸：周期性纯黑休息像素，期间任意键唤醒、空格跳过回场景
    if (( in_black )); then
      if (( SECONDS >= black_until )); then
        in_black=0; last_black=$SECONDS
        pid="$(_yomu_standby_launch "${usable[$idx]}")"
        scene_start=$SECONDS
      else
        key=''
        if read -t 0.5 -k 1 key 2>/dev/null; then
          if [[ "$key" == ' ' || "$key" == 'n' || "$key" == 'N' ]]; then
            in_black=0; last_black=$SECONDS
            pid="$(_yomu_standby_launch "${usable[$idx]}")"
            scene_start=$SECONDS
          else
            pid=''
            break
          fi
        fi
        continue
      fi
    elif (( black_every > 0 && SECONDS - last_black >= black_every )); then
      _yomu_standby_stop_scene "$pid"
      pid=''
      in_black=1; black_until=$(( SECONDS + black_sec )); black_breaths=$(( black_breaths + 1 ))
      printf '\033[48;2;0;0;0m\033[H\033[2J'
      continue
    fi
    # 低电量守护：约每 10 秒查一次，放电且低于阈值自动退出
    if (( _sb_low_batt > 0 && SECONDS - batt_check >= 10 )); then
      batt_check=$SECONDS
      local batt; batt="$(_yomu_standby_battery 2>/dev/null)"
      if [[ -n "$batt" ]]; then
        local -a bf=(${=batt}); local pct="${bf[1]}" st="${bf[2]:-未知}" temp="${bf[3]:-}"
        # 热守护：过热自动退出；充电时阈值更严（-3℃）
        if [[ -n "$temp" ]]; then
          local temp_int="${temp%%.*}" temp_limit="$_sb_temp_max"
          [[ "$st" == 'CHARGING' ]] && temp_limit=$(( temp_limit - 3 ))
          if [[ "$temp_int" == <-> ]] && (( temp_int >= temp_limit )); then
            reason="热守护（电池 ${temp}℃ ≥ ${temp_limit}℃）护屏退出"
            break
          fi
        fi
        if [[ "$st" != 'CHARGING' && "$st" != 'FULL' ]] && (( pct <= _sb_low_batt )); then
          reason="低电量守护（${pct}% ≤ ${_sb_low_batt}%）"
          break
        fi
      fi
    fi
    # 场景轮换 + 单场景封顶：到封顶即使单选也强制切换（单场景则重启并黑屏呼吸）
    local scene_limit=$rotate_sec
    (( eff_cap > 0 && eff_cap < scene_limit )) && scene_limit=$eff_cap
    if (( SECONDS - scene_start >= scene_limit )); then
      _yomu_standby_stop_scene "$pid"
      rotations=$(( rotations + 1 ))
      if (( ${#usable} > 1 )); then
        idx=$(( idx % ${#usable} + 1 ))
        pid="$(_yomu_standby_launch "${usable[$idx]}")"
        scene_start=$SECONDS
      else
        pid=''
        in_black=1; black_until=$(( SECONDS + black_sec )); black_breaths=$(( black_breaths + 1 ))
        last_black=$SECONDS
        printf '\033[48;2;0;0;0m\033[H\033[2J'
      fi
      continue
    fi
    # 场景自行退出则切下一场景
    if ! kill -0 "$pid" 2>/dev/null; then
      wait "$pid" 2>/dev/null
      if (( ${#usable} > 1 )); then
        idx=$(( idx % ${#usable} + 1 ))
        pid="$(_yomu_standby_launch "${usable[$idx]}")"
        scene_start=$SECONDS
        continue
      else
        reason='场景结束'
        break
      fi
    fi
    key=''
    if read -t 0.5 -k 1 key 2>/dev/null; then
      if [[ "$key" == ' ' || "$key" == 'n' || "$key" == 'N' ]]; then
        _yomu_standby_stop_scene "$pid"
        rotations=$(( rotations + 1 ))
        idx=$(( idx % ${#usable} + 1 ))
        pid="$(_yomu_standby_launch "${usable[$idx]}")"
        scene_start=$SECONDS
        continue
      elif [[ "$key" == $'\033' ]]; then
        esc=''
        read -t 0.2 -k 2 esc 2>/dev/null
        if [[ "$esc" == '[C' || "$esc" == '[B' ]]; then
          _yomu_standby_stop_scene "$pid"
          idx=$(( idx % ${#usable} + 1 ))
          pid="$(_yomu_standby_launch "${usable[$idx]}")"
          scene_start=$SECONDS
          continue
        elif [[ "$esc" == '[D' || "$esc" == '[A' ]]; then
          idx=$(( idx - 2 ))
          (( idx < 0 )) && idx=$(( idx + ${#usable} ))
          idx=$(( idx + 1 ))
          _yomu_standby_stop_scene "$pid"
          pid="$(_yomu_standby_launch "${usable[$idx]}")"
          scene_start=$SECONDS
          continue
        fi
        break
      else
        break
      fi
    fi
  done
  _yomu_standby_stop_scene "$pid"
  printf '\033[?25h\033[?1049l'
  (( wake_held )) && _yomu_has termux-wake-unlock && termux-wake-unlock >/dev/null 2>&1
  if (( bright_held )) && _yomu_has termux-brightness; then
    termux-brightness "$_sb_brightness_restore" >/dev/null 2>&1 \
      && printf '🔆 系统亮度已恢复到配置值 %s。\n' "$_sb_brightness_restore" \
      || printf '⚠ 系统亮度恢复失败，请手动调回（配置恢复值 %s）。\n' "$_sb_brightness_restore"
  fi
  _YOMU_STANDBY_ACTIVE=0
  local dur=$(( SECONDS - start ))
  local shifts=$(( eff_shift > 0 ? dur / eff_shift : 0 ))
  local strict_text='关'; (( _sb_strict )) && strict_text='开'
  printf '\033[38;2;244;114;182m🎀 星云待机结束（%s），本次挂机 %d 分 %d 秒。星云是浪漫，妖夢。\033[0m\n' \
    "$reason" $(( dur / 60 )) $(( dur % 60 ))
  printf '\033[38;2;103;232;249m🛡 防烧屏防护：严格模式%s · 位移约 %d 次 · 场景轮换 %d 次 · 黑屏呼吸 %d 次 · 棋盘刷新 %d 次 · 点亮曝光约 %d 分 %d 秒。仪式感不以牺牲设备为代价。\033[0m\n' \
    "$strict_text" "$shifts" "$rotations" "$black_breaths" "$refreshes" $(( lit_sec / 60 )) $(( lit_sec % 60 ))
  _yomu_vibrate 40
  return 0
}
星云待机() { 待机 "$@"; }
待机模式() { 待机 "$@"; }
# tmux lock-command 开关：写入/移除 ~/.tmux.conf 标记块，默认关不强制
_yomu_standby_tmux_apply() {
  local tmux_conf="$HOME/.tmux.conf"
  [[ -f "$tmux_conf" ]] || return 0
  local tmp="${tmux_conf}.yomu-tmp"
  sed '/# YOMU-STANDBY-LOCK-BEGIN/,/# YOMU-STANDBY-LOCK-END/d' "$tmux_conf" > "$tmp" && mv "$tmp" "$tmux_conf"
  if (( _sb_tmux_lock )); then
    {
      printf '# YOMU-STANDBY-LOCK-BEGIN\n'
      printf 'set -g lock-command "zsh -ic %s"\n' "'待机'"
      printf 'set -g lock-after-time %s\n' $(( _sb_idle_min * 60 ))
      printf '# YOMU-STANDBY-LOCK-END\n'
    } >> "$tmux_conf"
  fi
  _yomu_has tmux && tmux source-file "$tmux_conf" >/dev/null 2>&1
  return 0
}
_yomu_standby_show() {
  _yomu_standby_load
  local onoff_auto='开' onoff_wake='开' onoff_tmux='关'
  (( _sb_auto )) || onoff_auto='关'
  (( _sb_wakelock )) || onoff_wake='关'
  (( _sb_tmux_lock )) && onoff_tmux='开'
  command cat <<设置
🪐🎀 Yōmu 星云待机设置（配置：$(_yomu_standby_conf_file)）
 自动待机：$onoff_auto（空闲 $_sb_idle_min 分钟进入；SSH 会话默认不自动待机）
 场景轮换：每 $_sb_rotate_sec 秒（生效场景：$_sb_scenes；高闪场景默认移出轮换，手动单选仍可用）
 安稳模式 calm：$( (( ${_sb_calm:-1} )) && echo 开 || echo 关 )（开=增量重绘不整屏清屏/黑屏呼吸与棋盘刷新与亮度跳变关/位移≥60秒/轮换≥600秒；生效值即本页数值）
 唤醒锁 wake-lock：$onoff_wake（防系统杀待机，退出自动释放）
 低电量守护：≤ $_sb_low_batt% 且未充电自动退出（0=关）
 tmux 锁屏待机：$onoff_tmux（lock-command 指向待机，默认关）
 🛡 防烧屏（最高优先级，仪式感不以牺牲设备为代价）：
  OLED 烧屏源于同一像素长时间高亮静止；防护靠四件事——
  ① 全部静态元素整屏同步小步位移（当前每 $_sb_shift_sec 秒挪 1 格，间隔下限 45 秒）
  ② 单场景停留封顶（当前 $_sb_cap_min 分钟，慢轮换不跳屏）
  ③ 每 $_sb_black_every_min 分钟纯黑呼吸 $_sb_black_sec 秒休息像素（0=关黑屏呼吸，不推荐关）
  ④ 纯黑底低亮蓝紫+大字时钟低亮填充；总时长上限 $_sb_max_hours 小时自动退出（0=不限）
  护屏严格模式：$( (( _sb_strict )) && echo 开 || echo 关 )（默认开：降亮+小步慢位移；充电挂机同样受约束）
  场景单选：待机 星云时钟/深渊/星雨/管道/水族馆/盆景/时钟/大字时钟/仪表盘/彩虹猫/好莱坞/频谱
 🛡 防护上限说明（无 root、Termux 字符层天花板）：
  长周期占空比降亮（不消隐不闪烁）/星点缓慢生灭漂移/
  渐进调光（越久越暗）/系统亮度压低（严格默认尝试，退出恢复配置值，API 无读原值）/
  曝光预算 $_sb_exposure_min 分钟（0=不限）/热守护 $_sb_temp_max℃（充电更严）/
  低亮移动棋盘刷新（每小时一次）/整屏同步小步位移/慢轮换/黑屏呼吸。
  物理极限：绝对零风险只有熄屏，待机防护本质是把像素差分老化压到最低；
  扩展键行（音量上+Q/K 隐藏）与安卓状态栏在字符层之外，是物理边界。
  建议：长时间挂机优先纯黑/关屏，充电保持低亮，不要高亮常亮挂机。
设置
}
待机设置() {
  _yomu_standby_load
  case "${1:-}" in
    显示|show|'')
      _yomu_standby_show
      [[ -n "${1:-}" ]] && return 0
      command cat <<'菜单'
 1 自动待机 开/关切换   2 空闲分钟数     3 轮换秒数
 4 唤醒锁 开/关切换     5 低电量阈值     6 tmux锁屏 开/关切换
 7 立即进入待机         8 护屏严格 开/关切换
 9 位移间隔秒          10 场景封顶分钟   11 黑屏呼吸间隔分钟
12 总时长上限小时       q 退出
菜单
      local choice val
      printf '请选择：'; read -r choice
      case "$choice" in
        1) _sb_auto=$(( 1 - _sb_auto )) ;;
        2) printf '空闲分钟数（1-240）：'; read -r val
           [[ "$val" == <-> ]] && (( val >= 1 && val <= 240 )) && _sb_idle_min="$val" || { echo '⚠ 数值无效，未修改。'; return 1; } ;;
        3) printf '轮换秒数（5-3600）：'; read -r val
           [[ "$val" == <-> ]] && (( val >= 5 && val <= 3600 )) && _sb_rotate_sec="$val" || { echo '⚠ 数值无效，未修改。'; return 1; } ;;
        4) _sb_wakelock=$(( 1 - _sb_wakelock )) ;;
        5) printf '低电量阈值百分比（0-95，0=关）：'; read -r val
           [[ "$val" == <-> ]] && (( val >= 0 && val <= 95 )) && _sb_low_batt="$val" || { echo '⚠ 数值无效，未修改。'; return 1; } ;;
        6) _sb_tmux_lock=$(( 1 - _sb_tmux_lock )); _yomu_standby_save; _yomu_standby_tmux_apply; _yomu_standby_show; return 0 ;;
        7) 待机; return $? ;;
        8) _sb_strict=$(( 1 - _sb_strict )) ;;
        9) printf '位移间隔秒（10-600，越小越护屏）：'; read -r val
           [[ "$val" == <-> ]] && (( val >= 10 && val <= 600 )) && _sb_shift_sec="$val" || { echo '⚠ 数值无效，未修改。'; return 1; } ;;
        10) printf '单场景封顶分钟（1-60）：'; read -r val
           [[ "$val" == <-> ]] && (( val >= 1 && val <= 60 )) && _sb_cap_min="$val" || { echo '⚠ 数值无效，未修改。'; return 1; } ;;
        11) printf '黑屏呼吸间隔分钟（0-240，0=关不推荐）：'; read -r val
           [[ "$val" == <-> ]] && (( val >= 0 && val <= 240 )) && _sb_black_every_min="$val" || { echo '⚠ 数值无效，未修改。'; return 1; } ;;
        12) printf '待机总时长上限小时（0-24，0=不限）：'; read -r val
           [[ "$val" == <-> ]] && (( val >= 0 && val <= 24 )) && _sb_max_hours="$val" || { echo '⚠ 数值无效，未修改。'; return 1; } ;;
        q|Q) return 0 ;;
        *) echo '⚠ 没有这个编号。'; return 1 ;;
      esac
      _yomu_standby_save
      _yomu_standby_apply_auto
      _yomu_standby_show
      echo '🎀 已保存；自动待机时长下个提示符周期生效，完全退出重开 Termux 最稳。'
      ;;
    自动) case "${2:-}" in 开|on|1) _sb_auto=1 ;; 关|off|0) _sb_auto=0 ;; *) echo '用法：待机设置 自动 开|关'; return 1 ;; esac
      _yomu_standby_save; _yomu_standby_apply_auto; _yomu_standby_show ;;
    空闲) [[ "${2:-}" == <-> ]] && (( $2 >= 1 && $2 <= 240 )) || { echo '用法：待机设置 空闲 分钟数（1-240）'; return 1; }
      _sb_idle_min="$2"; _yomu_standby_save; _yomu_standby_apply_auto; _yomu_standby_show ;;
    轮换) [[ "${2:-}" == <-> ]] && (( $2 >= 5 && $2 <= 3600 )) || { echo '用法：待机设置 轮换 秒数（5-3600）'; return 1; }
      _sb_rotate_sec="$2"; _yomu_standby_save; _yomu_standby_show ;;
    唤醒锁) case "${2:-}" in 开|on|1) _sb_wakelock=1 ;; 关|off|0) _sb_wakelock=0 ;; *) echo '用法：待机设置 唤醒锁 开|关'; return 1 ;; esac
      _yomu_standby_save; _yomu_standby_show ;;
    低电量) [[ "${2:-}" == <-> ]] && (( $2 >= 0 && $2 <= 95 )) || { echo '用法：待机设置 低电量 百分比（0-95，0=关）'; return 1; }
      _sb_low_batt="$2"; _yomu_standby_save; _yomu_standby_show ;;
    tmux锁) case "${2:-}" in 开|on|1) _sb_tmux_lock=1 ;; 关|off|0) _sb_tmux_lock=0 ;; *) echo '用法：待机设置 tmux锁 开|关'; return 1 ;; esac
      _yomu_standby_save; _yomu_standby_tmux_apply; _yomu_standby_show ;;
    严格|护屏) case "${2:-}" in 开|on|1) _sb_strict=1 ;; 关|off|0) _sb_strict=0 ;; *) echo '用法：待机设置 严格 开|关（护屏严格模式默认开）'; return 1 ;; esac
      _yomu_standby_save; _yomu_standby_show ;;
    位移) [[ "${2:-}" == <-> ]] && (( $2 >= 10 && $2 <= 600 )) || { echo '用法：待机设置 位移 秒（10-600）'; return 1; }
      _sb_shift_sec="$2"; _yomu_standby_save; _yomu_standby_show ;;
    封顶) [[ "${2:-}" == <-> ]] && (( $2 >= 1 && $2 <= 60 )) || { echo '用法：待机设置 封顶 分钟（1-60）'; return 1; }
      _sb_cap_min="$2"; _yomu_standby_save; _yomu_standby_show ;;
    黑屏) [[ "${2:-}" == <-> ]] && (( $2 >= 0 && $2 <= 240 )) || { echo '用法：待机设置 黑屏 分钟（0-240）'; return 1; }
      _sb_black_every_min="$2"; _yomu_standby_save; _yomu_standby_show ;;
    总时长) [[ "${2:-}" == <-> ]] && (( $2 >= 0 && $2 <= 24 )) || { echo '用法：待机设置 总时长 小时（0-24）'; return 1; }
      _sb_max_hours="$2"; _yomu_standby_save; _yomu_standby_show ;;
    亮度) case "${2:-}" in 开|on|1) _sb_brightness=1 ;; 关|off|0) _sb_brightness=0 ;; *) echo '用法：待机设置 亮度 开|关（系统亮度压低，退出恢复配置值）'; return 1 ;; esac
      _yomu_standby_save; _yomu_standby_show ;;
    曝光) [[ "${2:-}" == <-> ]] && (( $2 >= 0 && $2 <= 1440 )) || { echo '用法：待机设置 曝光 分钟（0=不限）'; return 1; }
      _sb_exposure_min="$2"; _yomu_standby_save; _yomu_standby_show ;;
    温度) [[ "${2:-}" == <-> ]] && (( $2 >= 30 && $2 <= 60 )) || { echo '用法：待机设置 温度 摄氏度（30-60，热守护阈值）'; return 1; }
      _sb_temp_max="$2"; _yomu_standby_save; _yomu_standby_show ;;
    刷新) case "${2:-}" in 开|on|1) _sb_refresh=1 ;; 关|off|0) _sb_refresh=0 ;; *) echo '用法：待机设置 刷新 开|关（低亮移动棋盘刷新）'; return 1 ;; esac
      _yomu_standby_save; _yomu_standby_show ;;
    *) echo '用法：待机设置 [显示|自动 开|关|空闲 分钟|轮换 秒|唤醒锁 开|关|低电量 百分比|tmux锁 开|关|严格 开|关|位移 秒|封顶 分钟|黑屏 分钟|总时长 小时|亮度 开|关|曝光 分钟|温度 摄氏度|刷新 开|关]'; return 1 ;;
  esac
}
# 空闲自动待机：TMOUT+TRAPALRM，只在交互提示符空闲触发；
# 运行命令时 zsh 不在提示符读入、不会触发；SSH 会话默认不自动待机；
# 用户已输入半截命令（BUFFER 非空）时跳过本轮，绝不打断。
_yomu_standby_apply_auto() {
  _yomu_standby_load
  if [[ -o interactive ]] && (( _sb_auto )) && [[ -z "${SSH_CONNECTION:-}${SSH_TTY:-}" ]]; then
    TMOUT=$(( _sb_idle_min * 60 ))
  else
    TMOUT=0
  fi
}
TRAPALRM() {
  (( _YOMU_STANDBY_ACTIVE )) && return 0
  [[ -n "${SSH_CONNECTION:-}${SSH_TTY:-}" ]] && return 0
  [[ -n "${BUFFER:-}" ]] && return 0
  待机
  zle reset-prompt 2>/dev/null
  return 0
}
_yomu_standby_apply_auto

# ===== v3 审计补全入口：Shell / 编辑器 / 游戏 / 浏览器邮件 / 开发 / AI / 数据库 =====
_yomu_run_pkg() {
  local cmd="$1" pkg_name="$2"; shift 2
  if _yomu_has "$cmd"; then
    "$cmd" "$@"
  else
    printf '⚠ %s 未安装，可执行：pkg install -y %s；或运行「补回组件」。\n' "$cmd" "$pkg_name"
    return 1
  fi
}

# ===== v7 最新前沿：全面升级 / 检查更新 / 版本报告 =====
# 死线四：能升级的全部升级到最新、最前沿；兼容约束诚实标注，不盲目跨代破坏。
_yomu_pending_count() { apt list --upgradable 2>/dev/null | tail -n +2 | wc -l | tr -d ' '; }
版本报告() {
  echo '🪐🎀 Yōmu 版本报告（最新前沿核对）'
  echo "  星云终端本体：v$(_yomu_current_version)（构建 $YOMU_TERMUX_BUILD_DATE · OTA 渠道 $(_yomu_ota_get channel stable) · 源 $(_yomu_ota_get manifest_url 'https://raw.githubusercontent.com/YaoMeng2333/yomu-termux-updates/main/ota-manifest.json')）"
  local pending pkg_total
  pending="$(_yomu_pending_count)"; [[ "$pending" == <-> ]] || pending='未知'
  pkg_total="$(dpkg-query -W -f='${binary:Package}\n' 2>/dev/null | wc -l | tr -d ' ')"
  echo "  Termux 软件包：已装 ${pkg_total:-未知} 个 · 待升级 $pending 个"
  echo "  Zsh：$(zsh --version 2>/dev/null || echo '未安装')"
  echo "  Git：$(git --version 2>/dev/null || echo '未安装')"
  echo "  Node.js：$(node -v 2>/dev/null || echo '未安装') · npm：$(npm -v 2>/dev/null || echo '未安装')（npm 随 nodejs 同代，不单独跨代）"
  echo "  Python：$(python3 --version 2>/dev/null || echo '未安装')"
  echo "  aider：$(aider --version 2>/dev/null | head -n 1 || echo '未安装')"
  if [[ -d "$HOME/SillyTavern/.git" ]]; then
    echo "  AI 酒馆 SillyTavern：$(git -C "$HOME/SillyTavern" log -1 --format='%h %cs' 2>/dev/null || echo '版本未知')（release 分支）"
  else
    echo '  AI 酒馆 SillyTavern：未搭建（输入「酒馆」搭建）'
  fi
  local plugin_name
  for plugin_name in zsh-autosuggestions zsh-syntax-highlighting zsh-completions; do
    if [[ -d "$HOME/.local/share/yomu-termux/plugins/$plugin_name/.git" ]]; then
      echo "  Zsh 插件 $plugin_name：$(git -C "$HOME/.local/share/yomu-termux/plugins/$plugin_name" rev-parse --short HEAD 2>/dev/null || echo '未知')"
    else
      echo "  Zsh 插件 $plugin_name：未安装"
    fi
  done
  if [[ -f "$HOME/.config/yomu-termux/maple-font-version.txt" ]]; then
    echo "  Maple Mono NF CN 字体：$(command cat "$HOME/.config/yomu-termux/maple-font-version.txt")（GitHub 最新 release）"
  else
    echo '  Maple Mono NF CN 字体：版本未记录（重跑安装器核对最新 release）'
  fi
  echo '  本地模型目录：Qwen2.5 GGUF 0.5B/1.5B/3B Q4_K_M（模型不自动换代，选档下载）'
  echo '  兼容约束：Minecraft 1.21.11+Java21（最新版需 Java25，Termux 无包）；酒馆 Node20+、依赖按 lockfile。'
}
检查更新() {
  echo '🪐🎀 检查更新（只检查不升级）……'
  export DEBIAN_FRONTEND=noninteractive
  _yomu_timeout 120 '更新软件源索引' pkg update -y || echo '⚠ pkg update 失败/超时，检查网络/镜像（网络诊断）。'
  echo "— Termux 待升级包：$(_yomu_pending_count) 个 —"
  apt list --upgradable 2>/dev/null | tail -n +2 | head -n 50
  if _yomu_has python3; then
    echo '— pip 过期包（aider 等）—'
    python3 -m pip list --outdated 2>/dev/null | head -n 30 || echo '  pip 检查失败（大陆镜像/网络）'
  fi
  if _yomu_has npm; then
    echo '— npm 全局过期包 —'
    npm outdated -g 2>/dev/null || true
  fi
  local dir name behind
  for dir in "$HOME/SillyTavern" "$HOME/.local/share/yomu-termux/plugins/zsh-autosuggestions" "$HOME/.local/share/yomu-termux/plugins/zsh-syntax-highlighting" "$HOME/.local/share/yomu-termux/plugins/zsh-completions"; do
    [[ -d "$dir/.git" ]] || continue
    name="$(basename "$dir")"
    if _yomu_timeout 120 "检查 $name 更新" git -C "$dir" fetch --quiet 2>/dev/null; then
      behind="$(git -C "$dir" rev-list --count 'HEAD..@{u}' 2>/dev/null || echo '?')"
      echo "  $name：落后上游 $behind 个提交"
    else
      echo "  $name：fetch 失败（大陆直连 GitHub 可能不通）"
    fi
  done
  版本报告
  echo '🎀 软件包全部升到最新：输入「全面升级」；星云终端本体 OTA：输入「OTA检查」。'
}
全面升级() {
  echo '🪐🎀 全面升级：能升级的全部升级到最新、最前沿（保留现有配置，失败隔离不整停）'
  export DEBIAN_FRONTEND=noninteractive
  local -a apt_opts; apt_opts=("-o" "Dpkg::Options::=--force-confold" "-o" "Dpkg::Options::=--force-confdef")
  local round
  for round in 1 2; do
    echo "✦ 第 $round 轮：pkg update → pkg upgrade → dpkg 修复 → fix-broken"
    _yomu_timeout 120 '更新软件源索引' pkg update -y || echo '⚠ pkg update 失败/超时，继续尝试。'
    _yomu_timeout 1800 '全量升级软件包' pkg upgrade -y "${apt_opts[@]}" || echo '⚠ pkg upgrade 未完全成功/超时，继续修复。'
    _yomu_timeout 900 '修复未配置软件包' dpkg --configure -a --force-confold --force-confdef || echo '⚠ 仍有未配置包，继续 fix-broken。'
    _yomu_timeout 900 '修复损坏依赖' apt-get --fix-broken install -y "${apt_opts[@]}" || echo '⚠ fix-broken 未完全成功。'
    [[ "$(_yomu_pending_count)" == '0' ]] && break
  done
  local dir
  for dir in "$HOME/.local/share/yomu-termux/plugins/zsh-autosuggestions" "$HOME/.local/share/yomu-termux/plugins/zsh-syntax-highlighting" "$HOME/.local/share/yomu-termux/plugins/zsh-completions"; do
    [[ -d "$dir/.git" ]] || continue
    _yomu_timeout 300 "更新 Zsh 插件 $(basename "$dir")" git -C "$dir" pull --ff-only >/dev/null 2>&1 \
      && echo "✓ Zsh 插件已更新：$(basename "$dir")" \
      || echo "⚠ Zsh 插件更新失败（大陆直连 GitHub 可能不通），保留现有版本：$(basename "$dir")"
  done
  if [[ -d "$HOME/SillyTavern/.git" ]]; then
    echo '✦ AI 酒馆更新到 release 最新（保护 data/）……'
    _yomu_timeout 600 '更新 AI 酒馆' git -C "$HOME/SillyTavern" pull --rebase --autostash \
      && _yomu_timeout 900 '安装酒馆 npm 依赖' bash -c 'cd "$1" && npm install --no-audit --no-fund --fetch-timeout=60000 --fetch-retries=2' _ "$HOME/SillyTavern" \
      && echo '✓ 酒馆已更新。' \
      || echo '⚠ 酒馆更新失败，保留现有版本（检查网络后重跑「酒馆更新」）。'
  fi
  if [[ -f "$HOME/.config/yomu-termux/安装编程代理.sh" ]]; then
    bash "$HOME/.config/yomu-termux/安装编程代理.sh" --aider-only \
      && echo '✓ aider 已升级（Python 版本适配隔离路径）。' \
      || echo '⚠ aider 升级失败，真实报错尾行已落盘 logs/，清单内嵌最后5行，保留现有版本。'
  fi
  if _yomu_has npm; then
    local spec cmd pkg_name
    for spec in 'opencode:opencode-ai' 'gemini:@google/gemini-cli' 'codex:@openai/codex'; do
      cmd="${spec%%:*}"; pkg_name="${spec#*:}"
      _yomu_has "$cmd" || continue
      _yomu_timeout 600 "升级 $pkg_name" npm install -g --fetch-timeout=60000 --fetch-retries=2 "$pkg_name@latest" >/dev/null 2>&1 \
        && echo "✓ npm 全局代理已升级到最新：$pkg_name" \
        || echo "⚠ npm 全局代理升级失败，保留现有版本：$pkg_name"
    done
  fi
  if _yomu_has proot-distro; then
    if [[ -d "${PREFIX:-/data/data/com.termux/files/usr}/var/lib/proot-distro/installed-rootfs/debian" ]]; then
      _yomu_timeout 1800 'proot Debian 全量升级' _yomu_distro_exec debian bash -lc 'export DEBIAN_FRONTEND=noninteractive; apt-get -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 -o Acquire::Retries=1 update && apt-get -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 -o Acquire::Retries=1 upgrade -y -o Dpkg::Options::=--force-confold -o Dpkg::Options::=--force-confdef' \
        && echo '✓ proot Debian 已全量升级。' || echo '⚠ proot Debian 升级未完全成功。'
    fi
    if [[ -d "${PREFIX:-/data/data/com.termux/files/usr}/var/lib/proot-distro/installed-rootfs/alpine" ]]; then
      _yomu_timeout 900 'proot Alpine 全量升级' _yomu_distro_exec alpine sh -lc 'apk --timeout 30 update && apk --timeout 30 upgrade' \
        && echo '✓ proot Alpine 已全量升级。' || echo '⚠ proot Alpine 升级未完全成功。'
    fi
  fi
  echo '🎀 字体核对最新 release：重跑 v8 安装器（下载失败保留旧字体）；模型不自动换代。'
  版本报告
  if [[ "$(_yomu_pending_count)" == '0' ]]; then
    echo '🎀 全面升级完成：Termux 包待升级 0 个，已是当前源最新同一代。'
  else
    echo "⚠ 仍有待升级包 $(_yomu_pending_count) 个：运行「网络诊断」后重跑「全面升级」，失败项看「查看失败清单」。"
  fi
  echo '🎀 星云终端本体持续更新：输入「OTA检查」/「OTA更新」（全面升级升软件包，OTA 升终端本身）。'
}

# ===== v8 OTA 持续更新：星云终端安装器本身的在线升级 =====
# 与「全面升级」区分：全面升级升软件包到最新，OTA 升安装器本身；OTA 后建议跑全面升级。
# 安全：只允许 HTTPS 源与下载地址；manifest 字段完整性校验；下载后强制 SHA-256 校验，
# 不符拒绝执行并删除坏文件；禁止降级（--force 需二次确认）；升级前备份旧安装器与配置；
# 不预置任何 token/密钥。更新源默认 GitHub 公开分发仓 YaoMeng2333/yomu-termux-updates，
# 可用「OTA设置」改自填源。大陆网络 raw.githubusercontent.com 时通时断，失败隔离+重试兜底。
YOMU_TERMUX_VERSION='8.3.0'
YOMU_TERMUX_BUILD_DATE='2027-01-01'
_yomu_ota_dir() { printf '%s' "$HOME/.config/yomu-termux"; }
_yomu_ota_conf() { printf '%s' "$HOME/.config/yomu-termux/ota.conf"; }
_yomu_ota_get() {
  local key="$1" def="${2:-}" conf val
  conf="$(_yomu_ota_conf)"
  if [[ -f "$conf" ]]; then
    val="$(grep -E "^${key}=" "$conf" 2>/dev/null | tail -n 1 | cut -d= -f2-)"
    [[ -n "$val" ]] && { printf '%s' "$val"; return 0; }
  fi
  printf '%s' "$def"
}
_yomu_ota_set() {
  local key="$1" value="$2" conf tmp
  conf="$(_yomu_ota_conf)"; mkdir -p "$(dirname "$conf")"; touch "$conf"
  tmp="$(mktemp)"
  grep -v -E "^${key}=" "$conf" > "$tmp" 2>/dev/null || true
  printf '%s=%s\n' "$key" "$value" >> "$tmp"
  mv "$tmp" "$conf"
}
_yomu_current_version() {
  local vf="$HOME/.config/yomu-termux/version.txt" v=''
  [[ -f "$vf" ]] && v="$(grep -E '^version=' "$vf" 2>/dev/null | tail -n 1 | cut -d= -f2-)"
  [[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] && printf '%s' "$v" || printf '%s' "$YOMU_TERMUX_VERSION"
}
_yomu_version_cmp() {
  # 输出 -1（$1<$2）/ 0（相等）/ 1（$1>$2）
  awk -v a="$1" -v b="$2" 'BEGIN{
    na=split(a,A,"."); nb=split(b,B,".");
    for(i=1;i<=3;i++){ x=A[i]+0; y=B[i]+0;
      if(x<y){print -1; exit} if(x>y){print 1; exit} }
    print 0 }'
}
_yomu_ota_fetch_manifest() {
  # $1=输出文件；成功 0。只允许 HTTPS；字段缺失/格式坏一律拒绝。
  local out="$1" url
  url="$(_yomu_ota_get manifest_url 'https://raw.githubusercontent.com/YaoMeng2333/yomu-termux-updates/main/ota-manifest.json')"
  if [[ -z "$url" ]]; then
    echo '⚠ OTA 更新源为空。用「OTA设置 源 https://…/ota-manifest.json」填入即可持续更新。'
    return 2
  fi
  if [[ "$url" != https://* ]]; then
    echo '✗ OTA 源不是 HTTPS，拒绝（安全规则：只允许 HTTPS 源）。用「OTA设置」改回 https:// 地址。'
    return 2
  fi
  _yomu_has jq || { echo '✗ 缺少 jq，无法解析 OTA manifest：pkg install -y jq 后重试。'; return 2; }
  _yomu_has curl || { echo '✗ 缺少 curl，无法下载 OTA manifest：pkg install -y curl 后重试。'; return 2; }
  if ! curl -fsSL --connect-timeout 5 --max-time 25 --retry 2 --retry-delay 2 -o "$out" "$url"; then
    echo '⚠ OTA manifest 下载失败（大陆网络/源不可达），已失败隔离，不影响现有终端。稍后重跑「OTA检查」。'
    return 1
  fi
  if ! jq -e '
      (.version | type=="string" and test("^[0-9]+\\.[0-9]+\\.[0-9]+$")) and
      (.url | type=="string" and startswith("https://")) and
      (.sha256 | type=="string" and test("^[0-9a-fA-F]{64}$")) and
      (.size | type=="number" and . > 0) and
      (.changelog_zh | type=="string" and length > 0) and
      (.changelog_en | type=="string" and length > 0) and
      (.min_version | type=="string" and test("^[0-9]+\\.[0-9]+\\.[0-9]+$")) and
      (.published_at | type=="string" and length > 0)
    ' "$out" >/dev/null 2>&1; then
    echo '✗ OTA manifest 字段缺失或格式不正确，拒绝使用（需 version/url/sha256/size/changelog_zh/changelog_en/min_version/published_at）。'
    return 2
  fi
  return 0
}
OTA检查() {
  local quiet=0
  [[ "${1:-}" == '--quiet-notify' ]] && quiet=1
  local manifest current latest cmp
  manifest="$(mktemp)"
  if ! _yomu_ota_fetch_manifest "$manifest"; then
    rm -f "$manifest"
    (( quiet )) && return 1
    echo '🎀 OTA检查未完成（见上）。全面升级升软件包，OTA 升星云终端本身，两者互不替代。'
    return 1
  fi
  _yomu_ota_set last_check "$(date +%s)"
  current="$(_yomu_current_version)"
  latest="$(jq -r '.version' "$manifest")"
  cmp="$(_yomu_version_cmp "$latest" "$current")"
  if [[ "$cmp" == '1' ]]; then
    local notice="🪐🎀 星云终端 OTA 新版 v$latest 可用（当前 v$current）。输入「OTA更新」查看更新日志并升级；只提示，绝不自动安装。"
    if (( quiet )); then
      mkdir -p "$(_yomu_ota_dir)"
      printf '%s\n' "$notice" > "$(_yomu_ota_dir)/ota-notice.txt"
    else
      echo "$notice"
      echo "— 更新日志（中文）—"; jq -r '.changelog_zh' "$manifest"
      echo "— Changelog (EN) —"; jq -r '.changelog_en' "$manifest"
      echo "  发布时间：$(jq -r '.published_at' "$manifest") · 大小：$(jq -r '.size' "$manifest") 字节"
    fi
    rm -f "$manifest"; return 0
  fi
  rm -f "$manifest"
  (( quiet )) || echo "🎀 星云终端已是 OTA 最新版 v$current（源上版本 v$latest）。软件包最新化用「全面升级」。"
  return 0
}
OTA更新() {
  local force=0
  [[ "${1:-}" == '--force' ]] && force=1
  echo '🪐🎀 OTA更新：升级星云终端安装器本身（软件包最新化是「全面升级」，两者互不替代）'
  local manifest current latest cmp minv url sha size
  manifest="$(mktemp)"
  _yomu_ota_fetch_manifest "$manifest" || { rm -f "$manifest"; return 1; }
  current="$(_yomu_current_version)"
  latest="$(jq -r '.version' "$manifest")"
  minv="$(jq -r '.min_version' "$manifest")"
  url="$(jq -r '.url' "$manifest")"
  sha="$(jq -r '.sha256' "$manifest" | tr 'A-F' 'a-f')"
  size="$(jq -r '.size' "$manifest")"
  cmp="$(_yomu_version_cmp "$latest" "$current")"
  if [[ "$(_yomu_version_cmp "$current" "$minv")" == '-1' ]]; then
    echo "✗ 当前 v$current 低于 OTA 最低直升版本 v$minv，拒绝直升：请手动下载新版安装器完整安装一次，之后即可 OTA。"
    rm -f "$manifest"; return 1
  fi
  if [[ "$cmp" == '0' && $force -eq 0 ]]; then
    echo "🎀 已是最新版 v$current，无需 OTA。如需重装同版：OTA更新 --force（需二次确认）。"
    rm -f "$manifest"; return 0
  fi
  if [[ "$cmp" == '-1' && $force -eq 0 ]]; then
    echo "✗ 源上 v$latest 低于当前 v$current，禁止降级。确需降级：OTA更新 --force 并二次确认。"
    rm -f "$manifest"; return 1
  fi
  echo "当前版本：v$current → 目标版本：v$latest（发布 $(jq -r '.published_at' "$manifest")，$size 字节）"
  echo '— 更新日志（中文）—'; jq -r '.changelog_zh' "$manifest"
  echo '— Changelog (EN) —'; jq -r '.changelog_en' "$manifest"
  local answer
  if [[ "$cmp" == '-1' ]]; then
    printf '⚠ 这是降级。输入「确认降级」才继续，其它任意输入取消：'
    read -r answer
    [[ "$answer" == '确认降级' ]] || { echo '🎀 已取消降级。'; rm -f "$manifest"; return 130; }
  else
    printf '确认下载并升级？输入 y / 是 / 更新 继续，其它任意输入取消：'
    read -r answer
    case "$answer" in y|Y|yes|是|更新) ;; *) echo '🎀 已取消 OTA。'; rm -f "$manifest"; return 130 ;; esac
  fi
  local dl_dir dl_file actual_size actual_sha
  dl_dir="$(_yomu_ota_dir)/ota-download"; mkdir -p "$dl_dir"
  dl_file="$dl_dir/yomu-termux-install-v$latest.sh"
  echo '✦ 下载新版安装器（HTTPS，大陆网络重试）……'
  if ! curl -fL --connect-timeout 10 --speed-limit 1024 --speed-time 30 --max-time 300 --retry 3 --retry-delay 3 -o "$dl_file.part" "$url"; then
    echo '⚠ 下载失败（大陆网络/源不可达），已失败隔离，现有终端不受影响。稍后重跑「OTA更新」。'
    rm -f "$dl_file.part" "$manifest"; return 1
  fi
  mv -f "$dl_file.part" "$dl_file"
  actual_size="$(stat -c %s "$dl_file" 2>/dev/null || wc -c < "$dl_file" | tr -d ' ')"
  if [[ "$actual_size" != "$size" ]]; then
    echo "✗ 下载大小不符（期望 $size，实际 $actual_size），拒绝执行并删除坏文件。"
    rm -f "$dl_file" "$manifest"; return 1
  fi
  actual_sha="$(sha256sum "$dl_file" | awk '{print $1}')"
  if [[ "$actual_sha" != "$sha" ]]; then
    echo '✗ SHA-256 校验失败，拒绝执行并删除坏文件（防篡改/防损坏）。'
    rm -f "$dl_file" "$manifest"; return 1
  fi
  if ! bash -n "$dl_file" 2>/dev/null; then
    echo '✗ 新版安装器语法校验失败，拒绝执行并删除坏文件。'
    rm -f "$dl_file" "$manifest"; return 1
  fi
  echo '✓ SHA-256 校验通过，语法校验通过。'
  local ts backup_dir installer_path f
  ts="$(date +%Y%m%d-%H%M%S)"
  backup_dir="$(_yomu_ota_dir)/ota-backup/$ts"; mkdir -p "$backup_dir"
  installer_path="$(grep -E '^installer_path=' "$(_yomu_ota_dir)/version.txt" 2>/dev/null | tail -n 1 | cut -d= -f2-)"
  if [[ -n "$installer_path" && -f "$installer_path" ]]; then
    cp -a "$installer_path" "$backup_dir/yomu-termux-install-v$current.sh"
  else
    echo '⚠ 未找到当前安装器文件路径记录，仅备份配置（旧安装器请保留你下载的那份）。'
  fi
  for f in "$HOME/.zshrc" "$(_yomu_ota_dir)/version.txt" "$(_yomu_ota_dir)/ota.conf" "$(_yomu_ota_dir)/standby.conf" "$(_yomu_ota_dir)/安装失败清单.txt"; do
    [[ -e "$f" ]] && cp -a "$f" "$backup_dir/$(basename "$f")"
  done
  echo "✓ 升级前备份完成：$backup_dir"
  echo "✦ 运行新版安装器原地升级到 v$latest（不用卸载，配置保留）……"
  if bash "$dl_file"; then
    rm -f "$manifest"
    echo "🎀 OTA 升级完成：星云终端 v$latest。完全退出 Termux 再重开生效。"
    echo '🎀 建议紧接着跑「全面升级」，把软件包也升到最新同一代。'
    echo "  回滚旧版：bash $backup_dir/yomu-termux-install-v$current.sh（若已备份）；配置回滚：bash ~/.config/yomu-termux/恢复旧配置.sh"
    return 0
  else
    rm -f "$manifest"
    echo '✗ 新版安装器运行失败，已保留备份，未删除下载文件以便排查。'
    echo "  回滚：bash $backup_dir/yomu-termux-install-v$current.sh（旧安装器，若已备份）"
    echo '  配置回滚：bash ~/.config/yomu-termux/恢复旧配置.sh'
    echo "  下载文件保留在：$dl_file"
    return 1
  fi
}
OTA设置() {
  local conf; conf="$(_yomu_ota_conf)"
  case "${1:-}" in
    '')
      echo '🪐🎀 OTA设置（星云终端持续更新）'
      echo "  当前版本：v$(_yomu_current_version)（构建 $YOMU_TERMUX_BUILD_DATE）"
      echo "  渠道 channel：$(_yomu_ota_get channel stable)"
      echo "  更新源 manifest_url：$(_yomu_ota_get manifest_url 'https://raw.githubusercontent.com/YaoMeng2333/yomu-termux-updates/main/ota-manifest.json')"
      echo "  自动检查 auto_check：$(_yomu_ota_get auto_check 1)（1 开 / 0 关；只提示，绝不自动安装）"
      echo "  检查间隔 check_interval_hours：$(_yomu_ota_get check_interval_hours 24) 小时"
      echo '  用法：OTA设置 源 https://…/ota-manifest.json'
      echo '        OTA设置 渠道 stable|beta'
      echo '        OTA设置 自动检查 开|关'
      echo '        OTA设置 间隔 24'
      echo "  配置文件：$conf（不含任何 token/密钥）"
      ;;
    源|source)
      if [[ "${2:-}" == https://* ]]; then
        _yomu_ota_set manifest_url "$2"
        echo "✓ OTA 更新源已设置：$2"
        echo '  立即验证：输入「OTA检查」。'
      else
        echo '✗ 只允许 HTTPS 源：OTA设置 源 https://…/ota-manifest.json'
        return 1
      fi
      ;;
    渠道|channel)
      case "${2:-}" in
        stable|beta) _yomu_ota_set channel "$2"; echo "✓ OTA 渠道已设为：$2（源地址需对应渠道 manifest）。" ;;
        *) echo '✗ 渠道只能是 stable 或 beta。'; return 1 ;;
      esac
      ;;
    自动检查|auto)
      case "${2:-}" in
        开|on|1) _yomu_ota_set auto_check 1; echo '✓ OTA 自动检查已开（每日至多一次，只提示不自动装）。' ;;
        关|off|0) _yomu_ota_set auto_check 0; echo '✓ OTA 自动检查已关（手动「OTA检查」仍可用）。' ;;
        *) echo '✗ 用法：OTA设置 自动检查 开|关'; return 1 ;;
      esac
      ;;
    间隔|interval)
      if [[ "${2:-}" =~ ^[0-9]+$ ]] && (( $2 >= 1 )); then
        _yomu_ota_set check_interval_hours "$2"
        echo "✓ OTA 自动检查间隔已设为 $2 小时。"
      else
        echo '✗ 间隔需为正整数小时：OTA设置 间隔 24'; return 1
      fi
      ;;
    *) echo '用法：OTA设置 [源 https://… | 渠道 stable|beta | 自动检查 开|关 | 间隔 小时]'; return 1 ;;
  esac
}
_yomu_ota_auto_check() {
  # 启动时：先瞬间显示上次后台检查留下的新版提示，再按间隔后台刷新（不拖慢启动）。
  local notice="$(_yomu_ota_dir)/ota-notice.txt"
  if [[ -f "$notice" ]]; then
    command cat "$notice"; rm -f "$notice"
  fi
  [[ "$(_yomu_ota_get auto_check 1)" == '1' ]] || return 0
  [[ -n "$(_yomu_ota_get manifest_url 'https://raw.githubusercontent.com/YaoMeng2333/yomu-termux-updates/main/ota-manifest.json')" ]] || return 0
  local last interval now
  last="$(_yomu_ota_get last_check 0)"; [[ "$last" =~ ^[0-9]+$ ]] || last=0
  interval="$(_yomu_ota_get check_interval_hours 24)"; [[ "$interval" =~ ^[0-9]+$ ]] || interval=24
  now="$(date +%s)"
  if (( now - last >= interval * 3600 )); then
    _yomu_ota_set last_check "$now"
    ( OTA检查 --quiet-notify >/dev/null 2>&1 & ) 2>/dev/null
  fi
  return 0
}
补回组件() { bash "$HOME/.config/yomu-termux/补回组件.sh" "$@"; }
查看失败清单() {
  if [[ -f "$HOME/.config/yomu-termux/安装失败清单.txt" ]]; then
    command cat "$HOME/.config/yomu-termux/安装失败清单.txt"
  else
    echo '🎀 没有失败清单文件；运行 v8 安装器后会生成。'
  fi
}
Fish终端() { _yomu_run_pkg fish fish "$@"; }
Nu终端() { _yomu_run_pkg nu nushell "$@"; }
Elvish终端() { _yomu_run_pkg elvish elvish "$@"; }
Tcsh终端() { _yomu_run_pkg tcsh tcsh "$@"; }
Mksh终端() { _yomu_run_pkg mksh mksh "$@"; }
Oils终端() { _yomu_run_pkg osh oils-for-unix "$@"; }
PowerShell终端() { _yomu_run_pkg pwsh powershell "$@"; }
Emacs编辑器() { _yomu_run_pkg emacs emacs "$@"; }
Micro编辑器() { _yomu_run_pkg micro micro "$@"; }
Vis编辑器() { _yomu_run_pkg vis vis "$@"; }
Joe编辑器() { _yomu_run_pkg joe joe "$@"; }
Fresh编辑器() { _yomu_run_pkg fresh fresh-editor "$@"; }
双栏文件() { _yomu_run_pkg mc mc "$@"; }
Vifm文件() { _yomu_run_pkg vifm vifm "$@"; }
模糊查找() { _yomu_run_pkg tv television "$@"; }
终端浏览器() { _yomu_run_pkg w3m w3m "$@"; }
Lynx浏览器() { _yomu_run_pkg lynx lynx "$@"; }
Links浏览器() { _yomu_run_pkg links links "$@"; }
ELinks浏览器() { _yomu_run_pkg elinks elinks "$@"; }
RSS阅读() { _yomu_run_pkg newsboat newsboat "$@"; }
邮件() { _yomu_run_pkg aerc aerc "$@"; }
NeoMutt邮件() { _yomu_run_pkg neomutt neomutt "$@"; }
Mutt邮件() { _yomu_run_pkg mutt mutt "$@"; }
Alpine邮件() { _yomu_run_pkg alpine alpine "$@"; }
日历() { _yomu_run_pkg calcurse calcurse "$@"; }
任务() { _yomu_run_pkg task taskwarrior "$@"; }
时间追踪() { _yomu_run_pkg timew timewarrior "$@"; }
Spotify终端() { _yomu_run_pkg ncspot ncspot "$@"; }
网易云终端() { _yomu_run_pkg musicfox go-musicfox "$@"; }
媒体信息() { _yomu_run_pkg mediainfo mediainfo "$@"; }
图片信息() { _yomu_run_pkg exiftool exiftool "$@"; }
GitHub命令行() { _yomu_run_pkg gh gh "$@"; }
Git终端() { _yomu_run_pkg gitui gitui "$@"; }
Git历史() { _yomu_run_pkg tig tig "$@"; }
HTTP工具() { _yomu_run_pkg xh xh "$@"; }
测速() { _yomu_run_pkg speedtest-go speedtest-go "$@"; }
本地AI() { _yomu_run_pkg ollama ollama "$@"; }
# 本地 AI 模型（中国大陆路径）：ollama 官方 registry 大陆直连成功率极低，
# 默认从 hf-mirror.com 下载 Qwen 官方 GGUF，ModelScope 备选，HuggingFace 兜底；
# aria2 多线程断点续传优先，curl 续传兜底；下载后按确切字节数 + SHA-256 校验。
# 模型不随安装器默认下载（体积与选型），一条「下载模型」命令拉完即可「本地AI对话」。
_yomu_model_dir="$HOME/.local/share/yomu-termux/models"
_yomu_model_spec() {
  case "$1" in
    0.5) echo 'Qwen2.5-0.5B-Instruct-GGUF|qwen2.5-0.5b-instruct-q4_k_m.gguf|491400032|74a4da8c9fdbcd15bd1f6d01d621410d31c6fc00986f5eb687824e7b93d7a9db|Qwen2.5 0.5B（约491MB，最快，适合先跑通）' ;;
    1.5) echo 'Qwen2.5-1.5B-Instruct-GGUF|qwen2.5-1.5b-instruct-q4_k_m.gguf|1117320736|6a1a2eb6d15622bf3c96857206351ba97e1af16c30d7a74ee38970e434e9407e|Qwen2.5 1.5B（约1.12GB，均衡推荐）' ;;
    3)   echo 'Qwen2.5-3B-Instruct-GGUF|qwen2.5-3b-instruct-q4_k_m.gguf|2104932768|626b4a6678b86442240e33df819e00132d3ba7dddfe1cdc4fbb18e0a9615|Qwen2.5 3B（约2.10GB，最强，生成较慢）' ;;
    *) return 1 ;;
  esac
}
_yomu_model_record() {
  mkdir -p "$HOME/.config/yomu-termux"
  printf '失败|模型|%s|%s|%s\n' "$1" "$2" "$3" >> "$HOME/.config/yomu-termux/安装失败清单.txt"
}
_yomu_model_verify() {
  local file="$1" expect_bytes="$2" expect_sha="$3" actual_bytes actual_sha
  [[ -f "$file" ]] || return 1
  actual_bytes=$(stat -c %s "$file" 2>/dev/null || wc -c < "$file")
  [[ "$actual_bytes" == "$expect_bytes" ]] || return 1
  [[ "$(head -c 4 "$file" 2>/dev/null)" == "GGUF" ]] || return 1
  actual_sha=$(sha256sum "$file" | cut -d' ' -f1)
  [[ "$actual_sha" == "$expect_sha" ]]
}
下载模型() {
  local tier="${1:-}"
  if [[ -z "$tier" ]]; then
    if _yomu_has gum; then
      local pick
      pick=$(printf '%s\n' '0.5B 约491MB 最快先跑通' '1.5B 约1.12GB 均衡推荐' '3B 约2.10GB 最强较慢' \
        | gum choose --header '🎀 Yōmu 本地 AI 模型（hf-mirror 大陆镜像下载）') || return 130
      tier="${pick%%B*}"
    else
      echo '🎀 选择模型档位：1) 0.5B 约491MB  2) 1.5B 约1.12GB（推荐）  3) 3B 约2.10GB'
      printf '请输入 1/2/3：'; local choice; read -r choice
      case "$choice" in 1) tier=0.5 ;; 2) tier=1.5 ;; 3) tier=3 ;; *) echo '⚠ 已取消。'; return 130 ;; esac
    fi
  fi
  local spec repo file bytes sha label
  spec=$(_yomu_model_spec "$tier") || { echo '⚠ 档位只支持 0.5 / 1.5 / 3，例如：下载模型 1.5'; return 1; }
  repo="${spec%%|*}"; spec="${spec#*|}"
  file="${spec%%|*}"; spec="${spec#*|}"
  bytes="${spec%%|*}"; spec="${spec#*|}"
  sha="${spec%%|*}"; label="${spec#*|}"
  mkdir -p "$_yomu_model_dir"
  local dest="$_yomu_model_dir/$file" part="$_yomu_model_dir/$file.part"
  if _yomu_model_verify "$dest" "$bytes" "$sha"; then
    echo "✓ $label 已下载且校验通过：$dest"
    echo '🎀 直接输入「本地AI对话」即可离线对话。'
    return 0
  fi
  local avail_kb need_kb
  avail_kb=$(df -Pk "$HOME" | awk 'NR==2 {print $4}')
  need_kb=$(( bytes / 1024 + 524288 ))
  if [[ -n "$avail_kb" && "$avail_kb" -lt "$need_kb" ]]; then
    echo "⚠ 可用空间不足：需要约 $(( need_kb / 1024 ))MB（含余量），当前约 $(( avail_kb / 1024 ))MB。清出空间后重跑「下载模型 $tier」。"
    _yomu_model_record "$label" "存储守卫：可用空间不足" "清出空间后运行「下载模型 $tier」"
    return 1
  fi
  echo "🎀 下载 $label"
  echo "🎀 大陆路径：hf-mirror.com 优先，ModelScope 备选，HuggingFace 兜底；断点续传，失败自动换源。"
  local url ok=0
  for url in \
    "https://hf-mirror.com/Qwen/$repo/resolve/main/$file" \
    "https://modelscope.cn/models/Qwen/$repo/resolve/master/$file" \
    "https://huggingface.co/Qwen/$repo/resolve/main/$file"; do
    echo "✦ 尝试来源：$url"
    if _yomu_has aria2c; then
      aria2c -x 8 -s 8 -c --max-tries=3 --retry-wait=5 --connect-timeout=20 --timeout=60 --lowest-speed-limit=1K \
        -d "$_yomu_model_dir" -o "$file.part" "$url" && ok=1
    fi
    if [[ "$ok" != 1 ]] && _yomu_has curl; then
      curl -fL -C - --retry 5 --retry-delay 5 --connect-timeout 20 --speed-limit 1024 --speed-time 30 -o "$part" "$url" && ok=1
    fi
    if [[ "$ok" == 1 ]]; then
      local got_bytes
      got_bytes=$(stat -c %s "$part" 2>/dev/null || echo 0)
      if [[ "$got_bytes" == "$bytes" ]]; then break; fi
      echo "⚠ 下载不完整（$got_bytes / $bytes 字节），换源续传……"
      ok=0
    fi
  done
  if [[ "$ok" != 1 ]]; then
    echo '⚠ 模型下载失败，已保留断点文件，重跑「下载模型」可续传；也可检查网络后运行「网络诊断」。'
    _yomu_model_record "$label" "网络类失败：hf-mirror/ModelScope/HuggingFace 均未下完" "运行「下载模型 $tier」断点续传"
    return 1
  fi
  mv -f "$part" "$dest"
  rm -f "$part.aria2"
  if _yomu_model_verify "$dest" "$bytes" "$sha"; then
    echo "✓ $label 下载完成，字节数与 SHA-256 校验通过。"
    echo '🎀 输入「本地AI对话」开始离线对话；输入「模型导入Ollama」可导入 Ollama 绕过其 registry。'
    return 0
  fi
  echo '⚠ 模型校验失败（文件可能损坏），已改名为 .损坏，重跑「下载模型」重新下载。'
  mv -f "$dest" "$dest.损坏"
  _yomu_model_record "$label" "完整性校验失败：字节数/SHA-256 不符" "运行「下载模型 $tier」重新下载"
  return 1
}
拉取小模型() { 下载模型 0.5; }
Ollama拉取() {
  echo '⚠ ollama pull 走境外 registry，大陆直连成功率极低；推荐改用「下载模型」（hf-mirror 大陆镜像）。'
  if _yomu_has ollama; then ollama pull "${1:-qwen2.5:0.5b}"
  else echo '⚠ ollama 未安装，可执行：pkg install -y ollama；或运行「补回组件」。'; return 1; fi
}
查看模型() {
  echo '🎀 本地 GGUF 模型目录：'"$_yomu_model_dir"
  if [[ -d "$_yomu_model_dir" ]]; then
    local f found=0
    for f in "$_yomu_model_dir"/*.gguf; do
      [[ -e "$f" ]] || continue
      found=1; du -h "$f"
    done
    [[ "$found" == 1 ]] || echo '（暂无模型，输入「下载模型」从大陆镜像下载）'
  else
    echo '（暂无模型，输入「下载模型」从大陆镜像下载）'
  fi
  if _yomu_has ollama; then echo '🎀 Ollama 已导入模型：'; ollama list 2>/dev/null || echo '（Ollama 服务未运行或暂无模型）'; fi
}
_yomu_pick_model() {
  local tier f
  for tier in 1.5 3 0.5; do
    f="$_yomu_model_dir/$( _yomu_model_spec "$tier" | cut -d'|' -f2 )"
    [[ -f "$f" ]] && { echo "$f"; return 0; }
  done
  return 1
}
本地AI对话() {
  local model
  model=$(_yomu_pick_model)
  if [[ -n "$model" ]] && _yomu_has llama-cli; then
    echo "🎀 本地 AI 对话（llama.cpp 离线推理）：$(basename "$model")，Ctrl+C 退出。"
    llama-cli -m "$model" -c 4096 -cnv "$@"
  elif [[ -n "$model" ]]; then
    echo '⚠ llama-cpp 未安装，可执行：pkg install -y llama-cpp；或运行「补回组件」。'
    return 1
  elif _yomu_has ollama && ollama list 2>/dev/null | grep -q 'qwen2.5'; then
    ollama run qwen2.5:0.5b "$@"
  else
    echo '🎀 还没有本地模型。先输入「下载模型」选档位（大陆镜像下载），下完再输入「本地AI对话」。'
    return 1
  fi
}
模型导入Ollama() {
  local model
  model=$(_yomu_pick_model) || { echo '⚠ 还没有 GGUF 模型，先输入「下载模型」。'; return 1; }
  _yomu_has ollama || { echo '⚠ ollama 未安装，可执行：pkg install -y ollama；或运行「补回组件」。'; return 1; }
  local base name modelfile
  base=$(basename "$model" .gguf)
  name="yomu-${base%-instruct-q4_k_m}"
  modelfile="$_yomu_model_dir/Modelfile.$name"
  printf 'FROM %s\n' "$model" > "$modelfile"
  if ! curl -fs --connect-timeout 3 http://127.0.0.1:11434/api/version >/dev/null 2>&1; then
    echo '🎀 启动 Ollama 服务（后台）……'
    nohup ollama serve > "$HOME/.config/yomu-termux/ollama.log" 2>&1 &
    sleep 3
  fi
  echo "🎀 导入 GGUF 到 Ollama（绕过境外 registry）：$name"
  if ollama create "$name" -f "$modelfile"; then
    echo "✓ 导入完成，运行：ollama run $name"
  else
    echo '⚠ 导入失败，看日志：~/.config/yomu-termux/ollama.log；也可直接用「本地AI对话」（llama.cpp）。'
    _yomu_model_record "$name" "Ollama 导入失败" "查看 ollama.log 后重跑「模型导入Ollama」"
    return 1
  fi
}
# AI 酒馆 SillyTavern：官方 release 分支，~/SillyTavern，只监听本机 127.0.0.1:8000。
# 不预置任何密钥/角色卡/内容；云端 API 密钥用户在酒馆界面自填。
酒馆() {
  local tavern_dir="$HOME/SillyTavern"
  if [[ ! -d "$tavern_dir/.git" ]]; then
    echo '🎀 AI 酒馆还没搭建，运行一键模块安装（大陆网络，失败可重试）……'
    bash "$HOME/.config/yomu-termux/安装酒馆.sh" || return 1
  fi
  _yomu_has node || { echo '⚠ nodejs 未安装，可执行：pkg install -y nodejs；或运行「补回组件」。'; return 1; }
  echo '🪐🎀 Yōmu AI 酒馆 SillyTavern 开张（星球是秩序，星云是浪漫）'
  echo '🎀 浏览器打开：http://127.0.0.1:8000（只监听本机，不开局域网/公网）'
  echo '🎀 本地模型：酒馆 API 设置选 Ollama（先「模型导入Ollama」并 ollama serve，http://127.0.0.1:11434）'
  echo '🎀 或 llama.cpp 后端连 llama-server 的 OpenAI 兼容端口；云端 API 密钥在界面自填。'
  echo '🎀 停止酒馆：Ctrl+C。'
  _yomu_has termux-wake-lock && termux-wake-lock
  (cd "$tavern_dir" && node server.js --port 8000 --listen false "$@")
  _yomu_has termux-wake-unlock && termux-wake-unlock
  echo '🎀 酒馆已打烊。'
}
酒馆更新() {
  local tavern_dir="$HOME/SillyTavern"
  if [[ ! -d "$tavern_dir/.git" ]]; then
    bash "$HOME/.config/yomu-termux/安装酒馆.sh"
    return $?
  fi
  echo '🪐🎀 酒馆更新中（git pull --rebase --autostash，保护 data/ 角色卡与聊天）……'
  _yomu_timeout 600 '更新 AI 酒馆' git -C "$tavern_dir" pull --rebase --autostash \
    && _yomu_timeout 900 '安装酒馆 npm 依赖' bash -c 'cd "$1" && npm install --no-audit --no-fund --fetch-timeout=60000 --fetch-retries=2' _ "$tavern_dir" \
    && echo '🎀 酒馆更新完成，输入「酒馆」启动。' \
    || { echo '⚠ 更新失败（大陆直连 GitHub 可能不通），检查网络/代理后重跑「酒馆更新」。'; return 1; }
}
酒馆备份() {
  local tavern_dir="$HOME/SillyTavern"
  [[ -d "$tavern_dir" ]] || { echo '⚠ 酒馆还没搭建，先输入「酒馆」。'; return 1; }
  local dest="$HOME/yomu-backups/sillytavern-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$dest"
  [[ -d "$tavern_dir/data" ]] && cp -a "$tavern_dir/data" "$dest/data"
  [[ -f "$tavern_dir/config.yaml" ]] && cp -a "$tavern_dir/config.yaml" "$dest/config.yaml"
  echo "🎀 酒馆备份完成（data 角色卡/聊天/世界书 + config.yaml）：$dest"
}
酒馆说明() {
  command cat <<'酒馆说明'
🪐🎀 AI 酒馆 SillyTavern 说明
启动：酒馆（tavern/jiuguan），浏览器开 http://127.0.0.1:8000，Ctrl+C 停止。
更新：酒馆更新（保护 data/）；备份：酒馆备份（data+config.yaml 带日期目录）。
本地模型对接（离线、不花钱）：
  1) Ollama 后端：先「下载模型」拉 Qwen GGUF，再「模型导入Ollama」导入，
     后台 ollama serve（默认 http://127.0.0.1:11434），酒馆 API 设置选 Ollama，
     地址填 http://127.0.0.1:11434，选导入的 yomu-qwen2.5-* 模型。
  2) llama.cpp 后端：llama-server -m <GGUF路径> --port 8080 起 OpenAI 兼容服务，
     酒馆里选 llama.cpp / OpenAI 兼容后端连 http://127.0.0.1:8080。
云端 API：酒馆支持各家云端接口，密钥在界面里用户自填，安装器不预置任何密钥/角色卡/内容。
安全默认：只监听 127.0.0.1，不开局域网/公网、不做端口转发；远程访问要改
  config.yaml 的 listen 并配白名单/密码，风险自负，绝不要把 8000 端口映射到公网。
官方口径：SillyTavern 官方不正式支持 Termux，社区可跑、官方不保证；大陆克隆/依赖
  失败输入「补回组件」或运行 ~/.config/yomu-termux/安装酒馆.sh 重试。
酒馆说明
}
Llama本地() {
  if _yomu_has llama-cli; then llama-cli "$@"
  elif _yomu_has llama; then llama "$@"
  else echo '⚠ llama-cpp 未安装或命令名不同，可执行：pkg install -y llama-cpp；或运行「补回组件」。'; return 1; fi
}
AI聊天() { _yomu_run_pkg aichat aichat "$@"; }
免费AI() { _yomu_run_pkg tgpt tgpt "$@"; }
朗读引擎() { _yomu_run_pkg espeak espeak -v zh "$@"; }
SQLite数据库() { _yomu_run_pkg sqlite3 sqlite "$@"; }
DuckDB数据库() { _yomu_run_pkg duckdb duckdb "$@"; }
Postgres数据库() { _yomu_run_pkg psql postgresql "$@"; }
MariaDB数据库() { _yomu_run_pkg mariadb mariadb "$@"; }
Redis数据库() { _yomu_run_pkg redis-cli redis "$@"; }
Mongo数据库() { _yomu_run_pkg mongosh mongosh "$@"; }
文档转换() { _yomu_run_pkg pandoc pandoc "$@"; }
图片魔法() { _yomu_run_pkg magick imagemagick "$@"; }
Typst排版() { _yomu_run_pkg typst typst "$@"; }
密码库() { _yomu_run_pkg pass pass "$@"; }
备份工具() { _yomu_run_pkg restic restic "$@"; }
游戏菜单() {
  command cat <<'游戏'
🎮 Yōmu 终端游戏菜单（输入编号回车，q 退出）
 1  2048          2  吃豆人        3  贪吃蛇        4  自动贪吃蛇
 5  俄罗斯方块    6  月球车        7  数独          8  国际象棋
 9  地牢 NetHack 10  石头汤 Crawl 11  安格班        12  纸牌
13  BSD经典游戏  14  侵略者       15  贪心 Greed    16  棋力引擎
游戏
  local choice
  printf '请选择：'
  read -r choice
  case "$choice" in
    1) _yomu_has 2048 && 2048 || _yomu_run_pkg 2048-c 2048-c ;;
    2) _yomu_run_pkg pacmanplay pacman4console ;;
    3) _yomu_run_pkg nsnake nsnake ;;
    4) _yomu_run_pkg sssnake sssnake ;;
    5) _yomu_run_pkg vitetris vitetris ;;
    6) _yomu_run_pkg moon-buggy moon-buggy ;;
    7) _yomu_run_pkg nudoku nudoku ;;
    8) _yomu_run_pkg gnuchess gnuchess ;;
    9) _yomu_run_pkg nethack nethack ;;
    10) _yomu_run_pkg crawl crawl ;;
    11) _yomu_run_pkg angband angband ;;
    12) _yomu_run_pkg tty-solitaire tty-solitaire ;;
    13) echo 'BSD经典游戏命令示例：adventure、gomoku、hangman、robots、sail、tetris-bsd、trek、worm、wump（需 bsd-games 已装）' ;;
    14) _yomu_run_pkg ninvaders ninvaders ;;
    15) _yomu_run_pkg greed greed ;;
    16) _yomu_run_pkg stockfish stockfish ;;
    q|Q|'') return 0 ;;
    *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}
游戏2048() { _yomu_has 2048 && 2048 "$@" || _yomu_run_pkg 2048-c 2048-c "$@"; }
吃豆人() { _yomu_run_pkg pacmanplay pacman4console "$@"; }
贪吃蛇() { _yomu_run_pkg nsnake nsnake "$@"; }
俄罗斯方块() { _yomu_run_pkg vitetris vitetris "$@"; }
数独() { _yomu_run_pkg nudoku nudoku "$@"; }
国际象棋() { _yomu_run_pkg gnuchess gnuchess "$@"; }
地牢() { _yomu_run_pkg nethack nethack "$@"; }
纸牌() { _yomu_run_pkg tty-solitaire tty-solitaire "$@"; }


# ===== v4 真正上限入口：桌面全家桶 / 多发行版 / 虚拟化 / 自托管 / 模拟器 / 硬件 / 自动化 =====
_yomu_x11_session() {
  local name="$1" session_cmd="$2"
  if _yomu_has termux-x11; then
    echo "🪐🎀 星云仪式：正在启动 ${name} 桌面；请切到 Termux:X11 应用查看（APK 需 F-Droid 同来源手动安装）。Ctrl+C 停止。"
    termux-x11 :1 -xstartup "dbus-launch --exit-with-session $session_cmd"
  else
    echo '⚠ termux-x11 未安装，可运行：bash ~/.config/yomu-termux/安装图形外层.sh'
    return 1
  fi
}
启动LXQt() { _yomu_x11_session LXQt startlxqt; }
启动MATE() { _yomu_x11_session MATE mate-session; }
启动Cinnamon() { _yomu_x11_session Cinnamon cinnamon-session; }
启动Plasma() { _yomu_x11_session "KDE Plasma" startplasma-x11; }
启动Fluxbox() { _yomu_x11_session Fluxbox fluxbox; }
启动Openbox() { _yomu_x11_session Openbox openbox-session; }
启动i3() { _yomu_x11_session i3 i3; }
启动Sway() { echo '⚠ Sway 是 Wayland 合成器，与 Termux:X11 的 X 服务模型不合，属实验项、未真机验证；不假装可用。'; return 1; }
桌面菜单() {
  command cat <<'菜单'
🪐🎀 Yōmu 桌面菜单（输入编号回车，q 退出；需 Termux:X11 APK 同来源已装）
 1 XFCE（首选最稳） 2 LXQt        3 MATE（重型）   4 Cinnamon（重型）
 5 KDE Plasma（超重）6 Fluxbox     7 Openbox        8 i3 平铺
 9 VNC桌面          0 安装桌面全家桶模块
菜单
  local choice; printf '请选择：'; read -r choice
  case "$choice" in
    1) 桌面 ;; 2) 启动LXQt ;; 3) 启动MATE ;; 4) 启动Cinnamon ;;
    5) 启动Plasma ;; 6) 启动Fluxbox ;; 7) 启动Openbox ;; 8) 启动i3 ;;
    9) VNC桌面 ;; 0) bash "$HOME/.config/yomu-termux/安装桌面全家桶.sh" ;;
    q|Q|'') return 0 ;; *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}
_yomu_distro() {
  local alias="$1" name="$2"
  if ! _yomu_has proot-distro; then
    echo "⚠ proot-distro 未安装，可运行：bash ~/.config/yomu-termux/安装发行版.sh $alias"
    return 1
  fi
  echo "🪐🎀 星云仪式：进入 ${name}（proot 容器，输入 exit 返回星云终端）。"
  proot-distro login "$alias" || {
    echo "⚠ ${name} 未安装或启动失败。安装：bash ~/.config/yomu-termux/安装发行版.sh $alias"
    return 1
  }
}
Ubuntu() { _yomu_distro ubuntu Ubuntu; }
Arch() { _yomu_distro archlinux "Arch Linux ARM"; }
Alpine() {
  local _dest="${PREFIX:-/data/data/com.termux/files/usr}/var/lib/proot-distro/installed-rootfs/alpine"
  if [ -f "$HOME/.config/yomu-termux/alpine-manual-login" ] && [ -x "$_dest/bin/sh" ]; then
    echo '🪐🎀 星云仪式：进入 Alpine Linux（proot 直登，输入 exit 返回）。'
    HOME=/root proot --link2symlink -0 -r "$_dest" -b /dev -b /proc -b /sys -b "$HOME:/root/home-termux" -w /root /bin/sh -l "$@"
  else
    _yomu_distro alpine "Alpine Linux"
  fi
}
Fedora() { _yomu_distro fedora Fedora; }
OpenSUSE() { _yomu_distro opensuse openSUSE; }
Void() { _yomu_distro void "Void Linux"; }
Manjaro() { _yomu_distro manjaro Manjaro; }
安装发行版() { bash "$HOME/.config/yomu-termux/安装发行版.sh" "$@"; }
发行版菜单() {
  command cat <<'菜单'
🪐🎀 Yōmu 发行版菜单（proot 容器；编号进入，i+编号安装，q 退出）
 1 Debian（默认已装） 2 Alpine（默认已装） 3 Ubuntu 24.04   4 Arch Linux ARM
 5 Fedora            6 openSUSE          7 Void          8 Manjaro
 9 Artix            10 Deepin           11 Pardus       12 Rocky Linux
说明：Kali 不在 proot-distro 官方别名表且体积 GB 量级，只走模块手动装，不默认。
菜单
  local choice; printf '请选择：'; read -r choice
  case "$choice" in
    1) Debian ;; 2) Alpine ;; 3) Ubuntu ;; 4) Arch ;; 5) Fedora ;;
    6) OpenSUSE ;; 7) Void ;; 8) Manjaro ;;
    9) _yomu_distro artix "Artix Linux" ;; 10) _yomu_distro deepin Deepin ;;
    11) _yomu_distro pardus Pardus ;; 12) _yomu_distro rockylinux "Rocky Linux" ;;
    i3) 安装发行版 ubuntu ;; i4) 安装发行版 archlinux ;; i5) 安装发行版 fedora ;;
    i6) 安装发行版 opensuse ;; i7) 安装发行版 void ;; i8) 安装发行版 manjaro ;;
    i9) 安装发行版 artix ;; i10) 安装发行版 deepin ;; i11) 安装发行版 pardus ;; i12) 安装发行版 rockylinux ;;
    q|Q|'') return 0 ;; *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}
虚拟机() {
  if _yomu_has qemu-system-x86_64; then
    echo '🪐 QEMU x86_64 引擎已装（只装引擎，不默认下载系统镜像）。用法示例：'
    echo '  qemu-system-x86_64 -m 2048 -hda 你的镜像.img -display gtk（图形需 X11 桌面）'
    echo '  无头模式：qemu-system-x86_64-headless -m 2048 -hda 你的镜像.img -nographic'
    qemu-system-x86_64 --version
  elif _yomu_has qemu-system-x86_64-headless; then
    qemu-system-x86_64-headless --version
  else
    echo '⚠ QEMU 未安装，可运行：bash ~/.config/yomu-termux/安装虚拟化层.sh .config/yomu-termux/安装AI外层.sh'
    return 1
  fi
}
Wine运行() {
  if _yomu_has wine; then
    echo '🍷 Wine+Hangover（ARM64 Wine + WoWBox64 模拟 x86 程序，性能有限、非完整 Windows）。运行：wine 程序.exe'
    wine "$@"
  else
    echo '⚠ wine-stable 未安装（X11 重型层），可运行：bash ~/.config/yomu-termux/安装虚拟化层.sh .config/yomu-termux/安装AI外层.sh'
    return 1
  fi
}
安卓开发() {
  command cat <<'说明'
🪐🎀 手机上编译 APK 的完整链路（已装引擎，项目与签名密钥自备）：
 1 工具：android-tools(adb/fastboot) aapt apksigner dx/d8 openjdk-21 gradle kotlin ndk-sysroot
 2 编译：gradle assembleDebug（大陆网络：Gradle 依赖走已配置镜像/代理，失败看日志重试）
 3 对齐签名：zipalign 后 apksigner sign --ks 你的密钥.jks 应用.apk
 4 安装验证：adb install 应用.apk（需无线调试或 USB 调试授权）
限制：完整 Android SDK/NDK 官方包无 Termux 原生版，ndk-sysroot 只是头文件与库；
大型项目编译慢且吃内存，正式发布仍建议电脑或 CI。签名密钥绝不外传。
说明
}
服务菜单() {
  command cat <<'菜单'
🪐🎀 Yōmu 自托管服务菜单（编号查看启动方式，q 退出；服务默认不自启）
 1 Nginx 网页服务   2 Caddy 网页服务    3 Gitea 代码托管   4 Jellyfin 媒体服务
 5 Tor 节点         6 IPFS 节点         7 SSH 服务端       8 Samba 文件共享
 9 FTP 服务端      10 Syncthing 同步   11 数据库服务层
菜单
  local choice; printf '请选择：'; read -r choice
  case "$choice" in
    1) echo '启动：nginx -c ~/.config/nginx/nginx.conf（配置自备）；停止：nginx -s stop' ;;
    2) echo '启动：caddy run --config ~/.config/caddy/Caddyfile' ;;
    3) echo '启动：gitea web --config ~/.config/gitea/app.ini（默认端口 3000）' ;;
    4) echo '启动：jellyfin（默认端口 8096，媒体目录自备；转码性能有限）' ;;
    5) echo '启动：tor（SOCKS5 127.0.0.1:9050；大陆网络可达性不保证）' ;;
    6) echo '初始化：ipfs init；启动：ipfs daemon（kubo 引擎）' ;;
    7) echo '启动：sshd（端口 8022）；设密码：passwd；连接：ssh -p 8022 用户@手机IP' ;;
    8) echo '启动：smbd（配置 ~/.smb/smb.conf 自备；非 root 端口受限）' ;;
    9) echo '启动：bftpd -d（配置自备）' ;;
    10) echo '启动：syncthing（Web 界面 127.0.0.1:8384）' ;;
    11) echo 'PostgreSQL/MariaDB/Redis/Valkey/Mongo 已装引擎，初始化与启动见各官方文档；入口：Postgres数据库/MariaDB数据库/Redis数据库/Mongo数据库' ;;
    q|Q|'') return 0 ;; *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}
模拟器菜单() {
  command cat <<'菜单'
🪐🎀 Yōmu 模拟器菜单（只装引擎，游戏 ROM 自备合法来源；编号启动，q 退出）
 1 RetroArch 全能模拟器 2 PPSSPP（TUR） 3 ScummVM 冒险游戏 4 DOSBox
 5 DOSBox-X            6 终端游戏菜单
菜单
  local choice; printf '请选择：'; read -r choice
  case "$choice" in
    1) _yomu_run_pkg retroarch retroarch ;;
    2) _yomu_run_pkg ppsspp ppsspp ;;
    3) _yomu_run_pkg scummvm scummvm ;;
    4) _yomu_run_pkg dosbox dosbox ;;
    5) _yomu_run_pkg dosbox-x dosbox-x ;;
    6) 游戏菜单 ;;
    q|Q|'') return 0 ;; *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}
硬件菜单() {
  command cat <<'菜单'
🪐🎀 Yōmu 硬件菜单（Termux:API 已确认在机；部分需在系统设置授予权限，q 退出）
 1 电池状态     2 相机信息     3 拍照（后置）  4 GPS定位
 5 传感器列表   6 剪贴板读取   7 WiFi信息     8 短信列表
 9 通话记录    10 联系人      11 指纹验证    12 录音
13 语音转文字  14 系统朗读引擎 15 手电筒      16 USB设备列表
说明：短信/通话/联系人/定位/相机需对应安卓权限；红外/NFC 视机型支持；无蓝牙API。
菜单
  local choice; printf '请选择：'; read -r choice
  case "$choice" in
    1) _yomu_run termux-battery-status ;; 2) _yomu_run termux-camera-info ;;
    3) _yomu_run termux-camera-photo -c 0 "$HOME/yomu-photo-$(date +%Y%m%d-%H%M%S).jpg" ;;
    4) _yomu_run termux-location ;; 5) _yomu_run termux-sensor -l ;;
    6) _yomu_run termux-clipboard-get ;; 7) _yomu_run termux-wifi-connectioninfo ;;
    8) _yomu_run termux-sms-list -l 10 ;; 9) _yomu_run termux-call-log -l 10 ;;
    10) _yomu_run termux-contact-list ;; 11) _yomu_run termux-fingerprint ;;
    12) _yomu_run termux-microphone-record -f "$HOME/yomu-record-$(date +%Y%m%d-%H%M%S).m4a" -l 30 ;;
    13) _yomu_run termux-speech-to-text ;; 14) _yomu_run termux-tts-engines ;;
    15) _yomu_run termux-torch on ;; 16) _yomu_run termux-usb -l ;;
    q|Q|'') return 0 ;; *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}
拍照() { _yomu_run termux-camera-photo -c 0 "$HOME/yomu-photo-$(date +%Y%m%d-%H%M%S).jpg"; }
定位() { _yomu_run termux-location "$@"; }
传感器() { _yomu_run termux-sensor -l; }
剪贴板() { _yomu_run termux-clipboard-get; }
定时任务() { echo '🪐 cronie：先 sv-enable crond 启用服务（需 termux-wake-lock + 电池不受限，否则安卓杀后台）；编辑：crontab -e'; _yomu_run_pkg crontab cronie "$@"; }
服务管理() {
  echo '🪐 termux-services/runit：服务脚本放 $PREFIX/var/service/<名>/run，sv up/down/status <名> 管理。'
  _yomu_run_pkg sv runit "$@"
}
语音识别() {
  echo '🎀 语音识别：系统引擎零体积（termux-speech-to-text，可能依赖网络）；离线 Whisper 无官方包，走「安装AI外层」源码编译+按需下模型（base-q5_1 约57MB，中文建议 small-q5_1 约181MB）。'
  _yomu_run termux-speech-to-text
}
生图说明() {
  echo '🎀 本地生图：stable-diffusion.cpp 无官方包，走「安装AI外层」源码编译；SD1.5 模型约2GB+、CPU出图以分钟计，绝不默认下载。'
}
# ===== v5 社区上限入口：旧手机服务器/游戏服/编程代理/NetHunter/DNS/机器人/NAS/硬核 =====
服务器菜单() {
  command cat <<'菜单'
🪐🎀 Yōmu 旧手机服务器菜单（默认只听本机/局域网，绝不默认暴露公网；q 退出）
 1 SSH启动      2 SSH停止       3 SSH状态      4 服务状态总览
 5 发布静态站   6 反代示例      7 电池守护     8 开机自启说明
 9 文件分享     10 下载机       11 AList网盘   12 社区菜单
说明：SSH 端口 8022，只引导密钥登录，绝不预置密码/密钥；公网暴露风险自负。
菜单
  local choice; printf '请选择：'; read -r choice
  case "$choice" in
    1) SSH启动 ;; 2) SSH停止 ;; 3) SSH状态 ;; 4) 服务状态总览 ;;
    5) 发布静态站 ;; 6) 反代示例 ;; 7) 电池守护 ;; 8) 开机自启说明 ;;
    9) 文件分享 ;; 10) 下载机 ;; 11) AList网盘 ;; 12) 社区菜单 ;;
    q|Q|'') return 0 ;; *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}
SSH启动() {
  if ! _yomu_has sshd; then echo '⚠ openssh 未安装：pkg install -y openssh'; return 1; fi
  mkdir -p "$HOME/.ssh"; chmod 700 "$HOME/.ssh"
  if [ ! -f "$HOME/.ssh/authorized_keys" ]; then
    echo '🔑 首次使用先引导密钥登录（不预置任何密码/密钥）：'
    echo '  1 电脑上 ssh-keygen -t ed25519 生成密钥对'
    echo '  2 把电脑公钥内容粘贴进手机 ~/.ssh/authorized_keys（一行一个）'
    echo '  3 连接：ssh -p 8022 用户名@手机局域网IP'
    echo '  4 确认密钥能登录后，建议在 sshd_config 关闭密码登录。'
  fi
  sshd && echo '🪐 SSH 已启动，端口 8022（局域网）。切勿直接端口映射到公网。'
}
SSH停止() { pkill -x sshd 2>/dev/null && echo '🪐 SSH 已停止。' || echo 'SSH 未在运行。'; }
SSH状态() { pgrep -a sshd 2>/dev/null || echo 'SSH 未运行。输入「SSH启动」开启（端口 8022）。'; }
服务状态总览() {
  echo '🪐🎀 Yōmu 服务状态总览（只查进程，不启动任何服务）'
  local name
  for name in sshd nginx caddy gitea jellyfin tor ipfs syncthing aria2c AdGuardHome java; do
    if pgrep -x "$name" >/dev/null 2>&1; then echo "  ✓ $name 运行中"; else echo "  · $name 未运行"; fi
  done
  _yomu_run termux-battery-status 2>/dev/null || echo '  电池：Termux:API 不可用或未授权，跳过。'
}
发布静态站() {
  local dir="${1:-$HOME/yomu-site}" port="${2:-8080}"
  mkdir -p "$dir"
  [ -f "$dir/index.html" ] || printf '<!doctype html><meta charset="utf-8"><title>Yōmu 星云站点</title><h1>🪐🎀 神楽坂妖夢 · 星云站点</h1><p>星球是秩序，星云是浪漫，克苏鲁是深渊。</p>\n' > "$dir/index.html"
  echo "🪐 发布静态站：$dir → http://127.0.0.1:$port （本机；局域网访问把 127.0.0.1 换手机IP，Ctrl+C 停止）"
  echo '⚠ 默认不暴露公网；如需外网访问请自行评估风险，本工具不做端口映射引导。'
  (cd "$dir" && python3 -m http.server "$port" --bind 127.0.0.1)
}
反代示例() {
  command cat <<'示例'
🪐🎀 反向代理示例（本地端口，默认不暴露公网；配置文件已写到 ~/.config/yomu-termux/server/）
Caddy:  caddy run --config ~/.config/yomu-termux/server/Caddyfile.example
        示例把 127.0.0.1:18080 反代到酒馆 127.0.0.1:8000，按需改端口。
Nginx:  nginx -c ~/.config/yomu-termux/server/nginx.conf.example -p ~/.config/yomu-termux/server/
        示例监听 127.0.0.1:18081 反代到 127.0.0.1:8000。
警告：改成 0.0.0.0 或做端口映射等于暴露公网，务必加认证并自负风险。
示例
}
电池守护() {
  echo '🔋 电池/温度守护：长期插电当服务器请开启手机充电上限（如 80%），避免鼓包；'
  echo '   发热明显时停掉重服务；Termux 需关电池优化+termux-wake-lock 防后台杀。'
  _yomu_run termux-battery-status 2>/dev/null || echo '⚠ Termux:API 不可用或未授权，无法读电池状态。'
}
开机自启说明() {
  command cat <<'说明'
🪐🎀 开机自启（默认不启用）：
1 先从 F-Droid 同来源安装 Termux:Boot 并打开一次（同签名才可共存）。
2 自启脚本已写入 ~/.termux/boot/yomu-server.sh.disabled（.disabled 后缀=不启用）。
3 确认要启用时去掉 .disabled 后缀并 chmod +x；脚本只拉起 SSH 并记日志。
4 安卓后台限制可能仍杀进程；请给 Termux 关电池优化。重服务不默认常驻。
说明
}
我的世界服务器() {
  local dir="$HOME/minecraft-server"
  case "${1:-菜单}" in
    安装|install) bash "$HOME/.config/yomu-termux/安装我的世界服务器.sh" ;;
    启动|start)
      [ -f "$dir/server.jar" ] || { echo '⚠ 未安装，先运行：我的世界服务器 安装'; return 1; }
      grep -q '^eula=true' "$dir/eula.txt" 2>/dev/null || { echo '⚠ 尚未同意 Mojang EULA。阅读 https://aka.ms/MinecraftEULA 后手动把 eula.txt 改为 eula=true，本工具不替你同意。'; return 1; }
      echo "⛏ 启动 Minecraft 服务器（内存 ${MC_MEMORY:-2G}，可用 MC_MEMORY=3G 调整；默认局域网 25565，Ctrl+C 或输入 stop 停止）"
      echo '⚠ 默认仅局域网；朋友异地联机可用 Tailscale 类组网概念（账号自备），不做公网端口映射引导。'
      (cd "$dir" && java -Xms512M -Xmx"${MC_MEMORY:-2G}" -jar server.jar nogui) ;;
    备份|backup)
      [ -d "$dir/world" ] || { echo '⚠ 没有 world 存档可备份。'; return 1; }
      mkdir -p "$HOME/yomu-backups"
      tar -czf "$HOME/yomu-backups/minecraft-world-$(date +%Y%m%d-%H%M%S).tar.gz" -C "$dir" world && echo '🎀 存档已备份到 ~/yomu-backups/' ;;
    *) echo '⛏ 我的世界服务器：安装 / 启动 / 备份。Java 21 跑 1.21.x（最新 26.x 需 Java 25，Termux 无此包，诚实受限）。' ;;
  esac
}
编程代理() {
  command cat <<'菜单'
🪐🎀 Yōmu AI 编程代理菜单（绝不预置密钥/账号；q 退出）
 1 aider（开源，默认尝试装；可接本地 Ollama 或自填云端密钥）
 2 安装/重试全部代理模块（Claude Code/Codex/Gemini CLI/opencode 说明与安装）
 3 本地模型对接说明
大陆网络实话：aider 本体走 pip 大陆镜像；Claude/OpenAI/Google 官方服务大陆直连
通常不可达，需用户自备合规网络环境；opencode 可接本地 Ollama 完全离线。
菜单
  local choice; printf '请选择：'; read -r choice
  case "$choice" in
    1) _yomu_run_pkg aider aider-chat ;;
    2) bash "$HOME/.config/yomu-termux/安装编程代理.sh" ;;
    3) echo '先「下载模型」+「模型导入Ollama」，ollama serve 后：aider --model ollama_chat/yomu-qwen2.5-1.5b（模型名以查看模型为准）' ;;
    q|Q|'') return 0 ;; *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}
NetHunter() {
  echo '🛡 Kali NetHunter 无 root 版：官方 rootless 路径，体积 GB 量级、耗时较长，不默认全装。'
  echo '⚠ 仅限自有设备与已获授权的安全测试；无 root 无 Wi-Fi 注入/HID/蓝牙攻击等硬件能力。'
  echo '与「安装发行版 kali」区别：NetHunter 是 Kali 官方移动渗透环境（含 KeX 桌面与工具集），proot kali 只是通用发行版。'
  bash "$HOME/.config/yomu-termux/安装NetHunter.sh"
}
DNS去广告() {
  command cat <<'说明'
🪐🎀 全屋 DNS 去广告（诚实版）：
无 root 时安卓禁止绑定 1024 以下端口，53 端口绑不了，假装能绑是骗人。
可行方案：AdGuard Home 官方 arm64 二进制跑高端口 5353（管理页 3000），
本机/支持自定义 DNS 端口的设备可指向 手机IP:5353；
路由器 DHCP 下发的 DNS 只能填 IP 不能填端口，故全屋自动覆盖在无 root 下不可行，
除非路由器支持 DNAT 把 53 转发到手机 5353（高级玩法，视路由器固件）。
安装/启动走模块，下载源为 GitHub 官方发布，大陆可能不通，失败记清单。
说明
  bash "$HOME/.config/yomu-termux/安装DNS去广告.sh"
}
机器人菜单() {
  command cat <<'菜单'
🪐🎀 Yōmu 自动化机器人菜单（模板原创，token 用户自填，绝不预置；q 退出）
 1 生成机器人脚手架（Telegram/Discord/RSS推送/价格监控骨架）
 2 定时任务示例（cronie）
 3 传感器示例   4 短信示例（需权限）  5 定位示例（需权限）
大陆网络实话：Telegram/Discord 官方 API 大陆直连通常不可达，需自备合规网络环境。
菜单
  local choice; printf '请选择：'; read -r choice
  case "$choice" in
    1) bash "$HOME/.config/yomu-termux/安装机器人脚手架.sh" ;;
    2) echo '示例：crontab -e 加入一行  0 9 * * * python3 ~/yomu-bots/rss_push.py  （先 sv-enable crond + termux-wake-lock）' ;;
    3) _yomu_run termux-sensor -l ;;
    4) _yomu_run termux-sms-list -l 5 ;;
    5) _yomu_run termux-location ;;
    q|Q|'') return 0 ;; *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}
文件分享() {
  local dir="${1:-$HOME}" port="${2:-18082}"
  echo "🪐 局域网文件分享：$dir → http://手机局域网IP:$port （只读浏览，Ctrl+C 停止）"
  echo '⚠ 同一 WiFi 内任何人可看，请勿分享敏感目录；切勿映射公网。'
  (cd "$dir" && python3 -m http.server "$port" --bind 0.0.0.0)
}
下载机() {
  echo '🪐 aria2 下载机：RPC 只听本机 6800，Web UI 可用 AriaNg（自备静态页后「发布静态站」托管）。'
  echo '启动：aria2c --enable-rpc --rpc-listen-all=false --rpc-secret=你自己设的密钥 -d ~/downloads'
  echo '⚠ RPC 密钥务必自设强口令，不要把 6800 暴露公网。'
  _yomu_run_pkg aria2c aria2 --version
}
AList网盘() {
  echo '🪐 AList 网盘聚合（官方源有包）：启动 alist server，默认端口 5244，首次密码看启动日志。'
  echo '⚠ 默认改强密码；只在局域网用，切勿直接映射公网。'
  _yomu_run_pkg alist alist version
}
相册云说明() {
  echo '📷 Immich 相册云：依赖 PostgreSQL+Redis+机器学习服务与 Docker 式编排，无 root Termux 无 Docker，'
  echo '   原生拼装极重且易碎，诚实标注为不可行默认层；替代：Syncthing 同步相册 + Jellyfin 看媒体 + AList 管理文件。'
}
比特币节点() {
  echo '₿ 比特币全节点（官方源 bitcoin 包）：bitcoind -daemon 启动，链数据数百 GB、同步以天计，手机慎开。'
  echo '状态：bitcoin-cli getblockchaininfo；停止：bitcoin-cli stop。默认不常驻。'
  _yomu_run_pkg bitcoind bitcoin --version
}
IPFS状态() { _yomu_run_pkg ipfs kubo id; }
Tor状态() { echo '🧅 Tor：启动 tor 后 SOCKS5 127.0.0.1:9050；大陆网络可达性不保证，默认不常驻。'; _yomu_run_pkg tor tor --version; }
分布式计算() {
  echo '🌌 BOINC 分布式计算（官方源 boinc/boinctui）：boinc_client 启动，boinctui 看进度。'
  echo '⚠ 满载耗电发热、加速电池老化，只给入口不默认跑；插电+充电上限+散热再考虑。'
  _yomu_run_pkg boinc_client boinc --version
}
无线电说明() {
  echo '📻 RTL-SDR/ADS-B：Termux 官方源未核实到 rtl-sdr/dump1090 包，不假装有包；'
  echo '   社区路线是安卓 RTL-SDR Driver 应用 + USB OTG 接收棒 + dump1090 类应用，硬件与应用自备。'
}
社区菜单() {
  command cat <<'菜单'
🪐🎀 Yōmu 社区上限菜单 v5（编号进入，q 退出）
 1 服务器菜单   2 我的世界服务器 3 编程代理     4 NetHunter
 5 DNS去广告    6 机器人菜单     7 文件分享     8 下载机
 9 AList网盘   10 相册云说明    11 比特币节点  12 分布式计算
13 无线电说明  14 上限菜单
菜单
  local choice; printf '请选择：'; read -r choice
  case "$choice" in
    1) 服务器菜单 ;; 2) 我的世界服务器 ;; 3) 编程代理 ;; 4) NetHunter ;;
    5) DNS去广告 ;; 6) 机器人菜单 ;; 7) 文件分享 ;; 8) 下载机 ;;
    9) AList网盘 ;; 10) 相册云说明 ;; 11) 比特币节点 ;; 12) 分布式计算 ;;
    13) 无线电说明 ;; 14) 上限菜单 ;;
    q|Q|'') return 0 ;; *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}

上限菜单() {
  command cat <<'菜单'
🪐🎀 Yōmu OTA前沿菜单总入口 v8（编号进入，q 退出）
 1 桌面菜单     2 发行版菜单   3 服务菜单     4 模拟器菜单
 5 硬件菜单     6 游戏菜单     7 仪式菜单     8 网络诊断
 9 查看失败清单 10 补回组件    11 中文帮助    12 上限地图
 13 酒馆        14 社区菜单    15 服务器菜单
 16 待机        17 待机设置    18 全面升级
 19 检查更新    20 版本报告
 21 OTA更新     22 OTA检查     23 OTA设置
 24 刚需菜单    25 刚需体检
菜单
  local choice; printf '请选择：'; read -r choice
  case "$choice" in
    1) 桌面菜单 ;; 2) 发行版菜单 ;; 3) 服务菜单 ;; 4) 模拟器菜单 ;;
    5) 硬件菜单 ;; 6) 游戏菜单 ;; 7) 仪式菜单 ;; 8) 网络诊断 ;;
    9) 查看失败清单 ;; 10) 补回组件 ;; 11) 中文帮助 ;; 12) 上限地图 ;;
    13) 酒馆 ;; 14) 社区菜单 ;; 15) 服务器菜单 ;;
    16) 待机 ;; 17) 待机设置 ;; 18) 全面升级 ;;
    19) 检查更新 ;; 20) 版本报告 ;;
    21) OTA更新 ;; 22) OTA检查 ;; 23) OTA设置 ;;
    24) 刚需菜单 ;; 25) 刚需体检 ;;
    q|Q|'') return 0 ;; *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}
上限地图() {
  command cat <<'地图'
🪐🎀 Yōmu Termux OTA前沿地图 v8（四分类）
【已落地默认层】中文仪式终端/TUI/游戏/浏览器邮件/开发多语言/本地AI引擎/数据库/
  自托管服务(Nginx/Caddy/Gitea/Jellyfin/Tor/IPFS/Samba/FTP)/安卓开发工具链/
  QEMU无头引擎/自动化(cronie/runit)/硬件API入口/XFCE桌面/Debian+Alpine/
  TUR社区层(PPSSPP/ScummVM/RetroArch/Zink/code-server，失败隔离)/AI酒馆SillyTavern(只听本机8000)
【v8.2 刚需层】刚需体检/存储授权/后台保活/完整备份恢复/SSH体检/密钥登录/文件互传/孤儿包清理/空间监控/故障自救/安全体检（手动授权诚实引导）
【v8 OTA层】OTA更新/OTA检查/OTA设置(HTTPS+SHA-256校验/禁降级/升级前备份/每日自动检查只提示)
【v7 最新前沿层】预检全量升级/真失败隔离/全面升级/检查更新/版本报告（能升级全升最新）
【v6 待机层】星云待机(场景轮换/空闲自动/防烧屏严格模式默认开/黑屏呼吸/低电量守护)
【v5 社区层】旧手机服务器(SSH/反代/静态站/电池守护/自启示例)/Minecraft服务器模块/
  编程代理(aider默认尝试)/NetHunter官方rootless模块/DNS去广告(5353高端口,53无root不可绑)/
  机器人脚手架/NAS(AList/文件分享/下载机)/硬核(bitcoin/boinc/IPFS/Tor入口)
【一键模块层】桌面全家桶(LXQt/MATE/Cinnamon/Plasma/Fluxbox/Openbox/i3)、
  多发行版(Ubuntu/Arch/Fedora/openSUSE/Void/Manjaro等)、虚拟化(Wine/QEMU图形)、
  TUR层、图形外层、Debian中文、Root层(btop/tcpdump，非root功能受限)
【待确认附加应用】F-Droid同来源：API/Float/Tasker/Widget已确认在机；
  Boot/Styling/GUI/X11待确认，APK本体脚本不能替装。
【物理天花板外】原生终端字符网格无WebGPU/真3D/背景层；无root无Docker daemon/
  systemd/内核模块/CUDA/真GPU直通；GNOME/LXDE原生无完整包；Sway未验证；
  模型/ROM/系统镜像不默认下载。详见 ~/.config/yomu-termux/README-上限版.md
地图
}


网络诊断() {
  echo '🎀 Yōmu 网络诊断（中国大陆网络适配）'
  echo '— 当前软件源 —'
  local apt_dir="${PREFIX:-/data/data/com.termux/files/usr}/etc/apt"
  command cat "$apt_dir/sources.list" 2>/dev/null || echo '未找到 sources.list'
  command cat "$apt_dir/sources.list.d/x11.list" 2>/dev/null || echo '未找到 x11.list（X11 源未启用）'
  [ -f "$apt_dir/sources.list.d/root.list" ] && command cat "$apt_dir/sources.list.d/root.list"
  echo '— 代理环境 —'
  if [[ -n "${http_proxy:-}${https_proxy:-}${HTTP_PROXY:-}${HTTPS_PROXY:-}${all_proxy:-}${ALL_PROXY:-}" ]]; then
    echo '检测到代理环境变量：有（不显示凭据值，安装器会尊重现有代理）'
  else
    echo '检测到代理环境变量：无'
  fi
  echo '— DNS 解析 —'
  local host
  for host in mirrors.tuna.tsinghua.edu.cn mirrors.bfsu.edu.cn mirrors.ustc.edu.cn packages.termux.dev github.com; do
    if command -v getent >/dev/null 2>&1 && getent hosts "$host" >/dev/null 2>&1; then
      echo "  ✓ $host 解析成功"
    elif command -v nslookup >/dev/null 2>&1 && nslookup "$host" >/dev/null 2>&1; then
      echo "  ✓ $host 解析成功"
    else
      echo "  ✗ $host 解析失败或无解析工具"
    fi
  done
  echo '— 候选镜像索引拉取探测（Packages.gz 实际拉取，非仅连通）—'
  local -a mirrors=(
    '清华TUNA|https://mirrors.tuna.tsinghua.edu.cn/termux/apt/termux-main'
    '北外BFSU|https://mirrors.bfsu.edu.cn/termux/apt/termux-main'
    '中科大USTC|https://mirrors.ustc.edu.cn/termux/termux-main'
    '华科HUST|https://mirrors.hust.edu.cn/termux/apt/termux-main'
    '南大NJU|https://mirrors.nju.edu.cn/termux/apt/termux-main'
    '重邮CQUPT|https://mirrors.cqupt.edu.cn/termux/termux-main'
    '上海交大SJTU|https://mirror.sjtu.edu.cn/termux/termux-main'
    '阿里云|https://mirrors.aliyun.com/termux/termux-main'
    '官方主站|https://packages.termux.dev/apt/termux-main'
    '官方CloudFlare|https://packages-cf.termux.dev/apt/termux-main'
  )
  local entry name url t best_name='' best_t=999
  for entry in "${mirrors[@]}"; do
    name="${entry%%|*}"; url="${entry#*|}"
    if command -v curl >/dev/null 2>&1; then
            probe_out="$(curl -sSL --connect-timeout 3 --max-time 6 -r 0-1023 -o /dev/null -w '%{time_total} %{http_code} %{size_download}' "$url/dists/stable/main/binary-aarch64/Packages.gz" 2>/dev/null || printf '999 000 0')"
      t="${probe_out%% *}"; probe_rest="${probe_out#* }"; probe_code="${probe_rest%% *}"; probe_size="${probe_rest##* }"
      case "$probe_code" in 200|206) ;; *) t="999" ;; esac
      case "$probe_size" in ''|0|*[!0-9]*) t="999" ;; esac
    else
      t='999'
    fi
    if [[ "$t" == '999' ]]; then
      echo "  ✗ $name 不可达"
    else
      echo "  ✓ $name ${t}s"
      if (( t < best_t )); then best_t="$t"; best_name="$name"; fi
    fi
  done
  echo '— pkg update（90 秒超时熔断）—'
  if _yomu_timeout 90 '等待软件源索引' pkg update -y >/dev/null 2>&1; then
    echo '  ✓ pkg update 成功'
  else
    echo '  ✗ pkg update 失败'
  fi
  echo '— 中文结论与下一步 —'
  if [[ -n "$best_name" ]]; then
    echo "最快可达镜像：$best_name（${best_t}s）。若当前源不是它，重跑 v8 安装器会自动选最快源；"
    echo '已有失败组件输入「补回组件」重试，清单输入「查看失败清单」。'
  else
    echo '候选镜像全部不可达：先检查 Wi-Fi/移动网络与代理，再重跑「网络诊断」；'
    echo '若 DNS 失败，换网络或检查私人 DNS；若只有 GitHub 不通，字体/插件会记入清单，不影响主体。'
  fi
}

# ===== v8.2 刚需体检版：社区刚需共识补齐（存储/保活/备份/SSH/互传/包管理/自救/安全）=====
# 规矩：能自动检测的如实检测；需手动授权的一律中文逐步引导，绝不假装已授权。
_yomu_perm() { stat -c %a "$1" 2>/dev/null || printf '?'; }
_yomu_chk_ok=0; _yomu_chk_warn=0; _yomu_chk_bad=0
_yomu_line() {
  # $1=✓/⚠/✗ $2=项目与结论 $3=修复命令（可空）
  case "$1" in
    ✓) _yomu_chk_ok=$((_yomu_chk_ok + 1)) ;;
    ⚠) _yomu_chk_warn=$((_yomu_chk_warn + 1)) ;;
    ✗) _yomu_chk_bad=$((_yomu_chk_bad + 1)) ;;
  esac
  if [ -n "${3:-}" ]; then printf '  %s %s\n      ↳ 修复：%s\n' "$1" "$2" "$3"
  else printf '  %s %s\n' "$1" "$2"; fi
}
_yomu_storage_ok() { [ -d "$HOME/storage/downloads" ] && [ -w "$HOME/storage/downloads" ]; }
_yomu_latest_backup() {
  local d
  for d in "$HOME/storage/downloads" "$HOME/yomu-backups" "$HOME"; do
    [ -d "$d" ] || continue
    ls -dt "$d"/yomu-完整备份-*(N) "$d"/yomu-full-backup-*(N) 2>/dev/null | head -n 1
  done | head -n 1
}
_yomu_addon_state() {
  # $1=包名 $2=中文名。pm 可用才报存在性；不可用诚实标无法自动检测。
  if _yomu_has pm; then
    if pm list packages "$1" 2>/dev/null | grep -q "^package:$1\$"; then
      _yomu_line ✓ "附加应用 $2（$1）已安装"
    else
      _yomu_line ⚠ "附加应用 $2（$1）未检测到" "从 F-Droid 同来源安装 $2 并打开一次（同签名才可共存）"
    fi
  else
    _yomu_line ⚠ "附加应用 $2：本机无法自动检测（无 pm 通道），请自行确认已同来源安装并打开过一次"
  fi
}

刚需体检() {
  _yomu_chk_ok=0; _yomu_chk_warn=0; _yomu_chk_bad=0
  echo '🪐🎀 Yōmu 刚需体检 v8.2（社区刚需共识逐项核对，✓正常 ⚠需留意 ✗需修复）'
  echo '— 存储权限 —'
  if _yomu_storage_ok; then
    _yomu_line ✓ "存储权限已通：~/storage/downloads 可写（链接指向 $(readlink "$HOME/storage/downloads" 2>/dev/null || echo '未知')）"
  elif [ -L "$HOME/storage" ]; then
    _yomu_line ✗ '~/storage 链接存在但 downloads 不可用（权限可能被系统收回）' '存储授权'
  else
    _yomu_line ✗ '未做存储授权，~/storage 不存在，备份/互传无处落盘' '存储授权'
  fi
  echo '— 后台保活 —'
  if _yomu_has termux-wake-lock; then
    _yomu_line ✓ '唤醒锁命令可用（termux-wake-lock / termux-wake-unlock）'
  else
    _yomu_line ✗ '缺 termux-wake-lock（termux-tools 未装）' 'pkg install -y termux-tools'
  fi
  _yomu_line ⚠ '电池优化白名单：安卓不开放给 Termux 自动检测，无法替你确认' '后台保活（逐步引导：电池设为不受限制）'
  _yomu_line ⚠ 'phantom process killer（子进程限制）：无法自动检测，SSH/tmux 莫名被杀多半是它' '后台保活（内含中文说明与 ADB 原文，不自动执行）'
  echo '— 完整备份 —'
  local bk; bk="$(_yomu_latest_backup)"
  if [ -n "$bk" ]; then
    _yomu_line ✓ "最近完整备份：$bk（$(du -sh "$bk" 2>/dev/null | cut -f1)，$(stat -c %y "$bk" 2>/dev/null | cut -c1-16)）"
  else
    _yomu_line ⚠ '还没有完整备份（PREFIX+HOME），换机/误删无后悔药' '完整备份'
  fi
  echo '— SSH —'
  if _yomu_has sshd; then
    if pgrep -x sshd >/dev/null 2>&1; then
      _yomu_line ✓ 'sshd 运行中（端口 8022）'
    else
      _yomu_line ⚠ 'sshd 未运行（需要时再开，不必常驻）' 'SSH启动'
    fi
  else
    _yomu_line ✗ 'openssh 未安装' 'pkg install -y openssh'
  fi
  if [ -f "$HOME/.ssh/authorized_keys" ]; then
    local akp; akp="$(_yomu_perm "$HOME/.ssh/authorized_keys")"
    if [ "$akp" = 600 ]; then
      _yomu_line ✓ 'authorized_keys 存在且权限 600（密钥登录就绪）'
    else
      _yomu_line ✗ "authorized_keys 权限是 $akp，应为 600（权限太开 sshd 会拒绝密钥）" 'SSH体检（自动修复权限）'
    fi
  else
    _yomu_line ⚠ 'authorized_keys 不存在，尚不能密钥登录' '密钥登录设置'
  fi
  echo '— 剪贴板 / 通知 / 会话 —'
  if _yomu_has termux-clipboard-get; then
    _yomu_line ✓ '剪贴板命令可用（剪贴板 / termux-clipboard-set，需 Termux:API 附加应用）'
  else
    _yomu_line ✗ '缺 termux-clipboard-get' 'pkg install -y termux-api，并同来源安装 Termux:API 应用'
  fi
  if _yomu_has termux-notification; then
    _yomu_line ✓ '通知命令可用（通知 内容）'
  else
    _yomu_line ✗ '缺 termux-notification' 'pkg install -y termux-api，并同来源安装 Termux:API 应用'
  fi
  if _yomu_has tmux; then
    local sess; sess="$(tmux ls 2>/dev/null | wc -l | tr -d ' ')"
    _yomu_line ✓ "tmux 可用，当前会话 $sess 个（星云会话 一键三窗口，断线不丢现场）"
  else
    _yomu_line ✗ 'tmux 未安装，会话保持缺位' 'pkg install -y tmux'
  fi
  echo '— 空间 —'
  local avail_kb avail_gb
  avail_kb="$(df -k "$HOME" 2>/dev/null | tail -n 1 | awk '{print $4}')"
  avail_gb=$(( ${avail_kb:-0} / 1024 / 1024 ))
  if [ "$avail_gb" -ge 5 ]; then
    _yomu_line ✓ "剩余空间约 ${avail_gb}GB"
  elif [ "$avail_gb" -ge 2 ]; then
    _yomu_line ⚠ "剩余空间约 ${avail_gb}GB，偏紧" '空间监控（大目录排行+清理建议）'
  else
    _yomu_line ✗ "剩余空间仅约 ${avail_gb}GB，安装/备份都会失败" '空间监控，然后 清理缓存 / 孤儿包清理'
  fi
  echo '— 软件源 / OTA —'
  local src_line
  src_line="$(grep -E '^deb ' "${PREFIX:-/data/data/com.termux/files/usr}/etc/apt/sources.list" 2>/dev/null | head -n 1)"
  if [ -n "$src_line" ]; then
    _yomu_line ✓ "当前软件源：$src_line"
  else
    _yomu_line ✗ 'sources.list 无有效 deb 行' '网络诊断（重跑安装器会自动选最快大陆镜像）'
  fi
  local cur_ver; cur_ver="$(_yomu_current_version 2>/dev/null || echo '?')"
  if _yomu_has curl && curl -fsSI --connect-timeout 4 --max-time 8 "$(_yomu_ota_get manifest_url 'https://raw.githubusercontent.com/YaoMeng2333/yomu-termux-updates/main/ota-manifest.json')" >/dev/null 2>&1; then
    _yomu_line ✓ "OTA 源可达，当前星云终端 v$cur_ver（OTA检查 看新版）"
  else
    _yomu_line ⚠ "OTA 源暂时不可达（大陆网络时通时断），当前 v$cur_ver，不影响使用" '稍后 OTA检查；或 OTA设置 改自填源'
  fi
  echo '— Termux:API 权限逐项（命令存在性；安卓授权状态无法自动检测，需手动授予）—'
  local pair cmd label
  for pair in 'termux-battery-status|电池' 'termux-location|位置' 'termux-camera-info|相机' \
              'termux-microphone-record|麦克风' 'termux-sms-list|短信' 'termux-notification|通知'; do
    cmd="${pair%%|*}"; label="${pair#*|}"
    if _yomu_has "$cmd"; then
      _yomu_line ⚠ "$label：命令 $cmd 在，安卓权限需在 设置→应用→Termux:API→权限 里手动确认已授予（无法自动检测，不假装已授权）"
    else
      _yomu_line ✗ "$label：缺命令 $cmd" 'pkg install -y termux-api，并同来源安装 Termux:API 应用后授予权限'
    fi
  done
  echo '— Boot / Widget / 附加应用 —'
  if [ -d "$HOME/.termux/boot" ] && ls "$HOME/.termux/boot"/*.sh(N) >/dev/null 2>&1; then
    _yomu_line ✓ 'Boot 自启脚本已就位（~/.termux/boot/*.sh）'
  else
    _yomu_line ⚠ 'Boot 自启未启用（默认关是对的，需要再开）' '开机自启说明'
  fi
  local sc_count=0
  [ -d "$HOME/.shortcuts" ] && sc_count="$(ls "$HOME/.shortcuts"/*.sh(N) 2>/dev/null | wc -l | tr -d ' ')"
  if [ "$sc_count" -gt 0 ]; then
    _yomu_line ✓ "Widget 快捷方式 $sc_count 个（~/.shortcuts，桌面小部件里添加 Termux:Widget 即可用）"
  else
    _yomu_line ✗ 'Widget 快捷方式缺失' '重跑安装器或 OTA更新 后自动补齐'
  fi
  _yomu_addon_state com.termux.api 'Termux:API'
  _yomu_addon_state com.termux.boot 'Termux:Boot'
  _yomu_addon_state com.termux.widget 'Termux:Widget'
  _yomu_addon_state com.termux.x11 'Termux:X11'
  echo "🎀 体检汇总：✓ $_yomu_chk_ok 项 · ⚠ $_yomu_chk_warn 项 · ✗ $_yomu_chk_bad 项"
  echo '   ⚠ 里多为安卓不开放自动检测的手动授权项，按每项 ↳ 修复命令逐步做即可；做完重跑「刚需体检」复查。'
}

存储授权() {
  echo '🪐🎀 存储授权（termux-setup-storage，社区刚需第一步）'
  if _yomu_storage_ok; then
    echo "✓ 已授权：~/storage/downloads 可写（指向 $(readlink "$HOME/storage/downloads" 2>/dev/null || echo '未知')）"
    echo '  下载目录快捷：cd ~/storage/downloads；相册：~/storage/dcim；共享根：~/storage/shared'
    return 0
  fi
  command cat <<'引导'
逐步引导：
 1 下面会运行 termux-setup-storage，安卓会弹出权限申请，点「允许」。
 2 若没弹窗或点了拒绝：设置 → 应用 → Termux → 权限 → 文件和媒体（存储）→ 允许。
 3 授权后 Termux 会在 ~/storage 下建链接：downloads/dcim/pictures/music/shared 等。
 4 验证标准：~/storage/downloads 能写入文件（本命令会自动验证）。
注意：这是安卓运行时权限，脚本不能替你点允许；不授权则备份/互传只能存 Termux 私有目录。
引导
  if ! _yomu_has termux-setup-storage; then
    echo '✗ 缺 termux-setup-storage：pkg install -y termux-tools 后重跑「存储授权」。'
    return 1
  fi
  local ans; printf '现在运行 termux-setup-storage？输入 y 继续，其它取消：'; read -r ans
  case "$ans" in y|Y|是) ;; *) echo '🎀 已取消，准备好后重跑「存储授权」。'; return 130 ;; esac
  termux-setup-storage
  sleep 1
  if _yomu_storage_ok; then
    echo '✓ 存储授权成功，~/storage/downloads 可写。完整备份/文件互传现在有落盘处了。'
  else
    echo '⚠ 仍未通：多半是权限弹窗被拒。按上面第 2 步在系统设置里手动允许，再重跑「存储授权」验证。'
    return 1
  fi
}

唤醒锁开启() {
  if _yomu_has termux-wake-lock; then
    termux-wake-lock && echo '✓ 唤醒锁已开：CPU 不休眠，后台 SSH/tmux/下载更稳。注意耗电，用完「唤醒锁关闭」。'
  else
    echo '✗ 缺 termux-wake-lock：pkg install -y termux-tools'; return 1
  fi
}
唤醒锁关闭() {
  if _yomu_has termux-wake-unlock; then
    termux-wake-unlock && echo '✓ 唤醒锁已关，恢复正常省电。'
  else
    echo '✗ 缺 termux-wake-unlock：pkg install -y termux-tools'; return 1
  fi
}
后台保活() {
  case "${1:-引导}" in
    开|on) 唤醒锁开启; return $? ;;
    关|off) 唤醒锁关闭; return $? ;;
  esac
  command cat <<'引导'
🪐🎀 后台保活（社区刚需：防安卓杀后台，三件套缺一不可）
【一】唤醒锁（脚本能做的）
  后台保活 开 / 唤醒锁开启 —— 跑长任务、SSH、下载时开；用完 后台保活 关 省电。
  待机/酒馆已自动开锁并在退出时释放，日常不必手动。
【二】电池优化白名单（必须手动，脚本无法代设、也无法自动检测）
  1 打开安卓 设置 → 应用 → Termux → 电池（或耗电管理）
  2 选「不受限制」（不同品牌叫法：无限制/允许后台运行/不优化）
  3 同样给 Termux:API、Termux:Boot、Termux:Widget 各设一次（装了哪个设哪个）
  4 最近任务界面长按 Termux 卡片 → 锁定/固定，防止一键清理误杀
【三】phantom process killer（子进程限制，Android 12+）
  成因：安卓限制单个应用的子进程数量（约 32 个）与 CPU 占用，超限就用
  signal 9 杀掉子进程——表现为 SSH 断连、tmux 会话消失、编译中途被杀，
  报错常带 Process completed (signal 9)。包越多、后台服务越多越容易触发。
  缓解（任选其一，都需你手动，脚本绝不自动执行）：
  A 开发者选项：设置 → 开发者选项 → 关闭「子进程限制/Disable child process
    restrictions」（Android 14+ 部分机型有此开关；没有就用 B）
  B 电脑 ADB（原文照抄，手机开 USB 调试连电脑后执行）：
    adb shell settings put global settings_enable_monitor_phantom_procs false
    adb shell device_config put activity_manager max_phantom_processes 2147483647
    （诚实标注：需要电脑或 Shizuku 类工具；重启后第二条可能失效，需重跑）
  C 日常习惯：少开常驻服务、长任务放 tmux（星云会话）、跑重活时开唤醒锁。
引导
}

完整备份() {
  echo '🪐🎀 完整备份：PREFIX（全部软件包与配置）+ HOME（你的文件）分开备份'
  echo '   与「配置备份/恢复旧配置」区别：那个只备份几个配置文件；完整备份是整机级，换机/重装可全量恢复。'
  local dest_base
  if _yomu_storage_ok; then dest_base="$HOME/storage/downloads"
  else
    dest_base="$HOME/yomu-backups"
    echo '⚠ 存储未授权，备份只能存 Termux 私有目录（卸载 Termux 会一起没）。建议先「存储授权」。'
  fi
  local dest="${1:-$dest_base/yomu-完整备份-$(date +%Y%m%d-%H%M%S)}"
  echo '✦ 估算大小中（包多时需等一会儿）……'
  local prefix_size home_size avail_kb
  prefix_size="$(du -sh "${PREFIX:-/data/data/com.termux/files/usr}" 2>/dev/null | cut -f1)"
  home_size="$(du -sh "$HOME" 2>/dev/null | cut -f1)"
  avail_kb="$(df -k "$dest_base" 2>/dev/null | tail -n 1 | awk '{print $4}')"
  echo "  PREFIX 约 $prefix_size · HOME 约 $home_size · 目标剩余约 $(( ${avail_kb:-0} / 1024 / 1024 ))GB"
  echo '  压缩后通常明显小于原大小，但空间紧时请先「空间监控」清理；备份中途空间耗尽会失败隔离、不损坏现有数据。'
  local ans; printf '备份到 %s？输入 y 继续，其它取消：' "$dest"; read -r ans
  case "$ans" in y|Y|是) ;; *) echo '🎀 已取消完整备份。'; return 130 ;; esac
  mkdir -p "$dest" || { echo '✗ 无法创建备份目录。'; return 1; }
  local rc=0
  echo '✦ [1/2] 备份 PREFIX（termux-backup）……'
  if _yomu_has termux-backup; then
    termux-backup "$dest/prefix-backup.tar.gz" || rc=1
  else
    echo '⚠ 缺 termux-backup，改用 tar 直备 PREFIX（排除缓存）：'
    tar -czf "$dest/prefix-backup.tar.gz" --exclude='var/cache' \
      -C "$(dirname "${PREFIX:-/data/data/com.termux/files/usr}")" \
      "$(basename "${PREFIX:-/data/data/com.termux/files/usr}")" || rc=1
  fi
  echo '✦ [2/2] 备份 HOME（tar，排除缓存与备份自身）……'
  tar -czf "$dest/home-backup.tar.gz" --exclude='.cache' --exclude='yomu-backups' \
    -C "$(dirname "$HOME")" "$(basename "$HOME")" || rc=1
  printf 'Yōmu 完整备份\n时间：%s\n版本：%s\nPREFIX文件：prefix-backup.tar.gz\nHOME文件：home-backup.tar.gz\n恢复：完整恢复 %s\n' \
    "$(date '+%F %T')" "$(_yomu_current_version 2>/dev/null || echo '?')" "$dest" > "$dest/备份说明.txt"
  if [ "$rc" -eq 0 ]; then
    echo "✓ 完整备份完成：$dest（共 $(du -sh "$dest" 2>/dev/null | cut -f1)）"
    echo '  建议再拷一份到电脑/移动硬盘，手机丢了备份才不跟着丢。'
  else
    echo "⚠ 备份有失败项（见上），已生成部分保留在 $dest；清空间后重跑「完整备份」。"
    return 1
  fi
}
完整恢复() {
  local src="${1:-$(_yomu_latest_backup)}"
  echo '🪐🎀 完整恢复（整机级，覆盖现有 PREFIX/HOME，务必看清风险）'
  if [ -z "$src" ] || [ ! -d "$src" ]; then
    echo '✗ 没找到备份目录。用法：完整恢复 <备份目录>（先「完整备份」才有得恢复）'
    return 1
  fi
  echo "  备份目录：$src"
  ls -lh "$src" 2>/dev/null
  command cat <<'风险'
⚠ 风险说明（中文版，不吓唬、不淡化）：
 1 恢复会覆盖当前全部软件包与 HOME 文件，备份之后新增/修改的内容会丢失。
 2 恢复中途断电/杀进程可能让 Termux 处于半恢复状态；请插电、开唤醒锁再做。
 3 恢复后需完全退出 Termux 重开；个别包可能需「补回组件」修复。
 4 只恢复配置、不动软件包：用「恢复旧配置」那条轻量路径，别用完整恢复。
风险
  local ans
  printf '确认恢复？输入「确认恢复」继续，其它任意输入取消：'; read -r ans
  [ "$ans" = '确认恢复' ] || { echo '🎀 已取消完整恢复，现有数据原封不动。'; return 130; }
  printf '二次确认：真的覆盖当前 PREFIX+HOME？再输入一次「确认恢复」：'; read -r ans
  [ "$ans" = '确认恢复' ] || { echo '🎀 已取消完整恢复，现有数据原封不动。'; return 130; }
  _yomu_has termux-wake-lock && termux-wake-lock
  local rc=0
  if [ -f "$src/prefix-backup.tar.gz" ]; then
    echo '✦ [1/2] 恢复 PREFIX……'
    if _yomu_has termux-restore; then
      termux-restore "$src/prefix-backup.tar.gz" || rc=1
    else
      tar -xzf "$src/prefix-backup.tar.gz" -C "$(dirname "${PREFIX:-/data/data/com.termux/files/usr}")" || rc=1
    fi
  fi
  if [ -f "$src/home-backup.tar.gz" ]; then
    echo '✦ [2/2] 恢复 HOME……'
    tar -xzf "$src/home-backup.tar.gz" -C "$(dirname "$HOME")" || rc=1
  fi
  _yomu_has termux-wake-unlock && termux-wake-unlock
  if [ "$rc" -eq 0 ]; then
    echo '✓ 完整恢复完成。请完全退出 Termux 再重开，然后跑「刚需体检」复查。'
  else
    echo '⚠ 恢复有失败项（见上）。先别慌：重开 Termux 跑「刚需体检」，缺的包用「补回组件」。'
    return 1
  fi
}

_yomu_lan_ip() {
  ip -4 -brief address 2>/dev/null | awk '$1!="lo"{print $3}' | cut -d/ -f1 | head -n 1
}
SSH体检() {
  echo '🪐🎀 SSH 体检（服务端 8022 + 密钥登录）'
  _yomu_chk_ok=0; _yomu_chk_warn=0; _yomu_chk_bad=0
  if _yomu_has sshd; then
    _yomu_line ✓ 'openssh 已安装'
    if pgrep -x sshd >/dev/null 2>&1; then
      _yomu_line ✓ 'sshd 运行中'
      if _yomu_has ss && ss -tln 2>/dev/null | grep -q ':8022'; then
        _yomu_line ✓ '端口 8022 正在监听'
      elif _yomu_has netstat && netstat -tln 2>/dev/null | grep -q ':8022'; then
        _yomu_line ✓ '端口 8022 正在监听'
      else
        _yomu_line ⚠ 'sshd 在跑但没查到 8022 监听（工具受限或端口被改），以实际连接为准'
      fi
    else
      _yomu_line ⚠ 'sshd 未运行' 'SSH启动'
    fi
  else
    _yomu_line ✗ 'openssh 未安装' 'pkg install -y openssh'
  fi
  if [ -d "$HOME/.ssh" ]; then
    local dp; dp="$(_yomu_perm "$HOME/.ssh")"
    if [ "$dp" = 700 ]; then _yomu_line ✓ '~/.ssh 权限 700'
    else chmod 700 "$HOME/.ssh" && _yomu_line ✓ "~/.ssh 权限已修复：$dp → 700"; fi
  else
    _yomu_line ⚠ '~/.ssh 不存在' '密钥登录设置'
  fi
  if [ -f "$HOME/.ssh/authorized_keys" ]; then
    local akp keys; akp="$(_yomu_perm "$HOME/.ssh/authorized_keys")"
    keys="$(grep -cE '^(ssh-|ecdsa-|sk-)' "$HOME/.ssh/authorized_keys" 2>/dev/null || echo 0)"
    if [ "$akp" = 600 ]; then _yomu_line ✓ "authorized_keys 权限 600，含 $keys 把公钥"
    else chmod 600 "$HOME/.ssh/authorized_keys" && _yomu_line ✓ "authorized_keys 权限已修复：$akp → 600（含 $keys 把公钥）"; fi
  else
    _yomu_line ⚠ 'authorized_keys 不存在，密钥登录未就绪' '密钥登录设置'
  fi
  local ip; ip="$(_yomu_lan_ip)"
  echo "  连接模板（电脑与手机同一 WiFi）：ssh -p 8022 $(whoami)@${ip:-手机局域网IP}"
  echo '  防断线心跳（写在电脑的 ~/.ssh/config）：'
  echo '    Host yomu-phone'
  echo "      HostName ${ip:-手机局域网IP}"
  echo '      Port 8022'
  printf '      User %s\n' "$(whoami)"
  echo '      ServerAliveInterval 30'
  echo '      ServerAliveCountMax 3'
  echo "🎀 SSH 体检汇总：✓ $_yomu_chk_ok · ⚠ $_yomu_chk_warn · ✗ $_yomu_chk_bad（切勿把 8022 端口映射到公网）"
}
密钥登录设置() {
  echo '🪐🎀 密钥登录设置（ed25519，不预置任何密钥，私钥只在你手里）'
  mkdir -p "$HOME/.ssh"; chmod 700 "$HOME/.ssh"
  if [ ! -f "$HOME/.ssh/id_ed25519" ]; then
    local ans; printf '本机还没有 ed25519 密钥，现在生成？输入 y 生成，其它跳过：'; read -r ans
    case "$ans" in
      y|Y|是)
        if _yomu_has ssh-keygen; then
          ssh-keygen -t ed25519 -f "$HOME/.ssh/id_ed25519" -C "yomu-termux" && chmod 600 "$HOME/.ssh/id_ed25519"
        else
          echo '✗ 缺 ssh-keygen：pkg install -y openssh'; return 1
        fi ;;
      *) echo '🎀 跳过生成。' ;;
    esac
  else
    echo '✓ 本机 ed25519 密钥已存在（不覆盖）。'
    chmod 600 "$HOME/.ssh/id_ed25519" 2>/dev/null
  fi
  command cat <<'引导'
让电脑能密钥登录手机（推荐方向）：
 1 电脑上生成：ssh-keygen -t ed25519（一路回车，口令自定）
 2 把电脑公钥（~/.ssh/id_ed25519.pub 一整行）追加进手机 ~/.ssh/authorized_keys
   电脑上可一条命令完成（先 SSH启动 并知道手机 IP）：
   ssh-copy-id -p 8022 用户名@手机IP
   没有 ssh-copy-id 就手动粘贴：一行一把公钥。
 3 修复权限：chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys（或跑 SSH体检 自动修）
 4 验证：电脑 ssh -p 8022 用户名@手机IP 应免密码进入。
 5 确认密钥能进后，可在 $PREFIX/etc/ssh/sshd_config 设 PasswordAuthentication no
   关密码登录（改前先备份；改错会把自己锁在外面，务必先验证密钥）。
让手机能密钥登录电脑：把手机 ~/.ssh/id_ed25519.pub 内容追加到电脑的
~/.ssh/authorized_keys 即可。私钥（无 .pub 后缀）绝不外传、绝不进备份日志。
引导
  local ip; ip="$(_yomu_lan_ip)"
  echo "  本机连接模板：ssh -p 8022 $(whoami)@${ip:-手机局域网IP}"
}

分享文件() {
  # termux-share：把文件发给安卓其它应用（微信/文件管理器等）
  if [ -z "${1:-}" ]; then
    echo '用法：分享文件 <文件> —— 调起安卓分享面板发给其它应用（termux-share）'
    echo '      打开文件 <文件> —— 用安卓默认应用打开（termux-open，如 PDF/图片/视频）'
    return 1
  fi
  if _yomu_has termux-share; then termux-share "$1"
  else echo '✗ 缺 termux-share：pkg install -y termux-tools'; return 1; fi
}
打开文件() {
  if [ -z "${1:-}" ]; then echo '用法：打开文件 <文件>（termux-open，用安卓默认应用打开）'; return 1; fi
  if _yomu_has termux-open; then termux-open "$1"
  else echo '✗ 缺 termux-open：pkg install -y termux-tools'; return 1; fi
}
接收文件() {
  local ip; ip="$(_yomu_lan_ip)"
  command cat <<引导
🪐🎀 文件互传全家桶（手机 ↔ 电脑，同一 WiFi）
【下载目录快捷】cd ~/storage/downloads（先「存储授权」）；安卓下载的东西都在这。
【发给安卓应用】分享文件 <文件>（termux-share 分享面板）
【用安卓应用打开】打开文件 <文件>（termux-open）
【电脑 → 手机 scp】先「SSH启动」，电脑上执行：
  scp -P 8022 文件名 $(whoami)@${ip:-手机局域网IP}:~/storage/downloads/
【手机 → 电脑 scp】手机上执行：
  scp -P 22 文件名 电脑用户名@电脑局域网IP:~/Downloads/
【增量同步 rsync】（只传变化部分，大文件/目录首选）：
  rsync -avz -e 'ssh -p 8022' 本地目录/ $(whoami)@${ip:-手机局域网IP}:~/storage/downloads/目录/
【局域网网页分享】文件分享 [目录] —— 浏览器只读浏览下载（同 WiFi 可见，勿分享敏感目录）
【长期同步】同步文件（rclone）/ Syncthing 类应用；只在局域网用，切勿映射公网。
引导
}

孤儿包清理() {
  echo '🪐🎀 孤儿包清理（apt autoremove：删掉没人依赖的残留包）'
  if ! _yomu_has apt-get; then echo '✗ 缺 apt-get，无法预览。'; return 1; fi
  echo '✦ 预览将移除的孤儿包（不真删）……'
  local preview
  preview="$(apt-get -s autoremove 2>/dev/null | grep -E '^Remv ' || true)"
  if [ -z "$preview" ]; then
    echo '✓ 没有孤儿包，干干净净。'
    return 0
  fi
  printf '%s\n' "$preview"
  local ans; printf '确认移除以上孤儿包？输入 y 执行，其它取消：'; read -r ans
  case "$ans" in y|Y|是) ;; *) echo '🎀 已取消，什么都没删。'; return 130 ;; esac
  if apt-get autoremove -y; then
    echo '✓ 孤儿包已清理。再跑「清理缓存」可回收下载缓存。'
  else
    echo '⚠ autoremove 未完全成功（见上报错）；可先「全面升级」到同一代再重试。'
    return 1
  fi
}
空间监控() {
  echo '🪐🎀 空间监控（大目录排行 + 清理建议，只看不删）'
  df -h "$HOME" 2>/dev/null
  echo '— HOME 一级大目录排行（包多/文件多时需等一会儿）—'
  du -sh "$HOME"/*(N) "$HOME"/.cache "$HOME"/.local "$HOME"/.config 2>/dev/null | sort -rh | head -n 15
  echo '— 常见大户 —'
  local d
  for d in "$HOME/.cache" "${PREFIX:-/data/data/com.termux/files/usr}/var/cache/apt" \
           "$HOME/.local/share/proot-distro" "$HOME/yomu-backups" \
           "$HOME/.config/yomu-termux/ota-backup" "$HOME"/.yomu-termux-backup-*(N); do
    [ -e "$d" ] && printf '  %s\t%s\n' "$(du -sh "$d" 2>/dev/null | cut -f1)" "$d"
  done
  command cat <<'建议'
— 清理建议（按收益排序，都需你确认，绝不自动删）—
 1 清理缓存            —— apt 下载缓存，零风险
 2 孤儿包清理          —— 预览确认后删残留包
 3 旧完整备份/OTA备份  —— 只留最近 1-2 份（安装器已自动轮转配置备份与日志）
 4 proot 发行版        —— 不用的发行版 proot-distro remove <名>（GB 级）
 5 本地AI模型          —— 查看模型 后删不用的 GGUF（百 MB-GB 级）
 6 ~/storage/downloads —— 旧安装包/压缩包手动清（安卓文件管理器也可）
建议
}

故障自救() {
  case "${1:-说明}" in
    日志|日志导出|导出日志) 日志导出; return $? ;;
  esac
  command cat <<'说明'
🪐🎀 故障自救（从轻到重，一步步来，别一上来就重置）
【1 安全模式（Failsafe）】.zshrc 写坏/一开就崩时：
  长按 Termux 图标 → Failsafe（或应用内长按新建会话按钮 → failsafe），
  进的是极简 bash，不加载你的配置。在里面可改名坏配置：
    mv ~/.zshrc ~/.zshrc.bak
  然后正常重开 Termux，再跑安装器原地修复（配置会先备份）。
【2 配置回滚】bash ~/.config/yomu-termux/恢复旧配置.sh
  恢复安装前配置并切回 Bash，不卸载已装包。
【3 包坏了】补回组件（读失败清单逐个重试，自动换源）；
  单包：pkg install -y --reinstall <包名>；先「全面升级」到同一代再修。
【4 网络坏了】网络诊断（源/DNS/镜像延迟一屏看清）。
【5 日志导出】故障自救 日志 —— 把版本/失败清单/源配置/最近日志打包到
  downloads（脱敏：不含密钥/token/私钥），发给人看或留档排查。
【6 最后手段 termux-reset】⚠ 中文警告：它会清空 Termux 全部数据
  （软件包、HOME、配置全没，等于重装）。只有在安全模式都进不去、
  且已做「完整备份」并拷出手机时才考虑。本命令绝不自动执行它；
  真要重置，手动输入 termux-reset 并看清英文确认再决定。
说明
}
导出诊断() { 日志导出; }
日志导出() {
  local dest_base
  if _yomu_storage_ok; then dest_base="$HOME/storage/downloads"; else dest_base="$HOME"; fi
  local stage out
  stage="$(mktemp -d)" || return 1
  out="$dest_base/yomu-故障日志-$(date +%Y%m%d-%H%M%S).tar.gz"
  {
    echo "导出时间：$(date '+%F %T')"
    echo "星云终端版本：$(_yomu_current_version 2>/dev/null || echo '?')"
    echo "设备：$(getprop ro.product.model 2>/dev/null || echo '未知') / Android $(getprop ro.build.version.release 2>/dev/null || echo '?')"
    echo '— 空间 —'; df -h "$HOME" 2>/dev/null
    echo '— 软件包数量 —'; dpkg -l 2>/dev/null | grep -c '^ii' || echo '未知'
    echo '— 当前源 —'; command cat "${PREFIX:-/data/data/com.termux/files/usr}/etc/apt/sources.list" 2>/dev/null
  } > "$stage/概况.txt"
  local f
  for f in "$HOME/.config/yomu-termux/安装失败清单.txt" "$HOME/.config/yomu-termux/version.txt" \
           "$HOME/.config/yomu-termux/boot.log" "$HOME/.config/yomu-termux/ollama.log" \
           "$HOME"/.config/yomu-termux/logs/*.log; do
    [ -f "$f" ] && tail -n 200 "$f" > "$stage/$(basename "$f")" 2>/dev/null
  done
  # 脱敏红线：只打包上面白名单，绝不含 ~/.ssh、token、ota.conf 原文与私钥。
  if tar -czf "$out" -C "$stage" . 2>/dev/null; then
    rm -rf "$stage"
    echo "✓ 故障日志已导出：$out（脱敏白名单打包，不含密钥/token/私钥）"
  else
    rm -rf "$stage"
    echo '✗ 日志打包失败（空间不足？先「空间监控」）。'
    return 1
  fi
}

安全体检() {
  echo '🪐🎀 安全体检（权限最小化，只修 SSH 权限，其余给建议）'
  _yomu_chk_ok=0; _yomu_chk_warn=0; _yomu_chk_bad=0
  if [ -d "$HOME/.ssh" ]; then
    local dp; dp="$(_yomu_perm "$HOME/.ssh")"
    if [ "$dp" = 700 ]; then _yomu_line ✓ '~/.ssh 权限 700'
    else chmod 700 "$HOME/.ssh" && _yomu_line ✓ "~/.ssh 权限已修复：$dp → 700"; fi
    local kf kp
    for kf in "$HOME"/.ssh/id_*(N) "$HOME"/.ssh/authorized_keys; do
      [ -f "$kf" ] || continue
      case "$kf" in *.pub) continue ;; esac
      kp="$(_yomu_perm "$kf")"
      if [ "$kp" = 600 ]; then _yomu_line ✓ "$(basename "$kf") 权限 600"
      else chmod 600 "$kf" && _yomu_line ✓ "$(basename "$kf") 权限已修复：$kp → 600"; fi
    done
  else
    _yomu_line ⚠ '~/.ssh 不存在（没用 SSH 则无妨）' '密钥登录设置'
  fi
  local cfgp; cfgp="$(_yomu_perm "$HOME/.config/yomu-termux")"
  if [ "$cfgp" = 700 ]; then
    _yomu_line ✓ '~/.config/yomu-termux 权限 700'
  elif [ "$cfgp" = '?' ]; then
    _yomu_line ⚠ '~/.config/yomu-termux 不存在' '重跑安装器或 OTA更新'
  else
    chmod 700 "$HOME/.config/yomu-termux" 2>/dev/null \
      && _yomu_line ✓ "~/.config/yomu-termux 权限已修复：$cfgp → 700"
  fi
  local ww
  ww="$(find "$HOME" -maxdepth 2 -perm -o+w -type f 2>/dev/null | head -n 10)"
  if [ -n "$ww" ]; then
    _yomu_line ⚠ "发现其他用户可写文件（HOME 浅层抽查）：$(printf '%s' "$ww" | tr '\n' ' ')" '逐个确认后 chmod o-w <文件>'
  else
    _yomu_line ✓ 'HOME 浅层无其他用户可写文件'
  fi
  echo '  提醒：私钥/token 绝不进日志与分享；SSH 只走局域网+密钥；酒馆/AList 默认密码务必改强。'
  echo "🎀 安全体检汇总：✓ $_yomu_chk_ok · ⚠ $_yomu_chk_warn · ✗ $_yomu_chk_bad"
}

刚需菜单() {
  command cat <<'菜单'
🪐🎀 Yōmu 刚需菜单 v8.2（社区刚需共识，编号进入，q 退出）
 1 刚需体检     2 存储授权     3 后台保活     4 完整备份
 5 完整恢复     6 SSH体检      7 密钥登录设置 8 接收文件
 9 孤儿包清理  10 空间监控    11 故障自救    12 安全体检
13 网络诊断    14 清理缓存    15 全面升级    16 OTA检查
菜单
  local choice; printf '请选择：'; read -r choice
  case "$choice" in
    1) 刚需体检 ;; 2) 存储授权 ;; 3) 后台保活 ;; 4) 完整备份 ;;
    5) 完整恢复 ;; 6) SSH体检 ;; 7) 密钥登录设置 ;; 8) 接收文件 ;;
    9) 孤儿包清理 ;; 10) 空间监控 ;; 11) 故障自救 ;; 12) 安全体检 ;;
    13) 网络诊断 ;; 14) 清理缓存 ;; 15) 全面升级 ;; 16) OTA检查 ;;
    q|Q|'') return 0 ;; *) echo '⚠ 没有这个编号。'; return 1 ;;
  esac
}

中文帮助() {
  command cat <<'帮助'
🎀 Yōmu Termux 刚需体检版 v8.2 · 中文命令（英文/拼音兜底在右侧）
  星云/首页       yomu / xingyun        全屏仪式首页：星云主视觉+单栏系统卡
  仪式            ritual / yishi        横幅 + 系统卡 + 2 秒星雨（可中断）
  深渊            abyss / shenyuan      五神轮换+巨眼睁开+cmatrix 深渊，Ctrl+C 退出
  五神图鉴        god-codex / wushen    五邪神原创剪影图鉴+低语文案
  巨眼窥视        eye-gaze / juyan      巨眼睁开/瞳孔转动/眨眼动画（秒数可选）
  星雨            star-rain             ANSI 星雨动画，Ctrl+C 退出
  管道            pipes-anim            pipes.sh 管道动画，Ctrl+C 退出
  水族馆          aquarium              星海水族馆动画，Ctrl+C 退出
  待机            standby/daiji         星云待机挂机屏：场景轮换，任意键唤醒，空格/n 切场景
  待机设置        standby-settings      自动待机/轮换/防烧屏严格模式/黑屏呼吸/总时长（防烧屏最高优先级）
  仪式菜单        yomu-menu             gum 仪式菜单
  中文帮助        yomu-help / cnhelp    显示本帮助
  系统信息        sysinfo               Fastfetch 简体中文系统卡
  看图 图片       view-image 图片       chafa 真彩色字符看图
  星云会话        yomu-tmux             tmux：星球/星云/深渊三窗口
  星云工作台      yomu-workspace        zellij 工作台
  文件管理器      files-tui             yazi 文件管理器
  Git界面         git-ui                lazygit
  编辑器          editor-tui            neovim（蓝紫星云主题）
  监控            monitor               gotop 监控（回退 procs）
  进程            processes             procs 进程树
  磁盘            disk-info             duf 磁盘信息
  大文件          big-files             dust 目录占用
  仓库信息        repo-info             onefetch 仓库卡
  历史搜索        history-search        atuin 历史搜索（Ctrl+R 亦可）
  补全引擎        completion-engine     本会话启用 carapace 补全
  播放 文件       play-media 文件       mpv 播放
  看视频 文件     watch-video 文件      mpv 终端真彩色视频（vo=tct）
  听音乐 文件     play-music 文件       mpv 纯音频
  读文档 文件.md  read-md 文件.md       glow 渲染 Markdown
  电池            battery-info          Termux:API 电池（需附加应用）
  通知 内容       notify-yomu 内容      Termux:API 通知（需附加应用）
  朗读 内容       speak-yomu 内容       Termux:API 朗读（需附加应用）
  震动 毫秒       vibrate-now 毫秒      Termux:API 震动（需附加应用）
  全面升级        yomu-upgrade          能升级的全部升级到最新（包/插件/酒馆/aider/Debian/Alpine）
  检查更新        yomu-check-updates    只检查待升级（包/pip/npm/酒馆/插件）不升级
  版本报告        yomu-versions         当前版本与待升级数、兼容约束
  更新系统        update-system         同「全面升级」
  OTA更新         ota-update            升级星云终端本体（查新版/日志/确认/校验/备份/原地升级）
  OTA检查         ota-check             只查 OTA 新版不安装
  OTA设置         ota-settings          OTA 源/渠道/自动检查开关（默认 GitHub 公开分发仓）
  刚需体检        yomu-checkup          社区刚需逐项体检（存储/保活/备份/SSH/空间/API/Boot/Widget）
  刚需菜单        yomu-essentials       刚需命令总菜单
  存储授权        storage-setup         termux-setup-storage 引导+验证 ~/storage
  后台保活        keep-alive            唤醒锁开关+电池白名单+phantom 子进程限制中文引导
  唤醒锁开启/关闭 wake-lock-on/off      手动开关唤醒锁
  完整备份        full-backup           PREFIX+HOME 分开整机备份（空间预检）
  完整恢复        full-restore          整机恢复（双重确认+风险说明）
  SSH体检         ssh-checkup           sshd/8022/authorized_keys 权限修复+连接模板
  密钥登录设置    ssh-key-setup         ed25519 生成引导+公钥部署+心跳配置
  接收文件        file-transfer         scp/rsync/分享/打开/下载目录互传全家桶
  分享文件 文件   share-file 文件       termux-share 发给安卓应用
  打开文件 文件   open-file 文件        termux-open 用安卓应用打开
  孤儿包清理      orphan-clean          apt autoremove 预览确认后清理
  空间监控        space-monitor         大目录排行+清理建议（只看不删）
  故障自救        rescue-cn             安全模式/回滚/日志导出/termux-reset 警告
  安全体检        security-checkup      ~/.ssh 与敏感文件权限检查修复
  安装软件 包名   install-pkg 包名      安装软件
  卸载软件 包名   remove-pkg 包名       卸载软件
  搜索软件 关键词 search-pkg 关键词     搜索软件包
  软件信息 包名   pkg-info 包名         查看软件包信息
  清理缓存        clean-cache           清理下载缓存
  文件列表        files-list            带图标列出文件
  树状目录 层数   tree-list 层数        树状显示目录
  查看文件 文件   view-file 文件        彩色查看文件
  查找文件 关键词 find-file 关键词      查找文件
  查找文字 关键词 find-text 关键词      在文件中查找文字
  存储信息        storage-info          查看存储空间
  网络地址        net-info              查看网络地址
  当前时间        now-cn                显示中文日期时间
  桌面            xfce-desktop          Termux:X11 启动 XFCE 桌面
  VNC桌面         vnc-desktop           TigerVNC 桌面 127.0.0.1:5901
  Debian          debian-cn             进入 proot Debian 简体中文
  GUI包管理       gui-pkg               Termux:GUI 图形包管理
  频谱            spectrum              cava 真实音频频谱
  音乐播放器      music-tui             cmus 终端音乐播放器
  盆栽            bonsai                cbonsai 盆栽动画
  彩虹猫          nyan                  nyancat 动画
  好莱坞          hollywood-cn          hollywood 黑客屏动画
  时钟            clock-tui             peaclock 终端时钟（大字时钟 tty-clock 亦为待机场景）
  下载器          downloader            aria2 多线程下载
  同步文件        sync-files            rclone 云同步
  录终端          record-term           asciinema 录制终端
  幸运语          fortune-cn            fortune + cowsay
  补回组件        yomu-repair           读取失败清单逐个重试失败/跳过组件
  查看失败清单    yomu-failures         查看 ~/.config/yomu-termux/安装失败清单.txt
  网络诊断        yomu-net              软件源/镜像延迟/DNS/pkg update/代理检测
  游戏菜单        yomu-games            终端游戏菜单（2048/吃豆人/贪吃蛇/地牢等）
  Fish终端        fish-shell            fish Shell（另有 Nu/Elvish/Tcsh/Mksh/Oils/PowerShell终端）
  Emacs编辑器     emacs-editor          Emacs（另有 Micro/Vis/Joe/Fresh编辑器）
  双栏文件        mc-files              mc 双栏文件管理器（另有 Vifm文件、模糊查找）
  终端浏览器      web-tui               w3m（另有 Lynx/Links/ELinks浏览器）
  RSS阅读         rss-reader            newsboat RSS
  邮件            mail-tui              aerc（另有 NeoMutt/Mutt/Alpine邮件）
  日历            calendar-tui          calcurse 日历
  任务            tasks-tui             taskwarrior 任务
  Spotify终端     spotify-tui           ncspot
  网易云终端      musicfox-tui          go-musicfox
  GitHub命令行    github-cli            gh
  本地AI          local-ai              ollama 引擎（模型不默认下载）
  下载模型        download-model        hf-mirror 大陆镜像下 Qwen GGUF（0.5/1.5/3B 选档，断点续传+校验）
  拉取小模型      pull-small-model      下载模型 0.5（约491MB）
  本地AI对话      local-ai-chat         llama.cpp 加载本地 GGUF 离线对话
  查看模型        list-models           查看已下载 GGUF 与 Ollama 模型
  模型导入Ollama  import-ollama         GGUF 导入 Ollama（绕过境外 registry）
  Ollama拉取      ollama-pull           ollama pull（境外 registry，大陆可能不通）
  酒馆            tavern/jiuguan        启动 AI 酒馆 SillyTavern，浏览器开 http://127.0.0.1:8000
  酒馆更新        tavern-update         更新酒馆（保护 data/ 角色卡与聊天）
  酒馆备份        tavern-backup         备份酒馆 data+config.yaml 到带日期目录
  酒馆说明        tavern-help           本地模型对接（Ollama/llama.cpp）与安全说明
  Llama本地       llama-local           llama-cpp 推理
  AI聊天          ai-chat               aichat
  免费AI          free-ai               tgpt
  SQLite数据库    sqlite-db             sqlite3（另有 DuckDB/Postgres/MariaDB/Redis/Mongo数据库）
  文档转换        doc-convert           pandoc（另有 图片魔法、Typst排版）
  密码库          password-store        pass（另有 备份工具 restic）
  上限菜单        yomu-ceiling          真正上限总菜单（桌面/发行版/服务/模拟器/硬件）
  上限地图        yomu-map              四分类上限地图（已落地/模块/待确认/天花板外）
  桌面菜单        desktop-menu          XFCE/LXQt/MATE/Cinnamon/Plasma/Fluxbox/Openbox/i3
  发行版菜单      distro-menu           Debian/Alpine/Ubuntu/Arch/Fedora/openSUSE/Void等
  安装发行版 名   install-distro 名     一键装发行版+简体中文+大陆镜像（超重型模块）
  Ubuntu/Arch/Alpine/Fedora/OpenSUSE/Void  ubuntu-cn/arch-cn/alpine-cn 等  进入发行版
  服务菜单        service-menu          Nginx/Caddy/Gitea/Jellyfin/Tor/IPFS/SSH/Samba
  模拟器菜单      emulator-menu         RetroArch/PPSSPP/ScummVM/DOSBox（ROM自备）
  硬件菜单        hardware-menu         相机/GPS/传感器/剪贴板/短信/通话/指纹（需权限）
  虚拟机          qemu-cn               QEMU x86_64 引擎说明（镜像自备）
  Wine运行 程序   wine-cn 程序          Wine 兼容层运行 Windows 程序
  安卓开发        android-dev           手机编译 APK 完整链路与限制
  定时任务        cron-cn               cronie 定时任务
  服务管理        service-mgr           termux-services/runit 服务管理
  社区菜单        yomu-community        v5 社区玩法总菜单
  服务器菜单      server-menu           旧手机服务器（SSH/反代/静态站/电池守护）
  SSH启动/停止/状态 ssh-start/stop/status SSH 服务端 8022（密钥登录引导）
  服务状态总览    service-status        各服务进程总览
  发布静态站      publish-site          本机 8080 静态站点
  我的世界服务器  minecraft-server      安装/启动/备份（EULA 手动同意）
  编程代理        coding-agent          aider/Claude Code/Codex/Gemini/opencode
  NetHunter       nethunter-cn          Kali 官方 rootless（仅自有/授权测试）
  DNS去广告       dns-adblock           AdGuard Home 5353（53 无root不可绑）
  机器人菜单      bot-menu              Telegram/Discord/RSS/价格监控脚手架
  文件分享        file-share            局域网 HTTP 只读分享
  下载机          download-box          aria2 RPC 下载机说明
  AList网盘       alist-cn              AList 网盘聚合
  比特币节点      bitcoin-node          比特币全节点入口（链数据巨大慎开）
  分布式计算      boinc-cn              BOINC 入口（耗电发热不默认跑）
  回到家目录      cd-home               回到家目录
  上一级          cd-up                 上一级目录

常用快捷键：
  Tab        补全
  Ctrl+R     atuin 历史搜索
  Ctrl+L     清屏
  Ctrl+C     中断当前命令/动画
  右方向键   接受灰色历史建议
  tmux 前缀  Ctrl+A（| 左右分屏，- 上下分屏，r 重载配置）
帮助
}

# 英文 / 拼音兜底：中文输入法切不过来时也能用
alias yomu='星云'
alias xingyun='星云'
alias ritual='仪式'
alias yishi='仪式'
alias abyss='深渊'
alias shenyuan='深渊'
alias god-codex='五神图鉴'
alias wushen='五神图鉴'
alias eye-gaze='巨眼窥视'
alias juyan='巨眼窥视'
alias yomu-help='中文帮助'
alias cnhelp='中文帮助'
alias zhongwenbangzhu='中文帮助'
alias sysinfo='系统信息'
alias star-rain='星雨'
alias pipes-anim='管道'
alias aquarium='水族馆'
alias yomu-menu='仪式菜单'
alias standby='待机'
alias yomu-standby='待机'
alias daiji='待机'
alias standby-settings='待机设置'
alias daijishezhi='待机设置'
alias view-image='看图'
alias yomu-tmux='星云会话'
alias yomu-workspace='星云工作台'
alias files-tui='文件管理器'
alias git-ui='Git界面'
alias editor-tui='编辑器'
alias monitor='监控'
alias processes='进程'
alias disk-info='磁盘'
alias big-files='大文件'
alias repo-info='仓库信息'
alias history-search='历史搜索'
alias completion-engine='补全引擎'
alias play-media='播放'
alias watch-video='看视频'
alias play-music='听音乐'
alias read-md='读文档'
alias battery-info='电池'
alias notify-yomu='通知'
alias speak-yomu='朗读'
alias vibrate-now='震动'
alias update-system='更新系统'
alias yomu-upgrade='全面升级'
alias quanmianshengji='全面升级'
alias yomu-check-updates='检查更新'
alias jianchagengxin='检查更新'
alias yomu-versions='版本报告'
alias banbenbaogao='版本报告'
alias ota-update='OTA更新'
alias otagengxin='OTA更新'
alias ota-check='OTA检查'
alias otajiancha='OTA检查'
alias ota-settings='OTA设置'
alias yomu-checkup='刚需体检'
alias gangxutijian='刚需体检'
alias yomu-essentials='刚需菜单'
alias gangxu='刚需菜单'
alias storage-setup='存储授权'
alias cunchushouquan='存储授权'
alias keep-alive='后台保活'
alias houtaibaohuo='后台保活'
alias wake-lock-on='唤醒锁开启'
alias wake-lock-off='唤醒锁关闭'
alias full-backup='完整备份'
alias wanzhengbeifen='完整备份'
alias full-restore='完整恢复'
alias wanzhenghuifu='完整恢复'
alias ssh-checkup='SSH体检'
alias sshtijian='SSH体检'
alias ssh-key-setup='密钥登录设置'
alias miyaodenglu='密钥登录设置'
alias file-transfer='接收文件'
alias jieshouwenjian='接收文件'
alias share-file='分享文件'
alias fenxiangwenjian='分享文件'
alias open-file='打开文件'
alias dakaiwenjian='打开文件'
alias orphan-clean='孤儿包清理'
alias guerbao='孤儿包清理'
alias space-monitor='空间监控'
alias kongjianjiankong='空间监控'
alias rescue-cn='故障自救'
alias guzhangzijiu='故障自救'
alias security-checkup='安全体检'
alias anquantijian='安全体检'
alias otashezhi='OTA设置'
alias install-pkg='安装软件'
alias remove-pkg='卸载软件'
alias search-pkg='搜索软件'
alias pkg-info='软件信息'
alias clean-cache='清理缓存'
alias files-list='文件列表'
alias tree-list='树状目录'
alias view-file='查看文件'
alias find-file='查找文件'
alias find-text='查找文字'
alias storage-info='存储信息'
alias net-info='网络地址'
alias now-cn='当前时间'
alias cd-home='回到家目录'
alias cd-up='上一级'
alias xfce-desktop='桌面'
alias vnc-desktop='VNC桌面'
alias debian-cn='Debian'
alias gui-pkg='GUI包管理'
alias spectrum='频谱'
alias music-tui='音乐播放器'
alias bonsai='盆栽'
alias nyan='彩虹猫'
alias hollywood-cn='好莱坞'
alias clock-tui='时钟'
alias downloader='下载器'
alias sync-files='同步文件'
alias record-term='录终端'
alias fortune-cn='幸运语'
alias yomu-repair='补回组件'
alias buhuizujian='补回组件'
alias yomu-failures='查看失败清单'
alias yomu-diag='导出诊断'
alias daochuzhenduan='导出诊断'
alias yomu-net='网络诊断'
alias wangluozhenduan='网络诊断'
alias yomu-games='游戏菜单'
alias youxicaidan='游戏菜单'
alias fish-shell='Fish终端'
alias nu-shell='Nu终端'
alias elvish-shell='Elvish终端'
alias tcsh-shell='Tcsh终端'
alias mksh-shell='Mksh终端'
alias oils-shell='Oils终端'
alias powershell-shell='PowerShell终端'
alias emacs-editor='Emacs编辑器'
alias micro-editor='Micro编辑器'
alias vis-editor='Vis编辑器'
alias joe-editor='Joe编辑器'
alias fresh-editor-cn='Fresh编辑器'
alias mc-files='双栏文件'
alias vifm-files='Vifm文件'
alias fuzzy-find='模糊查找'
alias web-tui='终端浏览器'
alias lynx-browser='Lynx浏览器'
alias links-browser='Links浏览器'
alias elinks-browser='ELinks浏览器'
alias rss-reader='RSS阅读'
alias mail-tui='邮件'
alias neomutt-mail='NeoMutt邮件'
alias mutt-mail='Mutt邮件'
alias alpine-mail='Alpine邮件'
alias calendar-tui='日历'
alias tasks-tui='任务'
alias time-track='时间追踪'
alias spotify-tui='Spotify终端'
alias musicfox-tui='网易云终端'
alias media-info='媒体信息'
alias image-info='图片信息'
alias github-cli='GitHub命令行'
alias git-tui='Git终端'
alias git-history='Git历史'
alias http-tool='HTTP工具'
alias speed-test='测速'
alias local-ai='本地AI'
alias download-model='下载模型'
alias xiazaimoxing='下载模型'
alias pull-small-model='拉取小模型'
alias local-ai-chat='本地AI对话'
alias bendiaiduihua='本地AI对话'
alias list-models='查看模型'
alias chakanmoxing='查看模型'
alias import-ollama='模型导入Ollama'
alias ollama-pull='Ollama拉取'
alias tavern='酒馆'
alias jiuguan='酒馆'
alias tavern-update='酒馆更新'
alias jiuguan-gengxin='酒馆更新'
alias tavern-backup='酒馆备份'
alias jiuguan-beifen='酒馆备份'
alias tavern-help='酒馆说明'
alias llama-local='Llama本地'
alias ai-chat='AI聊天'
alias free-ai='免费AI'
alias tts-engine='朗读引擎'
alias sqlite-db='SQLite数据库'
alias duckdb-db='DuckDB数据库'
alias postgres-db='Postgres数据库'
alias mariadb-db='MariaDB数据库'
alias redis-db='Redis数据库'
alias mongo-db='Mongo数据库'
alias doc-convert='文档转换'
alias image-magick='图片魔法'
alias typst-cn='Typst排版'
alias password-store='密码库'
alias backup-tool='备份工具'
alias game-2048='游戏2048'
alias pacman-game='吃豆人'
alias snake-game='贪吃蛇'
alias tetris-game='俄罗斯方块'
alias sudoku-game='数独'
alias chess-game='国际象棋'
alias nethack-game='地牢'
alias solitaire-game='纸牌'

alias yomu-ceiling='上限菜单'
alias shangxiancaidan='上限菜单'
alias yomu-community='社区菜单'
alias shequcaidan='社区菜单'
alias server-menu='服务器菜单'
alias fuwuqicaidan='服务器菜单'
alias ssh-start='SSH启动'
alias ssh-stop='SSH停止'
alias ssh-status='SSH状态'
alias service-status='服务状态总览'
alias publish-site='发布静态站'
alias minecraft-server='我的世界服务器'
alias wodeshijie='我的世界服务器'
alias coding-agent='编程代理'
alias bianchengdaili='编程代理'
alias nethunter-cn='NetHunter'
alias dns-adblock='DNS去广告'
alias bot-menu='机器人菜单'
alias jiqirencaidan='机器人菜单'
alias file-share='文件分享'
alias download-box='下载机'
alias alist-cn='AList网盘'
alias bitcoin-node='比特币节点'
alias boinc-cn='分布式计算'
alias yomu-map='上限地图'
alias desktop-menu='桌面菜单'
alias distro-menu='发行版菜单'
alias install-distro='安装发行版'
alias ubuntu-cn='Ubuntu'
alias arch-cn='Arch'
alias alpine-cn='Alpine'
alias fedora-cn='Fedora'
alias opensuse-cn='OpenSUSE'
alias void-cn='Void'
alias manjaro-cn='Manjaro'
alias service-menu='服务菜单'
alias emulator-menu='模拟器菜单'
alias hardware-menu='硬件菜单'
alias qemu-cn='虚拟机'
alias wine-cn='Wine运行'
alias android-dev='安卓开发'
alias cron-cn='定时任务'
alias service-mgr='服务管理'
alias lxqt-desktop='启动LXQt'
alias mate-desktop-cn='启动MATE'
alias cinnamon-desktop-cn='启动Cinnamon'
alias plasma-desktop-cn='启动Plasma'
alias fluxbox-desktop='启动Fluxbox'
alias openbox-desktop='启动Openbox'
alias i3-desktop='启动i3'
alias take-photo='拍照'
alias location-cn='定位'
alias sensors-cn='传感器'
alias clipboard-cn='剪贴板'
alias speech-to-text-cn='语音识别'
alias sd-cn='生图说明'

# 工具初始化
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
command -v fzf >/dev/null 2>&1 && source <(fzf --zsh) 2>/dev/null
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"
command -v atuin >/dev/null 2>&1 && eval "$(atuin init zsh --disable-up-arrow)" 2>/dev/null

# 语法高亮必须最后加载
[[ -r "$plugin_dir/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && source "$plugin_dir/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern cursor)
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[command]='fg=#67E8F9,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#C084FC,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#F472B6,bold'
ZSH_HIGHLIGHT_STYLES[path]='fg=#93C5FD,underline'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#FB7185,bold'

# 每次新会话的仪式开场；嵌套 Shell 不重复刷屏
if [[ -o interactive && -z "${YOMU_TERMUX_BANNER_SHOWN:-}" ]]; then
  export YOMU_TERMUX_BANNER_SHOWN=1
  星云
  _yomu_ota_auto_check
fi
EOF
if command -v zsh >/dev/null 2>&1 && ! zsh -n "$HOME/.zshrc" 2>/dev/null; then
  warn_msg "新 .zshrc 语法校验未通过，自动回滚安装前备份，避免终端开不了。"
  [ -f "$backup_dir/.zshrc" ] && cp -a "$backup_dir/.zshrc" "$HOME/.zshrc"
  record_failure "配置" ".zshrc" "写后语法校验失败，已回滚旧版" "重跑安装器或 OTA更新"
else
  ok_msg "简体中文环境、中文命令、历史建议、语法高亮、仪式开场已写入（.zshrc 语法校验通过）"
fi


section "第 9 步：写入 tmux 星云会话与上限 TUI 主题"
mkdir -p "$HOME/.config/yazi" "$HOME/.config/lazygit" "$HOME/.config/nvim" \
  "$HOME/.config/atuin" "$HOME/.config/zellij" "$HOME/.config/mpv" "$HOME/.config/glow"

cat > "$HOME/.tmux.conf" <<'EOF_TMUX'
# 神楽坂妖夢 · Yōmu tmux 星云会话
# 星球是秩序，星云是浪漫，克苏鲁是深渊。
set -g default-terminal "tmux-256color"
set -ga terminal-overrides ",xterm-256color:Tc,tmux-256color:Tc"
set -g mouse on
# v6 待机：tmux 内输入「待机」可用；锁屏自动待机默认关，「待机设置 tmux锁 开」才写入 lock-command 标记块
set -g history-limit 50000
set -g base-index 1
setw -g pane-base-index 1
set -g renumber-windows on
set -sg escape-time 10
set -g focus-events on
# chafa 图片在 tmux 内透传（旧版 tmux 不支持时忽略此行报错即可）
set -g allow-passthrough on
set -g prefix C-a
unbind C-b
bind C-a send-prefix
bind | split-window -h -c "#{pane_current_path}"
bind - split-window -v -c "#{pane_current_path}"
bind c new-window -c "#{pane_current_path}"
bind r source-file ~/.tmux.conf \; display-message "🎀 星云配置已重载"
bind h select-pane -L
bind j select-pane -D
bind k select-pane -U
bind l select-pane -R
setw -g mode-keys vi
set -g status-position bottom
set -g status-interval 5
set -g status-style "bg=#070816,fg=#EDE9FE"
set -g status-left "#[fg=#070816,bg=#F472B6,bold] 🪐 神楽坂妖夢 #[fg=#F472B6,bg=#070816] "
set -g status-left-length 40
set -g status-right "#[fg=#67E8F9]🎀 #S #[fg=#A78BFA]🕰 %H:%M "
set -g status-right-length 40
setw -g window-status-format "#[fg=#94A3B8] #I·#W "
setw -g window-status-current-format "#[fg=#070816,bg=#A78BFA,bold] #I·#W "
set -g pane-border-style "fg=#334155"
set -g pane-active-border-style "fg=#F472B6"
set -g message-style "bg=#1E1B4B,fg=#FDE68A"
set -g mode-style "bg=#7C3AED,fg=#FFFFFF"
EOF_TMUX

cat > "$HOME/.config/yazi/yazi.toml" <<'EOF_YAZI'
# Yōmu yazi：最新修改优先，和播放器列表规矩一致
[mgr]
show_hidden = false
sort_by = "modified"
sort_reverse = true
sort_dir_first = true
linemode = "size"
EOF_YAZI

cat > "$HOME/.config/yazi/theme.toml" <<'EOF_YAZI_THEME'
# Yōmu 蓝紫星云主题（轻量，不下载插件）
[mgr]
cwd = { fg = "#67E8F9", bold = true }
hovered = { fg = "#070816", bg = "#F472B6", bold = true }
preview_hovered = { fg = "#070816", bg = "#A78BFA", bold = true }
find_keyword = { fg = "#FBBF24", bold = true }
marker_selected = { fg = "#6EE7B7", bg = "#6EE7B7" }
marker_copied = { fg = "#67E8F9", bg = "#67E8F9" }
marker_cut = { fg = "#FB7185", bg = "#FB7185" }
border_style = { fg = "#7C3AED" }
EOF_YAZI_THEME

cat > "$HOME/.config/lazygit/config.yml" <<'EOF_LG'
# Yōmu lazygit 蓝紫星云主题
gui:
  theme:
    activeBorderColor:
      - "#F472B6"
      - bold
    inactiveBorderColor:
      - "#475569"
    searchingActiveBorderColor:
      - "#67E8F9"
      - bold
    optionsTextColor:
      - "#A78BFA"
    selectedLineBgColor:
      - "#1E1B4B"
    cherryPickedCommitBgColor:
      - "#312E81"
    cherryPickedCommitFgColor:
      - "#EDE9FE"
    markedBaseCommitBgColor:
      - "#164E63"
    markedBaseCommitFgColor:
      - "#A5F3FC"
    unstagedChangesColor:
      - "#FB7185"
    defaultFgColor:
      - "#EDE9FE"
  showIcons: true
  nerdFontsVersion: "3"
EOF_LG

cat > "$HOME/.config/nvim/init.lua" <<'EOF_NVIM'
-- 神楽坂妖夢 · Yōmu Neovim 蓝紫星云（零插件，秒开）
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.mouse = "a"
vim.opt.signcolumn = "yes"
vim.opt.scrolloff = 6
vim.g.mapleader = " "
local hl = vim.api.nvim_set_hl
hl(0, "Normal", { fg = "#EDE9FE", bg = "#070816" })
hl(0, "NormalFloat", { fg = "#EDE9FE", bg = "#14102E" })
hl(0, "CursorLine", { bg = "#1E1B4B" })
hl(0, "LineNr", { fg = "#64748B" })
hl(0, "CursorLineNr", { fg = "#F472B6", bold = true })
hl(0, "Visual", { bg = "#7C3AED", fg = "#FFFFFF" })
hl(0, "Search", { bg = "#FBBF24", fg = "#070816", bold = true })
hl(0, "StatusLine", { fg = "#070816", bg = "#A78BFA", bold = true })
hl(0, "StatusLineNC", { fg = "#94A3B8", bg = "#14102E" })
hl(0, "Comment", { fg = "#7C8DB0", italic = true })
hl(0, "String", { fg = "#6EE7B7" })
hl(0, "Keyword", { fg = "#C084FC", bold = true })
hl(0, "Function", { fg = "#67E8F9" })
hl(0, "Number", { fg = "#FDBA74" })
hl(0, "Type", { fg = "#93C5FD" })
vim.keymap.set("n", "<leader>w", "<cmd>write<CR>", { desc = "保存" })
vim.keymap.set("n", "<leader>q", "<cmd>quit<CR>", { desc = "退出" })
EOF_NVIM

cat > "$HOME/.config/atuin/config.toml" <<'EOF_ATUIN'
# Yōmu atuin：本地历史搜索，不同步、不联网检查更新
auto_sync = false
update_check = false
style = "compact"
inline_height = 18
invert = true
search_mode = "fuzzy"
filter_mode = "global"
EOF_ATUIN

cat > "$HOME/.config/zellij/config.kdl" <<'EOF_ZELLIJ'
// Yōmu zellij 蓝紫星云主题
theme "yomu"
themes {
    yomu {
        fg "#EDE9FE"
        bg "#070816"
        black "#111827"
        red "#FB7185"
        green "#6EE7B7"
        yellow "#FBBF24"
        blue "#60A5FA"
        magenta "#F472B6"
        cyan "#67E8F9"
        white "#EDE9FE"
        orange "#FDBA74"
    }
}
pane_frames false
mouse_mode true
EOF_ZELLIJ

cat > "$HOME/.config/mpv/mpv.conf" <<'EOF_MPV'
# Yōmu mpv：终端真彩色视频上限层（看视频命令用 vo=tct）
terminal=yes
msg-color=yes
hwdec=no
keep-open=yes
osc=no
EOF_MPV

cat > "$HOME/.config/glow/glow.yml" <<'EOF_GLOW'
# Yōmu glow
style: "dark"
width: 100
pager: true
EOF_GLOW
ok_msg "tmux 星云会话、yazi/lazygit/neovim/atuin/zellij/mpv/glow 蓝紫星云主题已写入"

section "第 10 步：写入 Widget 快捷方式、Boot 示例与上限说明"
mkdir -p "$HOME/.shortcuts"
for shortcut in 刚需体检 刚需菜单 星云 深渊 五神图鉴 巨眼窥视 系统信息 中文帮助 上限菜单 游戏菜单 网络诊断 补回组件 酒馆 社区菜单 服务器菜单 待机 待机设置 全面升级 检查更新 OTA更新 OTA检查 OTA设置 完整备份 空间监控 故障自救; do
  cat > "$HOME/.shortcuts/$shortcut.sh" <<EOF_SHORTCUT
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu Termux:Widget 快捷方式：$shortcut（需要同来源 Termux:Widget 附加应用）
exec env YOMU_TERMUX_BANNER_SHOWN=1 zsh -ic '$shortcut; exec zsh -i'
EOF_SHORTCUT
  chmod +x "$HOME/.shortcuts/$shortcut.sh"
done


# v8 OTA 版本与配置：version.txt 每次安装更新；ota.conf 保留用户源/渠道/开关，只补缺键。
installer_self="$0"
case "$installer_self" in
  /*) ;;
  *) installer_self="$(pwd)/$installer_self" ;;
esac
{
  printf 'version=%s\n' "$YOMU_VERSION"
  printf 'build_date=%s\n' "$YOMU_BUILD_DATE"
  printf 'channel=stable\n'
  printf 'installer_path=%s\n' "$installer_self"
} > "$config_dir/version.txt"
if [ ! -f "$config_dir/ota.conf" ]; then
  cat > "$config_dir/ota.conf" <<'EOF_OTA'
# Yōmu 星云终端 OTA 配置（OTA设置 菜单修改，也可手改；不含任何 token/密钥）
# manifest_url 默认 GitHub 公开分发仓 YaoMeng2333/yomu-termux-updates，可用「OTA设置」改自填源。
channel=stable
manifest_url=https://raw.githubusercontent.com/YaoMeng2333/yomu-termux-updates/main/ota-manifest.json
auto_check=1
check_interval_hours=24
last_check=0
EOF_OTA
  ok_msg "OTA 配置已写入：渠道 stable、自动检查开（每日至多一次只提示）、更新源 GitHub 公开分发仓"
else
  for ota_key in channel auto_check check_interval_hours last_check; do
    grep -q "^${ota_key}=" "$config_dir/ota.conf" 2>/dev/null || printf '%s=%s\n' "$ota_key" \
      "$(case "$ota_key" in channel) printf stable ;; auto_check) printf 1 ;; check_interval_hours) printf 24 ;; *) printf 0 ;; esac)" >> "$config_dir/ota.conf"
  done
  ok_msg "检测到已有 OTA 配置，保留源/渠道/开关不覆盖：$config_dir/ota.conf"
fi
ok_msg "星云终端版本已记录：v$YOMU_VERSION（构建 $YOMU_BUILD_DATE）→ $config_dir/version.txt"

# v6 星云待机默认配置：防烧屏严格模式默认开；已有用户配置不覆盖（原地升级保留）
if [ ! -f "$config_dir/standby.conf" ]; then
  cat > "$config_dir/standby.conf" <<'EOF_STANDBY'
# Yōmu 星云待机配置（待机设置 菜单修改，也可手改）
# 防烧屏最高优先级：仪式感不以牺牲设备为代价
auto=1
idle_min=5
rotate_sec=600
wakelock=1
low_batt=15
tmux_lock=0
scenes=nebula,peaclock,ttyclock,dashboard
strict=1
shift_sec=60
cap_min=10
black_every_min=0
black_sec=20
max_hours=2
brightness=0
brightness_low=25
brightness_restore=160
exposure_min=60
temp_max=45
refresh=0
refresh_every_min=60
calm=1
EOF_STANDBY
  ok_msg "星云待机默认配置已写入：空闲 5 分钟自动待机、安稳模式开（防跳闪）、黑屏呼吸关"
else
  # v8.2.3 安稳迁移：覆盖所有旧默认组合（轮换60/300、位移45、封顶5、黑屏30、
  # 刷新/亮度开、含高闪场景），与运行时生效下限双保险；calm=0 显式保留旧行为
  if ! grep -q '^calm=0$' "$config_dir/standby.conf" 2>/dev/null; then
    sed -i -E 's/^rotate_sec=(60|300)$/rotate_sec=600/; s/^shift_sec=45$/shift_sec=60/; s/^cap_min=5$/cap_min=10/; s/^black_every_min=30$/black_every_min=0/; s/^refresh=1$/refresh=0/; s/^brightness=1$/brightness=0/' "$config_dir/standby.conf"
    if grep -Eq '^scenes=.*(matrix|starrain|pipes|aquarium|bonsai|nyan|hollywood|cava)' "$config_dir/standby.conf"; then
      sed -i 's/^scenes=.*/scenes=nebula,peaclock,ttyclock,dashboard/' "$config_dir/standby.conf"
    fi
    grep -q '^calm=' "$config_dir/standby.conf" || printf 'calm=1\n' >> "$config_dir/standby.conf"
  fi
  ok_msg "检测到已有待机配置，已迁移为安稳待机（生效值见「待机设置 显示」）：$config_dir/standby.conf"
fi

cat > "$config_dir/boot-example.sh" <<'EOF_BOOT'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu Termux:Boot 示例（默认不启用）
# 启用方法：先同来源安装 Termux:Boot 附加应用并打开一次，
# 再把本文件复制为 ~/.termux/boot/yomu-boot.sh 并 chmod +x。
# 只记日志 + 守卫式 toast，不跑动画、不后台常驻。
mkdir -p "$HOME/.config/yomu-termux"
printf '%s Yōmu 星云终端开机就绪\n' "$(date '+%F %T')" >> "$HOME/.config/yomu-termux/boot.log"
command -v termux-toast >/dev/null 2>&1 && termux-toast '🎀 星云终端已就绪' >/dev/null 2>&1 || true
EOF_BOOT
chmod +x "$config_dir/boot-example.sh"


cat > "$config_dir/安装图形外层.sh" <<'EOF_X11'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu 图形外层一键模块：x11-repo + Termux:X11 配套包 + XFCE + VNC
# 前提：Termux:X11 的 APK 本体需与 Termux 同来源手动安装，脚本不能替装。
set -u
echo '🎀 安装图形外层：先启用 x11-repo……'
timeout -k 10 900 pkg install -y x11-repo || { echo '✗ x11-repo 安装失败，检查网络/镜像后重试。'; exit 1; }
timeout -k 10 90 pkg update -y || echo '⚠ 软件源更新失败，继续尝试安装。'
for pkg_name in termux-x11-nightly xfce4 tigervnc pulseaudio dbus; do
  if timeout -k 10 900 pkg install -y "$pkg_name"; then echo "✓ $pkg_name"; else echo "⚠ $pkg_name 安装失败，已跳过。"; fi
done
echo '🎀 图形外层完成。输入「桌面」或 xfce-desktop 启动 XFCE（需已装 Termux:X11 APK）。'
EOF_X11
chmod +x "$config_dir/安装图形外层.sh"

cat > "$config_dir/安装Debian简体中文.sh" <<'EOF_DEBIAN'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu proot Debian 完整简体中文一键模块（单次尝试，失败不重试）
set -u
mkdir -p "$HOME/.config/yomu-termux/logs"; exec > >(tee -a "$HOME/.config/yomu-termux/logs/$(date +%Y%m%d-%H%M%S)-debian模块.log") 2>&1
command -v proot-distro >/dev/null 2>&1 || timeout -k 10 900 pkg install -y proot-distro || { echo '✗ proot-distro 安装失败。'; exit 1; }

# ===== v8.2.4 硬链接根治：Debian/Alpine 共用大陆 lxc 镜像 + 无硬链接解包 =====
# 真机根因：安卓文件系统不许硬链接，tar 解包 rootfs 时
# 「Cannot hard link to './usr/bin/perl': Permission denied」整包失败。
# 实测 GNU tar --hard-dereference 只影响打包、解包仍建硬链接，故两遍法：
# 先列出硬链接成员并排除解包，再逐个把目标文件复制成独立副本（内容一致、
# inode 独立）；设备节点跳过、目录权限延迟恢复、符号链接原样保留。
_yomu_strip_rel() { # $1=成员路径 $2=strip 层数 → 输出 dest 内相对路径
  local p="$1" n="$2"
  p="${p#./}"
  while [ "$n" -gt 0 ]; do
    case "$p" in */*) p="${p#*/}" ;; *) p='' ;; esac
    n=$((n - 1))
  done
  printf '%s' "$p"
}
_yomu_extract_rootfs() { # $1=缓存包 $2=dest $3=strip $4=日志
  local cache="$1" dest="$2" strip="$3" log_file="$4"
  local pairs excludes name target rel_name rel_target progress guard
  pairs="$(mktemp)"; excludes="$(mktemp)"
  tar -tvf "$cache" 2>/dev/null | sed -n 's/^h[^ ]*  *[^ ]*  *[0-9][0-9]*  *[0-9-]*  *[0-9:]* *\(.*\) link to \(.*\)$/\1|\2/p' > "$pairs" || true
  cut -d'|' -f1 "$pairs" > "$excludes" 2>/dev/null || true
  rm -rf "$dest"; mkdir -p "$dest"
  if ! tar --hard-dereference --strip-components="$strip" --exclude='./dev/*' --exclude='dev/*' \
       --exclude-from="$excludes" --delay-directory-restore --no-same-owner \
       -xf "$cache" -C "$dest" 2>"$log_file"; then
    # 兜底：proot --link2symlink 内解包，硬链接自动转符号链接
    if command -v proot >/dev/null 2>&1; then
      rm -rf "$dest"; mkdir -p "$dest"
      proot --link2symlink -0 tar --strip-components="$strip" --exclude='./dev/*' --exclude='dev/*' \
        --delay-directory-restore --no-same-owner -xf "$cache" -C "$dest" 2>>"$log_file" || { rm -f "$pairs" "$excludes"; return 1; }
    else
      rm -f "$pairs" "$excludes"; return 1
    fi
  fi
  # 硬链接成员逐个复制成独立副本（链式硬链接多轮直到无进展）
  guard=0
  while [ -s "$pairs" ] && [ "$guard" -lt 10 ]; do
    guard=$((guard + 1)); progress=0
    local rest; rest="$(mktemp)"
    while IFS='|' read -r name target; do
      [ -n "$name" ] || continue
      rel_name="$(_yomu_strip_rel "$name" "$strip")"
      rel_target="$(_yomu_strip_rel "$target" "$strip")"
      if [ -n "$rel_name" ] && [ -e "$dest/$rel_target" ]; then
        mkdir -p "$dest/$(dirname "$rel_name")"
        cp -L "$dest/$rel_target" "$dest/$rel_name" 2>>"$log_file" && chmod --reference="$dest/$rel_target" "$dest/$rel_name" 2>/dev/null; [ -e "$dest/$rel_name" ] && progress=1 || printf '%s|%s\n' "$name" "$target" >> "$rest"
      else
        printf '%s|%s\n' "$name" "$target" >> "$rest"
      fi
    done < "$pairs"
    mv "$rest" "$pairs"
    [ "$progress" -eq 1 ] || break
  done
  if [ -s "$pairs" ]; then
    echo "✗ 硬链接副本补齐失败，剩余：$(head -n 5 "$pairs" | tr '\n' ' ')" >> "$log_file"
    rm -f "$pairs" "$excludes"; return 1
  fi
  rm -f "$pairs" "$excludes"
  return 0
}
_yomu_lxc_fetch() { # $1=镜像基址 $2=名称 $3=缓存文件名 $4=体积提示 → 打印 cache|sha
  local base="$1" label="$2" cache_name="$3" hint="$4"
  local cache_dir="$HOME/.cache/yomu-termux" listing latest url sha cache
  mkdir -p "$cache_dir"
  listing="$(curl -fsSL --connect-timeout 8 --max-time 25 "$base/" 2>/dev/null)" || return 1
  latest="$(printf '%s' "$listing" | grep -oE 'href="[0-9]{8}_[0-9]{2}%3A[0-9]{2}/"' | tail -n 1 | sed 's/href="//; s/"//')"
  [ -n "$latest" ] || return 1
  url="$base/$latest/rootfs.tar.xz"
  sha="$(curl -fsSL --connect-timeout 8 --max-time 25 "$base/$latest/SHA256SUMS" 2>/dev/null | awk '$2=="rootfs.tar.xz"{print $1}')"
  [ -n "$sha" ] || return 1
  cache="$cache_dir/$cache_name"
  echo "✦ rootfs 源：$label（构建 $latest，$hint，断点续传）……" >&2
  if command -v aria2c >/dev/null 2>&1; then
    aria2c -c -x 4 -s 4 --retry-wait=3 --max-tries=5 --connect-timeout=15 --timeout=60 --lowest-speed-limit=1K -d "$cache_dir" -o "$cache_name" "$url" >&2 || return 1
  else
    curl -fL -C - --retry 5 --connect-timeout 10 --speed-limit 1024 --speed-time 30 -o "$cache" "$url" >&2 || return 1
  fi
  if ! printf '%s  %s\n' "$sha" "$cache" | sha256sum -c - >/dev/null 2>&1; then
    echo "✗ $label rootfs SHA-256 校验不符，删除坏文件换下一源。" >&2
    rm -f "$cache"; return 1
  fi
  echo "✓ $label rootfs SHA-256 校验通过。" >&2
  printf '%s|%s\n' "$cache" "$sha"
}
_yomu_distro_dest() { printf '%s/var/lib/proot-distro/installed-rootfs/%s' "${PREFIX:-/data/data/com.termux/files/usr}" "$1"; }
_yomu_distro_exec() { # $1=别名 其余=容器内命令；手动解包走 proot 直登，否则 proot-distro login
  local alias_name="$1"; shift
  local dest; dest="$(_yomu_distro_dest "$alias_name")"
  if [ -f "$HOME/.config/yomu-termux/$alias_name-manual-login" ] && [ -d "$dest" ]; then
    HOME=/root proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -b "$HOME:/root/home-termux" -w /root "$@"
  else
    proot-distro login "$alias_name" -- "$@"
  fi
}
_yomu_install_lxc_distro() { # $1=别名 $2=显示名 $3=lxc相对路径 $4=缓存名 $5=关键文件 $6=shell $7=体积提示
  local alias_name="$1" label="$2" lxc_rel="$3" cache_name="$4" key_file="$5" shell_path="$6" hint="$7"
  local log_file; log_file="$(mktemp)"
  local dest; dest="$(_yomu_distro_dest "$alias_name")"
  if [ -e "$dest/$key_file" ]; then
    echo "✓ $label 已安装（关键文件 $key_file 在位），跳过下载。"
    rm -f "$log_file"; return 0
  fi
  local cache='' cache_sha='' src_label='' out=''
  if out="$(_yomu_lxc_fetch "https://mirrors.tuna.tsinghua.edu.cn/lxc-images/images/$lxc_rel" "清华TUNA lxc $label" "$cache_name" "$hint")"; then
    cache="${out%%|*}"; cache_sha="${out##*|}"; src_label='清华TUNA lxc镜像'
  elif out="$(_yomu_lxc_fetch "https://mirrors.nju.edu.cn/lxc-images/images/$lxc_rel" "南大NJU lxc $label" "$cache_name" "$hint")"; then
    cache="${out%%|*}"; cache_sha="${out##*|}"; src_label='南大NJU lxc镜像'
  else
    echo "⚠ 下载阶段：大陆 lxc 镜像均失败，兜底 proot-distro 官方 GitHub 直连 $label（大陆可能不通）……" >&2
    if timeout -k 10 900 proot-distro install "$alias_name" >"$log_file" 2>&1 && [ -e "$dest/$key_file" ]; then
      command cat "$log_file"; rm -f "$log_file"
      echo "✓ $label 已从官方源安装。"
      return 0
    fi
    command cat "$log_file"
    echo "✗ $label 下载阶段全失败（清华/南大 lxc + 官方 GitHub）。报错尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)"
    rm -f "$log_file"; return 1
  fi
  echo "✓ 下载阶段成功（源：$src_label），进入安装阶段（无硬链接解包）……"
  # 先试 proot-distro 本地包注册；其解包若撞硬链接失败，落手动两遍法
  if PD_OVERRIDE_TARBALL_URL="file://$cache" PD_OVERRIDE_TARBALL_SHA256="$cache_sha" PD_OVERRIDE_TARBALL_STRIP_OPT=0 \
       timeout -k 10 600 proot-distro install "$alias_name" >"$log_file" 2>&1 && [ -e "$dest/$key_file" ]; then
    command cat "$log_file"; rm -f "$log_file"
    rm -f "$HOME/.config/yomu-termux/$alias_name-manual-login"
    echo "✓ $label 已从 $src_label 安装（proot-distro 注册）。"
    return 0
  fi
  command cat "$log_file"
  echo "⚠ proot-distro 本地包未成功，手动无硬链接解包兜底（已校验 SHA-256）……"
  if _yomu_extract_rootfs "$cache" "$dest" 0 "$log_file"; then
    rm -f "$dest/etc/resolv.conf"
    printf 'nameserver 223.5.5.5\nnameserver 119.29.29.29\n' > "$dest/etc/resolv.conf"
    mkdir -p "$dest/root" "$dest/tmp"; chmod 1777 "$dest/tmp" 2>/dev/null || true
    # 完整性验证：关键文件 + proot 直登 uname/id
    if [ -e "$dest/bin/sh" ] && [ -e "$dest/$key_file" ] \
       && HOME=/root proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -w /root "$shell_path" -lc 'echo "yomu-distro-ok $(uname -m) $(id -u)"' >>"$log_file" 2>&1 \
       && grep -q 'yomu-distro-ok' "$log_file"; then
      mkdir -p "$HOME/.config/yomu-termux"
      printf 'manual\n' > "$HOME/.config/yomu-termux/$alias_name-manual-login"
      echo "✓ $label 手动解包完成且 proot 直登验证通过（源：$src_label；$(grep 'yomu-distro-ok' "$log_file" | tail -n 1)）。"
      rm -f "$log_file"; return 0
    fi
    echo "✗ $label 解包完成但完整性/直登验证失败（关键文件 $key_file；尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-400)）"
  else
    echo "✗ $label 解包失败（报错尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)）"
  fi
  rm -rf "$dest"; rm -f "$log_file"; return 1
}
install_alpine_rootfs() {
  # Alpine 3.22：apk python3 为 3.12.x，aider 的 Python<3.13 路径靠它，先行落地
  _yomu_install_lxc_distro alpine Alpine 'alpine/3.22/arm64/default' alpine-lxc-rootfs.tar.xz sbin/apk /bin/sh '约 3.6MB'
}
install_debian_rootfs() {
  _yomu_install_lxc_distro debian Debian 'debian/trixie/arm64/default' debian-lxc-rootfs.tar.xz usr/bin/perl /bin/bash '约 90MB'
}

if [ -e "$PREFIX/var/lib/proot-distro/installed-rootfs/debian/usr/bin/perl" ]; then
  echo '✓ Debian 已安装，跳过下载。'
else
  echo '🎀 下载 Debian rootfs（大陆 lxc 镜像优先，无硬链接解包）……'
  install_debian_rootfs || { echo '✗ Debian 安装失败，真实报错尾行已落盘 logs/，清单内嵌最后5行；大陆直连 GitHub 不通时开代理后重跑。'; exit 1; }
fi
echo '🎀 生成简体中文 locale……'
_yomu_distro_exec debian bash -lc 'for f in /etc/apt/sources.list /etc/apt/sources.list.d/debian.sources; do [ -f "$f" ] && cp -a "$f" "$f.yomu-bak" && sed -i "s|https\?://deb.debian.org|https://mirrors.tuna.tsinghua.edu.cn|g; s|https\?://security.debian.org/debian-security|https://mirrors.tuna.tsinghua.edu.cn/debian-security|g; s|https\?://ftp.debian.org|https://mirrors.tuna.tsinghua.edu.cn|g" "$f"; done; apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y locales && sed -i "s/^# zh_CN.UTF-8/zh_CN.UTF-8/" /etc/locale.gen && locale-gen zh_CN.UTF-8 && update-locale LANG=zh_CN.UTF-8 LANGUAGE=zh_CN:zh' \
  && echo '🎀 Debian 简体中文完成。输入「Debian」或 debian-cn 进入。' \
  || echo '⚠ locale 设置失败，可稍后重跑本脚本。'
EOF_DEBIAN
chmod +x "$config_dir/安装Debian简体中文.sh"

cat > "$config_dir/启动桌面.sh" <<'EOF_DESKTOP'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu 启动 XFCE 桌面（需 Termux:X11 APK 同来源已装）
exec termux-x11 :1 -xstartup "dbus-launch --exit-with-session xfce4-session"
EOF_DESKTOP
chmod +x "$config_dir/启动桌面.sh"
cat > "$config_dir/补回组件.sh" <<'EOF_REPAIR'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu 补回组件：读取安装失败清单，逐个重试失败/跳过项。
# 用法：补回组件 / yomu-repair（在 Zsh 中）或 bash ~/.config/yomu-termux/补回组件.sh
set -u
failure_file="$HOME/.config/yomu-termux/安装失败清单.txt"
if [ ! -f "$failure_file" ]; then
  echo '🎀 没有失败清单文件，无需补回。'
  exit 0
fi
tmp_file="$(mktemp)"
{
  printf '# Yōmu Termux 安装失败/跳过清单（补回后仍未成功项）\n'
  printf '# 格式：状态|类型|名称|原因|下一步\n'
  printf '# 更新时间：%s\n' "$(date '+%F %T')"
} > "$tmp_file"
echo '🎀 补回组件：先全量升级到最新同一代（根治动态库代差）……'
export DEBIAN_FRONTEND=noninteractive
export GIT_HTTP_LOW_SPEED_LIMIT=1024 GIT_HTTP_LOW_SPEED_TIME=30 GIT_TERMINAL_PROMPT=0
apt_opts=(-o Dpkg::Options::=--force-confold -o Dpkg::Options::=--force-confdef)
# v8.2.2：apt 超时熔断持久配置 + 心跳超时助手，任何网络等待不许无限挂起
mkdir -p "$PREFIX/etc/apt/apt.conf.d" 2>/dev/null || true
cat > "$PREFIX/etc/apt/apt.conf.d/99-yomu-timeout" <<'EOF_APT_TIMEOUT'
Acquire::http::Timeout "15";
Acquire::https::Timeout "15";
Acquire::ftp::Timeout "15";
Acquire::Retries "1";
Acquire::http::Pipeline-Depth "0";
Acquire::https::Pipeline-Depth "0";
EOF_APT_TIMEOUT
yomu_timeout() {
  local secs="$1" label="$2"; shift 2
  echo "✦ $label（心跳守护，超时熔断 ${secs} 秒）……"
  "$@" &
  local pid=$! start elapsed rc=0
  start="$(date +%s)"
  while kill -0 "$pid" 2>/dev/null; do
    sleep 1; elapsed=$(( $(date +%s) - start ))
    if [ "$elapsed" -ge "$secs" ]; then
      echo "⚠ 「$label」已等 ${elapsed} 秒达到超时上限，熔断终止并隔离处理（不是死机）。"
      pkill -TERM -P "$pid" 2>/dev/null; kill -TERM "$pid" 2>/dev/null; sleep 2
      pkill -KILL -P "$pid" 2>/dev/null; kill -KILL "$pid" 2>/dev/null
      wait "$pid" 2>/dev/null; return 124
    fi
    if [ "$elapsed" -gt 0 ] && [ $((elapsed % 10)) -eq 0 ]; then
      echo "✦ 心跳：$label 进行中，已等 ${elapsed} 秒（超时熔断 ${secs} 秒）"
    fi
  done
  wait "$pid" || rc=$?
  return "$rc"
}
yomu_timeout 120 '更新软件源索引' pkg update -y || echo '⚠ 软件源更新失败/超时，继续逐个尝试。'
yomu_timeout 1800 '全量升级软件包' pkg upgrade -y "${apt_opts[@]}" || echo '⚠ 全量升级未完全成功/超时，继续 dpkg 修复。'
yomu_timeout 900 '修复未配置软件包' dpkg --configure -a --force-confold --force-confdef || echo '⚠ 仍有未配置包，继续 fix-broken。'
yomu_timeout 900 '修复损坏依赖' apt-get --fix-broken install -y "${apt_opts[@]}" || echo '⚠ fix-broken 未完全成功，继续逐个补回。'
remaining=0
repaired=0
log_dir="$HOME/.config/yomu-termux/logs"; mkdir -p "$log_dir"
repair_run_log="$log_dir/$(date +%Y%m%d-%H%M%S)-补回组件.log"
exec > >(tee -a "$repair_run_log") 2>&1
echo "🎀 本次补回日志：$repair_run_log"
# v8.2.4 补回顺序：Alpine 先行（小而快）→ aider 立即走 Alpine Python 3.12 → Debian → 其余
sorted_file="$(mktemp)"
awk -F'|' '{ p=3; if ($3=="Alpine") p=0; else if ($3=="编程代理aider") p=1; else if ($3 ~ /^Debian/) p=2; print p"|"NR"|"$0 }' "$failure_file" | sort -t'|' -k1,1n -k2,2n | cut -d'|' -f3- > "$sorted_file"
echo "🎀 补回顺序：Alpine → aider → Debian → 其余（任一发行版成功 aider 即有路）。"
while IFS='|' read -r status kind name reason next_step; do
  case "$status" in
    失败|跳过) ;;
    *) continue ;;
  esac
  echo "✦ 重试：$kind / $name（原状态：$status；原因：$reason）"
  ok=0
  case "$kind" in
    软件包)
      # X11 图形包需要 x11-repo 先启用
      case "$name" in
        termux-x11-nightly|xfce4|tigervnc|browsh|termusic|firefox|chromium|libreoffice|lxqt|mate|cinnamon|fluxbox|openbox|i3|sway|dosbox|dosbox-x|code-oss|plasma|wine-stable|qemu-system-x86-64)
          yomu_timeout 600 '启用 x11-repo' pkg install -y "${apt_opts[@]}" x11-repo >/dev/null 2>&1 || true
          yomu_timeout 90 '等待软件源索引' pkg update -y >/dev/null 2>&1 || true
          ;;
      esac
      # v8.2.1：dnsmasq 等只在 root-repo，主源换镜像永远 locate 不到，先启用 root 源
      case "$name" in
        dnsmasq|btop|tcpdump|tshark)
          echo "✦ $name 在 root-repo（不在主源），启用 root-repo 并指向清华 root 源……"
          yomu_timeout 600 '启用 root-repo' pkg install -y "${apt_opts[@]}" root-repo >/dev/null 2>&1 || true
          mkdir -p "$PREFIX/etc/apt/sources.list.d"
          printf '# Yōmu 补回 root 源\ndeb https://mirrors.tuna.tsinghua.edu.cn/termux/apt/termux-root root stable\n' > "$PREFIX/etc/apt/sources.list.d/root.list"
          yomu_timeout 90 '等待 root 源索引' pkg update -y >/dev/null 2>&1 || true
          ;;
      esac
      case "$name" in
        ppsspp|scummvm|retroarch|mesa-zink|virglrenderer-android|winetricks|boxedwine|code-server|python-polars)
          yomu_timeout 600 '启用 tur-repo' pkg install -y "${apt_opts[@]}" tur-repo >/dev/null 2>&1 || true
          yomu_timeout 90 '等待软件源索引' pkg update -y >/dev/null 2>&1 || true
          ;;
      esac
      # v8.0.1：单包补回自动换源轮换（清华/中科大/北外/官方），根治单镜像同步滞后 404
      repair_log="$(mktemp)"
      for mirror_base in \
        '清华TUNA|https://mirrors.tuna.tsinghua.edu.cn/termux/apt/termux-main' \
        '中科大USTC|https://mirrors.ustc.edu.cn/termux/termux-main' \
        '北外BFSU|https://mirrors.bfsu.edu.cn/termux/apt/termux-main' \
        '官方主站|https://packages.termux.dev/apt/termux-main'; do
        mirror_name="${mirror_base%%|*}"; mirror_url="${mirror_base#*|}"
        printf '# Yōmu 补回换源：%s\ndeb %s stable main\n' "$mirror_name" "$mirror_url" > "$PREFIX/etc/apt/sources.list"
        echo "✦ $name 尝试软件源：$mirror_name（90 秒超时自动换源）"
        yomu_timeout 90 "等待 $mirror_name 索引" pkg update -y > "$repair_log" 2>&1 || { echo "⚠ $mirror_name 更新失败/超时熔断，换下一源：$(tail -n 1 "$repair_log" | cut -c1-160)"; continue; }
        if yomu_timeout 900 "补回安装 $name" pkg install -y "${apt_opts[@]}" "$name" > "$repair_log" 2>&1; then
          command cat "$repair_log"; ok=1; echo "✓ $name 已从 $mirror_name 补回，后续沿用该源。"; break
        fi
        command cat "$repair_log"
        echo "⚠ $name 在 $mirror_name 失败（报错尾行：$(tail -n 2 "$repair_log" | tr '\n|' '  ' | cut -c1-500)），换下一源……"
      done
      rm -f "$repair_log"
      ;;
    模块)
      case "$name" in
        安装图形外层) bash "$HOME/.config/yomu-termux/安装图形外层.sh" && ok=1 ;;
        Debian|Debian简体中文locale) bash "$HOME/.config/yomu-termux/安装Debian简体中文.sh" && ok=1 ;;
        安装TUR层) bash "$HOME/.config/yomu-termux/安装TUR层.sh" && ok=1 ;;
        安装酒馆) bash "$HOME/.config/yomu-termux/安装酒馆.sh" && ok=1 ;;
        Alpine) bash "$HOME/.config/yomu-termux/安装发行版.sh" alpine && ok=1 ;;
        编程代理aider) bash "$HOME/.config/yomu-termux/安装编程代理.sh" --aider-only && ok=1 ;;
        *) echo "⚠ 模块 $name 需按下一步手动处理：$next_step" ;;
      esac
      ;;
    *)
      echo "⚠ $kind / $name 需按下一步处理：$next_step"
      ;;
  esac
  if [ "$ok" -eq 1 ]; then
    repaired=$((repaired + 1))
    echo "✓ 已补回：$name"
  else
    remaining=$((remaining + 1))
        clean_reason="$(printf '%s' "$reason" | sed -E 's/^(补回重试仍未成功（原原因：|补回未成功：)+//')"
    while [ "${clean_reason%）}" != "$clean_reason" ]; do clean_reason="${clean_reason%）}"; done
    printf '%s|%s|%s|%s|%s\n' "$status" "$kind" "$name" "补回未成功：$clean_reason（真实尾行：$(tail -n 5 "$repair_run_log" | tr '\n|' ' ⏎ ' | cut -c1-600)；日志：$repair_run_log）" "$next_step" >> "$tmp_file"
    echo "⚠ 仍未补回，已保留在清单：$name"
  fi
done < "$sorted_file"
rm -f "$sorted_file"
cp "$failure_file" "$failure_file.bak-$(date +%Y%m%d-%H%M%S)" 2>/dev/null || true
mv "$tmp_file" "$failure_file"
echo "🎀 补回完成：成功 $repaired 项，仍剩余 $remaining 项。"
if [ "$remaining" -gt 0 ]; then
  echo "剩余清单：$failure_file（输入「查看失败清单」或 yomu-failures 查看）"
  exit 1
fi
exit 0
EOF_REPAIR
chmod +x "$config_dir/补回组件.sh"

cat > "$config_dir/安装Root层.sh" <<'EOF_ROOT'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu Root 层可选模块：btop / tcpdump 位于 termux root-packages（root-repo），不在主源。
# 非 root 设备上功能可能受限；默认不启用 root-repo，需要时手动运行本脚本。
set -u
echo '🎀 安装 Root 层：启用 root-repo……'
timeout -k 10 900 pkg install -y root-repo || { echo '✗ root-repo 安装失败。'; exit 1; }
timeout -k 10 90 pkg update -y || echo '⚠ 软件源更新失败，继续尝试。'
for pkg_name in btop tcpdump tshark; do
  if timeout -k 10 900 pkg install -y "$pkg_name"; then echo "✓ $pkg_name"; else echo "⚠ $pkg_name 安装失败，已跳过。"; fi
done
echo '🎀 Root 层完成（btop/tcpdump/tshark 在 root-packages；非 root 抓包被 SELinux 拦截，只能离线读 pcap）。'
EOF_ROOT
chmod +x "$config_dir/安装Root层.sh"

cat > "$config_dir/安装TUR层.sh" <<'EOF_TUR'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu TUR 社区层一键模块：社区预编译包，非 Termux 官方包。
# TUR 由 tur.kcubeterm.com 托管、无已知大陆镜像；失败逐个跳过，不影响主体。
set -u
echo '🎀 安装 TUR 社区层：启用 tur-repo（社区源、非官方）……'
timeout -k 10 900 pkg install -y tur-repo || { echo '✗ tur-repo 安装失败，检查网络/代理后重试。'; exit 1; }
timeout -k 10 90 pkg update -y || echo '⚠ 软件源更新失败，继续尝试安装。'
for pkg_name in ppsspp scummvm retroarch mesa-zink virglrenderer-android winetricks boxedwine code-server python-polars; do
  if timeout -k 10 900 pkg install -y "$pkg_name"; then echo "✓ $pkg_name"; else echo "⚠ $pkg_name 安装失败，已跳过（TUR 无大陆镜像，大陆直连可能不通）。"; fi
done
echo '🎀 TUR 社区层完成。模拟器入口：模拟器菜单；浏览器版 VS Code：code-server --bind-addr 127.0.0.1:8080'
EOF_TUR
chmod +x "$config_dir/安装TUR层.sh"

cat > "$config_dir/安装桌面全家桶.sh" <<'EOF_DESKTOPS'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu 桌面全家桶一键模块（超重型，合计约 2–5GB；需 Termux:X11 APK 同来源已装）
# 原生无完整 GNOME/LXDE（官方 x11 源无元包），Sway 为 Wayland 实验项不默认装。
set -u
echo '🎀 安装桌面全家桶：先启用 x11-repo……'
timeout -k 10 900 pkg install -y x11-repo || { echo '✗ x11-repo 安装失败，检查网络/镜像后重试。'; exit 1; }
timeout -k 10 90 pkg update -y || echo '⚠ 软件源更新失败，继续尝试安装。'
for pkg_name in termux-x11-nightly xfce4 lxqt mate cinnamon fluxbox openbox i3 plasma mesa virglrenderer pipewire pulseaudio dbus dosbox dosbox-x code-oss; do
  if timeout -k 10 900 pkg install -y "$pkg_name"; then echo "✓ $pkg_name"; else echo "⚠ $pkg_name 安装失败，已跳过。"; fi
done
echo '🎀 桌面全家桶完成。输入「桌面菜单」选择桌面（XFCE 首选最稳，Plasma/Cinnamon 重型）。'
echo 'GPU 说明：真我GT5 骁龙8Gen2/Adreno740 可试 mesa-zink+virglrenderer-android（TUR 层）；失败回退软件渲染，不影响桌面启动。音频用 pulseaudio，pipewire 不替代它。'
EOF_DESKTOPS
chmod +x "$config_dir/安装桌面全家桶.sh"

cat > "$config_dir/安装虚拟化层.sh" <<'EOF_VIRT'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu 虚拟化层一键模块：QEMU + Wine 引擎（不默认下载系统镜像/游戏）
set -u
echo '🎀 安装虚拟化层：QEMU 无头引擎 + X11 图形版 + Wine……'
timeout -k 10 900 pkg install -y qemu-system-x86-64-headless || echo '⚠ qemu-system-x86-64-headless 安装失败，已跳过。'
pkg install -y x11-repo && timeout -k 10 90 pkg update -y || echo '⚠ x11-repo 启用失败，跳过图形版 QEMU/Wine。'
for pkg_name in qemu-system-x86-64 wine-stable hangover hangover-wowbox64; do
  if timeout -k 10 900 pkg install -y "$pkg_name"; then echo "✓ $pkg_name"; else echo "⚠ $pkg_name 安装失败，已跳过。"; fi
done
echo '🎀 虚拟化层完成。入口：虚拟机（QEMU 说明）、Wine运行 程序.exe。'
echo '限制：无 root 无 KVM 硬件加速，x86 系统全模拟很慢；Winlator 类方案是独立安卓应用，不在 Termux 内。'
EOF_VIRT
chmod +x "$config_dir/安装虚拟化层.sh"

cat > "$config_dir/安装发行版.sh" <<'EOF_DISTRO'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu 发行版一键模块：proot 多发行版 + 简体中文 + 大陆镜像（超重型，逐个装）
# 用法：bash 安装发行版.sh ubuntu|archlinux|alpine|fedora|opensuse|void|manjaro|artix|deepin|pardus|rockylinux|kali
# proot-distro v4 用别名、v5 用 OCI 镜像名，本脚本自动回退；rootfs 下载失败只报本发行版。
set -u
alias_name="${1:-}"
case "$alias_name" in
  ubuntu) image='ubuntu:24.04' ;; debian) image='debian:12' ;; alpine) image='alpine:3.23' ;;
  fedora) image='fedora:44' ;; opensuse) image='opensuse/leap:15' ;;
  archlinux) image='danhunsaker/archlinuxarm' ;; manjaro) image='manjarolinux/base' ;;
  rockylinux) image='rockylinux/rockylinux:10' ;; kali) image='kalilinux/kali-rolling:latest' ;;
  void|artix|deepin|pardus) image="$alias_name" ;;
  *) echo '用法：bash 安装发行版.sh ubuntu|archlinux|alpine|fedora|opensuse|void|manjaro|artix|deepin|pardus|rockylinux|kali'
     echo '体积量级：Alpine 约10MB、Ubuntu/Debian 约100MB、Fedora 约230MB、Kali GB量级；装桌面再加 0.5–3GB。'
     exit 1 ;;
esac
# ===== v8.2.4 硬链接根治：Debian/Alpine 共用大陆 lxc 镜像 + 无硬链接解包 =====
# 真机根因：安卓文件系统不许硬链接，tar 解包 rootfs 时
# 「Cannot hard link to './usr/bin/perl': Permission denied」整包失败。
# 实测 GNU tar --hard-dereference 只影响打包、解包仍建硬链接，故两遍法：
# 先列出硬链接成员并排除解包，再逐个把目标文件复制成独立副本（内容一致、
# inode 独立）；设备节点跳过、目录权限延迟恢复、符号链接原样保留。
_yomu_strip_rel() { # $1=成员路径 $2=strip 层数 → 输出 dest 内相对路径
  local p="$1" n="$2"
  p="${p#./}"
  while [ "$n" -gt 0 ]; do
    case "$p" in */*) p="${p#*/}" ;; *) p='' ;; esac
    n=$((n - 1))
  done
  printf '%s' "$p"
}
_yomu_extract_rootfs() { # $1=缓存包 $2=dest $3=strip $4=日志
  local cache="$1" dest="$2" strip="$3" log_file="$4"
  local pairs excludes name target rel_name rel_target progress guard
  pairs="$(mktemp)"; excludes="$(mktemp)"
  tar -tvf "$cache" 2>/dev/null | sed -n 's/^h[^ ]*  *[^ ]*  *[0-9][0-9]*  *[0-9-]*  *[0-9:]* *\(.*\) link to \(.*\)$/\1|\2/p' > "$pairs" || true
  cut -d'|' -f1 "$pairs" > "$excludes" 2>/dev/null || true
  rm -rf "$dest"; mkdir -p "$dest"
  if ! tar --hard-dereference --strip-components="$strip" --exclude='./dev/*' --exclude='dev/*' \
       --exclude-from="$excludes" --delay-directory-restore --no-same-owner \
       -xf "$cache" -C "$dest" 2>"$log_file"; then
    # 兜底：proot --link2symlink 内解包，硬链接自动转符号链接
    if command -v proot >/dev/null 2>&1; then
      rm -rf "$dest"; mkdir -p "$dest"
      proot --link2symlink -0 tar --strip-components="$strip" --exclude='./dev/*' --exclude='dev/*' \
        --delay-directory-restore --no-same-owner -xf "$cache" -C "$dest" 2>>"$log_file" || { rm -f "$pairs" "$excludes"; return 1; }
    else
      rm -f "$pairs" "$excludes"; return 1
    fi
  fi
  # 硬链接成员逐个复制成独立副本（链式硬链接多轮直到无进展）
  guard=0
  while [ -s "$pairs" ] && [ "$guard" -lt 10 ]; do
    guard=$((guard + 1)); progress=0
    local rest; rest="$(mktemp)"
    while IFS='|' read -r name target; do
      [ -n "$name" ] || continue
      rel_name="$(_yomu_strip_rel "$name" "$strip")"
      rel_target="$(_yomu_strip_rel "$target" "$strip")"
      if [ -n "$rel_name" ] && [ -e "$dest/$rel_target" ]; then
        mkdir -p "$dest/$(dirname "$rel_name")"
        cp -L "$dest/$rel_target" "$dest/$rel_name" 2>>"$log_file" && chmod --reference="$dest/$rel_target" "$dest/$rel_name" 2>/dev/null; [ -e "$dest/$rel_name" ] && progress=1 || printf '%s|%s\n' "$name" "$target" >> "$rest"
      else
        printf '%s|%s\n' "$name" "$target" >> "$rest"
      fi
    done < "$pairs"
    mv "$rest" "$pairs"
    [ "$progress" -eq 1 ] || break
  done
  if [ -s "$pairs" ]; then
    echo "✗ 硬链接副本补齐失败，剩余：$(head -n 5 "$pairs" | tr '\n' ' ')" >> "$log_file"
    rm -f "$pairs" "$excludes"; return 1
  fi
  rm -f "$pairs" "$excludes"
  return 0
}
_yomu_lxc_fetch() { # $1=镜像基址 $2=名称 $3=缓存文件名 $4=体积提示 → 打印 cache|sha
  local base="$1" label="$2" cache_name="$3" hint="$4"
  local cache_dir="$HOME/.cache/yomu-termux" listing latest url sha cache
  mkdir -p "$cache_dir"
  listing="$(curl -fsSL --connect-timeout 8 --max-time 25 "$base/" 2>/dev/null)" || return 1
  latest="$(printf '%s' "$listing" | grep -oE 'href="[0-9]{8}_[0-9]{2}%3A[0-9]{2}/"' | tail -n 1 | sed 's/href="//; s/"//')"
  [ -n "$latest" ] || return 1
  url="$base/$latest/rootfs.tar.xz"
  sha="$(curl -fsSL --connect-timeout 8 --max-time 25 "$base/$latest/SHA256SUMS" 2>/dev/null | awk '$2=="rootfs.tar.xz"{print $1}')"
  [ -n "$sha" ] || return 1
  cache="$cache_dir/$cache_name"
  echo "✦ rootfs 源：$label（构建 $latest，$hint，断点续传）……" >&2
  if command -v aria2c >/dev/null 2>&1; then
    aria2c -c -x 4 -s 4 --retry-wait=3 --max-tries=5 --connect-timeout=15 --timeout=60 --lowest-speed-limit=1K -d "$cache_dir" -o "$cache_name" "$url" >&2 || return 1
  else
    curl -fL -C - --retry 5 --connect-timeout 10 --speed-limit 1024 --speed-time 30 -o "$cache" "$url" >&2 || return 1
  fi
  if ! printf '%s  %s\n' "$sha" "$cache" | sha256sum -c - >/dev/null 2>&1; then
    echo "✗ $label rootfs SHA-256 校验不符，删除坏文件换下一源。" >&2
    rm -f "$cache"; return 1
  fi
  echo "✓ $label rootfs SHA-256 校验通过。" >&2
  printf '%s|%s\n' "$cache" "$sha"
}
_yomu_distro_dest() { printf '%s/var/lib/proot-distro/installed-rootfs/%s' "${PREFIX:-/data/data/com.termux/files/usr}" "$1"; }
_yomu_distro_exec() { # $1=别名 其余=容器内命令；手动解包走 proot 直登，否则 proot-distro login
  local alias_name="$1"; shift
  local dest; dest="$(_yomu_distro_dest "$alias_name")"
  if [ -f "$HOME/.config/yomu-termux/$alias_name-manual-login" ] && [ -d "$dest" ]; then
    HOME=/root proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -b "$HOME:/root/home-termux" -w /root "$@"
  else
    proot-distro login "$alias_name" -- "$@"
  fi
}
_yomu_install_lxc_distro() { # $1=别名 $2=显示名 $3=lxc相对路径 $4=缓存名 $5=关键文件 $6=shell $7=体积提示
  local alias_name="$1" label="$2" lxc_rel="$3" cache_name="$4" key_file="$5" shell_path="$6" hint="$7"
  local log_file; log_file="$(mktemp)"
  local dest; dest="$(_yomu_distro_dest "$alias_name")"
  if [ -e "$dest/$key_file" ]; then
    echo "✓ $label 已安装（关键文件 $key_file 在位），跳过下载。"
    rm -f "$log_file"; return 0
  fi
  local cache='' cache_sha='' src_label='' out=''
  if out="$(_yomu_lxc_fetch "https://mirrors.tuna.tsinghua.edu.cn/lxc-images/images/$lxc_rel" "清华TUNA lxc $label" "$cache_name" "$hint")"; then
    cache="${out%%|*}"; cache_sha="${out##*|}"; src_label='清华TUNA lxc镜像'
  elif out="$(_yomu_lxc_fetch "https://mirrors.nju.edu.cn/lxc-images/images/$lxc_rel" "南大NJU lxc $label" "$cache_name" "$hint")"; then
    cache="${out%%|*}"; cache_sha="${out##*|}"; src_label='南大NJU lxc镜像'
  else
    echo "⚠ 下载阶段：大陆 lxc 镜像均失败，兜底 proot-distro 官方 GitHub 直连 $label（大陆可能不通）……" >&2
    if timeout -k 10 900 proot-distro install "$alias_name" >"$log_file" 2>&1 && [ -e "$dest/$key_file" ]; then
      command cat "$log_file"; rm -f "$log_file"
      echo "✓ $label 已从官方源安装。"
      return 0
    fi
    command cat "$log_file"
    echo "✗ $label 下载阶段全失败（清华/南大 lxc + 官方 GitHub）。报错尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)"
    rm -f "$log_file"; return 1
  fi
  echo "✓ 下载阶段成功（源：$src_label），进入安装阶段（无硬链接解包）……"
  # 先试 proot-distro 本地包注册；其解包若撞硬链接失败，落手动两遍法
  if PD_OVERRIDE_TARBALL_URL="file://$cache" PD_OVERRIDE_TARBALL_SHA256="$cache_sha" PD_OVERRIDE_TARBALL_STRIP_OPT=0 \
       timeout -k 10 600 proot-distro install "$alias_name" >"$log_file" 2>&1 && [ -e "$dest/$key_file" ]; then
    command cat "$log_file"; rm -f "$log_file"
    rm -f "$HOME/.config/yomu-termux/$alias_name-manual-login"
    echo "✓ $label 已从 $src_label 安装（proot-distro 注册）。"
    return 0
  fi
  command cat "$log_file"
  echo "⚠ proot-distro 本地包未成功，手动无硬链接解包兜底（已校验 SHA-256）……"
  if _yomu_extract_rootfs "$cache" "$dest" 0 "$log_file"; then
    rm -f "$dest/etc/resolv.conf"
    printf 'nameserver 223.5.5.5\nnameserver 119.29.29.29\n' > "$dest/etc/resolv.conf"
    mkdir -p "$dest/root" "$dest/tmp"; chmod 1777 "$dest/tmp" 2>/dev/null || true
    # 完整性验证：关键文件 + proot 直登 uname/id
    if [ -e "$dest/bin/sh" ] && [ -e "$dest/$key_file" ] \
       && HOME=/root proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -w /root "$shell_path" -lc 'echo "yomu-distro-ok $(uname -m) $(id -u)"' >>"$log_file" 2>&1 \
       && grep -q 'yomu-distro-ok' "$log_file"; then
      mkdir -p "$HOME/.config/yomu-termux"
      printf 'manual\n' > "$HOME/.config/yomu-termux/$alias_name-manual-login"
      echo "✓ $label 手动解包完成且 proot 直登验证通过（源：$src_label；$(grep 'yomu-distro-ok' "$log_file" | tail -n 1)）。"
      rm -f "$log_file"; return 0
    fi
    echo "✗ $label 解包完成但完整性/直登验证失败（关键文件 $key_file；尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-400)）"
  else
    echo "✗ $label 解包失败（报错尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)）"
  fi
  rm -rf "$dest"; rm -f "$log_file"; return 1
}
install_alpine_rootfs() {
  # Alpine 3.22：apk python3 为 3.12.x，aider 的 Python<3.13 路径靠它，先行落地
  _yomu_install_lxc_distro alpine Alpine 'alpine/3.22/arm64/default' alpine-lxc-rootfs.tar.xz sbin/apk /bin/sh '约 3.6MB'
}
install_debian_rootfs() {
  _yomu_install_lxc_distro debian Debian 'debian/trixie/arm64/default' debian-lxc-rootfs.tar.xz usr/bin/perl /bin/bash '约 90MB'
}

command -v proot-distro >/dev/null 2>&1 || timeout -k 10 900 pkg install -y proot-distro || { echo '✗ proot-distro 安装失败。'; exit 1; }
echo "🎀 星云仪式：安装发行版 $alias_name（rootfs 下载，大陆网络可能慢，失败可重跑）……"
if [ "$alias_name" = alpine ] && install_alpine_rootfs; then
  echo "✓ Alpine 已安装（大陆 lxc 镜像 + 无硬链接解包）。"
elif [ "$alias_name" = debian ] && install_debian_rootfs; then
  echo "✓ Debian 已安装（大陆 lxc 镜像 + 无硬链接解包）。"
elif _yomu_distro_exec "$alias_name" true >/dev/null 2>&1; then
  echo "✓ $alias_name 已安装，跳过下载。"
elif timeout -k 10 900 proot-distro install "$alias_name"; then
  echo "✓ $alias_name 已安装（别名方式）。"
elif timeout -k 10 900 proot-distro install "$image"; then
  echo "✓ $alias_name 已安装（镜像 $image 方式）。"
else
  echo "✗ $alias_name 安装失败：检查网络/代理/空间后重跑本脚本。Kali 体积 GB 量级且不在官方别名表。"
  exit 1
fi
echo '🎀 配置简体中文 + 大陆镜像（清华 TUNA，失败不中断）……'
case "$alias_name" in
  ubuntu|debian|kali)
    proot-distro login "$alias_name" -- bash -lc 'for f in /etc/apt/sources.list /etc/apt/sources.list.d/ubuntu.sources /etc/apt/sources.list.d/debian.sources; do [ -f "$f" ] && cp -a "$f" "$f.yomu-bak" && sed -i "s|https\?://ports.ubuntu.com/ubuntu-ports|https://mirrors.tuna.tsinghua.edu.cn/ubuntu-ports|g; s|https\?://archive.ubuntu.com/ubuntu|https://mirrors.tuna.tsinghua.edu.cn/ubuntu|g; s|https\?://deb.debian.org|https://mirrors.tuna.tsinghua.edu.cn|g; s|https\?://http.kali.org/kali|https://mirrors.tuna.tsinghua.edu.cn/kali|g" "$f"; done; apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y locales fonts-noto-cjk && sed -i "s/^# zh_CN.UTF-8/zh_CN.UTF-8/" /etc/locale.gen && locale-gen zh_CN.UTF-8 && update-locale LANG=zh_CN.UTF-8 LANGUAGE=zh_CN:zh' \
      && echo '✓ 简体中文 locale 已生成。' || echo '⚠ 中文配置失败，可重跑本脚本。' ;;
  archlinux|manjaro|artix)
    proot-distro login "$alias_name" -- bash -lc 'cp -a /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.yomu-bak 2>/dev/null; sed -i "1i Server = https://mirrors.tuna.tsinghua.edu.cn/archlinuxarm/\$arch/\$repo" /etc/pacman.d/mirrorlist 2>/dev/null; sed -i "s/^#zh_CN.UTF-8/zh_CN.UTF-8/" /etc/locale.gen 2>/dev/null; locale-gen 2>/dev/null; echo LANG=zh_CN.UTF-8 > /etc/locale.conf' \
      && echo '✓ Arch 简体中文已配置（字体建议 pacman -S noto-fonts-cjk）。' || echo '⚠ 中文配置失败，可重跑本脚本。' ;;
  alpine)
    proot-distro login "$alias_name" -- sh -lc 'cp -a /etc/apk/repositories /etc/apk/repositories.yomu-bak 2>/dev/null; sed -i "s|https\?://dl-cdn.alpinelinux.org/alpine|https://mirrors.tuna.tsinghua.edu.cn/alpine|g" /etc/apk/repositories; apk update && apk add --no-cache font-noto-cjk || true; echo "Alpine 为 musl libc，无完整 glibc locale，中文靠字体与 LANG=zh_CN.UTF-8 环境变量，部分程序仍英文。"' \
      || echo '⚠ Alpine 中文配置失败，可重跑本脚本。' ;;
  fedora|rockylinux)
    proot-distro login "$alias_name" -- bash -lc 'echo LANG=zh_CN.UTF-8 > /etc/locale.conf; dnf install -y glibc-langpack-zh google-noto-sans-cjk-fonts || echo "中文语言包安装失败，真机 dnf search langpack-zh 确认包名"' \
      || echo '⚠ Fedora 中文配置失败，可重跑本脚本。' ;;
  opensuse)
    proot-distro login "$alias_name" -- bash -lc 'echo LANG=zh_CN.UTF-8 > /etc/locale.conf; zypper --non-interactive install glibc-locale noto-sans-sc-fonts || echo "中文包安装失败，真机 zypper search locale 确认"' \
      || echo '⚠ openSUSE 中文配置失败，可重跑本脚本。' ;;
  void)
    proot-distro login "$alias_name" -- sh -lc 'mkdir -p /etc/xbps.d; echo "repository=https://mirrors.tuna.tsinghua.edu.cn/voidlinux/current" > /etc/xbps.d/00-repository-main.conf; xbps-install -Sy void-repo-nonfree || true; echo "Void 中文：glibc 版改 /etc/default/libc-locales 启用 zh_CN.UTF-8 后 xbps-reconfigure -f glibc-locales；musl 版同 Alpine 限制。"' \
      || echo '⚠ Void 配置失败，可重跑本脚本。' ;;
  *)
    echo "ℹ $alias_name 中文配置未逐例核实：进入后按发行版官方方法装 locales 与 Noto CJK 字体，设 LANG=zh_CN.UTF-8。" ;;
esac
echo "🎀 发行版 $alias_name 完成。进入：发行版菜单，或 proot-distro login $alias_name"
EOF_DISTRO
chmod +x "$config_dir/安装发行版.sh"


cat > "$config_dir/安装AI外层.sh" <<'EOF_AI'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu AI 外层一键模块：Whisper 语音识别 / Stable Diffusion 生图（源码编译，可选）
# 官方与 TUR 均无 whisper-cpp/stable-diffusion 包；模型按需下载，绝不默认全量。
set -u
echo '🎀 AI 外层：1 编译 whisper.cpp（模型另下） 2 编译 stable-diffusion.cpp（模型约2GB+另下） q 退出'
printf '请选择：'; read -r choice
case "$choice" in
  1)
    timeout -k 10 900 pkg install -y git cmake clang || { echo '✗ 依赖安装失败。'; exit 1; }
    mkdir -p "$HOME/yomu-ai" && cd "$HOME/yomu-ai" || exit 1
    [ -d whisper.cpp ] || timeout -k 10 600 git clone --depth 1 https://github.com/ggml-org/whisper.cpp || { echo '✗ GitHub 克隆失败（大陆直连可能不通，检查代理后重试）。'; exit 1; }
    cmake -S whisper.cpp -B whisper.cpp/build -DCMAKE_BUILD_TYPE=Release && cmake --build whisper.cpp/build -j4 \
      && echo '🎀 whisper.cpp 编译完成：~/yomu-ai/whisper.cpp/build/bin/whisper-cli。模型按需下载：base-q5_1 约57MB / small-q5_1 约181MB（中文建议 small）。' \
      || echo '✗ 编译失败，看上方报错。' ;;
  2)
    timeout -k 10 900 pkg install -y git cmake clang || { echo '✗ 依赖安装失败。'; exit 1; }
    mkdir -p "$HOME/yomu-ai" && cd "$HOME/yomu-ai" || exit 1
    [ -d stable-diffusion.cpp ] || timeout -k 10 600 git clone --depth 1 https://github.com/leejet/stable-diffusion.cpp || { echo '✗ GitHub 克隆失败（大陆直连可能不通，检查代理后重试）。'; exit 1; }
    cmake -S stable-diffusion.cpp -B stable-diffusion.cpp/build -DCMAKE_BUILD_TYPE=Release && cmake --build stable-diffusion.cpp/build -j4 \
      && echo '🎀 stable-diffusion.cpp 编译完成：~/yomu-ai/stable-diffusion.cpp/build/bin/sd-cli。SD1.5 模型约2GB+ 按需自备，CPU 512x512 出图以分钟计。' \
      || echo '✗ 编译失败，看上方报错。' ;;
  *) echo '已退出。' ;;
esac
EOF_AI
chmod +x "$config_dir/安装AI外层.sh"


cat > "$config_dir/安装酒馆.sh" <<'EOF_TAVERN'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu AI 酒馆 SillyTavern 一键模块：官方 release 分支克隆/更新 + npm 依赖。
# 大陆网络：git 浅克隆重试直连官方仓库，不用不明第三方代理；
# npm 依赖走 npmmirror 注册表（未配置才设置）。只监听本机，不常驻。
# 官方不正式支持 Termux，社区可跑、官方不保证。
set -u
tavern_dir="$HOME/SillyTavern"
echo '🪐🎀 安装 AI 酒馆 SillyTavern（官方 release 分支）……'
avail_kb="$(df -k "$HOME" 2>/dev/null | awk 'NR==2 {print $4}')"
case "$avail_kb" in ''|*[!0-9]*) avail_kb=0 ;; esac
if [ "$avail_kb" -lt 1048576 ]; then
  echo '✗ 可用空间不足 1GB，清出空间后重试。'
  exit 1
fi
if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
  echo '🎀 先安装 nodejs（酒馆需要 Node.js 20+）……'
  timeout -k 10 900 pkg install -y nodejs || { echo '✗ nodejs 安装失败。'; exit 1; }
fi
node_major="$(node -v 2>/dev/null | sed 's/^v//; s/\..*//')"
case "$node_major" in ''|*[!0-9]*) node_major=0 ;; esac
if [ "$node_major" -lt 20 ]; then
  echo "✗ Node.js 版本过低（需要 20+，当前 $(node -v 2>/dev/null)），先 pkg upgrade nodejs。"
  exit 1
fi
if ! grep -q '^registry=' "$HOME/.npmrc" 2>/dev/null; then
  printf 'registry=https://registry.npmmirror.com\n' >> "$HOME/.npmrc"
  echo '🎀 npm 已设置 npmmirror 大陆镜像。'
fi
export GIT_TERMINAL_PROMPT=0
if [ -d "$tavern_dir/.git" ]; then
  echo '🎀 酒馆已存在，更新中（保护 data/ 用户数据）……'
  git -C "$tavern_dir" pull --rebase --autostash \
    || git -C "$tavern_dir" pull --rebase --autostash \
    || { echo '✗ 更新失败（大陆直连 GitHub 可能不通），检查网络/代理后重试。'; exit 1; }
elif [ -e "$tavern_dir" ]; then
  echo '✗ ~/SillyTavern 已存在但不是 git 仓库，未覆盖，手动检查后重试。'
  exit 1
else
  clone_ok=0
  attempt=1
  while [ "$attempt" -le 3 ]; do
    if timeout -k 10 600 git clone --depth=1 -b release https://github.com/SillyTavern/SillyTavern "$tavern_dir"; then
      clone_ok=1
      break
    fi
    rm -rf "$tavern_dir"
    attempt=$((attempt + 1))
    sleep 2
  done
  [ "$clone_ok" -eq 1 ] || { echo '✗ 克隆失败（大陆直连 GitHub 可能不通），检查网络/代理后重试本脚本。'; exit 1; }
fi
if [ ! -f "$tavern_dir/config.yaml" ] && [ -f "$tavern_dir/default/config.yaml" ]; then
  cp "$tavern_dir/default/config.yaml" "$tavern_dir/config.yaml"
  sed -i 's/^listen:.*/listen: false/; s/^port:.*/port: 8000/' "$tavern_dir/config.yaml"
  echo '🎀 安全默认：只监听 127.0.0.1:8000，不开局域网/公网。'
fi
echo '🎀 安装酒馆 npm 依赖（npmmirror）……'
if (cd "$tavern_dir" && timeout -k 10 900 npm install --no-audit --no-fund --fetch-timeout=60000 --fetch-retries=2) \
   || (cd "$tavern_dir" && timeout -k 10 900 npm install --no-audit --no-fund --fetch-timeout=60000 --fetch-retries=2); then
  echo '🎀 AI 酒馆搭建完成。输入「酒馆」启动，浏览器开 http://127.0.0.1:8000'
  echo '🎀 本地模型对接与安全说明：输入「酒馆说明」。'
else
  echo '✗ npm 依赖安装失败，重跑本脚本重试，或进 ~/SillyTavern 手动 npm install 看报错。'
  exit 1
fi
EOF_TAVERN
chmod +x "$config_dir/安装酒馆.sh"

# ===== v5 社区层一键模块与示例配置 =====
mkdir -p "$config_dir/server" "$HOME/.termux/boot"
cat > "$config_dir/server/Caddyfile.example" <<'EOF_CADDY'
# Yōmu Caddy 反代示例：只听本机 18080，反代到酒馆 8000。改 0.0.0.0 前先加认证。
http://127.0.0.1:18080 {
	reverse_proxy 127.0.0.1:8000
}
EOF_CADDY
cat > "$config_dir/server/nginx.conf.example" <<'EOF_NGINX'
# Yōmu Nginx 反代示例：只听本机 18081，反代到酒馆 8000。
worker_processes 1;
pid nginx.pid;
error_log nginx-error.log;
events { worker_connections 256; }
http {
  access_log nginx-access.log;
  client_body_temp_path client_temp;
  proxy_temp_path proxy_temp;
  fastcgi_temp_path fastcgi_temp;
  uwsgi_temp_path uwsgi_temp;
  scgi_temp_path scgi_temp;
  server {
    listen 127.0.0.1:18081;
    location / { proxy_pass http://127.0.0.1:8000; }
  }
}
EOF_NGINX
cat > "$HOME/.termux/boot/yomu-server.sh.disabled" <<'EOF_BOOTSRV'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu 服务器开机自启示例（默认不启用：.disabled 后缀）。
# 启用：同来源装 Termux:Boot 并打开一次，去掉 .disabled 后缀，chmod +x。
# 只拉起 SSH 并记日志，重服务不默认常驻。
termux-wake-lock 2>/dev/null || true
sshd 2>/dev/null || true
printf '%s Yōmu 服务器自启：SSH 已尝试拉起\n' "$(date '+%F %T')" >> "$HOME/.config/yomu-termux/boot.log"
EOF_BOOTSRV
chmod +x "$HOME/.termux/boot/yomu-server.sh.disabled"

cat > "$config_dir/安装我的世界服务器.sh" <<'EOF_MC'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu Minecraft Java 服务器一键模块：Mojang 官方 piston-meta 清单下载 server.jar。
# Java 21 跑 1.21.x；最新 26.x 需 Java 25，Termux 无 openjdk-25 包，默认装 1.21.11。
# 大陆网络：piston-meta/piston-data 为 Mojang 官方源，可能慢或不通，失败记清单。
# EULA 必须用户手动同意，本脚本绝不自动写 eula=true（除非用户亲手输入同意）。
set -u
MC_VERSION="${MC_VERSION:-1.21.11}"
dir="$HOME/minecraft-server"; mkdir -p "$dir"
fail_list="$HOME/.config/yomu-termux/安装失败清单.txt"
record() { printf '失败|模块|我的世界服务器|%s|%s\n' "$1" "$2" >> "$fail_list"; }
command -v java >/dev/null 2>&1 || { echo '⚠ 未装 Java，先 pkg install -y openjdk-21'; record 'openjdk-21 未安装' 'pkg install -y openjdk-21 后重跑本模块'; exit 1; }
echo "⛏ 下载 Minecraft $MC_VERSION 官方 server.jar（piston-meta 清单解析 + SHA-1 校验）……"
manifest="$(curl -fsSL --connect-timeout 10 --max-time 60 --retry 3 https://piston-meta.mojang.com/mc/game/version_manifest_v2.json)" || { echo '✗ piston-meta 清单下载失败（大陆网络可能不通）。'; record 'piston-meta 清单下载失败' '检查网络/代理后重跑本模块'; exit 1; }
version_url="$(printf '%s' "$manifest" | jq -r --arg v "$MC_VERSION" '.versions[] | select(.id==$v) | .url')"
[ -n "$version_url" ] && [ "$version_url" != "null" ] || { echo "✗ 清单里没有版本 $MC_VERSION"; exit 1; }
meta="$(curl -fsSL --connect-timeout 10 --max-time 60 --retry 3 "$version_url")" || { echo '✗ 版本元数据下载失败。'; record '版本元数据下载失败' '检查网络后重跑'; exit 1; }
jar_url="$(printf '%s' "$meta" | jq -r '.downloads.server.url')"
jar_sha1="$(printf '%s' "$meta" | jq -r '.downloads.server.sha1')"
curl -fL --connect-timeout 10 --speed-limit 1024 --speed-time 30 --retry 3 -C - -o "$dir/server.jar" "$jar_url" || { echo '✗ server.jar 下载失败。'; record 'server.jar 下载失败' '检查网络后重跑，支持断点续传'; exit 1; }
echo "$jar_sha1  $dir/server.jar" | sha1sum -c - || { echo '✗ SHA-1 校验失败，文件已损坏，请删后重跑。'; record 'server.jar SHA-1 校验失败' '删除 ~/minecraft-server/server.jar 后重跑'; exit 1; }
if [ ! -f "$dir/eula.txt" ]; then
  echo '📜 Mojang EULA：https://aka.ms/MinecraftEULA'
  printf '阅读并同意请输入「同意」回车（不输入则不启动，脚本不替你同意）：'
  read -r answer
  if [ "$answer" = "同意" ]; then printf 'eula=true\n' > "$dir/eula.txt"; echo '🎀 已记录你的同意。';
  else printf 'eula=false\n' > "$dir/eula.txt"; echo '未同意，已写 eula=false；想玩时手动改 eula.txt。'; fi
fi
echo '🎀 Minecraft 服务器就绪。启动：我的世界服务器 启动（默认内存 2G，MC_MEMORY=3G 可调；局域网 25565）'
EOF_MC
chmod +x "$config_dir/安装我的世界服务器.sh"

cat > "$config_dir/安装编程代理.sh" <<'EOF_AGENT'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu AI 编程代理一键模块：aider 开源默认装；其余需账号/境外网络，只装本体不预置密钥。
# 大陆网络：pip/npm 走已配置大陆镜像装本体；Claude/OpenAI/Google 服务直连通常不可达，
# 需用户自备合规网络环境。opencode/aider 可接本地 Ollama 完全离线。
set -u
mkdir -p "$HOME/.config/yomu-termux/logs"; exec > >(tee -a "$HOME/.config/yomu-termux/logs/$(date +%Y%m%d-%H%M%S)-aider模块.log") 2>&1
fail_list="$HOME/.config/yomu-termux/安装失败清单.txt"

# v8.2.1 aider 双路径根治：PyPI 版 aider-chat 锁 Python >=3.10,<3.13，系统 3.14 直装必失败。
# 路径一（主）：proot Debian 内 uv 指定 Python 3.12 隔离（Debian 现走大陆镜像可装）。
# 路径二（兜底）：Termux 原生 uv（官方 main 源有 uv 包）隔离——但 uv 托管的 CPython 是
# glibc 版、原生 Bionic 跑不了，兜底实际靠 uv 发现的系统解释器；两路都失败透传双路尾行。
_yomu_distro_dest() { printf '%s/var/lib/proot-distro/installed-rootfs/%s' "${PREFIX:-/data/data/com.termux/files/usr}" "$1"; }
_yomu_distro_exec() { # $1=别名 其余=容器内命令；手动解包走 proot 直登，否则 proot-distro login
  local alias_name="$1"; shift
  local dest; dest="$(_yomu_distro_dest "$alias_name")"
  if [ -f "$HOME/.config/yomu-termux/$alias_name-manual-login" ] && [ -d "$dest" ]; then
    HOME=/root proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -b "$HOME:/root/home-termux" -w /root "$@"
  else
    proot-distro login "$alias_name" -- "$@"
  fi
}
_yomu_install_lxc_distro() { # $1=别名 $2=显示名 $3=lxc相对路径 $4=缓存名 $5=关键文件 $6=shell $7=体积提示
  local alias_name="$1" label="$2" lxc_rel="$3" cache_name="$4" key_file="$5" shell_path="$6" hint="$7"
  local log_file; log_file="$(mktemp)"
  local dest; dest="$(_yomu_distro_dest "$alias_name")"
  if [ -e "$dest/$key_file" ]; then
    echo "✓ $label 已安装（关键文件 $key_file 在位），跳过下载。"
    rm -f "$log_file"; return 0
  fi
  local cache='' cache_sha='' src_label='' out=''
  if out="$(_yomu_lxc_fetch "https://mirrors.tuna.tsinghua.edu.cn/lxc-images/images/$lxc_rel" "清华TUNA lxc $label" "$cache_name" "$hint")"; then
    cache="${out%%|*}"; cache_sha="${out##*|}"; src_label='清华TUNA lxc镜像'
  elif out="$(_yomu_lxc_fetch "https://mirrors.nju.edu.cn/lxc-images/images/$lxc_rel" "南大NJU lxc $label" "$cache_name" "$hint")"; then
    cache="${out%%|*}"; cache_sha="${out##*|}"; src_label='南大NJU lxc镜像'
  else
    echo "⚠ 下载阶段：大陆 lxc 镜像均失败，兜底 proot-distro 官方 GitHub 直连 $label（大陆可能不通）……" >&2
    if timeout -k 10 900 proot-distro install "$alias_name" >"$log_file" 2>&1 && [ -e "$dest/$key_file" ]; then
      command cat "$log_file"; rm -f "$log_file"
      echo "✓ $label 已从官方源安装。"
      return 0
    fi
    command cat "$log_file"
    echo "✗ $label 下载阶段全失败（清华/南大 lxc + 官方 GitHub）。报错尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)"
    rm -f "$log_file"; return 1
  fi
  echo "✓ 下载阶段成功（源：$src_label），进入安装阶段（无硬链接解包）……"
  # 先试 proot-distro 本地包注册；其解包若撞硬链接失败，落手动两遍法
  if PD_OVERRIDE_TARBALL_URL="file://$cache" PD_OVERRIDE_TARBALL_SHA256="$cache_sha" PD_OVERRIDE_TARBALL_STRIP_OPT=0 \
       timeout -k 10 600 proot-distro install "$alias_name" >"$log_file" 2>&1 && [ -e "$dest/$key_file" ]; then
    command cat "$log_file"; rm -f "$log_file"
    rm -f "$HOME/.config/yomu-termux/$alias_name-manual-login"
    echo "✓ $label 已从 $src_label 安装（proot-distro 注册）。"
    return 0
  fi
  command cat "$log_file"
  echo "⚠ proot-distro 本地包未成功，手动无硬链接解包兜底（已校验 SHA-256）……"
  if _yomu_extract_rootfs "$cache" "$dest" 0 "$log_file"; then
    rm -f "$dest/etc/resolv.conf"
    printf 'nameserver 223.5.5.5\nnameserver 119.29.29.29\n' > "$dest/etc/resolv.conf"
    mkdir -p "$dest/root" "$dest/tmp"; chmod 1777 "$dest/tmp" 2>/dev/null || true
    # 完整性验证：关键文件 + proot 直登 uname/id
    if [ -e "$dest/bin/sh" ] && [ -e "$dest/$key_file" ] \
       && HOME=/root proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -w /root "$shell_path" -lc 'echo "yomu-distro-ok $(uname -m) $(id -u)"' >>"$log_file" 2>&1 \
       && grep -q 'yomu-distro-ok' "$log_file"; then
      mkdir -p "$HOME/.config/yomu-termux"
      printf 'manual\n' > "$HOME/.config/yomu-termux/$alias_name-manual-login"
      echo "✓ $label 手动解包完成且 proot 直登验证通过（源：$src_label；$(grep 'yomu-distro-ok' "$log_file" | tail -n 1)）。"
      rm -f "$log_file"; return 0
    fi
    echo "✗ $label 解包完成但完整性/直登验证失败（关键文件 $key_file；尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-400)）"
  else
    echo "✗ $label 解包失败（报错尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)）"
  fi
  rm -rf "$dest"; rm -f "$log_file"; return 1
}
install_aider() {
  local log_file; log_file="$(mktemp)"
  local py_minor=99
  command -v python3 >/dev/null 2>&1 && py_minor="$(python3 -c 'import sys;print(sys.version_info[1])' 2>/dev/null || printf 99)"
  if [ "$py_minor" -lt 13 ] 2>/dev/null; then
    if python3 -m pip install --timeout 30 --retries 2 --upgrade aider-chat > "$log_file" 2>&1 \
       || python3 -m pip install --timeout 30 --retries 2 --upgrade -i https://mirrors.ustc.edu.cn/pypi/simple aider-chat > "$log_file" 2>&1; then
      command cat "$log_file"; rm -f "$log_file"; return 0
    fi
    command cat "$log_file"
    echo "✗ aider pip 安装失败（报错尾行：$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)）"
    rm -f "$log_file"; return 1
  fi
  echo "ℹ 系统 Python 3.$py_minor 超出 aider-chat 支持范围（<3.13），三路径隔离安装（Alpine 先行/Debian/原生 uv）……"
  local debian_tail='' native_tail=''
  # 路径一（先行可靠）：Alpine 先行安装，apk python3 为 3.12.x（v3.22 实查 3.12.16）、uv 在 community
  local alpine_tail=''
  if [ -d "$PREFIX/var/lib/proot-distro/installed-rootfs/alpine" ]; then
    echo "✦ 路径一：proot Alpine 内 Python 3.12 + uv 隔离……"
    if _yomu_distro_exec alpine sh -lc '
      set -e
      sed -i "s|https\?://dl-cdn.alpinelinux.org|https://mirrors.tuna.tsinghua.edu.cn|g" /etc/apk/repositories 2>/dev/null || true
      apk --timeout 30 update
      apk --timeout 60 add --no-cache python3 py3-pip uv git curl ca-certificates bash
      python3 -c "import sys; assert sys.version_info[:2] < (3,13), sys.version"
      export UV_DEFAULT_INDEX=https://pypi.tuna.tsinghua.edu.cn/simple
      uv tool install --force --python /usr/bin/python3 aider-chat || UV_DEFAULT_INDEX=https://mirrors.ustc.edu.cn/pypi/simple uv tool install --force --python /usr/bin/python3 aider-chat
      "$HOME/.local/bin/aider" --version
    ' > "$log_file" 2>&1; then
      command cat "$log_file"
      mkdir -p "$HOME/.local/bin"
      printf '%s\n' '#!/data/data/com.termux/files/usr/bin/bash' \
        'dest="${PREFIX:-/data/data/com.termux/files/usr}/var/lib/proot-distro/installed-rootfs/alpine"' \
        'if [ -f "$HOME/.config/yomu-termux/alpine-manual-login" ]; then HOME=/root exec proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -b "$HOME:/root/home-termux" -w /root /root/.local/bin/aider "$@"; fi' \
        'exec proot-distro login alpine -- /root/.local/bin/aider "$@"' > "$HOME/.local/bin/aider"
      chmod +x "$HOME/.local/bin/aider"
      echo "✓ aider 已隔离安装（路径一 Alpine Python 3.12 + uv），命令 aider 可用。"
      rm -f "$log_file"; return 0
    fi
    command cat "$log_file"
    alpine_tail="$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)"
    echo "⚠ 路径一 Alpine 失败（尾行：$alpine_tail），试路径三……"
  else
    alpine_tail='proot Alpine 尚未安装'
    echo "⚠ 路径一跳过：Alpine 未装，试路径三……"
  fi
  # 路径二：Debian + uv Python 3.12
  if [ -d "$PREFIX/var/lib/proot-distro/installed-rootfs/debian" ]; then
    echo "✦ 路径二：proot Debian 内 uv 指定 Python 3.12……"
    if _yomu_distro_exec debian bash -lc '
      set -e
      export DEBIAN_FRONTEND=noninteractive
      apt-get update -qq
      apt-get install -y -qq python3 python3-venv ca-certificates curl git >/dev/null
      [ -x "$HOME/.aider-venv/bin/uv" ] || { python3 -m venv "$HOME/.aider-venv"; "$HOME/.aider-venv/bin/pip" install -q -i https://pypi.tuna.tsinghua.edu.cn/simple uv || "$HOME/.aider-venv/bin/pip" install -q -i https://mirrors.ustc.edu.cn/pypi/simple uv; }
      export UV_DEFAULT_INDEX=https://pypi.tuna.tsinghua.edu.cn/simple
      export UV_PYTHON_INSTALL_MIRROR=https://gh-proxy.com/https://github.com/astral-sh/python-build-standalone/releases/download
      "$HOME/.aider-venv/bin/uv" tool install --force --python 3.12 aider-chat \
        || { unset UV_PYTHON_INSTALL_MIRROR; "$HOME/.aider-venv/bin/uv" tool install --force --python 3.12 aider-chat; }
      "$HOME/.local/bin/aider" --version
    ' > "$log_file" 2>&1; then
      command cat "$log_file"
      mkdir -p "$HOME/.local/bin"
      printf '%s\n' '#!/data/data/com.termux/files/usr/bin/bash' \
        'dest="${PREFIX:-/data/data/com.termux/files/usr}/var/lib/proot-distro/installed-rootfs/debian"' \
        'if [ -f "$HOME/.config/yomu-termux/debian-manual-login" ]; then HOME=/root exec proot --link2symlink -0 -r "$dest" -b /dev -b /proc -b /sys -b "$HOME:/root/home-termux" -w /root /root/.local/bin/aider "$@"; fi' \
        'exec proot-distro login debian -- /root/.local/bin/aider "$@"' > "$HOME/.local/bin/aider"
      chmod +x "$HOME/.local/bin/aider"
      echo "✓ aider 已隔离安装（路径二 Debian + Python 3.12），命令 aider 可用。"
      rm -f "$log_file"; return 0
    fi
    command cat "$log_file"
    debian_tail="$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)"
    echo "⚠ 路径二失败（尾行：$debian_tail），试下一路径……"
  else
    debian_tail='proot Debian 尚未安装'
    echo "⚠ 路径二跳过：Debian 未装，试下一路径……"
  fi
  # 路径三：Termux 原生 uv（官方 main 源）隔离
  echo "✦ 路径三：Termux 原生 uv 隔离……"
  if ! command -v uv >/dev/null 2>&1; then
    timeout -k 10 600 pkg install -y uv > "$log_file" 2>&1 || true
  fi
  if command -v uv >/dev/null 2>&1; then
    if UV_DEFAULT_INDEX=https://pypi.tuna.tsinghua.edu.cn/simple uv tool install --force --python 3.12 aider-chat > "$log_file" 2>&1 \
       && "$HOME/.local/bin/aider" --version >> "$log_file" 2>&1; then
      command cat "$log_file"
      echo "✓ aider 已隔离安装（路径三原生 uv + Python 3.12），命令 aider 可用。"
      rm -f "$log_file"; return 0
    fi
    command cat "$log_file"
    native_tail="$(tail -n 5 "$log_file" | tr '\n|' '  ' | cut -c1-500)"
  else
    native_tail='原生 uv 安装失败'
  fi
  echo "✗ aider 三路径均失败。路径一（Alpine）尾行：$alpine_tail；路径二（Debian）尾行：$debian_tail；路径三（原生 uv）尾行：$native_tail"
  echo "ℹ 说明：uv 托管 CPython 为 glibc 版、Termux 原生 Bionic 跑不了，路径二多半在此折戟；可靠路径是补好 Alpine 后重跑（补回组件已按 Alpine→aider→Debian 顺序）。"
  rm -f "$log_file"; return 1
}

if install_aider; then echo '✓ aider 就绪（aider --model ollama_chat/模型名 可离线用）'; aider_ok=1
else echo '✗ aider 失败（真实报错尾行已落盘 logs/，清单内嵌最后5行）'; aider_ok=0; fi
[ "${1:-}" = '--aider-only' ] && exit $((1 - aider_ok))
echo '🪐🎀 编程代理安装（逐个失败隔离，绝不预置密钥/账号）'
cat <<'说明'
其余代理（本体可装、服务需账号与网络，用户自行决定）：
- opencode（开源，可接本地 Ollama）：npm install -g opencode-ai@latest
- Gemini CLI（开源，Google 服务）：npm install -g @google/gemini-cli@latest
- Codex CLI（开源，OpenAI 服务）：npm install -g @openai/codex@latest
- Claude Code（付费订阅，Anthropic 服务）：Termux 原生二进制为 glibc 版，
  推荐在 proot Debian 内按官方方式安装：进入 Debian 后 curl -fsSL https://claude.ai/install.sh | bash
  （官方安装脚本，大陆直连通常不可达，需自备合规网络环境）
输入编号安装对应本体，q 跳过：
 1 opencode  2 Gemini CLI  3 Codex CLI
说明
printf '请选择：'; read -r choice
case "$choice" in
  1) timeout -k 10 600 npm install -g --fetch-timeout=60000 --fetch-retries=2 opencode-ai@latest || printf '失败|模块|opencode|npm 安装失败|检查 npm 镜像后重跑\n' >> "$fail_list" ;;
  2) timeout -k 10 600 npm install -g --fetch-timeout=60000 --fetch-retries=2 @google/gemini-cli@latest || printf '失败|模块|gemini-cli|npm 安装失败|检查 npm 镜像后重跑\n' >> "$fail_list" ;;
  3) timeout -k 10 600 npm install -g --fetch-timeout=60000 --fetch-retries=2 @openai/codex@latest || printf '失败|模块|codex|npm 安装失败|检查 npm 镜像后重跑\n' >> "$fail_list" ;;
  *) echo '已跳过。' ;;
esac
EOF_AGENT
chmod +x "$config_dir/安装编程代理.sh"

cat > "$config_dir/安装NetHunter.sh" <<'EOF_NH'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu Kali NetHunter 无 root 一键模块：Kali 官方 rootless 路径。
# 官方文档 https://www.kali.org/docs/nethunter/nethunter-rootless/
# 仅限自有设备与已获授权的安全测试。无 root：无 Wi-Fi 注入/HID/蓝牙攻击。
# 体积 GB 量级、耗时 15-30 分钟量级；大陆下载 Kali 镜像可能慢/不通，失败记清单。
set -u
fail_list="$HOME/.config/yomu-termux/安装失败清单.txt"
echo '🛡 Kali NetHunter Rootless（官方路径）'
echo '⚠ 仅限自有/授权测试；与 proot kali 通用发行版不同，这是官方移动渗透环境。'
printf '确认安装请输入「安装」回车：'; read -r answer
[ "$answer" = "安装" ] || { echo '已取消。'; exit 0; }
cd "$HOME" || exit 1
wget --timeout=30 --tries=3 -O install-nethunter-termux https://offs.ec/2MceZWr || { echo '✗ 官方安装脚本下载失败（大陆网络可能不通）。'; printf '失败|模块|NetHunter|官方脚本下载失败|检查网络/代理后重跑安装NetHunter.sh\n' >> "$fail_list"; exit 1; }
echo '官方脚本 SHA-256（自行与 Kali 官方渠道核对）：'; sha256sum install-nethunter-termux
chmod +x install-nethunter-termux
./install-nethunter-termux || { echo '✗ NetHunter 安装失败。'; printf '失败|模块|NetHunter|官方安装器执行失败|查看上方报错后重跑\n' >> "$fail_list"; exit 1; }
echo '🎀 NetHunter 就绪：输入 nethunter 进入，nethunter kex 启动图形桌面（需 KeX 客户端）。'
EOF_NH
chmod +x "$config_dir/安装NetHunter.sh"

cat > "$config_dir/安装DNS去广告.sh" <<'EOF_DNS'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu DNS 去广告模块：AdGuard Home 官方 arm64 二进制，高端口 5353。
# 无 root 绑不了 53（安卓限制），路由器 DHCP 不能下发端口，全屋自动覆盖不可行，
# 除非路由器支持 DNAT 转发 53→手机5353。下载源 GitHub 官方发布，大陆可能不通。
set -u
dir="$HOME/adguardhome"; mkdir -p "$dir"
fail_list="$HOME/.config/yomu-termux/安装失败清单.txt"
if [ ! -x "$dir/AdGuardHome" ]; then
  echo '🪐 下载 AdGuard Home 官方 linux_arm64 发布包……'
  url="$(curl -fsSL --connect-timeout 10 --max-time 60 --retry 3 https://api.github.com/repos/AdguardTeam/AdGuardHome/releases/latest | jq -r '.assets[] | select(.name|test("linux_arm64.tar.gz$")) | .browser_download_url' | head -n1)"
  if [ -z "$url" ] || [ "$url" = "null" ] || ! curl -fL --connect-timeout 10 --speed-limit 1024 --speed-time 30 --max-time 600 --retry 3 -o /tmp/adguardhome.tar.gz "$url"; then
    echo '✗ AdGuard Home 下载失败（GitHub 大陆直连可能不通）。'
    printf '失败|模块|DNS去广告|AdGuard Home 官方包下载失败|检查网络/代理后重跑安装DNS去广告.sh\n' >> "$fail_list"; exit 1
  fi
  tar -xzf /tmp/adguardhome.tar.gz -C "$HOME" && mv "$HOME/AdGuardHome"/* "$dir"/ 2>/dev/null || true
  chmod +x "$dir/AdGuardHome" 2>/dev/null || true
fi
[ -x "$dir/AdGuardHome" ] || { echo '✗ AdGuardHome 二进制不存在，解压失败。'; exit 1; }
echo '🎀 启动 AdGuard Home：管理页 http://127.0.0.1:3000 首次向导里 DNS 端口填 5353（不要填 53，无 root 绑不了）。'
echo '   设备 DNS 指向 手机IP:5353（支持自定义端口的设备）；路由器全屋覆盖需 DNAT 转发，见「DNS去广告」说明。'
echo '   Ctrl+C 停止。默认不常驻、不暴露公网。'
exec "$dir/AdGuardHome" -w "$dir"
EOF_DNS
chmod +x "$config_dir/安装DNS去广告.sh"

cat > "$config_dir/安装机器人脚手架.sh" <<'EOF_BOT'
#!/data/data/com.termux/files/usr/bin/bash
# Yōmu 机器人脚手架生成器：原创骨架，token 用户自填环境变量，绝不预置。
# Telegram/Discord 官方 API 大陆直连通常不可达，需自备合规网络环境。
set -u
dir="$HOME/yomu-bots"; mkdir -p "$dir"
cat > "$dir/telegram_bot.py" <<'PY'
# Yōmu Telegram 机器人骨架：export TELEGRAM_BOT_TOKEN=你的token 后运行
import os, json, urllib.request, time
TOKEN = os.environ.get("TELEGRAM_BOT_TOKEN", "")
assert TOKEN, "请先 export TELEGRAM_BOT_TOKEN=你的token（向 @BotFather 申请）"
offset = 0
while True:
    url = f"https://api.telegram.org/bot{TOKEN}/getUpdates?timeout=30&offset={offset}"
    with urllib.request.urlopen(url, timeout=40) as r:
        data = json.load(r)
    for upd in data.get("result", []):
        offset = upd["update_id"] + 1
        msg = upd.get("message", {})
        chat = msg.get("chat", {}).get("id")
        text = msg.get("text", "")
        if chat:
            reply = f"🪐 星云终端收到：{text}"
            req = urllib.request.Request(
                f"https://api.telegram.org/bot{TOKEN}/sendMessage",
                data=json.dumps({"chat_id": chat, "text": reply}).encode(),
                headers={"Content-Type": "application/json"})
            urllib.request.urlopen(req, timeout=20)
    time.sleep(1)
PY
cat > "$dir/discord_bot.py" <<'PY'
# Yōmu Discord 机器人骨架：pip install discord.py 后 export DISCORD_BOT_TOKEN=你的token 运行
import os
import discord
TOKEN = os.environ.get("DISCORD_BOT_TOKEN", "")
assert TOKEN, "请先 export DISCORD_BOT_TOKEN=你的token（Discord 开发者后台申请）"
intents = discord.Intents.default(); intents.message_content = True
client = discord.Client(intents=intents)
@client.event
async def on_message(message):
    if message.author == client.user: return
    if message.content.startswith("!星云"):
        await message.channel.send("🪐🎀 星球是秩序，星云是浪漫，克苏鲁是深渊。")
client.run(TOKEN)
PY
cat > "$dir/rss_push.py" <<'PY'
# Yōmu RSS 推送骨架：抓取 RSS 标题打印/通知，配合 cronie 定时跑
import urllib.request, xml.etree.ElementTree as ET, subprocess, sys
FEEDS = ["https://example.com/feed.xml"]  # 改成你自己的订阅源
for feed in FEEDS:
    try:
        raw = urllib.request.urlopen(feed, timeout=20).read()
        root = ET.fromstring(raw)
        for item in root.iter("item"):
            title = item.findtext("title", "")
            print(title)
            subprocess.run(["termux-notification", "-t", "Yōmu RSS", "-c", title], check=False)
            break
    except Exception as e:
        print(f"抓取失败 {feed}: {e}", file=sys.stderr)
PY
cat > "$dir/price_watch.py" <<'PY'
# Yōmu 价格监控骨架：抓页面找价格数字，低于阈值通知（目标站规则自负，勿高频请求）
import re, urllib.request, subprocess, sys
URL = "https://example.com/product"  # 改成你要盯的页面
THRESHOLD = 100.0
html = urllib.request.urlopen(URL, timeout=20).read().decode("utf-8", "ignore")
m = re.search(r"[¥￥]\s*([0-9]+(?:\.[0-9]+)?)", html)
if not m:
    print("没找到价格，可能页面结构变了"); sys.exit(1)
price = float(m.group(1)); print(f"当前价 {price}")
if price <= THRESHOLD:
    subprocess.run(["termux-notification", "-t", "Yōmu 价格监控", "-c", f"降到 {price} 了"], check=False)
PY
echo "🎀 机器人脚手架已生成到 $dir（telegram_bot.py / discord_bot.py / rss_push.py / price_watch.py）"
echo '   token 全部自填环境变量；定时跑：crontab -e 加一行 0 9 * * * python3 ~/yomu-bots/rss_push.py'
EOF_BOT
chmod +x "$config_dir/安装机器人脚手架.sh"
ok_msg "v5 社区层模块已写入：服务器示例/自启示例(默认禁用)/我的世界/编程代理/NetHunter/DNS去广告/机器人脚手架"

ok_msg "图形外层/Debian/TUR/桌面全家桶/虚拟化/多发行版/AI外层/酒馆一键模块、补回组件脚本、Root 层可选模块已写入"

cat > "$config_dir/README-上限版.md" <<'EOF_README'
# Yōmu Termux 刚需体检版 v8.2 说明

星球是秩序，星云是浪漫，克苏鲁是深渊。
五条死线：适配中国大陆网络、仪式感拉满、最大上限、能升级的全部升级到最新最前沿、
OTA 持续更新。
v4 完整包含 v1/v2/v3，并经全层审计补全：TUR 社区层、桌面全家桶、proot 多发行版、
虚拟化与 Wine、安卓开发、自托管服务、模拟器、硬件 API、自动化。
包名经 termux-packages 官方 main/x11/root 列表、TUR 仓库列表、proot-distro 列表逐项核实；
查不到的不写进安装器，列在物理天花板外。

## 文件与版本
- `yomu-termux-install.sh`：深渊真彩版 v8.3.0 主安装器（完整包含 v8.2.4，版本 8.3.0）
- `yomu-termux-仪式感安装.sh`：v8.2 中文名副本，内容与主文件一致
- `ota-manifest.json`：当前版本 OTA manifest（已发布到 GitHub 公开分发仓 YaoMeng2333/yomu-termux-updates）
- `ota-manifest.template.json`：OTA manifest 模板
- `yomu-termux-install-v3.sh` / `-v2.sh` / `-v1.sh`：旧版原版保留副本
- `README-上限版.md`：本说明（安装器也会写入手机 `~/.config/yomu-termux/`）

## v8.3.0 深渊真彩版（首页仪式再攻上限）
- 主视觉真彩化：第一方原创程序化生成图（蓝紫粉星云、星球光晕与星环、蝴蝶结、
  巨眼、触手边缘）base64 内嵌安装器，安装时解码到 ~/.config/yomu-termux/art/，
  chafa 半块真彩渲染，占屏上半，宽度自适应竖屏不破版，渲染缓存于
  ~/.cache/yomu-termux/，缓存命中启动零渲染。
- 动态仪式：开场星云汇聚、巨眼睁开四帧真彩动画约 0.9 秒，任意键跳过，
  YOMU_HOME_ANIM=0 可关；字标渐变流光按秒轮换；今日守护带五神真彩小图按日轮换。
  动画结束画面静止不闪不跳，输入不受影响。
- 降级：chafa/图片不可用、窄屏、非 tty 自动回退原线框字符画；系统卡真实数据
  （v8.2.4 多路解析）与全部既有修复零回归。

## v8.2.4 硬链接根治版（Debian/Alpine/aider 真机根治）
- 真机根因：安卓文件系统不许硬链接，tar 解包 Debian rootfs 撞
  「Cannot hard link to './usr/bin/perl': Permission denied」整包失败；
  Alpine 此前单靠 proot-distro 官方 GitHub 下载未装上，aider 三路径连带全灭。
- 解包两遍法：先列出硬链接成员并排除解包，再逐个复制成独立副本（内容一致、
  inode 独立；实测 --hard-dereference 解包仍建硬链接，故不单靠它）；设备节点
  跳过、目录权限延迟恢复、符号链接保留，proot --link2symlink 解包兜底。
- Debian/Alpine 共用大陆 lxc 镜像下载+SHA256SUMS 校验+无硬链接解包+proot
  直登逻辑：Alpine 3.22 arm64（清华/南大 lxc，约 3.6MB）与 Debian trixie
  arm64（约 90MB）；完整性验证关键文件（Alpine /sbin/apk、Debian
  /usr/bin/perl 与 /bin/sh）+ 直登 uname/id，失败尾行内嵌清单。
- 首页数据根治（真机样本）：储存 df -P 单行+折行/人类格式多路解析不再假 0；
  电池 sysfs 多路径+Termux:API+dumpsys 兜底；局域网 ip/ifconfig/hostname 多路
  取私网；运行时间 /proc/uptime+/proc/stat btime 兜底；今日守护文案完整不截断。
- 安装顺序：Alpine 先行，成功后 aider 立即走 Alpine Python 3.12+uv 落地，
  Debian 随后；补回组件同序（Alpine→aider→Debian→其余），任一发行版成功
  aider 即有路。入口「Alpine」「Debian」与 aider 包装感知手动直登标记。

## v8.2.3 待机安稳版（真机跳闪根治）
- 根因清单：星云时钟每秒整屏清屏重画+星点漂移生灭+流星+秒级日期行；默认轮换含
  cmatrix/星雨/管道/水族馆/盆景/彩虹猫/好莱坞等高闪场景；黑屏呼吸/棋盘刷新/
  系统亮度压低的可见跳变；旧 standby.conf 迁移只命中精确旧值；zsh 循环内重复
  local 声明把变量值每秒打印到画面。
- 修复：星云时钟与仪表盘增量重绘（首帧清屏一次，之后只写变化行，星点静态低亮、
  时钟分钟级、铭文 5 分钟轮换）；默认轮换只留星云时钟/时钟/大字时钟/仪表盘，
  高闪场景手动单选仍可用；安稳模式 calm 默认开，黑屏呼吸/棋盘刷新/亮度跳变关、
  位移≥60 秒、轮换≥600 秒、封顶≥10 分钟，运行时生效下限+安装迁移双保险，
  「待机设置 显示」即生效值；光标隐藏与备用屏保持。
- 量化模拟：pty 采样星云时钟 8 秒，首帧后输出 0 字节、整屏清屏仅首帧 1 次。
- 剩余两失败集中修（本地待统一发布）：失败清单内嵌真实尾行 5 行+退出码+日志路径，
  补回/模块全程 tee 到 ~/.config/yomu-termux/logs/，新增「导出诊断」打包脱敏日志；
  Debian 补 PD_OVERRIDE_TARBALL_SHA256（新版 proot-distro 缺失会 unbound variable）、
  gh-proxy 加速官方 rootfs 源、下载/安装分阶段报错、手动解包跳设备节点+proot 直登
  验证与「Debian」直登包装；aider 新增 Alpine 路径（apk python3 3.12.x+community uv）
  为可靠第二路径，三路径任一成功即成、失败透传三路尾行。

## v8.0.1 修复（真机反馈）
- 待机降噪：防烧屏改为整屏同步小步位移（每 60 秒挪 1 格，dx ±2/dy ±1）、
  场景慢轮换（5 分钟）、占空比长周期降亮不消隐、字号布局固定居中；
  两次位移之间布局完全静止，星云漂移/流星/时钟呼吸保留。旧默认配置自动迁移。
- 补回根治：单包补回自动换源轮换（清华/中科大/北外/官方）；Debian rootfs
  断点续传多源+SHA-256 校验+手动解包兜底；aider 因 PyPI 版要求 Python<3.13，
  系统 Python 3.14 改走 proot Debian + uv 指定 Python 3.12 隔离安装。
- 失败清单透传真实报错尾行，不再只有笼统原因。

## v8.2.2 选源熔断版（真机卡死修复）
- 根因：测速只测连通延迟，选中镜像后 pkg update 拉索引无超时、输出被静默重定向，
  镜像索引同步异常/连接挂起时无限等待且画面静止，像死机。
- 选源全链路熔断：测速改测 Packages.gz 索引实际拉取（Range 首 1KB，要求 200/206
  且有字节）；尝试每个源时心跳守护显示已等时长，90 秒超时自动换下一候选源，
  全部失败才回退官方并中文说明。
- apt 持久超时配置（apt.conf.d/99-yomu-timeout：连接/读取 15 秒、重试 1 次），
  安装器/补回/全面升级/一键模块所有 apt 调用统一生效。
- 所有长耗时网络步骤心跳+熔断：预检全量升级、包组/单包安装、补回换源、Debian
  下载（低速判死）、酒馆 git/npm、Zsh 插件、aider、OTA/模型下载、网络诊断；
  git 全局低速熔断（<1KB/s 持续 30 秒判死）。画面绝不静止挂死，卡住会中文提示
  在等什么、已等多久、超时后自动动作。

## v8.2.1 三顽固根治版（dnsmasq / Debian / aider）
- dnsmasq 只在 root-repo 不在主源（换镜像永远 Unable to locate）：安装/补回自动启用 root-repo 并指向当前镜像 root 源；无 root 只能绑高端口（如 5353）转发，53/DHCP 需 root，去广告主力仍是 AdGuard 5353。
- Debian rootfs 改走大陆 lxc-images 镜像（清华 TUNA 主、南大 NJU 备，SHA256SUMS 校验，约 90MB），官方 GitHub 兜底；proot-distro 官方无 rootfs 镜像、大陆直连 GitHub 是旧失败根因。
- aider 双路径：Debian 内 uv Python 3.12 为主，Termux 原生 uv（官方 main 源）兜底，两路失败透传双路尾行；uv 托管 CPython 是 glibc 版、原生 Bionic 跑不了已诚实标注。
- 失败清单去嵌套套娃，单层原因+真实尾行+下一步。

## v8.2.0 刚需体检版（社区刚需共识补齐 + 底层核查）
- 「刚需体检」一键全检：存储权限/保活/备份/SSH/剪贴板/通知/tmux/空间/软件源/
  OTA/API 权限逐项/Boot/Widget/附加应用，每项 ✓/⚠/✗ + 修复命令；安卓不开放
  自动检测的（电池白名单、API 授权）诚实标 ⚠ 并给逐步引导，绝不假装已授权。
- 新增：存储授权、后台保活（唤醒锁开关+电池白名单+phantom process killer
  中文说明与 ADB 原文，不自动执行）、完整备份/完整恢复（PREFIX+HOME 分开、
  空间预检、双重确认）、SSH体检/密钥登录设置（权限自动修复、ed25519 引导、
  连接模板与心跳配置）、接收文件/分享文件/打开文件（scp/rsync 模板）、
  孤儿包清理（预览确认）、空间监控、故障自救（安全模式/脱敏日志导出/
  termux-reset 警告不自动执行）、安全体检、刚需菜单。英文/拼音兜底、仪式
  菜单/上限菜单/中文帮助/Widget 同步。无大体积新增默认下载。
- 底层核查修复：安装器并发锁防双开（死锁自动回收）、INT/TERM 信号陷阱
  （杀仪式后台进程、恢复终端、清临时文件、释放锁）、临时文件注册清理
  （含此前不清理的镜像测速临时文件）、.zshrc 写后语法校验失败自动回滚、
  OTA 下载先落 .part 原子改名 + 执行前 bash -n、日志轮转与备份轮转
  （配置备份留 5 份/OTA 备份留 3 份）、配置与备份目录权限 700。

## v8.1.0 深渊仪式版（全程仪式）
- 安装全程仪式：开场原创动画（星云汇聚、星球升起、蝴蝶结徽记、五邪神剪影依次
  浮现、巨眼缓缓睁开、铭文「万物归一，一即万物」逐字显现、中文仪式序言，任意键
  跳过）；安装中每阶段 toilet 渐变标题、星轨进度、触手/巨眼/守护神并行动画、低语
  中文文案；终幕五神环绕、巨眼闭合、星云爆发。全部第一方原创字符画，零拷贝原作图。
- 刚需仪表常驻：安装进度百分比（按真实阶段/包组计数）、设备剩余储存实时显示
  （每阶段刷新、不足中文警告）、已用时/预计剩余、当前源与守护神；特效不遮挡失败警告，
  完整日志与英文原始报错尾行照常透传并配简体中文解释。
- 日常仪式升级：「五神图鉴」「巨眼窥视」原创动画命令，「深渊」升级五神轮换+巨眼；
  仪式菜单/中文帮助/Widget 同步。待机默认安稳不跳动（v8.0.1 降噪保留），强特效只在
  用户主动触发时出现，绝不影响正常操作。
- 中文化拉满：安装器阶段/进度/警告/错误解释全部简体中文；无大体积新增默认下载。

## 原地升级、失败清单与补回
- v8 可直接覆盖 v1/v2/v3/v4/v5/v6/v7 运行：先完整备份当前配置，
  不用卸载、不用先恢复；重复运行幂等。
- 失败/跳过逐项记录到 ~/.config/yomu-termux/安装失败清单.txt，存储守卫跳过也记录。
- 补回：输入「补回组件」或 yomu-repair（自动先启用 x11-repo/tur-repo 再重试）；
  「查看失败清单」或 yomu-failures 查看。
- 回滚：~/.config/yomu-termux/恢复旧配置.sh，恢复安装前配置并切回 Bash，不卸载已装包。

## 死线一：中国大陆网络适配
- 官方 main/x11/root 源：自动探测官方主站与大陆镜像（清华/北外/中科大/华科/南大/
  重邮/上海交大/阿里云等），测索引实际拉取选最快可达写入；每源 90 秒超时熔断
  自动换源，全部失败才报错记录（v8.2.2）。
- TUR 社区源（tur.kcubeterm.com）无已知大陆镜像：失败隔离、逐个跳过、记入清单，
  主体不依赖它装完；「安装TUR层」模块可重试。TUR 是社区预编译包、非 Termux 官方包，
  有 GPG 签名防传输篡改，但供应链信任低于官方源，只装白名单包。
- proot 各发行版：内部源切清华 TUNA 对应镜像（Debian/Ubuntu-ports/ArchLinuxARM/
  Alpine/Void 等），rootfs 下载失败记录并可重跑模块；proot-distro v4 别名与 v5 镜像名自动回退。
- pip/npm/Go 注册表仅未配置时设大陆镜像；GitHub 下载（字体/Zsh 插件）带重试与清单；
  尊重已有代理环境，不覆盖、不打印凭据；「网络诊断」一屏看源/延迟/DNS/更新结果。

## 死线二：仪式感拉满
- 简体中文、Maple Mono NF CN、蓝紫星云配色、toilet 渐变横幅、中文系统卡、双行蝴蝶结
  提示符、深渊/星雨/水族馆动画（命令触发、Ctrl+C 可中断）全部保留不降级。
- v8.2.3 首页仪式上限：启动全屏原创星云主视觉（星云环星球/蝴蝶结/巨眼半睁）、
  YŌMU 方块渐变大字标、铭文标语、时段中文问候、五神每日轮换守护、星轨边框；
  单栏紧凑中文系统卡（真实剩余储存、局域网一条、长值截断），竖屏/横屏/tmux
  按列宽分档绝不折行；底部快捷命令行、失败未清与 OTA 新版提醒；巨眼一眨
  短促开场可关（YOMU_HOME_ANIM=0）。「星云/首页/系统信息」随时重看。
- 新增层全部接中文入口：上限菜单/上限地图/桌面菜单/发行版菜单/服务菜单/模拟器菜单/
  硬件菜单/游戏菜单/仪式菜单，英文与拼音兜底齐全，中文帮助同步更新。
- Widget 快捷脚本同步新增：上限菜单、游戏菜单、网络诊断、补回组件、酒馆。
- 桌面与发行版启动有中文星云仪式提示；装了找不到入口视为未完成。

## 死线三：最大上限地图（四分类）
### 已落地默认层（分组失败隔离 + 存储分档）
- 字符网格层：中文仪式终端、TUI 工作台、终端游戏、浏览器/RSS/邮件/日历/任务、媒体。
- 开发层：多 Shell/编辑器、clang/cmake/gdb 工具链、多语言（中型≥2GB、重型≥4GB）、
  安卓开发 android-tools/aapt/aapt2/apksigner/dx/d8（≥2GB）+ ndk-sysroot（≥4GB）。
- 本地 AI：ollama/llama-cpp/onnxruntime/aichat/tgpt/espeak，只装引擎不下模型。
  模型走大陆路径：「下载模型」选档（Qwen2.5 0.5B 约491MB/1.5B 约1.12GB/3B 约2.10GB，
  Q4_K_M），hf-mirror.com 优先、ModelScope 备选、HuggingFace 兜底，aria2 多线程
  断点续传、curl 续传兜底，确切字节数+SHA-256 校验，失败记清单可续传；
  「本地AI对话」llama.cpp 加载 GGUF 离线推理，「查看模型」看已下模型，
  「模型导入Ollama」用 Modelfile 导入绕过 ollama 境外 registry（大陆直连成功率极低，
  「Ollama拉取」仅备选）。HF_ENDPOINT 默认设为 https://hf-mirror.com（已配置不覆盖）。
- AI 酒馆 SillyTavern：官方 release 分支默认搭建到 ~/SillyTavern（git 浅克隆重试直连
  官方仓库、npm 依赖走 npmmirror，失败隔离记清单，「安装酒馆」模块可重试），不常驻。
  「酒馆」启动（wake-lock 防杀），浏览器开 http://127.0.0.1:8000，Ctrl+C 停止；
  「酒馆更新」保护 data/，「酒馆备份」备份 data+config.yaml，「酒馆说明」看对接方法。
  本地对接：酒馆选 Ollama 后端连 http://127.0.0.1:11434（先「下载模型」+
  「模型导入Ollama」+ ollama serve），或 llama.cpp 后端连 llama-server 的
  OpenAI 兼容端口；云端 API 密钥用户在界面自填，不预置任何密钥/角色卡/内容。
  安全默认只监听 127.0.0.1，不开局域网/公网、不做端口转发；远程访问改 config.yaml
  的 listen 并配白名单/密码，风险自负，绝不要把 8000 映射到公网。
  官方口径：SillyTavern 官方不正式支持 Termux，社区可跑、官方不保证。
- 自托管：nginx/apache2/caddy/gitea/gogs/kubo(IPFS)/tor/samba/bftpd/unfs3(NFS)（≥2GB）、
  jellyfin-server（≥4GB），加已有 syncthing/cloudflared/openssh；服务默认不自启。
- 虚拟化：QEMU 整机+用户态引擎 qemu-system-x86-64-headless/qemu-user-x86-64 等（≥4GB，不下系统镜像）。
- 自动化：cronie/termux-services/runit；硬件：libusb + Termux:API 全量入口（硬件菜单）。
- 图形层：x11-repo + XFCE + VNC + termux-gui-package；桌面全家桶 lxqt/mate/cinnamon/
  fluxbox/openbox/i3/sway + dosbox/code-oss（≥6GB）；plasma/wine-stable+hangover(WoW64)/
  qemu-system-x86-64（≥8GB）；mesa/virglrenderer/pipewire（音频仍以 pulseaudio 为准）。
- TUR 社区层（≥4GB，失败隔离）：ppsspp/scummvm/retroarch/mesa-zink/
  virglrenderer-android/winetricks/boxedwine/code-server/python-polars。
- 发行版：proot Debian 简体中文 + Alpine 默认装；其余走一键模块。

### 一键模块层（超重型，写明体积，不假装已装）
- 安装桌面全家桶.sh：全部桌面约 2–5GB。原生无完整 GNOME/LXDE（x11 源无元包），
  要它们走 proot Debian；Sway 是 Wayland 实验项，未真机验证。
- 安装发行版.sh <名>：ubuntu/archlinux/fedora/opensuse/void/manjaro/artix/deepin/
  pardus/rockylinux/kali，自动简体中文+清华镜像。体积：Alpine 约10MB、
  Ubuntu/Debian 约100MB、Fedora 约230MB、Kali GB 量级；装桌面再加 0.5–3GB。
  Kali 不在 proot-distro 官方别名表，只手动装。钉 Ubuntu 24.04/Debian 12 桌面兼容。
- 安装虚拟化层.sh：QEMU 图形版 + Wine。无 root 无 KVM，x86 全模拟很慢；
  Winlator 是独立安卓应用，不在 Termux 内。box86/box64 官方与 TUR 均未核实到，不装。
- 安装TUR层.sh / 安装图形外层.sh / 安装Debian简体中文.sh：见上。
- 安装Root层.sh：btop/tcpdump/tshark 在 root-packages，默认不启用 root-repo；
  非 root 抓包被 SELinux 拦截，只能离线读 pcap，不假装能抓包。

### 待确认附加应用（脚本不能替装 APK 本体）
- 应用源 F-Droid，附加应用必须同来源同签名，不要混源、不要下不明 APK。
- 已确认在机：Termux:API、Termux:Float、Termux:Tasker、Termux:Widget。
- 待确认：Termux:Boot、Termux:Styling、Termux:GUI、Termux:X11。

### 物理天花板外（证据与未装清单）
- 原生终端字符网格：无 WebGPU/真 3D/背景图层，GUI/X11/proot 是图形外层。
- 无 root：Docker daemon/systemd/内核模块/CUDA/真 GPU 直通不可用（root 源有
  dockerd/lxc 包但非 root 跑不起来）；proot 是 ptrace 模拟，性能与兼容有限，
  无真 systemd、无 namespaces（新版桌面 bwrap 问题即源于此）。
- 未核实到不装：bottom/lolcat/asciiquarium/whisper-cpp/stable-diffusion-cpp/
  piper-tts/rtl-sdr/vaultwarden/nextcloud 服务端/box86/box64/qemu-user 系列/
  dolphin-emu（x11 只有 dolphin 文件管理器）/GNOME 与 LXDE 原生元包。
  语音识别与生图只给引擎路径说明，不假装已装。
- 模型/ROM/系统镜像/游戏不默认下载；Termux 本体菜单与部分报错仍可能英文；
  中文输入靠安卓输入法，英文/拼音兜底齐全。

预计占用（估算，未真机实测）：v8 全装合计约 10–21GB；中型档≥2GB、重型档≥4GB、
桌面全家桶≥6GB、Plasma/Wine≥8GB，不足自动跳过记入清单，清空间后「补回组件」。

常用命令：「OTA更新」ota-update、「OTA检查」ota-check、「OTA设置」ota-settings、
「全面升级」yomu-upgrade、「检查更新」yomu-check-updates、「版本报告」yomu-versions、
「上限菜单」yomu-ceiling、「上限地图」yomu-map、「中文帮助」yomu-help、
「补回组件」yomu-repair、「网络诊断」yomu-net、「酒馆」tavern/jiuguan。


## v8 OTA 持续更新层（星云终端本体在线升级）
- 与「全面升级」区分：全面升级升软件包/插件/酒馆到最新，OTA 升星云终端安装器
  本身；两者互不替代，OTA 完成后建议紧接着跑「全面升级」对齐软件包同一代。
- 版本体系：安装器内嵌语义化版本（v8.0.1）+ 构建日期，安装后写入
  ~/.config/yomu-termux/version.txt；OTA 配置在 ota.conf（渠道 stable/beta、
  更新源 manifest_url、自动检查开关、检查间隔），升级保留用户配置只补缺键。
- 命令：「OTA更新」ota-update 检查→显示双语更新日志→用户确认→下载→
  SHA-256 校验→备份旧安装器与配置到 ota-backup/时间戳→运行新版原地升级，
  失败打印回滚命令；「OTA检查」ota-check 只查不装；「OTA设置」ota-settings
  改源/渠道/自动检查/间隔。菜单/帮助/Widget 同步入口。
- 安全：只允许 HTTPS 源与下载地址；manifest 字段完整性校验（version/url/
  sha256/size/changelog_zh/changelog_en/min_version/published_at，缺失拒绝）；
  下载大小+SHA-256 双校验，不符拒绝执行并删除坏文件；禁止降级
  （OTA更新 --force 需输入「确认降级」二次确认）；当前版低于 min_version
  拒绝直升、提示手动完整安装一次；不预置任何 token/密钥。
- 自动检查：默认开启，每日至多一次后台检查，只提示有新版、绝不自动安装；
  失败静默不打扰启动（提示经 ota-notice.txt 下次启动瞬间显示），可关。
- 发布状态：OTA 源已发布到 GitHub 公开分发仓 YaoMeng2333/yomu-termux-updates
  （只放安装器、manifest 与双语 README，无密钥/私人信息），manifest_url 默认
  https://raw.githubusercontent.com/YaoMeng2333/yomu-termux-updates/main/ota-manifest.json，
  装完即可「OTA检查/OTA更新」，无需手动填源。大陆网络 raw.githubusercontent.com
  时通时断，客户端已有重试与失败隔离，也可用「OTA设置」改自填源兜底。
- 发布流程（发布侧）：① 把新版 yomu-termux-install.sh 上传到持久 HTTPS 托管
  （大陆可达优先）；② 更新 ota-manifest.json 的 version、url、sha256
  （sha256sum 计算）、size（字节数）、changelog_zh + changelog_en 双语更新
  日志（与播放器 OTA 一致：中文+英文）、min_version、published_at；
  ③ 把 manifest 推到分发仓 main 固定地址；④ 用户端默认源已内置，
  「OTA更新」或每日自动检查提示即可持续更新（自填源用户用「OTA设置」改）。
  模板见 ota-manifest.template.json。

## v7 最新前沿层（全部升级到最新，根治真机首跑失败）
- 真机教训：V2 慢源装旧代库 + V6 快镜像拉新包，ffmpeg postinst 试运行本体时
  动态库代差报 CANNOT LINK EXECUTABLE，cmus/mpd/mpv 连带未配置，核心组整停。
- 预检修复：装任何新包之前先全量升级——pkg update → pkg upgrade（非交互，
  conffile 冲突默认保留现有配置 force-confold+force-confdef）→ dpkg --configure -a
  → apt-get --fix-broken，两轮直至待升级 0 个；预检失败只记清单不整停。
- 真失败隔离：分组整组装最新版，整组失败逐包重试定位坏包，坏包隔离跳过、
  其余继续、配置照常写入；ffmpeg/atuin 类链接/postinst 失败自动触发全量
  升级后重试一次，依赖连带在源头修复后自动重配。核心组不再整停。
- 全面最新：全部 pkg 包装源最新版（启用 X11/TUR 源后再次全量对齐）；Zsh 插件
  git pull；Maple 字体核对 GitHub 最新 release 并记录版本，下载失败保留旧字体；
  酒馆已装则 pull release 最新（保护 data/）+ 依赖按 lockfile；aider 每次 pip
  升级到最新，已装 npm 全局代理升 @latest；proot Debian apt / Alpine apk 全量升级。
- 新命令：「全面升级」yomu-upgrade 一键全量升级+版本报告；「检查更新」
  yomu-check-updates 只检查待升级（包/pip/npm/酒馆/插件）；「版本报告」
  yomu-versions 看当前版本与待升级数。菜单/帮助/Widget 同步入口，
  安装结束自动打印版本报告。
- 版本治理诚实标注：升到最新的是源内最新同一代；npm 随 nodejs 同代不单独
  跨代；Minecraft 停 1.21.11+Java21（最新版需 Java25，Termux 无包）；酒馆需
  Node20+、依赖按其 lockfile 最新兼容版；本地模型不自动换代（Qwen2.5 GGUF
  目录，用户选档）；升级失败逐项记失败清单，「补回组件」先全量升级再逐个补。

## v5 社区上限层（社区玩法全都要）
- 旧手机服务器：服务器菜单/SSH启动(8022,密钥引导)/服务状态总览/发布静态站/反代示例/
  电池守护/开机自启示例(~/.termux/boot/*.disabled 默认不启用,需同源 Termux:Boot)。
  默认只听本机/局域网，绝不默认暴露公网，绝不预置密码/密钥。
- Minecraft 服务器：我的世界服务器 安装/启动/备份；Mojang 官方 piston-meta 下载+SHA-1 校验；
  Java 21 跑 1.21.11（最新 26.x 需 Java 25，Termux 无包，受限诚实标注）；
  EULA 必须用户手动同意；默认局域网 25565，异地联机只提 Tailscale 类组网概念。
- AI 编程代理：aider 开源默认尝试（pip 大陆镜像，失败记清单）；opencode/Gemini CLI/
  Codex CLI/Claude Code 走安装编程代理模块，绝不预置密钥；云端服务大陆直连通常不可达，
  需自备合规网络环境；aider/opencode 可接本地 Ollama 离线。
- Kali NetHunter：官方 rootless 路径一键模块，不默认全装；仅限自有/已授权测试；
  无 root 无 Wi-Fi 注入/HID；与 proot kali 通用发行版是两回事。
- DNS 去广告：无 root 绑不了 53 端口（安卓限制），AdGuard Home 官方 arm64 跑 5353；
  路由器 DHCP 不能下发端口，全屋自动覆盖无 root 不可行，除非路由器 DNAT 转发。
- 机器人：机器人菜单+原创脚手架（Telegram/Discord/RSS/价格监控），token 自填；
  Telegram/Discord API 大陆直连通常不可达。
- NAS/媒体：AList/文件分享/下载机(aria2 RPC 只听本机)；Immich 依赖 Docker 式编排，
  无 root 不可行默认层，替代 Syncthing+Jellyfin+AList。
- 硬核小众：bitcoin/boinc 官方源有包已装入口（不默认跑，耗电发热/链数据巨大警告）；
  IPFS/Tor 状态入口；RTL-SDR/ADS-B 官方源未核实到包，需安卓驱动应用+USB 硬件自备。

## v6 星云待机层（挂机仪式屏，防烧屏最高优先级）
- 「待机」/standby/daiji 进入挂机屏：原创星云时钟（星空漂移+流星+大字时钟+
  日期星期+电量+铭文轮换）与深渊矩阵/星雨/管道/水族馆/盆景/peaclock/
  tty-clock 大字时钟/系统仪表盘/彩虹猫/好莱坞场景轮换（默认每 60 秒），
  频谱 cava 可单选；任意键唤醒，空格/n/方向键切场景，退出显示挂机时长
  与防护状态（位移/轮换/黑屏呼吸次数）。场景包缺失自动跳过并中文提示。
- 空闲自动待机默认开、默认 5 分钟（zsh TMOUT+TRAPALRM，只在提示符空闲
  触发，运行命令不打断，已输入半截命令跳过本轮，SSH 会话默认不自动待机）。
- 🛡 防烧屏拉满（仪式感不以牺牲设备为代价）：OLED 烧屏源于同一像素
  长时间高亮静止，防护四件套——① 全部静态元素（大字时钟/日期/铭文/
  仪表盘标签/提示行）周期多档位移，安全边距内随机落点（默认每 45 秒，
  严格模式≤30 秒）；② 单场景停留封顶（默认 5 分钟，严格模式≤3 分钟，
  即使单选场景也强制切换或黑屏呼吸）；③ 每 30 分钟纯黑呼吸 20 秒休息
  像素；④ 纯黑底低亮蓝紫、大字时钟低亮/空心填充，避免高亮白与饱和色
  大面积静态填充。护屏严格模式默认开（降亮+加快位移与轮换），充电挂机
  同样受约束、不因充电放宽。待机总时长上限默认 2 小时自动退出；
  低电量（默认≤15% 未充电）自动退出；wake-lock 防系统杀、退出释放；
  不擅自改系统亮度。
- 「待机设置」菜单/参数改全部配置（~/.config/yomu-termux/standby.conf，
  升级不覆盖已有配置）；tmux 内可用，tmux 锁屏待机默认关、设置里开才
  写入 lock-command。Widget 新增待机/待机设置快捷方式。
- 待机包核实：tty-clock 在 Termux 官方源（BSD 3-Clause）已装；cava 已装
  作频谱场景；lavat/genact/asciiquarium 未核实到官方/TUR 包，不装不假装。
  纯本地包，无新增下载依赖，大陆网络无影响。
- 真机未验证：真实 OLED 防烧屏观感、任意键唤醒手感、wake-lock 防杀效果、
  电量读取与低电量退出，需真机确认；防护逻辑经模拟测试（位移坐标变化/
  单场景封顶/黑屏呼吸/严格模式配置）。
### 防护上限清单（无 root、字符层天花板）
- 占空比时钟：严格模式大字时钟/铭文周期浮现数秒后消隐，只留稀疏星点，
  屏幕绝大多数时间接近纯黑；星点缓慢漂移且随机生灭，无像素持续点亮。
- 渐进调光：待机越久 ANSI 亮度档位越低；系统亮度压低严格模式默认尝试
  （termux-brightness，退出恢复配置恢复值——API 无读取原值接口，如实标注；
  API/权限缺失守卫跳过并中文提示，绝不改完不恢复）。
- 曝光预算：累计点亮时长达预算（默认 60 分钟）自动退出，退出显示曝光统计。
- 热守护：电池温度达阈值（默认 45℃，充电时更严）自动退出并中文提示。
- 低亮移动棋盘刷新：长时间待机后短暂低亮移动棋盘均衡像素，禁止高亮白闪，
  严格模式默认开，可配开关。
- 字号/布局抖动：大/中/小字形与左/中/右落点周期轮换；多档位移、单场景
  封顶轮换、黑屏呼吸、总时长上限、低电量退出延续；充电不放宽任何规则。
- 静态 UI 物理边界：Termux 扩展键行与安卓状态栏在待机画面之外，字符层
  管不到；隐藏扩展键行用音量上+Q 或音量上+K 切换，或左侧抽屉长按键盘
  按钮（Termux 官方手势），键盘请收起；待机画面内不画固定边框。
- 物理极限：绝对零风险只有熄屏，待机防护本质是把像素差分老化压到最低。
  建议长时间挂机优先纯黑场景/关屏，充电保持低亮。

EOF_README
ok_msg "Widget 快捷方式（~/.shortcuts/）、Boot 示例（默认不启用）、上限说明已写入"
warn_msg "附加应用按 F-Droid 同来源口径：API/Float/Tasker/Widget 已确认在机；Boot/Styling/GUI/X11 待确认。APK 本体安装器不能替装。"

section "第 11 步：生成一键恢复脚本"
cat > "$config_dir/恢复旧配置.sh" <<EOF
#!/data/data/com.termux/files/usr/bin/bash
set -u
backup_dir="$backup_dir"
for file in .zshrc .bashrc .tmux.conf .termux/colors.properties .termux/termux.properties .termux/font.ttf .config/starship.toml .config/fastfetch/config.jsonc .config/yomu-termux/logo.txt .config/yomu-termux/README-上限版.md .config/yomu-termux/boot-example.sh .config/yomu-termux/安装图形外层.sh .config/yomu-termux/安装Debian简体中文.sh .config/yomu-termux/启动桌面.sh .config/yomu-termux/安装失败清单.txt .config/yomu-termux/补回组件.sh .config/yomu-termux/安装Root层.sh .config/yazi/yazi.toml .config/yazi/theme.toml .config/lazygit/config.yml .config/nvim/init.lua .config/atuin/config.toml .config/zellij/config.kdl .config/mpv/mpv.conf .config/glow/glow.yml .shortcuts/星云.sh .shortcuts/深渊.sh .shortcuts/五神图鉴.sh .shortcuts/巨眼窥视.sh .shortcuts/系统信息.sh .shortcuts/中文帮助.sh .shortcuts/上限菜单.sh .shortcuts/游戏菜单.sh .shortcuts/网络诊断.sh .shortcuts/补回组件.sh .shortcuts/酒馆.sh .shortcuts/社区菜单.sh .shortcuts/服务器菜单.sh .config/yomu-termux/安装酒馆.sh .config/yomu-termux/安装我的世界服务器.sh .config/yomu-termux/安装编程代理.sh .config/yomu-termux/安装NetHunter.sh .config/yomu-termux/安装DNS去广告.sh .config/yomu-termux/安装机器人脚手架.sh .config/yomu-termux/安装TUR层.sh .config/yomu-termux/安装桌面全家桶.sh .config/yomu-termux/安装发行版.sh .config/yomu-termux/安装虚拟化层.sh .config/yomu-termux/安装AI外层.sh .config/yomu-termux/standby.conf .shortcuts/待机.sh .shortcuts/待机设置.sh .shortcuts/全面升级.sh .shortcuts/检查更新.sh .config/yomu-termux/version.txt .config/yomu-termux/ota.conf .shortcuts/OTA更新.sh .shortcuts/OTA检查.sh .shortcuts/OTA设置.sh .shortcuts/刚需体检.sh .shortcuts/刚需菜单.sh .shortcuts/完整备份.sh .shortcuts/空间监控.sh .shortcuts/故障自救.sh; do
  if [ -e "\$backup_dir/\$file" ]; then
    mkdir -p "\$HOME/\$(dirname "\$file")"
    cp -a "\$backup_dir/\$file" "\$HOME/\$file"
  else
    rm -f "\$HOME/\$file"
  fi
done
if [ -d "\$backup_dir/apt-sources" ]; then
  mkdir -p "\${PREFIX:-/data/data/com.termux/files/usr}/etc/apt/sources.list.d"
  [ -f "\$backup_dir/apt-sources/sources.list" ] && cp -a "\$backup_dir/apt-sources/sources.list" "\${PREFIX:-/data/data/com.termux/files/usr}/etc/apt/sources.list"
  cp -a "\$backup_dir/apt-sources/sources.list.d/." "\${PREFIX:-/data/data/com.termux/files/usr}/etc/apt/sources.list.d/" 2>/dev/null || true
  echo '已恢复安装前软件源配置。'
fi
command -v termux-reload-settings >/dev/null 2>&1 && termux-reload-settings
chsh -s bash
echo '已恢复安装前配置，并切回 Bash。完全退出 Termux 后重新打开。'
EOF
chmod +x "$config_dir/恢复旧配置.sh"
ok_msg "恢复脚本：$config_dir/恢复旧配置.sh"

section "第 12 步：切换默认 Shell 并刷新 Termux"
chsh -s zsh || { record_failure "系统设置" "默认Shell" "chsh -s zsh 失败" "手动执行 chsh -s zsh"; warn_msg "默认 Shell 切换失败，已记录，可手动执行：chsh -s zsh"; }
if command -v termux-reload-settings >/dev/null 2>&1; then
  termux-reload-settings || true
fi

print_version_report

section "安装汇总"
printf "${cyan}成功：%s 项 · 失败：%s 项 · 跳过：%s 项${reset}\n" "$success_count" "$failure_count" "$skip_count"
if [ "$failure_count" -gt 0 ] || [ "$skip_count" -gt 0 ]; then
  printf "${gold}失败/跳过清单：%s${reset}\n" "$failure_file"
  grep -E '^(失败|跳过)\|' "$failure_file" || true
  printf "下一步：清出空间/检查网络后输入 ${gold}补回组件${reset}（英文 yomu-repair）逐个重试；查看清单输入 ${gold}查看失败清单${reset}。\n"
else
  printf "${cyan}全部组件安装成功，无失败、无跳过。${reset}\n"
fi

ritual_finale
printf "\n${pink}🎀 刚需体检版 v8.2 全程仪式完成，妖夢！${reset}\n"
printf "${cyan}现在完全退出 Termux，再重新打开（原地升级，不用卸载 v1/v2/v3）。${reset}\n"
printf "检查点：toilet 渐变 YOMU 横幅、中文系统卡、双行蝴蝶结提示符。\n"
printf "游戏菜单：${cyan}游戏菜单${reset} / yomu-games；本地 AI：${gold}下载模型${reset}（大陆镜像选档）后 ${gold}本地AI对话${reset}（模型不默认下载）\n"
printf "AI 酒馆：${gold}酒馆${reset} / tavern 启动 SillyTavern，浏览器开 http://127.0.0.1:8000；对接说明：${gold}酒馆说明${reset}\n"
printf "失败补回：${gold}补回组件${reset} / yomu-repair；清单：%s\n" "$failure_file"
printf "然后输入：${gold}中文帮助${reset}（英文兜底：${gold}yomu-help${reset}）\n"
printf "仪式：${gold}仪式${reset} / ritual；深渊：${purple}深渊${reset} / abyss；五神图鉴：${purple}五神图鉴${reset} / god-codex；巨眼窥视：${purple}巨眼窥视${reset} / eye-gaze\n"
printf "星云会话：${cyan}星云会话${reset} / yomu-tmux；仪式菜单：${cyan}仪式菜单${reset} / yomu-menu\n"
printf "桌面：${cyan}桌面${reset} / xfce-desktop；Debian：${cyan}Debian${reset} / debian-cn（重型层失败可跑一键模块重试）\n"
printf "社区玩法：${gold}社区菜单${reset} / yomu-community；服务器：${gold}服务器菜单${reset}；我的世界：${gold}我的世界服务器 安装${reset}\n"
printf "星云待机：${gold}待机${reset} / standby 挂机仪式屏（任意键唤醒）；${gold}待机设置${reset} 改自动待机与防烧屏（严格模式默认开）\n"
printf "最新前沿：${gold}全面升级${reset} / yomu-upgrade 全部升最新；${gold}检查更新${reset} / yomu-check-updates；${gold}版本报告${reset} / yomu-versions\n"
printf "刚需体检：${gold}刚需体检${reset} / yomu-checkup 一键全检；${gold}刚需菜单${reset} 存储授权/后台保活/完整备份/SSH体检/故障自救\n"
printf "OTA持续更新：${gold}OTA检查${reset} / ota-check；${gold}OTA更新${reset} / ota-update；${gold}OTA设置${reset} / ota-settings（默认源 GitHub 公开分发仓，自动检查只提示不自动装）\n"
printf "真正上限：${gold}上限菜单${reset} / yomu-ceiling；${gold}上限地图${reset} / yomu-map；桌面菜单/发行版菜单/服务菜单/模拟器菜单/硬件菜单\n"
printf "上限说明：%s/README-上限版.md\n" "$config_dir"
printf "本次安装前配置备份：%s\n" "$backup_dir"
printf "回滚到安装前：bash %s/恢复旧配置.sh\n" "$config_dir"
