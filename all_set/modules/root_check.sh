#!/bin/bash
source "$(dirname "$BASH_SOURCE")/colors.sh"

check_root() {
  local silent=${1:-0}
  if [ "$(id -u)" -ne 0 ]; then
    [ "$silent" -eq 0 ] && {
      echo -e "${YELLOW}Предупреждение: Этот скрипт требует root-прав.${NC}" >&2
      echo -e "${YELLOW}Используйте: sudo $0${NC}" >&2
    }
    return 1
  fi
  return 0
} 