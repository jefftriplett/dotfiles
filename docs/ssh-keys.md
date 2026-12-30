# SSH keys

Each Mac has its own ECDSA P-384 key. It is used for GitHub and for ssh to the other
machines. The move away from Ed25519 follows Hugo van Kemenade's
[Upgrading SSH keys][hugo], which recommends P-384 first and RSA-4096 where P-384 is not
supported. Hugo's post builds on Seth Larson's
[How to find and upgrade SSH and PGP keys][seth], and [GitHub's docs][github] give the
same advice.

1Password's ssh agent does not support P-384 keys yet, so these keys live on disk. Use
RSA-4096 for a key that has to be stored in 1Password.

## Add a key for a new Mac

```shell
name=$(hostname -s | tr '[:upper:]' '[:lower:]')
ssh-keygen -t ecdsa -b 384 -C "$USER@$name-p384" -f ~/.ssh/id_ecdsa_p384_$name
gh ssh-key add ~/.ssh/id_ecdsa_p384_$name.pub --title "$name P-384"
```

Then append the `.pub` file to `~/.ssh/authorized_keys` on each machine the Mac connects
to. The scripts run ssh without a prompt, so a passphrase stops them unless an agent
already holds the key.

## ssh config

`~/.ssh/config` is per-machine and not in the dotfiles. Put this above every other `Host`
block, so the new key is tried first and the old one is the fallback:

```text
Host github.com mac-studio-2023 mac-studio-2023.*
    IdentityFile ~/.ssh/id_ecdsa_p384_<name>
    IdentityFile ~/.ssh/<old key>
    IdentitiesOnly yes
    IdentityAgent none
```

`IdentityAgent none` matters. Without it, ssh offers keys held by the agent before the
ones on disk, and 1Password can wait for an approval on the screen.

## Test before removing an old key

Log in with only the new key. `-F /dev/null` skips the config, so the fallback cannot hide
a failure:

```shell
ssh -F /dev/null -o IdentitiesOnly=yes -o IdentityAgent=none -o BatchMode=yes \
    -i ~/.ssh/id_ecdsa_p384_<name> <user>@<host> hostname
```

Remove an old key only after this works from every Mac to every host.

Home Assistant's SSH add-on keeps its own key list. Add keys in the add-on's
configuration, or they may be lost when it restarts.

[github]: https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent
[hugo]: https://hugovk.dev/blog/2026/upgrading-ssh-keys/
[seth]: https://sethmlarson.dev/how-to-find-and-upgrade-256-bit-curve-keys
