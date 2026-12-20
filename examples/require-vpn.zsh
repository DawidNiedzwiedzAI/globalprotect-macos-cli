#!/bin/zsh -f
# Example for a parent script. Keep the VPN connected after the work ends.
cli="${0:A:h:h}/gpvpn"
"$cli" connect --silent || {
  code=$?
  print -ru2 -- "Could not confirm the VPN tunnel (exit $code). Skipping the task."
  exit "$code"
}

# Replace this line with the work that needs the VPN.
print 'VPN connected. Starting the task.'
