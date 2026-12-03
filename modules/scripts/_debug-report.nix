{ pkgs, ... }:
let
  cat = "${pkgs.coreutils}/bin/cat";
  coredumpctl = "${pkgs.systemd}/bin/coredumpctl";
  date = "${pkgs.coreutils}/bin/date";
  dconf = "${pkgs.dconf}/bin/dconf";
  df = "${pkgs.coreutils}/bin/df";
  free = "${pkgs.procps}/bin/free";
  grep = "${pkgs.gnugrep}/bin/grep";
  id = "${pkgs.coreutils}/bin/id";
  ip = "${pkgs.iproute2}/bin/ip";
  journalctl = "${pkgs.systemd}/bin/journalctl";
  loginctl = "${pkgs.systemd}/bin/loginctl";
  lsblk = "${pkgs.util-linux}/bin/lsblk";
  lscpu = "${pkgs.util-linux}/bin/lscpu";
  lspci = "${pkgs.pciutils}/bin/lspci";
  readlink = "${pkgs.coreutils}/bin/readlink";
  systemctl = "${pkgs.systemd}/bin/systemctl";
  tail = "${pkgs.coreutils}/bin/tail";
  uname = "${pkgs.coreutils}/bin/uname";
  uptime = "${pkgs.procps}/bin/uptime";
in
pkgs.writeShellScriptBin "debug-report" /* bash */ ''
  set -uo pipefail

  out=""
  to_stdout=0
  full=0

  while [ $# -gt 0 ]; do
    case "$1" in
      -o|--output)
        shift
        out=''${1:-}
        if [ -z "$out" ]; then
          printf -- "--output needs a file path\n" >&2
          exit 1
        fi
        ;;
      -s|--stdout) to_stdout=1 ;;
      -f|--full) full=1 ;;
      -h|--help)
        echo "Usage: debug-report [-o|--output <file>] [-s|--stdout] [-f|--full]"
        echo ""
        echo "Collects system, NixOS, hardware, GNOME/desktop, extension, dconf,"
        echo "display, network, audio, and recent journal/coredump data into a"
        echo "plain-text report you can share for debugging."
        echo ""
        echo "  -o, --output <file>  write report to <file> (default: /tmp/debug-report-<host>-<time>.txt)"
        echo "  -s, --stdout         print report to stdout instead of writing a file"
        echo "  -f, --full           include full logs instead of tailing recent lines"
        exit 0
        ;;
      *)
        printf "unknown option: %s\n" "$1" >&2
        exit 1
        ;;
    esac
    shift
  done

  host=$(${uname} -n)
  stamp=$(${date} +%Y%m%d-%H%M%S)
  if [ -z "$out" ]; then
    out="/tmp/debug-report-''${host}-''${stamp}.txt"
  fi

  section() {
    printf '\n========================================================================\n'
    printf '== %s\n' "$1"
    printf '========================================================================\n'
  }

  run_cmd() {
    local label="$1"
    shift
    printf '\n--- %s ---\n' "$label"
    "$@" 2>&1 || printf '[exit %s]\n' "$?"
  }

  run_if_present() {
    local label="$1"
    local bin="$2"
    shift 2
    if command -v "$bin" >/dev/null 2>&1; then
      run_cmd "$label" "$bin" "$@"
    else
      printf '\n--- %s ---\n[not installed: %s]\n' "$label" "$bin"
    fi
  }

  tail_or_all() {
    local n="$1"
    if [ "$full" -eq 1 ]; then
      ${cat}
    else
      ${tail} -n "$n"
    fi
  }

  collect() {
    printf 'HNIKT Debug Report\n'
    printf 'Generated: %s\n' "$(${date} -Is)"
    printf 'Host:      %s\n' "$host"
    printf 'User:      %s (uid=%s)\n' "''${USER:-unknown}" "$(${id} -u)"

    section "SYSTEM & NIXOS"
    run_cmd "uname -a" ${uname} -a
    run_cmd "uptime" ${uptime}
    run_if_present "nixos-version" nixos-version
    run_cmd "current-system" ${readlink} -f /run/current-system
    if [ -f /etc/os-release ]; then
      run_cmd "/etc/os-release" ${cat} /etc/os-release
    fi

    section "HARDWARE & STORAGE"
    run_cmd "lscpu" bash -c "${lscpu} | ${grep} -E 'Model name|Architecture|CPU\(s\)|Thread|Core|Vendor'"
    run_cmd "free -h" ${free} -h
    run_cmd "GPUs (lspci)" bash -c "${lspci} -nn | ${grep} -iE 'vga|3d|display|nvidia|amd|intel' || true"
    run_cmd "df -h" ${df} -h -x tmpfs -x devtmpfs
    run_cmd "lsblk" ${lsblk} -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS

    section "SYSTEMD & COREDUMPS"
    run_cmd "systemd state" ${systemctl} is-system-running
    run_cmd "failed system units" ${systemctl} --failed --no-pager
    run_cmd "failed user units" ${systemctl} --user --failed --no-pager
    run_cmd "coredumps (this boot)" ${coredumpctl} list --no-pager --since "$(${uptime} -s)"

    if command -v system-check >/dev/null 2>&1; then
      section "SYSTEM-CHECK SUMMARY"
      if [ "$full" -eq 1 ]; then
        run_cmd "system-check --full" system-check --full
      else
        run_cmd "system-check" system-check
      fi
    fi

    section "SESSION & DESKTOP ENVIRONMENT"
    printf 'XDG_SESSION_TYPE=%s\n' "''${XDG_SESSION_TYPE:-unset}"
    printf 'XDG_CURRENT_DESKTOP=%s\n' "''${XDG_CURRENT_DESKTOP:-unset}"
    printf 'XDG_SESSION_DESKTOP=%s\n' "''${XDG_SESSION_DESKTOP:-unset}"
    printf 'DESKTOP_SESSION=%s\n' "''${DESKTOP_SESSION:-unset}"
    printf 'WAYLAND_DISPLAY=%s\n' "''${WAYLAND_DISPLAY:-unset}"
    printf 'DISPLAY=%s\n' "''${DISPLAY:-unset}"
    run_cmd "loginctl sessions" ${loginctl} list-sessions --no-pager

    section "GNOME & EXTENSIONS"
    run_if_present "gnome-shell --version" gnome-shell --version
    run_if_present "enabled extensions" gnome-extensions list --enabled
    run_if_present "disabled extensions" gnome-extensions list --disabled
    run_if_present "all extensions" gnome-extensions list
    run_cmd "dconf /org/gnome/shell/" ${dconf} dump /org/gnome/shell/
    run_cmd "dconf /org/gnome/desktop/interface/" ${dconf} dump /org/gnome/desktop/interface/
    run_cmd "dconf /org/gnome/mutter/" ${dconf} dump /org/gnome/mutter/
    run_cmd "dconf /org/gnome/desktop/wm/" ${dconf} dump /org/gnome/desktop/wm/

    section "DISPLAYS & MONITORS"
    local monitors_xml="''${XDG_CONFIG_HOME:-$HOME/.config}/monitors.xml"
    if [ -f "$monitors_xml" ]; then
      run_cmd "$monitors_xml" ${cat} "$monitors_xml"
    else
      printf '\n--- monitors.xml ---\n[not present: %s]\n' "$monitors_xml"
    fi
    run_cmd "DRM connector status" bash -c "for f in /sys/class/drm/*/status; do [ -e \"\$f\" ] && printf '%s: %s\n' \"\$f\" \"\$(${cat} \"\$f\")\"; done"
    run_if_present "xrandr" xrandr --query

    section "NETWORK & AUDIO"
    run_cmd "ip -br addr" ${ip} -br addr
    run_if_present "nmcli general" nmcli general status
    run_if_present "wpctl status" wpctl status

    section "JOURNAL: GNOME / GDM / PORTALS (THIS BOOT)"
    ${journalctl} -b -t gnome-shell -t gnome-session-binary -t gdm -t gdm-x-session -t gdm-wayland-session -t xdg-desktop-portal -t xdg-desktop-portal-gnome --no-pager 2>&1 \
      | tail_or_all 200

    section "JOURNAL: SYSTEM ERRORS & WARNINGS (THIS BOOT)"
    ${journalctl} -b -p 0..4 --no-pager 2>&1 \
      | tail_or_all 250

    section "JOURNAL: KERNEL ERRORS & WARNINGS (THIS BOOT)"
    ${journalctl} -b -k -p 0..4 --no-pager 2>&1 \
      | tail_or_all 150
  }

  if [ "$to_stdout" -eq 1 ]; then
    collect
  else
    collect > "$out"
    printf 'Debug report written to: %s\n' "$out"
    printf 'Please send this file when reporting issues.\n'
  fi
''
