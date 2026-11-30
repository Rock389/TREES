
# TREES 4.1.0
[Russian version](README.ru.md)

A Lua script for Axiom that generates highly configurable trees.

**Donate here:** https://www.donationalerts.com/r/rock389

> [!CAUTION]
> **Important:** When copying a preset, delete all existing code first, otherwise the sliders won't update! (may have been fixed in the latest Axiom version, but probably not)

> [!IMPORTANT]
> Starting with version 4.1.0, gradient mode is enabled by default for everything. To randomize blocks, you additionally need to wrap them in `{}`. There is also a `linear_gradient({...}, n)` function that automatically creates a gradient from the given blocks. `{...}` — the blocks from which the gradient will be made; `n` — the smoothness of the transition between two blocks (recommended value: `2 - 3`). More details and examples below.

## Block Selection

Unfortunately, there's no proper way to select blocks via buttons, so you'll have to write them by hand.

At the beginning of the script there are lines:

- `trunk["blocks"] = {...}` — trunk
- `trunk["bark_blocks"] = {...}` — trunk bark blocks
- `trunk["outside_blocks"] = {...}` — additional blocks* around the trunk
- `branches["blocks"] = {...}` — branches
- `branches["bark_blocks"] = {...}` — branch bark blocks
- `branches["outside_blocks"] = {...}` — additional blocks* around branches
- `leaves["blocks"] = {...}` — leaves
- `leaves["outside_blocks"] = {...}` — outer leaves layer
- `oriented_blocks = {...}` — blocks that need proper orientation (fences, panes, slabs, trapdoors, stairs)

*additional blocks are essentially trunk smoothing in certain non-random spots. It is recommended to put fences there.

Instead of `...`, list the blocks separated by commas using `blocks.<block_name>`. Example:

`trunk["blocks"] = {blocks.oak_wood, blocks.spruce_wood}`

By default, gradient mode is enabled for every line (except `oriented_blocks`, where it cannot be used). If you need to randomize blocks, you must additionally wrap them in `{}`. Complex gradients are also supported. For example:

`branches["blocks"] = { {blocks.oak_wood, blocks.oak_planks}, {blocks.oak_planks, blocks.spruce_planks}, blocks.spruce_planks}`
will create the following gradient: first a mix of oak wood and planks, then a mix of oak and spruce planks, then only spruce planks.

For gradients, you can use the `linear_gradient({...}, n)` function, which automatically creates a gradient from the given blocks. `{...}` — the blocks from which the gradient will be made; `n` — the smoothness of the transition between two blocks (recommended value: `2 - 3`). For example:

`trunk["blocks"] = linear_gradient({blocks.spruce_planks, blocks.stripped_spruce_wood, blocks.stripped_dark_oak_wood}, 2)`

If you need to change a block state (e.g. candle count), use `withBlockProperty`:

`candle2 = withBlockProperty(blocks.brown_candle, "candles=2")`

`leaves["outside_blocks"] = {candle2}`

Blocks listed in `oriented_blocks` will automatically connect to adjacent blocks (fences and walls, glass panes, slabs, trapdoors, signs (wall_sign), stairs are supported).

## Parameters

Some parameters are in the code, others are sliders. If you add too many sliders, the interface becomes unusable — this bug can't be fixed (I contacted the mod's developer).

**If an error occurs when spawning a tree, it's most likely because some parameter has a min value greater than its max.**

### Slider Parameters

#### Trunk

| Parameter | Description |
|-----------|-------------|
| `min/max_height` | Trunk height range |
| `min/max_curve` | Trunk tilt angle range (degrees) |
| `min/max_width` | Width of the top and base (block count, not radius) |
| `generate_leaves` | 1 — generate leaves around the trunk, 0 — don't |

#### Branches

| Parameter | Description |
|-----------|-------------|
| `min/max_count` | Number of branches |
| `min/max_length` | Branch length |
| `min/max_curve` | Branch tilt angle (0 — perpendicular, >0 — upward, <0 — downward) |
| `min/max_width` | Width of branch end and start |
| `generate_leaves` | 1 — generate leaves around branches, 0 — don't |

#### Leaves

| Parameter | Description |
|-----------|-------------|
| `density` | Leaves density (0–100%) |
| `outside_density` | Outer leaves layer density (0–100%) |
| `min/max_width` | Leaves thickness (radius) |
| `min_start_height` / `max_start_height` | Range for the minimum leaf spawn height (a value is randomly picked from it) |

### In-Code Parameters
*Parameters with curly brackets, e.g. {1, 2}, mean that 1 is min value and 2 is max value*

#### Trunk

| Parameter | Description |
|-----------|-------------|
| `trunk["count"]` | Minimum and maximum number of trunks |
| `trunk["algorithm"]` | 1 — random (noisy), 2 — smooth |
| `trunk["bark_density"]` | Trunk bark density/frequency (0-100%) |

#### Branches

| Parameter | Description |
|-----------|-------------|
| `branches["algorithm"]` | 1 — random, 2 — smooth, 3 — smart algorithm that builds branches one block thick out of full blocks, stairs, slabs and trapdoors (see `TREES preset DEAD TREE.txt` or `TREES preset GRADIENT OAK.txt`). It requires a special way of setting `branches["blocks"]`: `branches["blocks"] = { {...}, {...}, {...}, {...} }` The first `...` is for solid blocks, the second for stairs, the third for slabs, the fourth for trapdoors (nothing prevents you from using slabs instead of trapdoors, for instance, but the branch may taper toward the end, and trapdoors are better suited for that). Randomization and gradients are also supported, but each `{...}` needs its own gradient. That is, you can end up with up to three curly-bracket groups. It may sound complicated, but I recommend looking at the preset — it'll make more sense. The algorithm is worth using |
| `branches["curve_algorithm"]` | 1 — sine curve, 2 — linear |
| `branches["bark_density"]` | Branch bark density/frequency (0-100%) |
| `branches["gradient_mode"]` | Gradient mode for branch blocks. 1 — gradient applies from the trunk base, 2 — from the branch start |
| `branches["convexity"]` | 1 — bend away from the trunk, 2 — toward the trunk, 3 — both |
| `branches["branching_count"]` | Minimum and maximum number of sub-branches per branch |
| `branches["branching_length_coef"]` | Length coefficient of sub-branches relative to the branch length |
| `branches["grouping"]` | Minimum and maximum grouping coefficient. A value is picked per branch, and with that chance the branch spawns next to another branch |
| `branches["compression"]` | Branch compression |
| `branches["min_height"]` | Minimum height for branches to appear |
| `branches["max_height_coef"]` | Maximum height coefficient for branches to appear, relative to trunk height |
| `branches["enable_stabilization"]` | 1 — enable branch stabilization, 0 — disable. If enabled, branches are generated so that the tree has no side without branches ("bald spot") |

#### Branches — extra parameters
| Parameter | Description |
|-----------|-------------|
| `branches["enable_leaves_only_on_vertical_branches"]` | If 1, leaves will only generate around vertical branches |
| `branches["vertical_branches_count_per_branch"]` | Minimum and maximum number of vertical branches per branch |
| `branches["vertical_branches_length"]` | Minimum and maximum vertical branches length |
| `branches["vertical_branches_blocks"]` | Blocks for vertical branches |

#### Leaves

| Parameter | Description |
|-----------|-------------|
| `leaves["start_y"]` | Lower bound of leaves appearance relative to the spawn block (e.g. at 0, leaves only generate in the upper hemisphere) |
| `leaves["end_y"]` | Same, but upper bound of leaves appearance relative to the spawn block |
| `leaves["compression"]` | Vertical compression of the leaves sphere (1.0 — sphere, >1 — compressed, <1 — stretched OR, if you prefer, from -1 to 0 — compressed, <-1 — stretched) |
| `leaves["start_x%"]` | Distance from branch/trunk start in percent, where leaves begin to generate (0 — everywhere, 100 — only the very tip) |
| `leaves["algorithm"]` | Leaves generation algorithm (1–8, see below) |
| `leaves["spawn_density"]` | Density in % of branch and trunk blocks that can generate leaves |
| `leaves["quality"]` | Generation quality (1–10). Higher value — better quality, but slower generation |

#### Leaves — extra parameters
| Parameter | Description |
|-----------|-------------|
| `leaves["algo7_width"]` | [For algorithm 7] Radius (width) of hanging leaves |
| `leaves["algo8_count"]` | [For algorithm 8] Minimum and maximum number of palm fronds |
| `leaves["algo8_tilt_coef"]` | [For algorithm 8] Minimum and maximum tilt coefficient of palm fronds |

### Leaf Generation Algorithms (`leaves["algorithm"]`)

| Value | Description |
|-------|-------------|
| 1 | Simple random selection |
| 2 | Random, but with grouping |
| 3 | The closer to the branch — the higher the chance |
| 4 | Neighbor-based; farther from branches |
| 5 | Neighbor-based; closer to branches (recommended) |
| 6 | Farther from branches; improved algorithm |
| 7 | Hanging leaves (like willow). The slider (leaves width) is used for length, `leaves["algo7_width"]` for width |
| 8 | Palm leaves. Intended for palms without branches — but can also be tried on regular trees! Maybe something good will come out of it (for example, it is used that way in `TREES preset GRADIENT OAK.txt`) |

## Creating Presets

To change a slider's default value, edit the corresponding parameter:

`trunk["min_height"] = $int(Trunk Min Height, 8, 5, 100)$`

Here `8` is the default value.

For parameters without sliders, just change the number directly in the code.

## Block Orientation

Blocks in the `oriented_blocks` list automatically connect to adjacent trunk, branch, and leaves blocks. Fences and walls, glass panes, slabs, trapdoors, signs (wall_sign) and stairs are supported.

## Updating Presets

To automatically update presets (from version 4.0.0), you can use `presets_updater.py`. It updates all files located next to it in the `presets` folder. `TREES.lua` must also be placed next to the file.

## Screenshots

Acacia
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/51c1685f-4cca-4398-ae6e-d4aef78e5dd3" />

Big Acacia
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/eaabd6cc-8a2b-4866-8a5b-e660f9a4390a" />

Birch
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/e3e333b4-4da5-431a-bf1d-99844e3405ac" />

Cypress
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/1992af60-62fe-4dac-a3d0-c604ad895d4a" />

Dark Gradient Seqouia
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/49b3b434-6275-43bc-92da-858562d387b7" />

Dead Tree
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/becaa668-dba5-4859-9836-487898400cf8" />

Gradient Oak
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/e395c4b0-cfcc-4045-bdd1-131de66a6bad" />

Oak
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/dfccd84a-0da9-4845-acf7-7b16cf7e3b0d" />

Palm
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/a0581e1a-4f23-4c67-b846-e4e31b73419d" />

Pine
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/faeba19b-26be-4e59-974f-4e892409837f" />

Seqouia
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/669273ea-ff09-4a43-bb07-7922c160f0d3" />

Small Gradient Seqouia
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/255cd9e0-7aea-4056-8711-38fe16da1ac4" />

Spruce
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/30f4c903-4039-4d28-9ce6-e641dbab1883" />

Willow
<img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/9895d044-7026-4203-855d-044d861db5fe" />
