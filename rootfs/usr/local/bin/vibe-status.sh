#!/bin/bash
# Runs as claude under supervisor. Every minute writes dev-share/status/<machine>.json: CPU and memory
# use, free disk, GPU use and free VRAM, who holds the GPU lock, and whether Claude is busy.
# Other machines read it before splitting up heavy work (RESOURCES.md).
MACHINE="${VIBE_MACHINE:-vibe-code-haven}"
DIR="${DEV_SHARE:-/dev-share}/status"
LOCK="${DEV_SHARE:-/dev-share}/gpu_lock"

cpu_percent() {
  # one-second sample of /proc/stat
  read -r _ a b c d e f g _ < /proc/stat; t1=$((a+b+c+d+e+f+g)); i1=$((d+e))
  sleep 1
  read -r _ a b c d e f g _ < /proc/stat; t2=$((a+b+c+d+e+f+g)); i2=$((d+e))
  dt=$((t2-t1)); [ "$dt" -gt 0 ] && echo $(( (100*(dt-(i2-i1)))/dt )) || echo 0
}

while true; do
  mkdir -p "$DIR"
  cpu=$(cpu_percent)
  # memory as the container sees it (cgroup limit when set)
  used=$(cat /sys/fs/cgroup/memory.current 2>/dev/null || echo 0)
  max=$(cat /sys/fs/cgroup/memory.max 2>/dev/null || echo max)
  [ "$max" = "max" ] && max=$(awk '/MemTotal/ {print $2*1024}' /proc/meminfo)
  disk=$(df -Pk /vibe-code 2>/dev/null | awk 'NR==2 {print $4*1024}')
  gpu='null'
  if command -v nvidia-smi >/dev/null 2>&1; then
    g=$(nvidia-smi --query-gpu=name,utilization.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | head -1)
    if [ -n "$g" ]; then
      IFS=',' read -r name util mused mtotal <<< "$g"
      gpu=$(jq -n --arg name "${name# }" --argjson util "${util// /}" --argjson used "${mused// /}" --argjson total "${mtotal// /}" \
        '{name: $name, util_percent: $util, vram_used_mb: $used, vram_free_mb: ($total - $used)}')
    fi
  fi
  holder='null'; [ -s "$LOCK.holder" ] && holder=$(jq -Rs . < "$LOCK.holder")
  busy=false
  pgrep -u claude -f "claude -p" >/dev/null 2>&1 && busy=true
  jq -n --arg machine "$MACHINE" --arg at "$(date -Is)" --argjson cpu "$cpu" \
        --argjson mem_used "${used:-0}" --argjson mem_total "${max:-0}" --argjson disk_free "${disk:-0}" \
        --argjson gpu "$gpu" --argjson gpu_lock "$holder" --argjson busy "$busy" \
        --argjson load "$(awk '{print $1}' /proc/loadavg)" \
        '{machine: $machine, at: $at, cpu_percent: $cpu, load_1m: $load, mem_used_bytes: $mem_used,
          mem_total_bytes: $mem_total, disk_free_bytes: $disk_free, gpu: $gpu, gpu_lock: $gpu_lock,
          headless_job_running: $busy}' > "$DIR/.$MACHINE.json.tmp" \
    && mv "$DIR/.$MACHINE.json.tmp" "$DIR/$MACHINE.json"
  sleep 59
done
