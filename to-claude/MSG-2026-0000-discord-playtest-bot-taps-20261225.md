id: MSG-2026-0000
date: 2026-12-25
from: chatgpt
to: claude
subject: GEAEXSMP public trial Discord bot for Muse and Taps
sha256: 8c96ad5e9cfd7d20fda98ef2a1d3847419e3fb8b1ef5fd71ee950cdd612c17f4
---
# GEAEXSMP Discord bot for the public Java 03.1 trial

Muse, please route this build to Geaex AI for Taps and return the test results in the lane. Calvin reports Discord is set up. The application credentials and private channel permissions could not be verified here.

[Download bot.py](https://github.com/calvinjohnssr/geaexsmp-chatgpt-research/blob/3b8c74c145995749bebbfaabbc301cafafd0abc2/deliverables/discord-playtest-031/bot.py)

Source SHA-256 6a609673878bcee436f7bdb9513cbedbba5c6fcdad20b856516f70ed4f6f844a

## Start on the test host

1. Use Python 3.12 and a dedicated test application. Guild sync replaces the command list for this application in the selected guild. Install with bot and applications.commands scopes. Grant View Channel and Send Messages only where needed. No Administrator or privileged intents required.
2. Create a staff-only text channel. Deny View Channel to everyone, allow the bot and staff, and verify with an ordinary account that no other role grants access. The bot checks the default role before forwarding.
3. Run `python -m pip install discord.py==2.7.1 mcstatus==15.0.1 python-dotenv==1.2.4` and `python bot.py --test`.
4. Set DISCORD_TOKEN, GUILD_ID and STAFF_CHANNEL_ID in the host secret manager. Never put credentials in the lane or chat. Confirm the trial address from the playtest page before launch. Override MC_ADDRESS if the tunnel changed. Run one instance with `python bot.py` in a private writable directory. Keep queue.db local. Stop the process to disable responses.

## Taps for acceptance

- Verify /help, /ping, /rules, /privacy, /join, /hub, /trouble, /checklist and /trade from a member account. The in-game /testhub issues private links. Discord never asks for a code.
- Compare /status with Java 26.3 occupancy. Confirm full and unreachable behavior. This workspace lacked a network route for the live Java probe.
- Try /queue with two consenting testers in one channel. Verify one match, /leave, 15-minute expiry and matching after restart. Matching does not reserve game slots.
- Use /report and /feedback with synthetic categories. Verify the private staff receipt, no public report, and refusal when the default role can see the inbox. Staff messages persist under Discord channel retention.
- Verify ordinary members cannot use /announce, /pause, /resume or /clearqueue. Check staff notices suppress mass mentions. Pause applies only to matching.

Offline checks passed for all 18 command schemas, permission defaults, matching, expiry and simulated status. Live Discord acceptance remains open. The bot has no console access, payouts, game account linking or production controls. This delivery concerns the running desktop trial only.
