# First walk

Use [Studio testing modes](https://create.roblox.com/docs/studio/testing-modes) with a fresh place. Check the Output window on both sides. Record actual Studio version, place source revision and device. Builds do not establish the observations below.

1. Start without instructions. Can you find the first lantern and distinguish the choices without help? Record where you first hesitate.
2. Take the left path. Fall before the pines and again after lighting the first lantern. Expect the gate, then pines. Look for one light trailing you across the bridge. Light the second lantern and turn. Both lights should catch up. Check that each lamp changes from dark wood to glowing gold, including after a fall. Ring the bell. Look for a circle of lights. Return and confirm the river prompt is back.
3. Spend the flame at the right lantern. Expect immediate ascent and a solitary ending. Verify only the active prompt is highlighted. Try touch, gamepad and keyboard. Toggle both palettes on a small viewport.
4. Start Server & Clients with two clients. Take opposite paths. Check that one player's return cannot change the other player's route, flame, prompts or ending. An out-of-order prompt must not advance the server.
5. Ask which choice the player would make again and why. If a prompt feels unresponsive, separate missing input, time held, range, stage and round-trip latency before changing the design.

Use the fields in `contracts/playtest-v1.json`. Mark unavailable tests blocked. For a failure, include the expected and observed behavior and the smallest repeatable action. Keep feedback free of personal data.

The offline server fixture exercises the shipped script with two simulated players. It cannot verify replication, movement, rendering or real inputs. Record the first moment a player notices the trail changing without prompting them.

Built on [PointLight](https://create.roblox.com/docs/reference/engine/classes/PointLight), [ProximityPrompt](https://create.roblox.com/docs/ui/proximity-prompts), [server validation](https://create.roblox.com/docs/scripting/security/client-server-boundary) and [Rojo](https://rojo.space/docs/v7/getting-started/new-game/).
