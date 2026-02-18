# RubinOnRails

> "Rubin doesn't play instruments, or write lyrics, or usually sing. What he does is make records." — *The Wall Street Journal*

**You don't need to play the instrument.**

An agentic development CLI where you produce and Claude performs.
Give direction. Listen back. Strip what doesn't belong. Ship when it feels right.

---

## The Insight

The way software gets made now: you steer with taste. You say "that feels wrong" and "strip it back" and "try it again with less." The model brings the expertise. You bring the judgment.

This is a production framework. Not production as in *deploy to prod*. Production as in Rick Rubin sitting barefoot on a couch telling Johnny Cash to try it one more time, quieter.

RubinOnRails puts development on rails — guided, smooth, opinionated. You produce. The system performs.

## Install

Requires Ruby 3.0+.

```
gem install rubin_on_rails
```

If `rubin` isn't found after install, add your gem bin directory to your PATH:

```bash
# Find where gems install executables
ruby -e "puts Gem.bindir"

# Add to your shell config (~/.bashrc, ~/.zshrc, etc.)
export PATH="$(ruby -e 'puts Gem.bindir'):$PATH"
```

## Setup

RubinOnRails needs a performer. Pick one:

**Claude Code CLI** (recommended) — if you have the `claude` CLI installed, RubinOnRails uses it automatically. Nothing to configure.

**Anthropic API** — set your key and go:

```bash
export ANTHROPIC_API_KEY=sk-ant-...
```

That's it. RubinOnRails detects which is available and uses it. No config files. No setup wizards.

## Usage

```bash
# Give direction. The performer writes the code.
rubin produce "a CLI that converts markdown to plain text, keep it under 30 lines"

# Listen back to what was created.
rubin listen

# Too much? Strip it back.
rubin strip

# Vibe check. Does it feel right?
rubin feel

# Start over. Fresh take. New energy.
rubin silence
```

## Commands

| Command | What it does |
|---------|-------------|
| `produce` | Give direction. The performer writes code. Files appear. |
| `listen` | Review the current take. See what was created. |
| `strip` | Send it back: simplify, remove, do less. |
| `feel` | Vibe check — mechanical checks + producer's ear. |
| `silence` | Clear the session. Start from nothing. |

## Example Session

```
$ rubin produce "a function that checks if a string is a palindrome"

  Producing.......

  Created: lib/palindrome.rb

  The take is ready. 1 files recorded. Run `rubin listen` to hear it back.

$ rubin listen

  Current session: 1 files, 8 lines total.

  palindrome.rb        — palindrome — ruby source

  Direction: a function that checks if a string is a palindrome

$ rubin feel

  Vibe check:
  ✓ Under 100 lines. Rick would approve.
  ✓ 1 files. Focused.
  ✓ Direction is clear.
  ✓ It does one thing.

  This feels done.

  Producer notes:
  Clean. Does one thing with no wasted motion. The early return
  on empty strings is a nice touch. Don't add anything.

$ rubin strip

  Stripping back....

  Stripped back. Listen again — does it still have the feeling?

  Current state: 1 files, 5 lines.
```

## Philosophy

1. **Less is more.** Then less again.
2. **Taste over technique.** You don't need to know the implementation. You need to know when it's wrong.
3. **Specificity is kindness.** "Make it better" is useless. "The error message should sound like a friend, not a compiler" — that's a note.
4. **The work tells you what it wants.** Listen to it.
5. **Know when it's done.** The hardest skill. Don't touch what's finished.

## How It Works

```
 You (producer)          RubinOnRails          Claude (performer)
      │                      │                       │
      │  "build a greeter"   │                       │
      ├─────────────────────>│   direction + prompt   │
      │                      ├──────────────────────>│
      │                      │       code files       │
      │                      │<──────────────────────┤
      │   files on disk +    │                       │
      │   session tracking   │                       │
      │<─────────────────────┤                       │
      │                      │                       │
      │  "strip"             │    current files +    │
      ├─────────────────────>│    "simplify" prompt  │
      │                      ├──────────────────────>│
      │                      │   simpler files       │
      │                      │<──────────────────────┤
      │   rewritten files    │                       │
      │<─────────────────────┤                       │
```

No agents. No chains. No graphs. Just a producer, a performer, and a session.

## Environment Variables

| Variable | What it does |
|----------|-------------|
| `ANTHROPIC_API_KEY` | Your API key. Used if Claude CLI isn't available. |
| `RUBIN_MODEL` | Override the model. Default: `claude-sonnet-4-5-20250929`. |

## Contributing

If you're thinking about adding a feature, first ask: does Rick need this? If the answer isn't an immediate yes, it's a no.

Keep PRs small. One idea per PR. Write the commit message like liner notes.

## License

MIT. Free as in barefoot.

## See Also

[Landing page](https://qry.zone/fun/rubin-on-rails/) — produced by rubin itself.

---

> "My job is to just be there and hear things and feel things and say, this one's better than that one."
> — Rick Rubin
