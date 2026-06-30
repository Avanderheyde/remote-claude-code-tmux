# remote-claude-code-tmux

A [Claude Code Agent Skill](https://docs.claude.com/en/docs/claude-code/skills)
that runs **Claude Code persistently on a remote machine using tmux** — so it
survives SSH disconnects and you can reattach from any device, laptop or phone.

Start `claude` on a VPS, close your laptop, walk away. Hours later, reconnect from
your phone — Claude is still running, right where you left it. As
[@levelsio](https://x.com/levelsio) puts it, "it just keeps going all night while
you sleep."

This is a standalone mirror of the tmux/persistence module from
[levelsio-vps-setup-skill](https://github.com/Avanderheyde/levelsio-vps-setup-skill).
Use this one if all you want is "keep Claude Code alive on a remote box"; use the
full skill if you also want to provision, secure, and host an app on that box.

## The problem

SSH into a server, run `claude`, close the lid — the SSH session dies and Claude
dies with it, mid-task. tmux runs Claude inside a session that lives on the
*server*, independent of your connection. Disconnect freely; it keeps going.

## Quickstart

1. **Install the skill** (so Claude Code can drive this for you):

   ```bash
   git clone https://github.com/Avanderheyde/remote-claude-code-tmux
   mkdir -p your-project/.claude/skills
   cp -r remote-claude-code-tmux your-project/.claude/skills/remote-claude-code-tmux
   ```

   Then ask Claude: "set up persistent Claude Code on my server with tmux."

2. **Or set it up by hand**, on the box:

   ```bash
   bash scripts/setup.sh                 # installs tmux + the `tm` helper
   # bash scripts/setup.sh --with-claude # also installs Claude Code globally
   ```

3. **Use it:**

   ```bash
   ssh you@box
   cd <project> && tm        # one tmux session per folder
   claude                    # first time: /login (browser-link flow)
   # Ctrl-b d to detach — Claude keeps running. Reconnect any time to reattach.
   ```

## What's in here

```
SKILL.md          # the skill: tmux primer, the tm helper, phone + login workflow
scripts/setup.sh  # installs tmux + the tm helper (optionally Claude Code)
LICENSE           # MIT
```

The `tm` helper gives you **one tmux session per folder** (no duplicate-session
pileups) and auto-attaches on interactive login while staying out of the way of
scp/rsync. See `SKILL.md` for the full function, the phone/Termius workflow, and
how to log Claude Code in on a headless box.

## Credit

The `tm` function and the develop-on-a-remote-box workflow are inspired by
**[@levelsio](https://x.com/levelsio)** (Pieter Levels). Not affiliated with or
endorsed by levels.io.

## License

[MIT](./LICENSE) © 2026 Avanderheyde
