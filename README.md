# ssh-terminfo

Automatically sync the active local terminfo entry to remote machines before SSH sessions start using the terminal.

## Problem

SSH forwards `TERM` when it allocates a pseudo-terminal, but it forwards only the name, not the terminfo definition behind that name.

If your local terminal sets `TERM=foot`, the remote shell also sees `TERM=foot`. That is correct because the remote programs are still talking to your local terminal emulator through SSH, but it breaks when the remote machine does not have a `foot` terminfo entry.

## Before / After

Before installing `ssh-terminfo`, connecting from a terminal such as `foot` to a machine without a matching terminfo entry can leave remote programs unable to look up terminal capabilities:

```sh
$ ssh old-host
$ echo "$TERM"
foot
$ tput colors
tput: unknown terminal "foot"
```

After installing `ssh-terminfo`, SSH still forwards the correct `TERM`, and the remote user also gets the matching terminfo entry automatically:

```sh
$ ssh old-host
$ echo "$TERM"
foot
$ tput colors
256
$ infocmp -x "$TERM" >/dev/null && echo ok
ok
```

Remote programs such as `vim`, `less`, `tmux`, and other terminal UIs can now look up the capabilities they need.

## How it works

`ssh-terminfo` is meant to run from OpenSSH `LocalCommand`.

On each terminal-oriented SSH connection, it:

1. reads the local terminal definition with `infocmp -x "$TERM"`;
2. opens a recursion-disabled side-channel SSH command to the same host;
3. compares the remote terminfo entry when possible;
4. streams the local terminfo source into remote `tic`;
5. installs the compiled entry into the remote user's `~/.terminfo`.

The local side supplies the real terminal description. The remote side runs its own `tic` so the compiled database matches the remote curses/terminfo implementation.

## Install

```sh
./install.sh
```

Then add this to `~/.ssh/config`:

```sshconfig
Host *
  PermitLocalCommand yes
  LocalCommand ~/.local/bin/ssh-terminfo '%n' '%p' '%r'
```

## Usage

After installation, use `ssh` normally:

```sh
ssh host
```

To test a host:

```sh
ssh -tt host 'printf "remote TERM=%s\n" "$TERM"; infocmp -x "$TERM" >/dev/null && printf "terminfo=ok\n"'
```

## Notes

The tool updates only the active `$TERM` entry in the remote user's `~/.terminfo`. Other entries are untouched.

If the remote host lacks `tic`, rejects the side-channel command, or cannot write to `~/.terminfo`, `ssh-terminfo` prints a warning and lets the SSH session continue.

Password-only hosts may prompt twice unless SSH multiplexing is already configured.

## License

0BSD
