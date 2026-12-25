"""GEAEXSMP public playtest bot. Python 3.12.
Install with python -m pip install discord.py==2.7.1 mcstatus==15.0.1 python-dotenv==1.2.4
Use a dedicated Discord application with bot and applications.commands scopes.
Grant View Channel and Send Messages in the test channels. No privileged intents.
Set DISCORD_TOKEN, GUILD_ID and STAFF_CHANNEL_ID in host secrets, then run python bot.py.
STAFF_CHANNEL_ID must be a private staff text channel. Manage Server controls staff commands.
Optional MC_ADDRESS overrides the trial address. Keep queue.db private on persistent storage.
Run python bot.py --test offline. Never commit .env or queue.db.
"""
import asyncio
import os
import sqlite3
import sys
from typing import Literal
import discord
from discord import app_commands as app
from dotenv import load_dotenv
from mcstatus import JavaServer

load_dotenv()
ADDRESS = os.getenv("MC_ADDRESS") or "lotion-careful.tun.ply.gg"
GUIDES = {
    "join": f"**GEAEXSMP • Java 26.3**\nMultiplayer → Direct Connection → `{ADDRESS}` → Join Server. Two slots. Public Bedrock access is unconfirmed.",
    "hub": "In Minecraft press T, enter `/testhub`, press Enter, then reopen chat and click **Open player hub**. Sign in within two minutes. Get a fresh link after a restart. Never share the link or code.",
    "rules": "Playtest guidance • Use test credits only. Respect other testers and their builds. Keep sign-in details private. Use /report for staff help. No real money or promised rewards.",
    "checklist": "Join → move around spawn → move one item → open /hub → try /trade with a partner → reconnect and check inventory → /feedback.",
    "trade": "Use two accounts and separate browsers. Seller lists one test item. Buyer buys once with test credits. Check both receipts and balances. Reconnect and verify exactly one delivery. If uncertain, check receipts before retrying and use /report.",
    "trouble": "Full? Use /queue for a partner or try later. Timeout? Check /status and retry Direct Connection on Java 26.3. Expired link? Run /testhub in Minecraft. Missing delivery? Save the receipt privately and contact staff.",
    "privacy": "Commands reply privately except partner notices and staff announcements. /report and /feedback send your Discord ID and category to staff. Use the hub for detailed evidence. /queue stores your ID for up to 15 minutes of matching. /leave withdraws it.",
    "help": "**GEAEXSMP • Public test**\nStart with /join, /status, /hub and /rules.\nFind a partner with /queue or /leave. Use /checklist, /trade and /trouble.\nSend /report or /feedback. See /privacy and /ping.\nStaff can /announce, /pause, /resume and /clearqueue."
}

class Queue:
    def __init__(self, path):
        self.db = sqlite3.connect(path)
        self.db.executescript("""
        CREATE TABLE IF NOT EXISTS waiting(channel INTEGER PRIMARY KEY, player INTEGER, expires INTEGER);
        CREATE TABLE IF NOT EXISTS paused(flag INTEGER PRIMARY KEY);
        """)
        self.expire()

    def expire(self):
        with self.db:
            self.db.execute("DELETE FROM waiting WHERE expires<=unixepoch()")

    def action(self, op, channel, player):
        self.expire()
        with self.db:
            sql = self.db.execute
            if op in ("pause", "clearqueue"):
                sql("DELETE FROM waiting")
                if op == "pause":
                    sql("INSERT OR IGNORE INTO paused VALUES(1)")
                    return "Matching paused and queue cleared."
                return "Queue cleared."
            if op == "resume":
                sql("DELETE FROM paused")
                return "Matching enabled."
            if op == "leave":
                sql("DELETE FROM waiting WHERE player=?", (player,))
                return "You are out of the queue."
            if sql("SELECT 1 FROM paused").fetchone():
                return "Matching is paused by staff."
            sql("DELETE FROM waiting WHERE player=?", (player,))
            other = sql("SELECT player FROM waiting WHERE channel=?", (channel,)).fetchone()
            if other:
                sql("DELETE FROM waiting WHERE channel=?", (channel,))
                return other[0]
            sql("INSERT INTO waiting VALUES(?,?,unixepoch()+900)", (channel, player))
            return "Waiting here for 15 minutes. A match mentions both players here. No slot is reserved. Use /leave to cancel."

async def probe():
    server = await JavaServer.async_lookup(ADDRESS, timeout=4)
    return (await server.async_status()).players

async def get_status(check=probe):
    try:
        p = await asyncio.wait_for(check(), 8)
        return f"Java online • {p.online}/{p.max} players • " + ("Full" if p.online >= p.max else "Space available")
    except Exception:
        return "Status unavailable from this bot. Try /join to check directly."

class Bot(discord.Client):
    async def setup_hook(self):
        self.cleanup_task = asyncio.create_task(self.cleanup())
        await tree.sync(guild=discord.Object(id=guild_id))

    async def cleanup(self):
        while True:
            queue.expire()
            await asyncio.sleep(60)

bot = Bot(intents=discord.Intents(guilds=True), allowed_mentions=discord.AllowedMentions.none())
tree = app.CommandTree(bot)

def register(guild_id):
    guild = discord.Object(id=guild_id)
    def simple(name, description, staff=False):
        async def run(i: discord.Interaction):
            if staff and not i.permissions.manage_guild:
                return await i.response.send_message("Manage Server required.", ephemeral=True)
            if name in GUIDES:
                answer = GUIDES[name]
            elif name == "ping":
                answer = f"Discord gateway • {bot.latency*1000:.0f} ms"
            else:
                answer = queue.action(name, i.channel_id, i.user.id)
                if isinstance(answer, int):
                    return await i.response.send_message(
                        f"<@{answer}> and {i.user.mention} matched for /trade. Check /status first. No slot reserved.",
                        allowed_mentions=discord.AllowedMentions(users=[discord.Object(id=answer), i.user]))
            await i.response.send_message(answer, ephemeral=True)
        if staff:
            app.default_permissions(manage_guild=True)(run)
        tree.command(name=name, description=description, guild=guild)(run)

    for name, guide in GUIDES.items():
        simple(name, guide.splitlines()[0].replace("**","")[:95])
    simple("ping", "Check the bot connection")
    simple("queue", "Find a partner here for 15 minutes. A match publicly mentions you both.")
    simple("leave", "Withdraw from matching")
    for name, desc in [("pause","Pause matching and clear the queue"),("resume","Enable matching"),("clearqueue","Remove all waiting players")]:
        simple(name, desc, True)

    @tree.command(guild=guild, description="Check live Java slot availability")
    @app.checks.cooldown(1, 10, key=lambda i:i.guild_id)
    async def status(i: discord.Interaction):
        await i.response.defer(ephemeral=True)
        await i.followup.send(await get_status(), ephemeral=True)

    @tree.command(guild=guild, description="Share a playtest notice in this channel")
    @app.default_permissions(manage_guild=True)
    @app.checks.has_permissions(manage_guild=True)
    async def announce(i: discord.Interaction, message: app.Range[str,1,1500]):
        await i.response.send_message("**GEAEXSMP • Playtest**\n" + message)

    async def relay(i, category):
        ch = i.guild.get_channel(staff_id)
        if not isinstance(ch, discord.TextChannel) or ch.permissions_for(i.guild.default_role).view_channel:
            return await i.response.send_message("Private staff inbox unavailable. Nothing sent. Contact a moderator.", ephemeral=True)
        await i.response.defer(ephemeral=True)
        await ch.send(f"**{i.command.name} • {category}** from <@{i.user.id}> • Request {i.id}")
        await i.followup.send(f"Sent to staff. Reference {i.id}. Keep codes and private links out of reports.", ephemeral=True)

    @tree.command(guild=guild, description="Send a category and your Discord ID privately to staff")
    @app.checks.cooldown(1,60)
    async def report(i: discord.Interaction, issue: Literal["Join","Timeout","Hub login","Inventory","Trade","Safety","Other"]):
        await relay(i, issue)

    @tree.command(guild=guild, description="Send a test outcome and your Discord ID to staff")
    @app.checks.cooldown(1,60)
    async def feedback(i: discord.Interaction, result: Literal["Joined","Hub opened","Trade successful","Reconnect successful","Blocked"]):
        await relay(i, result)



@tree.error
async def error(i, exc):
    msg = "Unable to confirm completion. Check with staff before retrying."
    if isinstance(exc, app.CommandOnCooldown):
        msg = f"Try again in {exc.retry_after:.0f} seconds."
    elif isinstance(exc, app.MissingPermissions):
        msg = "Manage Server required."
    send = i.followup.send if i.response.is_done() else i.response.send_message
    await send(msg, ephemeral=True)

async def tests():
    from types import SimpleNamespace
    q = Queue(":memory:")
    assert isinstance(q.action("queue",1,5), str)
    assert isinstance(q.action("queue",1,5), str)
    assert isinstance(q.action("queue",2,6), str)
    assert q.action("queue",1,7) == 5
    q.action("leave",2,6)
    assert isinstance(q.action("queue",2,8), str)
    q.db.execute("UPDATE waiting SET expires=0")
    assert isinstance(q.action("queue",2,9), str)
    q.action("pause",1,1)
    assert "paused" in q.action("queue",2,8)
    q.action("resume",1,1)
    assert isinstance(q.action("queue",2,8), str)
    async def full(): return SimpleNamespace(online=2,max=2)
    async def down(): raise TimeoutError
    assert "Full" in await get_status(full)
    assert "unavailable" in await get_status(down)
    register(1)
    commands = tree.get_commands(guild=discord.Object(id=1))
    assert len(commands)==18
    for c in commands:
        assert c.to_dict(tree)["name"] == c.name
        assert bool(c.default_permissions and c.default_permissions.manage_guild) == (c.name in ("announce","pause","resume","clearqueue"))
    print("Passed queue, expiry, status, permissions and 18 command schema checks.")

if __name__ == "__main__":
    if "--test" in sys.argv:
        asyncio.run(tests())
    else:
        guild_id = int(os.environ["GUILD_ID"])
        staff_id = int(os.environ["STAFF_CHANNEL_ID"])
        queue = Queue("queue.db")
        register(guild_id)
        bot.run(os.environ["DISCORD_TOKEN"])
