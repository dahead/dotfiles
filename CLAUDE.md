# Working notes for Claude — machine and git setup

This repo is deployed to several machines (Linux workstations plus one
Windows work laptop). What follows is the setup those machines share, so a
fresh Claude session on any of them does not have to rediscover it.

**This repo is public on Codeberg.** Nothing here may contain host names,
LAN addresses, user names, key fingerprints, mail addresses or tokens. Where
a concrete value is needed, this file names the command that prints it on the
machine at hand. Note that `preview/` governs only what `scripts/deploy.sh`
copies into `$HOME` — it does not govern what git pushes. Every tracked file
outside `preview/` is published too, `NOTES.md` included.

## Every repo has two push targets

Repos live on Codeberg **and** on a self-hosted Forgejo instance on the local
network. Both must carry the same commits — a repo current on one and stale
on the other is not finished.

- Read the actual URLs off `git remote -v`; do not assume them. Two wirings
  are in use: a separate remote named `forgejo`, and a second `pushurl` on
  `origin` so one plain `git push` reaches both. Some repos have both, some
  only the Codeberg remote.
- The Forgejo owner is not uniform across repos — `git remote -v` is the only
  authority on it.
- Forgejo's SSH port is **not** the port of its web UI. The port is part of
  the remote URL (`ssh://git@<host>:<port>/<owner>/<repo>.git`), so it does
  not need to be configured anywhere else.
- Forgejo has **push-to-create disabled**: pushing to a repo that does not
  exist yet fails. It has to be created in the web UI first.
- At the *start* of a session, `git fetch --all` and compare every remote
  against `HEAD`. If one is ahead, stop and ask before writing code. If the
  two remotes disagree with each other, say so and do not resolve it alone —
  nothing on either may be lost, and a force-push is never the first option.

## SSH keys: one key per destination

`~/.ssh/config` binds a separate key to each destination with
`IdentitiesOnly yes`, so ssh offers exactly one key instead of walking
through all of them. Codeberg, the LAN hosts and the Forgejo git service each
have their own entry. Run `ssh -G git@<host>` to see which key ssh will
actually pick for a destination — that beats reading the config by eye,
because `Match` blocks and first-match-wins ordering are easy to misread.

The Forgejo entry is a `Match host <addr> user git` block rather than a plain
`Host` block. Reason: the same address is also used for an ordinary shell
login under a different account, and a `Host` block would force the git key
and `IdentitiesOnly` onto that login too. Matching on the connection user
`git` keeps the two apart. If you add such a block, verify both paths:

```sh
ssh -G git@<addr>  | grep -E '^(identityfile|identitiesonly) '   # git service
ssh -G <user>@<addr> | grep -E '^identitiesonly '                # shell login
```

## The agent, and why keys are passphrase-free

The OpenSSH agent is socket-activated by systemd (`ssh-agent.socket`).
Nothing in a Hyprland session exports `SSH_AUTH_SOCK` on its own, so two
places set it: `~/.config/environment.d/ssh-agent.conf` for the systemd user
manager, and a fallback in `~/.bashrc` for shells started outside it. Without
that, `ssh-add` answers "Could not open a connection to your authentication
agent".

Keys used for git are kept **without a passphrase**. This is a deliberate
trade: an agent only caches a passphrase for its own lifetime, so an
encrypted key means one `ssh-add` after every boot, on every machine. Since
these are single-user machines, the keys are unencrypted on disk instead and
no agent interaction is needed at all — ssh reads the key file directly.

Per machine, the setup is:

```sh
ssh-keygen -p -N "" -f ~/.ssh/<key>      # strip the passphrase (asks for the old one)
ssh-keygen -lf ~/.ssh/<key>              # fingerprint is unchanged by this
```

The fingerprint and the public key do **not** change when a passphrase is
removed, so no key has to be re-registered at Codeberg or Forgejo afterwards.

Verify a destination end to end with the agent deliberately taken out of the
picture — this is the check that proves no passphrase is involved anywhere:

```sh
SSH_AUTH_SOCK= ssh -o BatchMode=yes -T git@<host>          # Codeberg
SSH_AUTH_SOCK= ssh -o BatchMode=yes -p <port> -T git@<addr>  # Forgejo
```

Both answer with a greeting naming the key that authenticated. `BatchMode=yes`
matters: it makes the command fail instead of silently prompting.

## Commit signing

Commits are signed with an SSH key, not GPG:

```
gpg.format     = ssh
user.signingkey = <path to a .pub file>
commit.gpgsign  = true
```

Consequence for the passphrase question above: signing needs the *private*
key reachable at commit time, exactly like pushing does. An encrypted signing
key means every `git commit` prompts once per agent lifetime, not just
`git push`. A passphrase-free key removes both prompts — `ssh-keygen -Y sign`
then reads the key file directly.

Two practical notes:

- `git commit` fails or signs against intent if the signing key is not
  reachable. When committing on behalf of the user, pass `--no-gpg-sign`
  unless signing is explicitly wanted.
- `git log --format=%G?` shows `N` and complains that
  `gpg.ssh.allowedSignersFile` is not configured. That is about *verifying*
  signatures, not producing them. The commits are signed regardless — confirm
  with `git cat-file commit HEAD | grep 'BEGIN SSH SIGNATURE'`. Configuring
  an allowed-signers file is optional and only affects local verification
  output.

## Windows work laptop

The systemd pieces above do not apply. OpenSSH ships with Windows and its
agent is a Windows service (`ssh-agent`), configured through Services or
`Get-Service ssh-agent`; the client config is `%USERPROFILE%\.ssh\config` and
uses the same syntax. The passphrase-free approach is a worse fit on a
machine that is not solely yours — prefer leaving keys encrypted there and
accepting the prompt. This section is written from general Windows OpenSSH
behaviour and has not been measured on that machine.

## Checking a fresh machine

```sh
ssh-add -l                                  # agent reachable, which keys are loaded
ssh-keygen -y -P "" -f ~/.ssh/<key>         # exits 0 only if the key has no passphrase
git config --global --get-regexp 'gpg|commit|user'
git -C <repo> remote -v
```
