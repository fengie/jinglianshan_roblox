# Gallery playtest

## Tracked local preview

For agent previews on Windows use Node and PowerShell 7 from the repository root.
After checking existing windows and available memory, use a frozen XML build in
a private output folder outside source control. Use its independently recorded
digest and the clean shared checkout at the subscribed revision.

`node bench/preview.mjs READER STUDIO_EXE BUILD.rbxlx SHA256`

Keep the original command running through review. Confirm the full local path
and live contents before using a matching editor. A repeated request does not
own that editor. End Play and any child tests from the launching editor, then
close only your own preview through Studio. Inspect each prompt individually.
Save reviewed edits locally to the separate preview copy. Never discard or
publish. Stop on uncertainty. Verify XML, the original digest, process exit and
the second inventory before reporting cleanup. Keep edits and interrupted copies
for recovery. Reconcile them before using a new output directory. An interrupted
run or a matching title never grants close authority.

## Visible runtime review

Freeze the build and the intended player outcome before testing. Record the
baseline, requirements, meaningful gain and cost limit privately. Keep the
following instructions away from the observer.

* Give a fresh observer ordinary Play without coaching or prior context.
  If they can only watch, use one private continuous recording with game
  sound. Preserve their exact first reaction, inferred purpose, next action,
  evidence and limits against that build before discussing intent. The owner
  indexes the entire session through action, result and recovery afterward.
  A model turntable or an agent's impression cannot establish player acceptance.
* While they explore, work on a separate copy. Reproduce known failures,
  reconcile the research behind the shared rule and correct it at source.
  For example, if a rack and its full-size counterpart disagree, trace both
  to the library and placement rules. Regenerate that pair, check a second
  entry sharing the rule and compare an unrelated entry against baseline.
  Never patch only the displayed copy.
* Replay the whole route including return to the gate. Use a fresh observer
  for material changes. Record preferences separately. Default to one matched
  comparison per hypothesis and keep the simpler passing option on a tie.
  If both fail, hold the affected family and revisit the rule or missing
  evidence before another variant. Keep technical, observer and player
  results separate in the parent report.

Use real Play visibly on H1 throughout. Check the actual foreground viewport before starting. Compare every interval from arrival through interaction, interruption and recovery with observed high-quality reference moments. Inspect controls, environment, character appearance and behavior, motion, sound, HUD and performance even outside the feature under test. Record missed intervals and incidental defects, repair the shared cause, check related instances and replay before acceptance. Use the parent experience report and evidence review. Builds and scripted probes alone leave acceptance open.

At spawn keep chat visible. Character, Travel and time of day occupy separate cells in the third row. Check their bounds and text on desktop and narrow screens. Open Travel and confirm it receives clicks over covered cells. Close it, open Character by touch and N, close and respawn. Repeat in court and at the lake. Check both chat and the controls remain usable.

## Character and save recovery

In N, use Cinnabar, turn the portrait and change one layer. Undo must
restore the last saved choices. Close and reopen before applying to confirm
that a preview never saves. After applying, compare the cross collar, face,
shoulders and split panels at a quarter turn, running and landing. Verify a
legacy five-choice save still opens. To recover, restore Attire and Wardrobe
together and keep the saved choices.

For the geometry check run tests/wardrobe.studio.luau as an edit-mode
RunScript on the matching downloaded local gallery. Require one exact
`Wardrobe passed` line and a clean exit. It builds off-world mannequins
with different head widths, varies one choice at a time and returns to the
preset. It checks individual panel and sleeve attachment, contact flags,
preview shape, the 32-stud embroidery limit and the final descendant count.
This does not measure clipping in motion, frame time or visual appeal.


Use N with a fresh Studio test profile. Turn, zoom, change gaze, fringe and layers, randomize, close, reopen and confirm no outfit change. Apply a distinct look. Check the R6 face, sleeves, hair and dash in motion. Reset and repeat. Finish one hunt, report once, buy one herb and practice once. Expect 2 contribution, 1 duty, 0 herbs and 1 practice. Rejoin after Saved and compare. Test an immediate exit during the two-second batching delay. On another account check that appearance replicates and stats remain independent. Verify idle and repeated open/close have no datastore calls, orphan previews or cumulative costume parts. Check a narrow screen.

Run tests/server.py with Luau for invalid and stale records. Retry a dropped acknowledgement with the original snapshot. Never replace an unreadable record with defaults. On conflict rejoin to load the winning save. To roll back restore the previous scripts together and retain the versioned stores. Review any record recovery against Roblox version history before restoration. Never copy live keys into test fixtures.


## Performance is P0

**Before comparing Studio with Roblox Player**, check one place in Version History.
In the reviewed game development checkout run
`python -B studio_inventory.py --arrival SAVED PUBLISHED RECOVERED`.
Use the newest version under All saves, the newest under Published and the version
of the backup you actually opened and tested through return. If any is missing
or differs, stop the comparison and keep both builds. Local tests can continue.

Even when the numbers agree, verify both copies against the intended release.
Join in Player, leave and rejoin. If you see **Lift the flame** instead of
**Browse**, record the mismatch and check the place and publication history.
Only compare after the same [gallery visit and return](#gallery-routes) works
in both without counters, including **To gate**. These checks never publish a build.

Apply this to visuals, maps, movement, UI, combat, residents, persistence and networking. Start with the same player action on the current build. Hold the camera, settings, device, player count, lighting and route fixed. Record the proposed benefit and what work grows per player, component or frame. Bound each source of work before adding detail. Prefer reuse, inactive sleep and local presentation. Keep authority on the server.

Run the [tour](#automated-sweep-before-a-performance-claim) for client changes. Compare frame tails, stalls and visible motion through entry, steady play and recovery. For shared work compare server step stalls, send rate and retained instances, heap and process memory under matched active and idle loads. Include disconnect, respawn and teardown. Repeat suspect windows and isolate one change. Use the GameDev window checks. Hold expansion on repeatable regressions until repaired or rolled back. A pass on one machine does not clear lower tiers, multiplayer capacity or long sessions.

Clouds use hidden placement guides and a local pool of up to 32 moving particle sources. Check the 16 particles per second steady emission limit and one startup puff per source. At Mirror Lake watch both side towers from the approach for 30 seconds. Look for a passing cloud that hides part of a floor and reveals it again while the entrance remains readable. Repeat after C off/on and leaving and returning to the lake. Even correct WorldPosition and Enabled readings can coincide with invisible particles. Record p99 alongside p95 and max. Inspect soft edges, gaps, travel and fade in Play. Test C off and on, reduced motion, travel between peaks and teardown. Script counters cannot verify rendered particles.

## R6 and flicker

Run python -B tests/server.py with the path to the Luau executable. Keep luau-analyze beside it. Offline analysis checks even the Studio-only branches. Run each live probe separately and stop Play after any interrupted run.

Run [parkour.luau](tests/parkour.luau) in solo Play and focus the viewport. Check redirection, rejected third jump, short release, climb limit, saved jump into a sideways flicker and landing. Repeat manually at a building. The wall check requires an anchored solid face. The shared climb allowance is 0.65 seconds between landings.

Use Avatar Settings in Studio and check the overflow menu for R6 Only. This is an experience setting covering all its places. A new experience or a downloaded local file can have other settings. Confirm an R6 Humanoid and Torso on first spawn and again after resetting. Check the shoulder during Palm and count one Flicker trail on the new root. Preserve player appearance and automatic character loading.

In solo Play run [flight.luau](tests/flight.luau) in the client command bar, focus the viewport and let the four trials finish. Check ground, rising, falling and jump during dash. Require actual forward motion, an upright avatar, vertical travel for jump cases, under 0.4 stud of descent during fast travel, a stopped wake and no residual slide. Inspect air strokes for stray ground dust. Test a wall next. Use a separate pass with reduced motion. Stop Play to reset.

## Dash and moving contacts

In solo Play run [movement.luau](tests/movement.luau) from the client command bar and focus the viewport during the countdown. Keep the default keyboard controls and leave them alone. The sweep places the avatar at each approach, sends actual double taps and measures only the subsequent movement. It returns to Gate. Stop Play to remove any interrupted fixture.

Face an oblique camera away from the initial avatar heading. Double tap each direction. The torso and root should snap to the camera's level heading at takeoff even while strafing or retreating. Confirm rotation control returns on braking and on wall impact. Check the four directions, low curb, thin offset corner and both directions across the court edge and the inclined deck at each of eight peak landings. Output lists travel, peak speed, residual speed, stalls, slowest frame in ms and sampled forward speeds. Check lines show changes in ground clearance, lateral error and reverse step in hundredths of a stud, then whether braking occurred. Measure clearance relative to the local floor so climbing a bridge does not count as bouncing. Repeat lost-focus runs. Review visible texture flicker separately.

Compare a single press, mixed directions, a held second press, menu input and a respawn. Expect immediate walking on the first tap, an immediate burst and a weighted stop. Listen for the push, air and lighter plant. Keep the same direction through the burst. Check ordinary walking immediately after release. No gamepad binding or touch gesture is assigned.

## Motion and impact effects

Watch the hand, trail and sound together through a Palm strike. Compare the
gather, extension and return with the previous build at the same frame rate.
The arm holds full extension from 310 to 360 ms and rests by 670 ms. Check
that a seated avatar, death or opening Browse during the gather cancels
the pending strike. Close Browse and try a new strike. Expect one accent.
If the first contact frame misses the trail window (410 ms), discard it.
Check a jump landing separately. The offline Flow replay samples 100 input
phases at each of five rates. It cannot establish device audio sync or feel.

Start fresh solo Play at Gate. Paste [weather.luau](tests/weather.luau) in the client command bar, focus the viewport and leave the controls alone. The test drives Palm, jump, a higher drop, repeated strikes and three fixed weather comparisons. Check Output for Effects complete, three reusable contact anchors and twelve moving sources at the gate, court and lake. Stop Play to reset. Compare frame times on the same device at the same settings. Repeat on weaker hardware before increasing density.

In a separate pass, check a distant warning during a burst. Listen for a heavier landing after a longer fall. Travel should never count as a landing. Reset during recovery and check one hand trail and one body wake on the new avatar. With reduced motion enabled check that the trail and contour drift stop. In the gallery keep Flow and LightCheck together when restoring the previous release. The separate combat client retains its fallback when Flow is absent.

## High court duty checks

In solo Play run both west hall jobs from README. Try reporting early and twice. Expect zero then nine points for a first hunt and no extra payment. Leave before trading and return. Buy once, fail a second purchase, practice once, and check two points remain. Compare the two named residents while travelling and after a return. Count 16 rigs and no PeakLife folder after leaving. Compare timed travel and focused windows. Check the same identities with a second client and separate point balances before multiplayer claims.

Run tests/server.py for deterministic loss, retreat, successor, savings, spending and a full memorial buffer. The server owns consequential outcomes. Keep future combat, inventory and character adapters behind the same checks. Restore the prior client scripts and remove only the matching Sect script together when reverting.

## Resident motion and frame time

Compare the same court with and without practice. During a 220–250 ms hitch,
check the first projected step, movement around corners, immediate defense
and the return to the timed path. Short visible gaps advance the displayed
path by up to 50 ms per sample and catch up at up to 1.25× speed. Hidden
residents, a new duty and path delays above 350 ms resync directly.
Keep the actual frame stall and elapsed sample gap in the report even
when the visible step improves. Combat and the server clock stay current.

### Automated sweep before a performance claim

This sweep measures Studio alone. For a Player comparison, [verify both builds first](#performance-is-p0).

In the gallery start a fresh solo Studio Play at Gate. Keep J closed. Paste tests/tour.luau as a single command in the Play client command bar, run once and focus the viewport during the ten second countdown. Leave it foreground and untouched until Tour complete. Stop Play on interruption or input failure. Never put this driver into the shipped place. Use a single paste, since simulating individual keystrokes can stall the editor during entry.

The sweep reads the travel list, drives the server request for each landing, checks arrival, measures entry, a fixed view and a full turn, then checks Gate recovery. It also clicks Browse, Next and Back and switches assembly on, off and on. Expect 56 rows and no invalid focus. Check resident counts at each phase (16 peak, 6 lake, 12 river or assembly, zero at Gate), activity folders and the first and last Gate turn instance counts. Missing bodies or routes invalidate comparisons. Save only Tour lines from ready to complete locally. GameDev windows.py tour accepts these on stdin.

Investigate p95 above 33 ms, any frame above 100 ms or visible root step above one stud. These are short screening windows. Steps count changes between consecutive viewport projections beyond 160 studs, including occluded residents. A low count may mean idle residents or no sightline. Repeat flagged views at fixed lighting for two focused 30 second windows. Compare sky and crowd at the same location, then a second device tier, multiplayer and repeated travel with a matched idle soak. Keep load, server and client results separate.


In solo Studio Play, use J to reach High court. Face the north hall with residents beyond 160 studs, focus the viewport, leave J closed and let loading settle. Save two consecutive 30 second Motion and Kit client pairs locally. Repeat with the same camera, lighting and graphics. Compare a turn away, the full crowd, a near greeting and return to Gate separately. Reject focus loss, missing bodies and intervals without distant walking. A low update count includes idle time.

- Compare p95 and over33ms against frame budget. Compare maxGapMs with the longest frame. This measures time between samples for continuously walking distant residents outside the rear cull, including some offscreen actors. Check actual visible displacement from the player camera too.
- maxStepMs measures the worst single resident batch, including rig creation. It excludes rendering, physics and building the district. Record rigs separately on arrival and at steady state. Watch for long frames even when the batch is cheap.
- Run tests/server.py with Luau. Exercise the production presentation loop at 25 through 144 fps. Keep route selection cached. Render moving roots on frame time, limit joint updates separately and spread rig creation over frames. Verify quick turns, interruptions, cleanup and return. Restore the previous pair of Residents and LightCheck scripts together if a regression appears.

## Lighting and recovery

From the gate compare the shadow under the eaves, warm lanterns, edge mist and far ridge at each T stop. Confirm the live shadow moves again. Swap assemblies at night and check both extra lights disappear with the lanterns. Compare G, River town and Mirror Lake at the same hour. Walk through a bank to check visibility. Toggle C twice, switch L off and back on outside the lake and respawn. Repeat with a second viewer on Live.

Use the same warm camera, device and quality. Alternate plain and live windows, record median, p95 and frames over 33 ms. A plain view is a diagnostic control. Compare builds separately. Check one Atmosphere, one grade, up to four extra banks outside the lake and two shadowless lamps at the nearby festival gate. Check for retained emitters on exit. Keep the standalone workshop comparison fixed.

## Gallery routes

Try a visit while seated. The preview should stay open and explain how to retry.
Stand and retry. Check the right player moves and the panel closes. Repeat for
To gate immediately after arrival. On a timeout check location before retrying.
Reset during a visit. The new character should stay at spawn until a fresh request.

In Browse, find Steam Tower and choose Vent steam. Turn during the lift.
Both halves of the lid and grip should stay together while the curls rise
and fade. The camera should keep its distance. Try Clear steam, switch to
Spice Bins mid-lift, then return. Check that the lid settles, the cloud
clears and the shared exhibit stays still. With reduced motion on, expect
a still pose until cleared. Visit the tower and return to the gate.

1. Start Play at the demonstration gate. The browser should show 102 pieces. Open and close the character sheet. Tap Full view above the time of day. Swap three times at the prompt without moving. Check the roof tips and threshold stay visible and the first assembly returns. Tap Return and check the original camera and exposure. Repeat at 320 pixels wide, after rotation and with V and E. Check that each tap triggers only its own action.
2. Open Browse, select Shrine and turn a prop. Press L, N and G. In Studio also try Shift+J, Y and U. Check the lighting, character sheet, location and probes stay unchanged. Visit exhibit. Walk around it, toggle L twice, open and close N, reopen Browse and check the selection survived. Choose To gate.
3. Scroll the collection list down to Tea. Turn the three patches and select the next one. Check the centre changes. Repeat for Highland and Orchard. Visit a roof and a paving cell at full scale.
4. Press G and walk into the high hall. Cross each bridge both ways. With a second player on the court, use P to look down and return. The other player should stay on solid ground.
5. Open J or tap Travel. Try every landing including both lake shrines. Walk the side approaches across the water and enter the river palace. Jump to Gate from the fixed vista, fall from a peak and check the gate, browser and camera recover.
6. In Server & Clients leave one player browsing while a second changes the assembly. Check the preview stays independent. Swap roles, fall off the floor and check respawn. Record the release, device, player count, failures, frame time and retained memory on repeat visits.

Use [Bridge checks](bench/README.md) and the [construction rack](bench/CONSTRUCTION.md) in the same gallery. Verify the release against SHA256SUMS.txt. Keep a copy of the current shared edit and compare it before any replacement. Test the previous verified build locally if recovery is needed. Preserve unrelated places and edits. Verify Team Create and a non-editor member joining separately.

## Movement, surfaces and service standard

Use the player as the ruler. The provisional 36-stud sensing radius and 48-stud movement burst are layout probes, not character abilities. Reserve six bursts plus 16 studs at each end across both court axes. Keep 36 studs overhead clear. Reserve 72 studs between bridge rails. Place activity beyond the fight square. At 64 studs per second check turn room, bridge transitions and return at the edges. Repeat at ordinary walking speed. Only change speed in a throwaway Studio Play session.

Run verify.py against the actual gallery. tests/standards.py checks the 100 models by category, including their material, anchor, contact, budget and functional parts. Check each new piece by eye at hand, approach and skyline distances. Use textured materials on working surfaces, emissive trim sparingly, and a stable contact surface independent of decoration. Reject visible gaps, unreadable labels, missing prompts or blocked routes even when the build passes. Inspect gate, lamp and model interaction in Play.

Walk into each lodge from outside. Confirm a native seat weld, jump and walk away, then travel. On both banks use real input at the counter. Check five studs of shutter travel, reverse mid-motion and depart while open. Expect the shutter down on return. Follow all six carpet relays and check both directions. Watch one resident through a doorway for a full return, a pause and a change of gesture. Verify a live R6 Humanoid, moving shoulders nearby, no collisions and no server copy. Compare with another client in a different district. Check that RiverLife, PeakLife and LakeActivity disappear on exit, overview ranks clear on return and no activity survives a respawn. Reject extra warm-cache rigs.

At each town landing compare the first walking frame with the previous gallery under the same T preset, field of view and UI. Before moving, point to the relay. The near inlay should lead to a gate framing the seal, with separate lantern roofs visible against sky. Repeat in 3:4. Check the approach in motion for shimmering edges. A projected point alone can pass with its object missing in Studio. Dismiss the overview before judging. Check tests/court.luau through tests/server.py for the 160 local decoration limit per occupied town and the open fight square. Leave and verify the decoration leaves with PeakLife.

For all five towns use the relay and timed desks. Try finishing before starting. Repeat after a fall. Validate 16 walkers, changing positions and a single PeakLife folder per occupant. Return to Gate and require its removal. No individual server loops. Cap the shared peak hierarchy at 1300 instances and the gallery file at 4 MiB. Repeat five circuits, record frames over 33 ms and p95, then compare idle counts with the same camera after warmup. Investigate p95 above 33 ms, a sustained rise after settling or any retained scene. Repeat on a lower-end client and with a peer. A short Studio pass does not establish server lifetime or capacity.

### Training and movement

Use fresh R6 Play. Run tests/flight.luau in the client command bar. Check both air attempts beyond cooldown, ground recovery and the four directional silhouettes. The optional second argument of Flow.start accepts a skin table. Each forward, side or back function receives normalized progress and side sign. It returns additive XYZ rotations in radians for waist, rightShoulder, leftShoulder, rightHip and leftHip. Omit any direction for its default. Physics, charge and collision remain in Flow.

At a peak face a disciple, click once and hold position. Expect repeated guards and counters. Five landed counters exhaust practice HP. Strike back to force a yield or win. Cross behind a windup to dodge. Leave eight studs or break sight for twelve seconds to end the search. Return sooner to resume the duel. Check the route resumes without a jump. A new server assignment takes priority. Practice HP never changes the real avatar. Repeat while moving away, behind cover and during travel. Check X and clicks on menus do nothing. School comes from the peak identity, with role as the temporary rank input. Keeper, disciple or guard, elder and master unlock zero through three extra techniques. Replace these inputs with authoritative identity data before any shared damage or rewards. Never infer real progression from the cosmetic actors.

Check the path under arches and through open bays. Dash against posts, bridge rails, counters and rock bases. Keep thin overlays, foliage, wind and effects intangible. Inspect moving mist after walking several hundred studs along each axis. Restore the previous gallery as a unit to roll back both the scripts and the component flags.

## Session actor functions

These are callable rules for the main place. There is no sprint key, new remote,
save migration or automatic replacement of gallery training. Use the server's
Schedule module from StarterPlayerScripts and Actors from ReplicatedStorage.
Pass a unique life ID, a trusted rank ordinal, a stable integer seed and a
school key from Schedule.fighter. Reuse one state per life across activities.

```luau
local Actors = require(game.ReplicatedStorage.Actors)
local Schedule = require(game.StarterPlayer.StarterPlayerScripts.Schedule)
local a = Actors.new(72, Actors.QiCondensation, 19, "TeaCounter", Schedule)
local distance, speed, trail, seconds = Actors.run(a, 0.2, true, true)
```

For simulated travel use distance and ordinary pace for the remainder of dt.
For live movement apply the returned end speed or restore the prior controller
on nil. Never apply distance and velocity together. Pass actual moving intent.
Ordinary running spends 10 stamina/s at 24 studs/s. Enhanced running also
spends 20 Qi/s at 36. Qi exhaustion drops to ordinary running. Release to
recover 10/s. Mortals have zero Qi. Send the technique only on changes and
use Flow.runTrail with a dedicated pooled trail. Disable and clear it on stop,
death, reduced motion and teardown. Actors.dash shares the existing distance
curve, cooldown and one air use. Only confirmed ground support resets air use.

After server validation use the shared clock and local duty roster below.
Assign sect, guard, leader, righteous and steadfast from authored data.
The dispatchers resolve alarms once and append the chosen defender. The host
supplies visibility, pursuit,
navigation, search timeout ticks and available allies. Only pass confirmed
Mercy, Escaped or Departed outcomes. Feed a death record to the existing
bounded memorial workflow and only eligible kin. Require a witness or active
treasure plus tracker ability. Use fresh identities on succession.

Repeat a hit on the same resident while the guard searches. Expect one call
until the guard resumes duty. At the 12-second search deadline another hit
must recall a defender even before a combat tick. Test direct hits and strikes.
With an empty post, further hits retry at most every two seconds per caller
and threat. A responder shares a notice with callers without retaining them.
The server profile initializer returns changed, active and the shared clock.
Use the clock with workspace:GetServerTimeNow(). The first server station
lookup creates one mortal session actor. active(player) returns the account
and that actor, withholding the account during combat. Profile saves contain
neither the actor nor session coins. PlayerRemoving retires the actor before
any save wait. Shutdown retires remaining actors and stops the clock.
The offline suite runs those handlers with simulated events and a paused
write. Verify actual delivery separately in Studio by using a station before
leaving, then rejoining and repeating with a second client still present.

For separately managed actors use Actors.depart(clock, now, actor) before dropping a life from its roster
and before stopping the clock. It settles due sales first, releases future
holds and ends defense without a death. Duplicate removal is harmless.
A stale roster cannot reassign that life. Drop the host references, cancel
pending work and use a fresh life ID on return. A streamed-out character
still in the simulation keeps its life. A Departed outcome on dispatchTurn
ends only that encounter. Observers release a retired target on their next
turn or duty check. Before first sight a tracker has only an ID and needs an explicit outcome.
After visual confirmation a duty check releases pursuit on death or departure
even if there is no further combat turn.

The offline tests/server.py replay keeps 4,096 observers and a control alive
while collecting retired actors, auction lots and clocks through weak keys.
Check this in the pinned Luau CLI only. Never force collection in gameplay.
Repeat live departures with the server retention test to measure engine
instances, connections and memory separately.

At calendar boundaries call Schedule.activity before moving a routine forward.
Hold the ordinary duty while committed. Recompute from current venue time on
resolution. Never pay a skipped duty. Use separate session coins for sample
commerce. Validate proximity and inventory before visit or bid. Give each lot
an integer price, positive reserve, seed and opening interval. A bid requires
continued participation. Combat, tracking and death withdraw it immediately.
Use Schedule.withdraw only to cancel an offer while staying active. Outbid actors have no remaining obligation.
Reopen bidding from reserve within the original window and require fresh offers.
Use one Schedule.session(lots) for the simulation window. Supply fresh lots
from all venues, keep their deadlines fixed and use one server time source.
Use clock:bid(now,actor,lot) and these entry points for separate events.

```luau
local reaction, alarm, death, defender = Actors.dispatchHit(clock, now, roster, victim, enemy, damage, grounds)
local action, detail, response, alarmFromStrike, fatal, relief = Actors.dispatchTurn(clock, now, roster, actor, target, range, visible, grounds, outcome)
local joined = Actors.dispatchArrival(clock, now, request, leader, enemy, ally)
```

Pass an empty roster when nobody is on duty. For Attack, detail is the move
and the strike has already landed. For SaluteAndWard, forward a non-nil detail
as the request once. Dispatch arrival only when the ally actually reaches the
fight. At the search deadline the old request expires even if arrival runs
before the next turn. A dispatched turn already processes the search timeout.
The first activity, visit, bid attempt or perception update at or after the
deadline also clears the old incident. Use the same trusted time for the
clock and the action. Select the current window once. Never replay skipped
visits. Seeing the former target after expiry needs a fresh encounter.
In local practice, back away 16 studs after two counters. A wall, ledge,
different floor or height change must prevent the run. On a clear anchored
slab expect one straight commitment per bout, stopping four studs short of
the observed position. A keeper pays stamina at ordinary speed. A disciple
also spends Qi. Check trail suppression under reduced motion and cleanup
after arrival, surrender or unloading. Move beyond 24 studs, wait for search
expiry and watch the resident retrace its step before resuming. Confirm real
health stays unchanged. The corridor check assumes static scenery.

For practice, land five follow-up palms after opening a bout. At 15 HP
a cautious opponent bows for one second, then retraces any closing step.
A steadfast opponent can still counter until the sixth follow-up ends
practice. Repeat with the same resident. Identity and role determine the
provisional trait once per bout. An explicit steadfast value takes priority.
Neither outcome changes real health or awards progress.

During a fight, feed Pursue into Actors.run only while moving. Request Qi
when the turn supplies a technique. On Recover, release sprint and its trail,
call Actors.run with both intents false and keep observing the same target.
Below 12 stamina the actor rests until 24 to resume pursuit. In reach,
12 is enough to strike. Advance resources once per elapsed interval.
Use clock:at(now,action,...) for other actions, passing their usual arguments including time
where required. Never dispatch a raw hit first. Process equal-time actions in
server order. Expiry wins ties. Earlier hits withdraw the bid. Late events
must use observation time, since the clock rejects backdating.
clock:advance(now) returns the next deadline for a single wakeup. Cancel that
wakeup on teardown and call clock:stop(now) to settle expired lots and cancel
the rest. Read winner ID and paid amount from the closed lot once for display.
The wallet already reflects settlement. Discard old windows.
No persisted currency or client authority. Run tests/server.py with Luau for
rate, incident, resource and settlement checks. Visual and multiplayer behavior
require a later adapter trial.

### Walking at a distance

Track a single guard on a continuous patrol. Move the camera from 220 studs
to 32 and back to 220. Moving the player alone leaves camera distance unchanged.
Check the arm relative to the body in each three-second view. Compare movement
counts, longest held pose and frame peak. Investigate holds over 50 ms that
exceed the frame peak by more than 20 ms. Review timing and visible quality
separately. Check the skyline crowd beyond 232 studs and turn away to verify
the cheaper background updates. Unload during the walk and check cleanup.
Restore the presenter and resident tests together if cost or contact regresses.

### Pursuit animation

Watch a distant disciple go from guard to running and back to guard.
Compare arm rotation relative to the root on each moving frame. Check
the first change separately. Look for repeated holds followed by a snap.
Follow visible running at the existing root cadence and ease into guard
for 0.2 seconds. Verify the counter still lands or misses on time and
that the resident returns to its ordinary pose budget. Repeat with the
camera turned away and unload mid-run. Restore Residents and its replay
test together if movement, contact timing or frame cost regresses.

## Preview controls

Every model inspection surface, including customization, needs direct yaw and pitch, zoom in and out, screen-plane pan and a view reset independent of content changes. Reuse PreviewCamera on the existing ViewportFrame. Keep shortcuts optional and leave walking and the world camera alone.

The starting gallery only offered fixed steps. Use the [Three.js OrbitControls](https://threejs.org/docs/pages/OrbitControls.html) gesture conventions with original Luau and no added dependency. Follow Roblox [GuiObject](https://create.roblox.com/docs/reference/engine/classes/GuiObject) for local starts and [InputObject](https://create.roblox.com/docs/reference/engine/classes/InputObject) for movement and touch identity. Keep one camera per preview and no idle render loop. Input routing and frame cost need device checks.

In Play try the portrait, Browse kit (including steam and the three-piece comparison) and the component checker. Drag left/right and above/below, wheel both ways and drag with right or middle to pan. Repeat with one finger and with two fingers moving together and apart. Change clothing while inspecting, then Reset view without undoing the change. Release outside, interrupt with focus loss and close mid-drag. Check reopening, a sibling selection, existing Turn and Face detail shortcuts, and ordinary movement and world zoom outside each panel. Check the world camera stays still during inspection.
