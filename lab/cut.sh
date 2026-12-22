# Experiment: sourced by bash before a script (BASH_ENV): logs each command; before command number $CUT, the power goes.
_c=0
_step() { _c=$((_c + 1)); [ -z "${CUTLOG:-}" ] || echo "$_c $1" >> "$CUTLOG"; [ "$_c" != "${CUT:-0}" ] || [ -e "${CUTONCE:-/nonexistent}" ] || { [ -z "${CUTONCE:-}" ] || { touch "$CUTONCE"; sync "$CUTONCE"; }; echo 1 > /proc/sys/kernel/sysrq; echo b > /proc/sysrq-trigger; sleep 9; }; }
set -T; trap '_step "$BASH_COMMAND"' DEBUG
