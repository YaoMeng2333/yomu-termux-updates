#!/data/data/com.termux/files/usr/bin/bash
# 神楽坂妖夢 · Yōmu Termux 简体中文仪式感终端 · 硬链接根治版 v8.2.4（完整包含 v1-v8.2.3）
# 星球是秩序，星云是浪漫，克苏鲁是深渊。
set -u

# v8 OTA 版本体系：语义化版本号 + 构建日期，OTA manifest 与 version.txt 以此为准。
YOMU_VERSION="8.2.4"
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
    printf "${purple}🪐 神楽坂妖夢 · Yōmu Termux 硬链接根治版 v%s${reset}\n" "$YOMU_VERSION"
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
  printf "${pink}🎀 神楽坂妖夢 · Yōmu Termux 硬链接根治版 v%s${reset}\n" "$YOMU_VERSION"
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
_yomu_home_art() {
  # 原创主视觉：星云环绕星球、蝴蝶结徽记、巨眼半睁（蓝紫粉渐变逐行）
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
  local i pad=$(( ($1 - 25) / 2 )); (( pad < 0 )) && pad=0
  for (( i=1; i<=3; i++ )); do
    printf '%*s\033[1;38;2;%sm%s\033[0m\n' "$pad" '' "${cols_rgb[$i]}" "${rows[$i]}"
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
  # 短促开场：巨眼一眨（可关 YOMU_HOME_ANIM=0），不拖慢打开终端
  if [[ -t 1 && "${YOMU_HOME_ANIM:-1}" != '0' ]]; then
    printf '\033[2J\033[H\033[38;2;167;139;250m        .-~~~~~~~~-.        \033[0m\n'
    printf '\033[38;2;244;114;182m     .~     ◉       ~.   巨眼睁开\033[0m\n'
    printf '\033[38;2;124;93;250m        `-..________..-`        \033[0m\n'
    sleep 0.18
  fi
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
  printf '  ✦ %s，妖夢 · %s %s\n' "$(_yomu_home_greeting)" "$(date '+%m月%d日')" "${wk[$(date +%u)]}"
  printf '  👁 今日守护：%s %s\n' "${gods[$gi]}" "${god_marks[$gi]}"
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
YOMU_TERMUX_VERSION='8.2.4'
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
- `yomu-termux-install.sh`：硬链接根治版 v8.2.4 主安装器（完整包含 v8.2.3，版本 8.2.4）
- `yomu-termux-仪式感安装.sh`：v8.2 中文名副本，内容与主文件一致
- `ota-manifest.json`：当前版本 OTA manifest（已发布到 GitHub 公开分发仓 YaoMeng2333/yomu-termux-updates）
- `ota-manifest.template.json`：OTA manifest 模板
- `yomu-termux-install-v3.sh` / `-v2.sh` / `-v1.sh`：旧版原版保留副本
- `README-上限版.md`：本说明（安装器也会写入手机 `~/.config/yomu-termux/`）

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
