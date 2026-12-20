#!/bin/zsh -f
# Run only against synthetic state. Never start, connect or disconnect a client.
emulate -R zsh
setopt PIPE_FAIL
cd "${0:A:h:h}" || exit 1
for f in gpvpn examples/*.zsh tests/*.zsh; do
  /bin/zsh -n "$f" || exit 1
done
source ./gpvpn || exit 1
unset GPVPN_MODE
# Keep even the contention test separate from the user's real action lock.
test_dir=$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/gpvpn-test.XXXXXXXX") || exit 1
trap '/bin/rm -f "$test_dir/gpvpn-action.lock" "$test_dir/active" "$test_dir/result" "$test_dir/progress"; /bin/rmdir "$test_dir"' EXIT
lock_directory() { print -r -- "$test_dir"; }
[[ $(./gpvpn --version) == "gpvpn $GPVPN_VERSION" ]] || exit 1
[[ $(./gpvpn --help) == "gpvpn $GPVPN_VERSION "* ]] || exit 1
# Parse the exact embedded panel helper without reaching the GUI handler.
[[ $(panel_action invalid preview '') == invalid ]] || exit 1
{ /usr/bin/awk '/^use framework "Foundation"/ {take=1} /^on run argv/ {exit} take' gpvpn
  /bin/cat tests/panel.applescript
} | /usr/bin/osascript - || exit 1

integer passed=0
# A fresh subshell per scenario also releases the kernel lock on return.
simulate() (
  local scenario=$1
  shift
  local address=192.0.2.21 family=IPv4 dev=utun71 link=inet
  case $scenario in
    ipv6) address=2001:db8::4; family=IPv6; link=inet6 ;;
    scoped) address=fe80::4; family=IPv6; link=inet6 ;;
    local4) address=169.254.21.7 ;;
    wrong4) address=2001:db8::4 ;;
    wrong6) family=IPv6; link=inet6 ;;
    bad4) address=192.0.2.256 ;;
    loopback) address=127.0.0.1 ;;
    baddev) dev=en0 ;;
    v6fallback) address=2001:db8::4; family=IPv6; link=inet6 ;;
  esac
  gp_service() {
    [[ $scenario == v6fallback && $1 == IPv4 ]] && return 1
    case $scenario in
      denied) print 'Permission denied'; return 0 ;;
      unavailable) return 1 ;;
      corrupt) print '<dictionary> {}'; return 0 ;;
      off|noapp|closed|rejected|timeout) print '  No such key'; return 0 ;;
    esac
    if [[ $1 != "$family" ]]; then print '  No such key'; return 0; fi
    print -r -- "<dictionary> {
  Addresses : <array> {
    0 : $address
  }
  InterfaceName : $dev
}"
  }
  gp_interface() {
    [[ $1 == $dev && $scenario != gone ]] || return 1
    if [[ $scenario == other ]]; then print "utun72: flags=1<UP,POINTOPOINT,RUNNING>"
    elif [[ $scenario == down ]]; then print "$dev: flags=1<RUNNING>"
    else print "$dev: flags=1<UP,POINTOPOINT,RUNNING>"; fi
    if [[ $scenario == stale ]]; then print '  inet 192.0.2.22'
    else print "  $link $address"; fi
  }
  client_ok() { [[ $scenario != noapp ]]; }
  client_running() { [[ $scenario != closed ]]; }
  start_client() { print -u2 launch; return 0; }
  panel_action() {
    print -ru2 -- "ui $1 $2 ${3:-auto}"
    case $scenario in
      denied-ui) print permission ;;
      mismatch) print busy ;;
      rejected) print portal-mismatch ;;
      *) if [[ $2 == preview ]]; then print preview; else print pressed; fi ;;
    esac
  }
  wait_for_target() {
    [[ $scenario == timeout ]] && return 3
    print -r -- "wait $1 $2"
  }
  if [[ $1 == dispatch ]]; then
    shift
    notify_result() { print -ru2 -- "notification $1"; }
    case $scenario in
      envmode) local GPVPN_MODE=silent ;;
      badmode) local GPVPN_MODE=unrecognized ;;
      lost) read_tunnel() { [[ $ZSH_SUBSHELL -gt $initial_level ]]; }; local initial_level=$ZSH_SUBSHELL ;;
    esac
    dispatch "$@"
  else
    main "$@"
  fi
)
check() {
  local scenario=$1 expected=$2 pattern=$3 output rc
  shift 3
  output=$(simulate "$scenario" "$@" 2>&1)
  rc=$?
  if [[ $rc != $expected || $output != ${~pattern} ]]; then
    print -ru2 -- "FAIL [$scenario] $* returned $rc and '$output', expected $expected and '$pattern'"
    exit 1
  fi
  (( ++passed ))
}
check on 0 connected status
check off 1 disconnected status
check ipv6 0 connected status
check v6fallback 0 connected status
for sample in denied unavailable corrupt stale down scoped gone other local4 wrong4 wrong6 bad4 loopback baddev; do
  check "$sample" 2 'Cannot determine*' toggle
  check "$sample" 2 '' dispatch run --silent -- /bin/echo never
done
check noapp 2 'Install*' connect
check off 0 disconnected disconnect
check on 0 connected connect
check off 0 'ui connect apply auto*wait 0 300' connect
check on 0 'ui disconnect apply auto*wait 1 30' disconnect
check off 0 'ui connect apply auto*wait 0 300' toggle
check on 0 'ui disconnect apply auto*wait 1 30' toggle
check off 0 'ui connect preview auto*Would press connect' toggle --dry-run
check on 0 'ui disconnect preview auto*Would press disconnect' disconnect --dry-run
check off 0 'ui connect apply vpn.example.org*wait 0 18' connect --portal vpn.example.org --timeout 18
check on 2 'Already connected*' connect --portal other.example.org
check rejected 2 'ui connect apply other.example.org*did not match*' connect --portal other.example.org
check denied-ui 2 'ui disconnect apply auto*denied*' disconnect
check mismatch 2 'ui disconnect apply auto*busy*' toggle
check closed 2 'Open GlobalProtect*' connect --dry-run
check closed 0 'launch*ui connect apply auto*wait 0 300' connect
check off 64 'Use --portal*' connect --portal 'https://vpn.example.org'
check off 64 'Use --portal*' disconnect --portal vpn.example.org
check off 64 'Use --portal*' connect --portal
for bad in 'vpn..example.org' 'vpn.example.org:0' 'vpn.example.org:65536' 'name@vpn.example.org' 'a.-host.example' 'bad-.example' '192.0.2.256' 'bad name' 'vpn.example.org/path'; do
  check off 64 'Use --portal*' connect --portal "$bad"
done
check off 0 'ui connect preview vpn.example.org:443*Would press connect' connect --portal vpn.example.org:443 --dry-run
check off 0 'ui connect preview 192.0.2.21:443*Would press connect' connect --portal 192.0.2.21:443 --dry-run
check on 64 'gpvpn*' unknown
check off 64 'gpvpn*' status --dry-run
for invalid in 0 -1 3601 abc 2.5; do check off 64 'Expected*' connect --timeout "$invalid"; done

# No actual notification is sent. Check the event, streams and exit code.
check on 0 $'connected\nnotification connected' dispatch status
check off 1 $'disconnected\nnotification disconnected' dispatch --notify status
check off 0 $'disconnected\nnotification disconnected' dispatch disconnect
check on 0 '' dispatch status --silent
check off 1 '' dispatch status --silent
check off 0 '' dispatch --silent disconnect
check on 0 '*Reading*connected*' dispatch status --verbose
check off 1 '*Reading*disconnected' dispatch --verbose status
check denied 2 '' dispatch connect --silent
check denied 2 'Cannot determine*notification error' dispatch connect
check off 0 '*Would press connect*notification preview-connect' dispatch toggle --dry-run
check envmode 0 '' dispatch status
check envmode 0 '*notification connected' dispatch status --notify
check badmode 64 'GPVPN_MODE*' dispatch status
check on 64 'Choose one*' dispatch connect --verbose --notify

# The payload is an argument vector. Simulate both success and refusal.
check on 0 'job result' dispatch run --silent -- /bin/echo 'job result'
check on 0 'two words --silent --timeout' dispatch run --silent -- /bin/echo 'two words' --silent --timeout
check on 7 'child' dispatch run --silent -- /bin/sh -c 'echo child; exit 7'
check on 0 '*confirmed*payload' dispatch run --verbose -- /bin/echo payload
check on 0 '*notification connected*payload' dispatch run -- /bin/echo payload
check denied 2 '' dispatch run --silent -- /bin/echo never
check lost 2 '' dispatch run --silent -- /bin/echo never
check timeout 3 '' dispatch run --silent --timeout 1 -- /bin/echo never
check rejected 2 '' dispatch run --silent --portal other.example.org -- /bin/echo never
check on 2 '' dispatch run --silent --portal vpn.example.org -- /bin/echo never
check on 0 'a b,,--,literal' dispatch run --silent -- /usr/bin/printf '%s,%s,%s,%s' 'a b' '' -- 'literal'
check on 0 'from stdin' dispatch run --silent -- /bin/cat <<< 'from stdin'
check on 64 'Usage*' dispatch run --silent
check on 64 'Usage*' dispatch run --dry-run -- /bin/echo never
check on 64 'Only run*' dispatch connect -- /bin/echo never

# Simulate a full transition. Share state with the panel subshell and verify
# the real wait loop, second tunnel check, child streams and retained session.
transition() (
  client_ok() { return 0; }
  client_running() { return 0; }
  notify_result() { print -ru2 -- "notification $1"; }
  gp_service() {
    if [[ $1 == IPv4 && -f $test_dir/active ]]; then
      print -r -- '<dictionary> {
  Addresses : <array> {
    0 : 192.0.2.21
  }
  InterfaceName : utun71
}'
    else
      print 'No such key'
    fi
  }
  gp_interface() {
    [[ $1 == utun71 ]] || return 1
    print 'utun71: flags=1<UP,POINTOPOINT,RUNNING>'
    print '  inet 192.0.2.21'
  }
  panel_action() {
    [[ $1 == connect && $2 == apply && $3 == vpn.example.org ]] || return 1
    : > "$test_dir/active" || return 1
    print pressed
  }
  dispatch run --portal vpn.example.org --timeout 1 -- /bin/sh -c 'echo ready; echo child >&2; exit 7'
)
transition >"$test_dir/result" 2>"$test_dir/progress"
rc=$?
[[ $rc == 7 && -f $test_dir/active && $(<"$test_dir/result") == ready &&
   $(<"$test_dir/progress") == $'Connecting. Complete any sign-in or MFA in the app or browser.\nconnected\nnotification connected\nchild' ]] ||
  { print -u2 'Simulated connect and run failed'; exit 1; }
(( ++passed ))

# Verify the real wait loop and lock contention without touching network state.
(
  read_tunnel() { return 1; }
  wait_for_target 1 0 >/dev/null || exit 1
  wait_for_target 0 0 2>/dev/null
  [[ $? == 3 ]] || exit 1
  read_tunnel() { return 2; }
  wait_for_target 1 0 2>/dev/null
  [[ $? == 2 ]] || exit 1
  local lock_fd
  action_lock || exit 1
  check off 2 'Another action*' toggle
) || { print -u2 'Wait or lock check failed'; exit 1; }
print -r -- "$passed command scenarios and 4 wait/lock checks passed."
