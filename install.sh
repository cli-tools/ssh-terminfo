#!/bin/sh

set -eu

prefix=${PREFIX:-"$HOME/.local"}
bindir=${BINDIR:-"$prefix/bin"}

mkdir -p "$bindir"
cp "$(dirname "$0")/ssh-terminfo" "$bindir/ssh-terminfo"
chmod 755 "$bindir/ssh-terminfo"

cat <<EOF
Installed $bindir/ssh-terminfo

Add this to ~/.ssh/config:

Host *
  PermitLocalCommand yes
  LocalCommand $bindir/ssh-terminfo '%n' '%p' '%r'
EOF
