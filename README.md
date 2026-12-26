# LX scripts Merry whether V2 • Public 2.3.0

Live defaults enable persistent cooldowns and Wasabi Ambulance recovery. Test revival, restart resets, debug logging and unchecked spawn reserves are disabled. Keep the supplied configuration files when upgrading from localhost. Copy only the gameplay settings you want to keep. Existing rc_merryweather_* tables are reused.

## Upgrading from 2.2.1

Stop the previous resource while idle. Replace the old startup entry with `ensure lx_scripts_merry_whether_v2`. Keep only one copy running. Use the new config.lua and copy your preferred values across. The database tables and private webhook convar are unchanged.

## Optional Discord logging

No webhook is bundled. For all seven log categories, put the following in your private server.cfg before starting this resource. Replace the placeholder with your own URL. Use only a server-side set command. Omit this line to leave logging off.

```cfg
set lx_merryweather_webhook "YOUR_PRIVATE_WEBHOOK_URL"
```

Use a restricted channel because logs include player identifiers. Do not redistribute your server.cfg.

Original FiveM resource for one OneSync server per database. Start on foot at **566.0871, -3121.4592, 18.7686**. Target “Start LX scripts Merry whether V2”. The team leader and each member must select Ready. Keep members within 5 metres of the leader and the leader within 2 metres of the interaction. Solo starts directly. No police are required by default.

## Installation

Clone directly into the expected FiveM resource folder from your resources directory.

```bash
git clone https://github.com/Adithyan386/Merry-Whether-Script.git lx_scripts_merry_whether_v2
```

If you download the GitHub ZIP, rename the extracted folder to `lx_scripts_merry_whether_v2`. The file `fxmanifest.lua` should sit directly inside that folder.


1. Back up the database and import `sql/install.sql` into the database used by oxmysql. Use InnoDB and synchronize the host and MySQL clocks. The installer creates tables and does not migrate existing custom schemas.
2. Extract the entire `lx_scripts_merry_whether_v2` folder under resources. Keep the folder name and ensure fxmanifest.lua sits directly inside it. Enable OneSync. Reserve routing bucket **935712** exclusively for this resource or select another unused positive number in config.lua. Players enter from bucket 0 and return to 0. Do not use an existing housing, event or character selection bucket.
3. Start your existing framework stack first. A typical QBox order after the base server dependencies is shown below. Keep any extra dependencies your existing resources need. For QBCore replace qbx_core with qb-core. For qb-target set Config.Target to 'qb' and ensure PolyZone and qb-target in place of ox_target. Use your actual installed Wasabi name.
4. Configure optional logs as described above. Restrict administrator commands with ACE. Restart after configuration changes and complete the staging checklist before opening to players.

```cfg
set onesync on
ensure oxmysql
ensure ox_lib
ensure qbx_core
ensure ox_target
ensure ox_inventory
ensure wasabi_ambulance_v2
ensure lx_scripts_merry_whether_v2
add_ace group.admin command.mwcancel allow
add_ace group.admin command.mwresolve allow
```

## Play

- The closest eligible player receives a private 30 second invitation. The team can have 2–4 players including the leader. Escape leaves a lobby and disbands it for the leader. The lobby expires after 180 seconds.
- The team prepares for 10 seconds. A single clock (10 minutes solo or 15 minutes for squads) covers all five waves. Each of the four 30-second reinforcement periods has its own countdown, with combat time paused. Finish before zero. The final death must clear a short server confirmation window. The leader must survive through that check.
- The leader can use `/mwleave` to abandon. Going beyond 150 metres for 30 seconds also fails the session. Member death permanently eliminates the member from combat. A connected eliminated teammate keeps their share and sees results. Disconnects forfeit shares. The server never reallocates a forfeited share.
- `/mwcancel` is an ACE-restricted failure with normal cooldowns. Avoid restarting during a live mission. Normal failure and success apply the same two-hour cooldown globally and to each original participant. Change Config.GlobalCooldown in seconds to adjust both.

## Configuration

Edit the top-level defaults in config.lua before the nested tables that read them. Keep aliases linked. Restart when idle. Config.Name supplies the UI, target, blip and Discord title. Config.UI contains the menu buttons, colors, sound volume and HUD settings. Config.Messages contains notifications. Config.Commands controls command names. Update matching ACE entries if you rename admin commands. Config.Logs controls individual events. Keep the webhook value in server.cfg.

RequiredPolice defaults to zero. When enabled it counts players outside the crew with jobs in PoliceJobs. PoliceOnDutyOnly requires an on-duty job. Team sizes are supported up to four. Leader survival, the combat deadline and cleanup are enforced game rules. Technical validation and database schema remain in the implementation.

| Area | Settings |
| --- | --- |
| Bridges | Framework accepts auto, qbx_core or qb-core. Auto prefers QBox. Target prefers ox or qb with fallback. Ambulance defaults to auto with automatic preference for wasabi_ambulance_v2. Set the exact v2 resource name to require it. |
| Location | HeistLocation, NPCSpawnLocation, Entries and RespawnLocation are independent. Use walkable vector3 centers in Entries. Blip is optional. Spawn controls candidate radius, separation, vertical tolerance, missing-entity grace time and retry spacing. |
| Combat | NPCModels, NPCWeapons, Difficulty and Scale control the loadout, first wave stats and capped increments. StreakSeconds sets the streak gap. Change WaveCount, NPCPerWave and TimeBetweenWaves together with the spawn area if rebalancing. |
| Medical | DeathSystem controls automatic revival, delay in milliseconds, destination, health and armour. Server uses RevivePlayer and replicated death evidence. No force-resurrection fallback bypasses medical state. |
| Rewards | MoneyType accepts cash, bank or black_money. BlackItem must exist in ox_inventory with capacity for the full share. Other accounts use framework AddMoney. RewardEliminatedPlayers controls the eliminated share. |
| Cooldowns | AccountWide=false uses character ID. Set true before first use for Rockstar license restrictions. Changing identifier schemes requires migrating existing cooldown keys. CooldownOnInterrupt applies failure cooldowns at recovery by default. |
| Display | UI controls name, description, scale, gold, vitals and score duration. Timer and KillEffects control placement, sound and details. Position accepts top/bottom combined with left/center/right, e.g. top-center. Use fixed seats that do not overlap the crew panel. |
| Diagnostics | Debug prints event summaries with player identifiers in the server console. Keep logs private. The optional Discord webhook accepts start, completion, failure, elimination, reward, suspicious request and administrator records. |

Mandatory rules stay enforced by code. Compatibility fields describing these rules are informational. These include private HUD visibility, all guards dead, zero police, no late join or rejoin, no leadership transfer, no offline or failure payment, equal splitting, required cleanup and persistent cooldowns. Cleanup.DeadNPCDelay controls corpse lifetime. No props, temporary combat blips or loose reward pickups are created. Guard owners suppress weapon drops. Disable third-party NPC loot handlers for peds with Entity(ped).state.rcMWGuard if your server adds its own loot.

## Persistence and accounting

The database records entrants before combat. The session reserves the mission in memory during the insert. A failed settlement write suspends new starts until an operator restores database access and restarts. The next boot marks active rows interrupted and sweeps tagged guards and stranded players in the reserved bucket. In-flight kill totals, medical callbacks and unsent webhooks can be lost on abrupt shutdown. Inspect affected players with EMS before reopening. Do not run two copies against the same tables.

Each eligible payment has a unique session and citizen pair. Only a successful pending-to-sending database claim permits the money bridge to run. Framework and inventory balances are outside the SQL transaction. On restart ambiguous transfers go to review and are never automatically resent.

```sql
SELECT * FROM rc_merryweather_payments
WHERE payment_status IN ('review','failed','sending','pending')
ORDER BY created_at DESC;
```

Compare the transaction reference against framework logs, inventory history, and the player's actual balance. Only after confirming what happened, use the console command `mwresolve <transaction_reference> paid` or `mwresolve <transaction_reference> failed` for review rows while idle. This records the finding without moving money. Handle confirmed unpaid shares through your audited staff process. A failed robbery has no payable entries.

## Troubleshooting

- **No interaction** — confirm the target resource was started first, check the Z coordinate on your MLO and enable Debug. Check that the character is alive, on foot, unrestrained and in bucket 0.
- **Cannot deploy** — the leader's game probes collision and navigation during preparation. The server bounds and spaces candidate points. Test the dock with your map pack. Add more open anchors, adjust vertical tolerance or move obstructions. Check mwdoctor before opening the heist to players. Dynamic obstructions can still affect paths. Stationary guards retry their path. A missing guard is replaced in its original slot and may regain health.
- **No revive** — verify your installed Wasabi build exposes the documented server RevivePlayer and replicates death or last stand. Check medical logs and disable conflicting hospital respawns during the delay. A missing provider blocks new launches. A failed recovery prompts EMS assistance.
- **Missed headshot** — OneSync damage details vary with ownership and game build. Check damage events, last bone and entity owner on staging. Unattributed deaths advance the wave without personal credit. Client-owned physics and bone hints cannot independently prove shooter identity.
- **Webhook absent** — check the lx_merryweather_webhook setting, outbound access and permissions. Delivery uses a bounded in-memory queue with retries. No messages are sent for empty URLs.
- **No payment** — inspect the four tables, server logs and recipient inventory capacity. Check that your framework returns a boolean for AddMoney. Do not clear payment rows to retry.
- **Unknown native or export** — use current FXServer artifacts and compare installed versions against the bridge files. Keep the resource offline until staging succeeds.

See TESTING.md and tests/CHECKLIST.md for verification boundaries.
