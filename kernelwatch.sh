#!/usr/bin/env bash

INTERVAL=1

# ANSI colors
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
CYAN="\033[36m"
BOLD="\033[1m"
RESET="\033[0m"

declare -A PREV
declare -A CUR
declare -A DELTA

START_TS=$(date +"%Y-%m-%d_%H-%M-%S")
LOGFILE="kernelwatch_log_${START_TS}.txt"

# Initialize log file
{
  echo "# Kernel Counter Isolation Watch"
  echo "# Started: $(date +"%Y-%m-%d %H:%M:%S")"
  echo "# Interval: ${INTERVAL}s"
  echo
  echo "timestamp,counter,current,delta,status"
} >> "$LOGFILE"

read_stats() {
  read cpu user nice system idle iowait irq softirq steal _ < <(grep '^cpu ' /proc/stat)
  CUR[cpu_active]=$((user + system))
  CUR[ctxt]=$(grep '^ctxt ' /proc/stat | awk '{print $2}')
  CUR[intr]=$(grep '^intr ' /proc/stat | awk '{print $2}')

  CUR[pgfault]=$(grep '^pgfault ' /proc/vmstat | awk '{print $2}')
  CUR[pgmajfault]=$(grep '^pgmajfault ' /proc/vmstat | awk '{print $2}')
  CUR[pgpgin]=$(grep '^pgpgin ' /proc/vmstat | awk '{print $2}')
  CUR[pgpgout]=$(grep '^pgpgout ' /proc/vmstat | awk '{print $2}')
}

calc_delta() {
  for k in "${!CUR[@]}"; do
    DELTA[$k]=$(( CUR[$k] - ${PREV[$k]:-0} ))
    PREV[$k]=${CUR[$k]}
  done
}

flag_isolation() {
  local key=$1
  local value=${DELTA[$key]}

  if (( value <= 0 )); then
    echo "normal"
    return
  fi

  case "$key" in
    ctxt)
      if (( DELTA[cpu_active] == 0 && DELTA[pgpgin] == 0 && DELTA[pgpgout] == 0 )); then
        echo "ISOLATED"
      else
        echo "active"
      fi
      ;;
    intr)
      if (( DELTA[cpu_active] == 0 )); then
        echo "ISOLATED"
      else
        echo "active"
      fi
      ;;
    *)
      echo "active"
      ;;
  esac
}

draw_table() {
  clear
  echo -e "${BOLD}${CYAN}Kernel Counter Isolation Watch${RESET}"
  echo "Interval: ${INTERVAL}s   $(date)"
  echo "Logging to: ${LOGFILE}"
  echo
  printf "%-15s %-15s %-15s %-12s\n" "COUNTER" "CURRENT" "DELTA" "STATUS"
  echo "---------------------------------------------------------------"

  local now
  now=$(date +"%Y-%m-%d %H:%M:%S")

  for key in cpu_active ctxt intr pgfault pgmajfault pgpgin pgpgout; do
    local status
    status=$(flag_isolation "$key")

    local color=$GREEN
    (( DELTA[$key] > 0 )) && color=$YELLOW
    [[ "$status" == "ISOLATED" ]] && color=$RED

    printf "%-15s ${color}%-15s %-15s${RESET} %-12s\n" \
      "$key" \
      "${CUR[$key]}" \
      "+${DELTA[$key]}" \
      "$status"

    # Write to log
    echo "${now},${key},${CUR[$key]},${DELTA[$key]},${status}" >> "$LOGFILE"
  done
}

# Prime previous values
read_stats
calc_delta

while true; do
  sleep "$INTERVAL"
  read_stats
  calc_delta
  draw_table
done
