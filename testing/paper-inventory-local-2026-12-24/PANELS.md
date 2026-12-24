# Managing the Paper lab

Keep Crafty for the existing servers. Keep the local development server under its own console while debugging plugin load order and transactions. A panel change will not supply missing account routes, economy providers, or inventory synchronization.

[Crafty's scheduler](https://docs.craftycontrol.com/pages/user-guide/task-scheduler/) already covers automated backups, console commands and service restarts. First test restoring a backup to a disposable world with separate ports and a separate economy. Verify player data, links, listings, balances and queued deliveries together. A backup job alone cannot prove recovery.

[Multicraft](https://www.multicraft.org/site/page/pricing?table=true) is worth evaluating for hosting across machines. The current personal free tier lists unlimited game servers on one machine per panel. Dynamic lists multiple machines and the first 25 servers free. Older purchase terms should be checked independently. No license activation is needed for this comparison.

A useful pilot would run a disposable Paper server under Multicraft on its own ports. Use a restricted account with the [Multicraft API](https://www.multicraft.org/site/docs/api) to read status from a private backend. Keep panel credentials out of the browser. Compare time to restore, staff permission scope, scheduler reliability and handling of a failed boot before deciding whether migration pays off. Never let two panels write to the same server directory or supervise the same process.

No panel was installed or changed for this evaluation.
