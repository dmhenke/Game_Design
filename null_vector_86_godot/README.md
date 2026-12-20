# NULL-VECTOR 86 — Godot 4 (3D Shaders Prototype)

A Godot 4.3+ (**Forward+**) 3D vertical slice prioritizing custom holographic spatial shaders (`res://shaders/*.gdshader`), Newtonian drift physics, Flash-Freeze cover states, a **5-node diamond Relay Lattice**, and active tactical modules.

## Included 3D Shaders
- `shaders/relay_field.gdshader`: Additive Fresnel holographic dome with vertex distortion waves, scanlines, radial pulses, and **Sensor Shroud** interference noise.
- `shaders/relay_ring.gdshader`: Diegetic radial floor capture-progress ring driven by `capture_progress` and `contested`.
- `shaders/hull_holo.gdshader`: Metallic unit hull with team Fresnel rim glow, crystalline **Cryo-Freeze** transition, **thaw countdown tint**, and ghostly **Sensor Shroud** concealment.
- `shaders/conduit_beam.gdshader`: Directional scrolling energy pulse beam connecting adjacent Relay Nodes; intensifies along the chosen **Conduit Overclock** link.
- `shaders/gate_shield.gdshader`: Polarity barrier grid tied directly to each Vector Gate’s `shield_ratio`.

## Implemented Features & Controls
- **Bullet-Time Aiming + Bounce Preview:** Drag from any Cyan unit to slow simulation (`0.22×`) and preview a deterministic 1-bounce trajectory off arena walls. Launching from a **docked Anchor Node** (green ring) is **free**; mid-drift burns cost `8 FX`.
- **Active Tactical Modules:** Select a unit and press **`Q` (Repulsor Pulse — 6 FX)** to shove frozen hulls and defenders, or **`E` (Hardlight Barrier — 10 FX)** to deploy a temporary bounce wall.
- **Role Signatures:** `Dart` preserves `99%` speed on ricochets; `Aegis` resists knockback (`0.4×`) and captures Relays `1.5×` faster; `Vector` ignores **Sensor Shroud** targeting penalties.
- **Momentum Rebates:** Earn `+4 FX` for clean Anchor ricochets or freezing an enemy inside a contested Relay Node.
- **5-Node Diamond Lattice & Directed Overclock:** Click any captured Relay Node (`R1–R5`) to install a System Modulator. Setting **Conduit Overclock** lets you route the boost to **one chosen linked neighbor** (capped at 1 incoming boost per node).
- **Hybrid Win Conditions:** Win by **Elimination** or **Gate Breach** (holding two unfrozen units inside the enemy Gate). Holding an unbroken chain from your Gateway to the far Gateway activates an **Overload Beam** that drains the enemy Gate’s polarity shield.
- **ROTATE FRAME (90°):** Smoothly orbits the camera to keep the enemy Gate visually "down."

## Running Locally
1. Install **Godot 4.3 or newer** (Standard edition; no .NET required).
2. Import `project.godot` in this folder and press **F5**.
