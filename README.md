# RubinOnRails

> "My job is to just be there and hear things and feel things and say, this one's better than that one."
> — Rick Rubin

An opinionated agentic development framework where you produce and the machine performs.

You don't need to know how to play the instrument.

---

## The Insight

The way software gets made now: you steer with taste. You say "that feels wrong" and "strip it back" and "try it again with less." The model brings the expertise. You bring the judgment.

This is a production framework. Not production as in "deploy to prod." Production as in "Rick Rubin sitting barefoot on a couch telling Johnny Cash to try it one more time, quieter."

RubinOnRails puts development on rails — guided, smooth, opinionated. You produce. The system performs.

## Install

```
gem install rubin_on_rails
```

## Usage

```bash
# Start a production session
rubin produce "build me an auth system, keep it minimal"

# Listen back to what was created
rubin listen

# Too much? Strip it back.
rubin strip

# Vibe check the current state of things
rubin feel

# Start over. Fresh take. New energy.
rubin silence
```

## Commands

| Command | What it does |
|---------|-------------|
| `produce` | Start a session. Give direction. The model performs. |
| `listen` | Review the current state of work. Hear it back. |
| `strip` | Remove complexity. Simplify. Take something away. |
| `feel` | Get a read on the vibe. Is this right? Does it land? |
| `silence` | Clear the session. Start from nothing. |

## Philosophy

1. **Less is more.** Then less again.
2. **Taste over technique.** You don't need to know the implementation. You need to know when it's wrong.
3. **Specificity is kindness.** "Make it better" is useless. "The error message should sound like a friend, not a compiler" — that's a note.
4. **The work tells you what it wants.** Listen to it.
5. **Know when it's done.** The hardest skill. Don't touch what's finished.

## Example Session

```
$ rubin produce "a CLI that greets people"

  Producing...

  Created: lib/greeter.rb
  Created: bin/greet

  The take is ready. Run `rubin listen` to hear it back.

$ rubin listen

  Current session: 2 files, 14 lines total.

  bin/greet        — entry point, parses a name argument
  lib/greeter.rb   — builds the greeting, defaults to "friend"

  Feeling: clean. minimal. ready.

$ rubin feel

  Vibe check:
  ✓ Under 20 lines. Rick would approve.
  ✓ No unnecessary dependencies.
  ✓ Error messages are gentle.
  ✓ It does one thing.

  This feels done.
```

## Configuration

Create a `.rubinrc` in your project root if you want. Or don't. Defaults are good.

```yaml
# .rubinrc — keep it simple
style: minimal
verbosity: quiet
```

## Contributing

If you're thinking about adding a feature, first ask: does Rick need this? If the answer isn't an immediate yes, it's a no.

Keep PRs small. One idea per PR. Write the commit message like liner notes.

## License

MIT. Free as in barefoot.

---

> "The best art divides the audience. If you put out a record and half the people who hear it absolutely love it and half the people who hear it absolutely hate it, you've done well."
> — Rick Rubin
