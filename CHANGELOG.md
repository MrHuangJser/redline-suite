# Redline Manager 1.0.4 | Update check

Manager only. Redline itself stays at 1.0.9.

- Checks for a new release when it opens, with a manual check in the footer.
- Update & restart downloads a new Manager, checks its signature and hash, then replaces only itself. It restores the old copy if the new one cannot start.
- Continues into the normal Redline update for a selected build that is older and unmodified, with a backup first.
- Help & logs can write a problem report for you to review and post. Logs are never uploaded.
- Older Managers cannot update themselves. Download 1.0.4 once by hand.

# Redline 1.0.9 | Elegy, mixer and exhaust heat

- The Annis Elegy gets one modified OFLU R34 preset across all exhausts. Idle, acceleration, coast and downshift blips use the same bank. This is a tuned recording set, not a verified factory RB26 capture.
- Adjust Redline volume plus six component levels. Engine and starts, player pops, turbo spool, supercharger, blow-off and flutter, and downshift blips each have their own level. GTA audio stays separate.
- Heat glow and hot smoke follow exhaust tip anchors instead of the projected flame point. Each effect has its own switch. Leave Exhaust flames enabled to use either one.
- Windows Manager 1.0.2 checks the 1.0.9 files, preserves custom settings and provides a volume-only reset. Download it separately.

## Test scope

The Elegy street preset was heard and approved on Bogdy 3.2.0 Deluxe with VISE 1.2.0. This test used the pre-release label. Other exhausts, physical outlet alignment on the reported Jaguar, the final mixer balance, RDNA playback and frame times still need player feedback. The parent VISE Plugins list may require keyboard input. Native Linux is outside this Windows package.

# Redline 1.0.8 — Engine Audio Rework, Part 1

- Eleven revised engine profiles cover stock and upgraded setups. Five are the main group and six are experimental. See the README for the lineup. Feedback on idle, light throttle, full pulls, shifts, lift-off and cabin sound will guide the next batch.
- Exhaust heat responds to sustained revs, launch holds, wheelspin and driving load. The model uses vehicle and upgrade estimates. The replacement smoke effect removed the repeating hiss in the owner’s Demon test. The nighttime glow is retained.
- Vehicle throttle can feed heat when assisted driving supplies the power. Brief interruptions preserve heat on the same car. Isolated frame spikes no longer immediately reduce flame strength.
- Turbo releases require sustained modeled boost and a lift or inferred moving shift. Stationary limiter cycling is excluded from the shift trigger. Engine timing and driving physics are unchanged.
- Includes earlier work on tuned-car crowd reactions, fitted flame colors and nitrous effects. These are less tested. Rev battles, parked alarms and police wanted-level escalation remain disabled by default.

## Compatibility and known issues

Tested on VODKA RDNA, VISE 1.1.0, game 1.0.2.1 in offline story mode. The latest drive logged the Demon and Dubsta. Other cars and effects have varying live coverage. Other runners, forks, older loaders and graphics backends are unverified for this build. No FPS guarantee. The outer VISE list may need keyboard input. Manager 1.0.0 targets the previous release. Use manual installation. A supported upgrade is required for loud pops. The game’s own audio may remain audible.

The GTAHub inventory refresh covered 71 public pages. The three additional listings do not establish new runtime support. No change to the declared test target.
