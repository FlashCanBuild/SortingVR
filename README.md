# SortingVR

**Don't just watch a sorting algorithm. Be the sorting algorithm.**

SortingVR is a PC VR game built in Godot where you physically act out a sorting algorithm. Blocks of different heights sit in slots in front of you, pseudocode floats on a panel beside you, and at every step you decide what the algorithm does next: compare two blocks, move a block, or update an index variable. You may only take the actions the algorithm would take, and a referee checks every move.

[Video walkthrough](https://www.youtube.com/watch?v=OAUCVCvbMRI) | [itch.io](https://james-goodwin.itch.io/sortingvr) | Latest release: v1.0.0

---

## Who it's for

High school/college computer science students learning algorithms and data structures. SortingVR is a learning aid and not a replacement for analyzing algorithms on paper. Use it to build intuition, then go back to the pseudocode and ask why it works.

Created for DES 156, Project 4 UX for the Future, at Lehigh University.

---

## Requirements

- A Windows PC with a dedicated GPU (developed on an NVIDIA RTX 4070 Laptop GPU)
- A VR headset with an OpenXR runtime set as the active runtime
  - Developed and tested with a **Meta Quest 2 over a USB-C Link cable**
  - SteamVR with an OpenXR-compatible headset should also work, but is untested
- Tracked controllers (hand tracking is not supported)

### Quest setup tips

- Use a **USB 3 data cable**. Power-only and USB 2 cables cause lag or fail to connect. Meta's official Link cable works well.
- Start the Meta Horizon Link app and enable Link on the headset **before** launching the game.
- If Link shows a "hardware is incompatible" banner on a laptop with both embedded and higher-end graphics, it is not necessarily a hard block. The headset may still connect.
- If the game is stuck on a loading screen, close and restart the Meta Horizon Link process, then relaunch.

---

## Download and run

1. Download `SortingVR-windows.zip` from the [Releases page](https://james-goodwin.itch.io/sortingvr).
2. Extract the whole folder. Do not run the `.exe` from inside the zip.
3. Connect your headset and start your OpenXR runtime.
4. Run `SortingVR.exe`.

Windows SmartScreen may warn about an "unknown publisher" because the build is not code-signed. Choose **More info**, then **Run anyway**, if you trust the source.

---

## How to play

Start with the **tutorial panel** in the world. It walks through the controls and the three kinds of steps.

### Controls

| Input | Action |
| --- | --- |
| Left stick | Move and strafe |
| Right stick | Look around |
| Grip | Grab blocks and panels |
| Trigger | Click UI with the hand laser pointer |
| Grip while pointing at a panel | Pull that panel in front of you |
| Fingertip | Press the TRUE and FALSE buttons |

### The board

- **Blocks** are numbered, and their height and color match their value. Smaller values are redder, larger values are bluer.
- **Slots** hold the blocks and represent array indices. A separate **temp slot** makes the hidden `temp` variable of a swap visible.
- **Pseudocode panel** shows the algorithm and highlights the line you are currently on.
- **Index sliders** represent variables such as `i`, `j`, and `minIndex`.
- **TRUE / FALSE buttons** answer comparisons.
- **Info display** shows the sort name, progress, comparisons made, and mistakes made.
- **Randomize** shuffles a new starting order. **Reset** replays the same one.

### The three kinds of steps

1. **Compare.** Two blocks are highlighted. Press TRUE or FALSE to choose which branch of the code runs.
2. **Move.** Pick up a block and place it in the correct slot. A swap is three moves: block to temp, block to its new slot, temp to the other slot, mirroring the pseudocode line for line.
3. **Set.** Move an index slider to the correct notch and let go. The value only counts on release.

Loop variables (`i`, `j`) can be moved automatically for you, which you can toggle in the settings panel.

### Mistakes

A wrong move sends the block back to its slot and counts as a mistake. **Three mistakes restart the algorithm** with the same starting values.

### Settings panel

Reset your height, adjust height up and down, change music and sound effect volume, and toggle auto-move for loop variables.

---

## Known issues

- A loud, high-pitched audio squeal appeared occasionally after many resets or randomizes during development. It stopped on its own and the cause is unconfirmed. Keep your volume moderate, and please report if it occurs!
- Placing a block into a slot can still feel finicky at times.
- Tested only on my own hardware. Reports from other setups are very welcome.

---

## Roadmap

- More sorting algorithms: Recursive and auxiliary-memory sorts (Quick, Merge, Heap, Radix, Bucket)
- Floppy-disk algorithm selector
- Learning mode that disables anything not needed for the current step
- Native Quest (Android) build

---

## Building from source

### Requirements

- [Godot](https://godotengine.org/) **4.7.2**
- [Godot XR Tools](https://godotvr.github.io/godot-xr-tools/) addon (included in `addons/`)
- A headset set up as described above

### Steps

1. Clone the repository:
   ```
   git clone https://github.com/FlashCanBuild/SortingVR.git
   ```
2. Open the project in Godot 4.7.2.
3. Go to **Project > Project Settings > Plugins** and make sure **Godot XR Tools** is enabled. If it is not, you will see many parse and compile errors.
4. Confirm OpenXR is enabled in the project's XR settings.
5. Start your headset's Link or SteamVR session.
6. Run the main scene.

### Architecture overview

The game logic is separated from the VR layer so the logic can be tested without a headset.

- `SortAlgorithm` is the base class for an algorithm. It provides its name, pseudocode, variables, and a `build` function that runs the real algorithm on a copy of the data and returns a list of `Step`s. `SelectionSort` is the first implementation.
- `Step` has three subclasses: `CompareStep`, `MoveStep`, and `SetStep`. Each stores the pseudocode line it belongs to.
- `PlayerAction` has matching subclasses: `CompareAction`, `MoveAction`, and `SetAction`.
- `Referee` holds the steps, validates the player's actions, tracks progress and mistakes, and emits signals. It never touches the 3D scene.
- `SortingBoard` is a mediator. It listens to the referee and tells the VR parts what to do, and it forwards player events back to the referee.
- The VR parts include `SortBlock`, `Slot`, `BlockRow`, `IndexSlider`, `CompareButton`, `FloatingPanel`, and more.

Adding a new algorithm means writing a new `SortAlgorithm` subclass whose pseudocode and trace builder live in the same file so the line numbers and text cannot drift apart. Algorithms with no recursion and no auxiliary memory fit the current three step types.

---

## Credits

- 3D environment: [Space Station Kit](https://kenney.nl/) by Kenney (CC0)
- Audio: Kenney and [Pixabay](https://pixabay.com/)
- Font: Orbitron (SIL Open Font License)
- Interaction framework: [Godot XR Tools](https://godotvr.github.io/godot-xr-tools/) (MIT)
- Engine: [Godot](https://godotengine.org/) (MIT)

See `CREDITS.md` for the full list and license details.

---

## License

MIT License. Third-party assets keep their own licenses, listed in `CREDITS.md`.

---

## Author

James Goodwin, Lehigh University, Computer Science & Engineering

Bug reports and feedback: open an issue on this repository or leave a comment on the itch.io page.