# First walk

Before Play, expand ServerStorage in Explorer. Look for **Build**, the place name and
the eight-character prefix of the [release](https://github.com/fengie/jinglianshan_roblox/releases)
revision. Select it to compare the full Value with the Studio tag after removing `studio-`.
Manual builds normally say `local`. Older copies may have no label. A label identifies the input
build only. Check version history for later edits and preserve them before replacing a copy.

Use [Studio testing modes](https://create.roblox.com/docs/studio/testing-modes) with a fresh place. Check the Output window on both sides. Record actual Studio version, place source revision and device. Builds do not establish the observations below.

1. Open the downloaded game in a fresh Studio session. Record any migration dialog
   before Play. Keep chat and the player list open. Check that you can read
   the objective and switch Light and Dark at the first lantern. Resize from a
   narrow tall view to wide and back. Also check a short phone landscape view
   where the objective stays at the top to leave room for prompts. Can you find
   the first lantern and distinguish the choices without help? Record where you first hesitate.
2. Take the left path. Fall before the pines and again after lighting the first lantern. Expect the gate, then pines. Look for one light trailing you across the bridge. Light the second lantern and turn. Both lights should catch up. Check that each lamp changes from dark wood to glowing gold, including after a fall. Ring the bell. Look for a circle of lights. Return and confirm the river prompt is back.
3. Spend the flame at the right lantern. Expect immediate ascent and a solitary ending. Verify only the active prompt is highlighted. Try touch, gamepad and keyboard. Toggle both palettes on a small viewport.
4. Start Server & Clients with two clients. Before moving, check both views for separate feet on the court and a readable lantern prompt. Reset one while the other stays, then return together after the endings. Take opposite paths. Check that one player's return cannot change the other player's route, flame, prompts or ending. An out-of-order prompt must not advance the server.
5. Ask which choice the player would make again and why. If a prompt feels unresponsive, separate missing input, time held, range, stage and round-trip latency before changing the design.

Two simultaneous arrivals in build 7d1a0ab stacked at the lantern. The server
used the same [PivotTo](https://create.roblox.com/docs/reference/engine/classes/PVInstance#PivotTo)
target for every character. Test horizontal clearance even after gravity settles.
Exercise the 30 by 26 stud courts with ordinary avatars. A full court or oversized
accessories can still cause overlap. End Session and check both clients and the
server have closed.

Use the fields in `contracts/playtest-v1.json`. Mark unavailable tests blocked. For a failure, include the expected and observed behavior and the smallest repeatable action. Keep feedback free of personal data.

The offline server fixture exercises the shipped script with two simulated players. It cannot verify replication, movement, rendering or real inputs. Record the first moment a player notices the trail changing without prompting them.

Built on [PointLight](https://create.roblox.com/docs/reference/engine/classes/PointLight), [ProximityPrompt](https://create.roblox.com/docs/ui/proximity-prompts), [server validation](https://create.roblox.com/docs/scripting/security/client-server-boundary) and [Rojo](https://rojo.space/docs/v7/getting-started/new-game/).

## East bank

Use [Studio server and clients](https://create.roblox.com/docs/studio/testing-modes). Two players start fresh. Try the bridge without instructions first. Record time to first spirit kill, whether startup and recovery were readable, and any misread hit. Try a short and full Lotus, step out of a telegraph, try T twice in air, then advance a realm. Test taps and hold/release on a phone viewport with chat open and both themes. Verify one-sided duel consent does no damage. Opt both in, fight, leave during a cast and check damage stops.

Buy the last ore from two clients against the same listing. Only one sale should complete. Check stale price rejection, keeper restocking, pause/resume, full storage and withdrawal. Before persistence, measure the effects of exhausted treasury, departing hoarders, new arrivals, trade volume and ore oversupply. Constant currency alone cannot stabilize prices.

Capture frame times and memory at idle and under overlapping effects using [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler). Compare the same devices and player counts before adding terrain. Follow [Roblox performance guidance](https://create.roblox.com/docs/performance-optimization/improve). No frame budget has been verified.

Reference study. [Odyssey guidebook](https://roblox-arcane-odyssey.fandom.com/wiki/Guidebook) and [techniques](https://roblox-arcane-odyssey.fandom.com/wiki/Techniques) informed the T traversal input and tradeoffs between reach, speed and recovery. [Arcane Reborn](https://www.rolimons.com/game/3099809263) is indirect context for Adventures. No original timing table assumed. Test these original values against player decisions.

## Performance and cleanup

Run `python -B tests/server.py` with Luau on PATH. CI already runs this on each build.
The four loads (1, 16, 64, 128) exercise real server callbacks against doubles in one
crowd for 32 waves each. They check teardown after interrupted casts, storage bounds,
reconnects and silver conservation. Compare timings only on the same runner.
These numbers exclude Roblox physics, replication and rendering.

Keep the warning, impact and timing readable first. Spend spare work on motion
and color. For 128 simultaneous Petal strikes, CI compares a tight group with
200-stud spacing. Count character lookups separately from deliveries. The
85-stud cutoff allows 16,384 player impact cues in the group. The server
sends up to 16 strikes per viewer per message and flushes within the same
step. Expect 1,024 impact calls in the group and 128 when spread out.
One strike still uses the original message. Windups go out immediately
and still scan online players. Message counts cannot predict bytes or FPS.
In two-client Play, start Tide about 0.35 seconds before Petal nearby.
Check both warnings and impact positions, then repeat with one player
outside the 85-stud range. Return and confirm a single strike still appears.
Each client shows every ring and up to eight immediate six-petal bursts,
refilling ten bursts per second. Repeat after a quiet second to check recovery.
In multiplayer compare the same scene, device and input schedule. Check that
the first quiet cast still blooms, warnings disappear, and the busiest view
stays legible. Profile network traffic before increasing the player limit.

In KunlunKit, open Output before Play. Studio prints aggregate Kit client and Kit server
lines every 30 seconds without uploading data. Client render intervals use 0.5 ms
upper bins capped at 250 ms, plus the uncapped peak. Server steps use Heartbeat.
Process memory can include Studio and both sides of a solo test. Never add their MB.
The Luau heap fluctuates with collection. A single increase does not establish a leak.

In the [two-client comparison](https://github.com/fengie/jinglianshan_roblox/issues/2#issuecomment-7787574292)
the slower client switched with focus. Click the measured viewport before
warmup and leave it active. The probe uses [Roblox window events](https://create.roblox.com/docs/reference/engine/classes/UserInputService#WindowFocused)
and initial input to track focus. Unknown, inactive and transition windows
print `Kit client excluded` instead of frame statistics. Repeat a phase if
any window was excluded. Switching away during Y invalidates the whole
comparison even if the avatar returns normally. Stop Play and start fresh.
These events do not measure visibility, hardware tier or the cause of a stall.

If a name floats above an empty lane, first [compare against a plain spawn](https://github.com/fengie/jinglianshan_roblox/issues/2#issuecomment-7790439734).
In local Studio Play press **J** for [body part boxes](https://create.roblox.com/docs/reference/engine/classes/SelectionBox)
on your current character (jade) and one other (amber). Walk through the gate
and check separation. Press J to clear. Refresh after a respawn. A roster
change clears the boxes. They show part extents, not collision shapes or
loaded appearances. Ignore all timings from this diagnostic session. Restart
Play with visible moving avatars before a graphics comparison or soak.

J also prints aggregate mesh status for each snapshot. Every 30 seconds
Studio checks the first 15 local body parts, skipping the root. A failed
or unresolved mesh, an empty body or a missing character excludes the
window. Discard the first clear window after a failure too. Keep these
markers in the log. A clear boundary cannot prove visibility between
samples, successful animations or a fully loaded peer.

A join or departure prints `Kit server excluded` for that window, even if
a replacement restores the count. Keep that marker. Restart an interrupted
comparison after warmup. During the hour test, schedule churn outside the
steady samples. Check a leave and rejoin within 30 seconds, then confirm
the next full stable window reports steps again.

1. Record build, device class, resolution, graphics quality and actual client count.
   Start with low graphics on the weakest available machine, then repeat on a faster one.
   Use separate Studio clients for multiplayer. Discard the first two windows.
2. Compare three windows each at spawn, K then B through the plaza, and H at shore.
   Repeat with clouds and effects toggled, keeping the camera and route identical.
   Compare p50 and p95, frames over 50 ms, server steps, outbound rate and peak.
   Initially investigate sustained p95 over 34 ms on low or 17 ms on fast hardware.
3. Keep one client connected for six blocks of 20 server windows after warmup.
   In windows 1 through 15 repeat K returns, swaps and respawns. Have another
   client leave during travel and rejoin in each block. Check the remaining
   player can still travel. Restore occupancy and camera before window 16.
   Rest for windows 16 and 17. Compare the lowest instances, heap and process
   memory in windows 18 through 20. Repeat with both clients idle throughout
   as a control. Keep all exclusion markers and restart if recovery is interrupted.
   Investigate repeated rising floors across three recoveries, lingering effects,
   duplicate callbacks or lost controls. Profile the responsible phase before scaling.
4. Repeat on a private server with real clients and the Developer Console before
   raising capacity. Studio probes are off there. Include crowded activity and dispersed
   exploration. Keep the last proven cap if any tier fails or has no measurements.

Before comparing performance, start Server & Clients with two players.
Check both cameras after physics settles. Each avatar should stand on the
floor, at least five studs apart horizontally, with the full swap key visible
above the travel controls. Keep one at spawn and use K twice on the other.
Repeat with M and after reset. Check the idle avatar stayed put. Try both
at the same destination, then disconnect one and check the remaining player
can still return. Twelve candidate spots are a spacing aid, not a capacity
claim. When all are occupied the server takes the spot with most clearance.
Record which window has focus. Background Studio clients can run at a
different cadence. Never use the inactive window to classify the device.

For a shorter Studio-only cleanup test, stand at the workshop spawn after
warmup and press Y once in Play. Leave controls alone for about five minutes.
Each of three cycles visits and leaves the lake eight times through K, then
rests for 60 seconds and prints three aggregate samples five seconds apart.
Keep the player count fixed. Compare the minimum of each metric per cycle.
Any interrupted run is incomplete. Stop Play before retrying. A slow server
may miss the 1.5 second check. Inspect the destination before blaming cleanup.
This checks one client's local effects. Keep the longer server test above.

For an idle control start fresh with the same build, graphics, occupancy,
camera and warmup. Press U at spawn instead of Y. The client stays at spawn
through the same 48 waits and nine samples. Confirm both runs show the
expected avatars and textures. Discard both if occupancy changes or either
run loses focus. Compare first-to-last cycle minima within each run before
comparing the two changes. If both climb, repeat in reverse order before
attributing growth to visits. Keep each complete 11-line block separate.

Stop Play to reset. For rollback reopen the preceding workshop and game release.
Record aggregate outcomes only. Never attach raw logs or player identifiers.
