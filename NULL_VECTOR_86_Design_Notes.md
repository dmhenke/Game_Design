# NULL-VECTOR 86 — Game Design Notes

**Working Title:** NULL-VECTOR 86  
**Genre:** Multiplayer Inertial Tactics & Asynchronous Fleet Strategy  
**Platforms:** Mobile (iOS / Android) and Web Browser (Cross-Platform)  
**Core Inspirations:** Orson Scott Card’s *Ender’s Game* (Zero-G Battle Room drills, Command School fleet simulators, and hierarchical delegation) and Parallel Space’s *Hades’ Star* (low-APM orbital strategy, hydrogen/fuel logistics, modular ships, and time-dilated alliance warfare).

---

## 1. High Concept & Design Pillars

*NULL-VECTOR 86* is a cross-platform multiplayer strategy game where **momentum, spatial geometry, and command delegation** replace twitch reflexes and high actions-per-minute (APM). Players begin as tactical squad leaders executing fast, zero-gravity "Battle Room" skirmishes and progress into Fleet Commanders orchestrating persistent, time-dilated solar campaigns alongside their alliance.

**Elevator Pitch:** *Plot the push, rewrite the sector, eliminate the line.* Every unit obeys clean Newtonian drift between anchor monoliths; disabled hulls become floating shields; teams fight a territorial **tug-of-war** over intermediary nodes whose local physics, vision, and combat rules can be actively rewritten; and the largest battles are won not by clicking faster, but by issuing clearer orders to human sub-commanders.

### Core Design Pillars

1. **Pure Inertial Geometry (No Space Friction):** Units do not hover or turn on a dime. Once launched from an anchor monolith ("Star"), a unit drifts along a straight ballistic vector until it collides with another monolith, engages a grapple tether, or burns finite **Delta-V (Propellant)** to alter course.
2. **Disable-as-Terrain ("Flash-Freeze" Mechanics):** Following *Ender’s Game*, standard kinetic or beam fire rarely vaporizes units immediately. Instead, hits **freeze** limbs/thrusters or lock a hull’s controls. Frozen units remain physically present in the arena, drifting on their last vector and acting as movable cover or ramming hazards.
3. **Tug-of-War System Modulation (Rewritable Terrain):** Intermediary **Relay Nodes** link the two home sectors into a contested lattice. Capturing a node lets a team reprogram that local system’s rules—obscuring opponent vision, shifting relative drift velocity, amplifying or suppressing damage, or overclocking an adjacent captured node.
4. **Hybrid Elimination & Control Objective:** Teams win by combining territorial pressure with attrition—either **eliminating** the opposing fleet/squad or riding a captured corridor to breach the enemy’s **Vector Gate**.
5. **Subjective Orientation ("The Gate Is Down"):** The tactical map has no permanent up or down. Players freely rotate their holographic frame so their primary attack vector points downward. Polarity shields reward flanking from perpendicular or inverted angles relative to a target’s heading.
6. **Low-APM, High-Intent Decisions:** Inspired by *Hades’ Star*, inputs are deliberate and sparse. Players plot trajectory splines, queue module activations along those splines, and let the deterministic physics simulation unfold.
7. **Dual-Scale Command Hierarchy:** The same core engine powers both rapid 6-minute **Battle Room Drills** (direct control of a 4-unit squad) and 72-hour **Command School Fleet Wars** (one Commander directing macro-vectors while human Toon Leaders execute local engagements).

---

## 2. Synthesis of Inspirations

| Source Inspiration | Core Element Borrowed | Translation in *NULL-VECTOR 86* |
| :--- | :--- | :--- |
| **Zero-G Battle Room** (*Ender’s Game*) | Wall-to-wall launching, cover "stars," flash-gun freezing, feet-first shielding | Anchor monoliths ("Nodes") provide free launches; frozen hulls block sightlines and can be shoved forward as dynamic shields. |
| **Command School Simulator** (*Ender’s Game*) | Hierarchical delegation, Toon Leaders, decisive strike objectives, adaptive scenarios | Fleet Commanders draw strategic corridors and objective markers; human Wing Leaders command individual squads within those sectors. |
| **Hades’ Star** (Base / Logistics) | Hydrogen economy, persistent home sector, modular ship loadouts | Every burn, tether, and active module consumes **Flux** harvested from orbital wells; ships have 3–4 swappable tactical modules. |
| **Hades’ Star** (White / Red Stars) | Time-dilated alliance wars and timed cooperative extraction | **Command Wars** run over 72 real-world hours with slow-motion ticks; **Breach Drills** offer 10-minute cooperative PvE extraction. |

---

## 3. Core Gameplay Mechanics

### 3.1 Movement: Push, Drift, Grapple, Burn

Every match takes place inside a bounded tactical arena (either a rectangular Battle Room cube projection or a circular solar sector) populated by floating **Anchor Nodes** (monoliths/asteroids).

* **Anchor Launch (Free):** A unit clinging to an Anchor Node can push off in any direction at its base impulse speed at zero Flux cost.
* **Ballistic Drift:** While in open space, the unit maintains constant velocity and heading. Trajectory preview lines show exact arrival times, potential collisions, and intersection points with enemy lines of fire.
* **Magnetic Grapple:** When passing within range of an Anchor Node or a larger hull, a unit can fire a tether to either **arrest momentum** (docking) or **slingshot** around the node to redirect velocity by up to 90 degrees without burning propellant.
* **Delta-V Burn (Flux Cost):** Players can trigger a mid-drift thruster burn to alter heading or speed. Because Flux is scarce across a match, disciplined players conserve burns for decisive dodges and interceptions.
* **Bouncing / Ricochet:** Units glancing off angled monolith surfaces or energy barriers reflect cleanly along the angle of reflection, allowing trick shots into flanked firing lanes.

### 3.2 Combat: Flash-Freeze & Localized Damage

Rather than depleting a generic HP bar into an instant explosion, combat in *NULL-VECTOR 86* progresses through three distinct **Integrity States**:

1. **Nominal:** Full propulsion, grapple, and weapons availability.
2. **Stasis-Locked (Frozen):** Hit by **Cryo-Flash** or EMP weaponry. Thrusters and weapons are disabled for a duration (or until thawed by an ally’s Thermal Tether). The hull retains its current velocity vector and becomes **solid, hard cover** capable of absorbing incoming shots.
3. **Shattered / Breached:** Sustained focused fire against an already frozen hull or a direct hit from a heavy **Resonance Lance** removes the unit from the match (or leaves an inert debris field in Fleet Mode).

**Signature Tactical Play — The Shield Push:** A player launches a low-value Scout or already-frozen teammate directly ahead of their Striker along the same vector, using the hull as a moving ballistic shield to breach an entrenched sniper lane.

### 3.3 Intermediary Positions: Tug-of-War Control & System Modulation

Between the two opposing **Vector Gates** lies a connected lattice of **Relay Nodes** (intermediary positions—typically 3–5 in Battle Room Drills and 9–15 interconnected star systems in Command Wars). Adjacent nodes share visible **Conduit Links**, creating shifting front lines where teams play a spatial **tug-of-war** alongside direct combat.

#### Capturing & Flipping Nodes
* **Control Gauge:** Holding an unfrozen unit inside a Relay Node’s capture ring fills the team’s control bar (neutral → contested → captured). Larger hulls or multiple units accelerate capture, while enemy presence pauses or reverses the bar.
* **Reversible Front Line:** No intermediary node is permanently locked. The opponent can counter-push, eject or freeze the defender, and flip the system back to their control—clearing any enemy modulator and resetting the slot.
* **Recalibration Window:** Installing or changing a node’s active effect costs **Flux** and triggers a brief recalibration cooldown (e.g., 8 seconds in Battle Room Drills; 2 real-world hours in Command Wars), preventing frantic mode-spamming and rewarding foresight.

#### Active System Modulators

Once a team controls a Relay Node, they can configure it with **one Active System Modulator** that alters the rules of that local area (and optionally feeds linked neighbors):

| Modulator | Local Effect | Tactical Use Case |
| :--- | :--- | :--- |
| **Sensor Shroud** *(Vision)* | Reduces opponent sensor range inside the sector and hides live drift trajectory previews (showing only stale last-known pings). | Masks ambushes, conceals shield-push staging, and blinds enemy prediction splines. |
| **Velocity Field — Accelerate** | Increases relative drift velocity and anchor-launch impulse by **+35%** inside the node’s radius. | Creates high-speed slingshot highways for Gate runners and rapid reinforcements. |
| **Velocity Field — Dampen** | Reduces relative drift velocity and incoming impulse by **−35%** inside the node’s radius. | Bogs down enemy flankers, arrests momentum near choke points, and stabilizes firing lanes. |
| **Harmonic Amplifier** *(Damage Up)* | Increases Flash-Freeze pressure and hull breach damage by **+25%** for shots fired from or passing through the zone. | Turns a central node into a lethal kill-box for breaking entrenched Aegis walls. |
| **Harmonic Suppressor** *(Damage Down)* | Reduces incoming weapon effectiveness and freeze buildup by **−25%** inside the zone. | Fortifies a contested forward node to hold a tug-of-war front line under heavy fire. |
| **Conduit Overclock** *(Adjacency Boost)* | Projects a glowing relay beam along Conduit Links to **enhance one adjacent captured system’s effect** (e.g., expanding its field radius by +40% and intensifying its modifier). | Creates high-value chained synergies—forcing the opponent to decide whether to assault the buffed node or sever the Overclock node behind it. |
| **Flux Siphon** *(Logistics)* | Generates bonus **Flux** while held, fueling more Delta-V burns and future node reconfigurations. | Supports economic attrition during prolonged tug-of-war stalemates. |

**Chain Synergy Example:** A team captures Node B (mid-lane) and configures it as a **Harmonic Suppressor** while setting an adjacent rear Node A to **Conduit Overclock**—boosting the Suppressor to turn Node B into a near-impregnable staging bastion. If the opponent uses a **Sensor Shroud** on Node C to sneak a Dart behind the line and flip Node A, the entire defensive chain collapses.

### 3.4 Hybrid Objective: Tug-of-War Meets Elimination

*NULL-VECTOR 86* blends territorial tug-of-war with classic elimination so neither passive turtling nor reckless suicide-rushing dominates:

* **Elimination Victory:** Permanently shattering or simultaneously freezing all opposing units immediately wins the match.
* **Gate Breach Victory:** Pushing **at least two unfrozen units** into the enemy’s **Vector Gate** and holding the lock-in channel wins the match. Each Gate emits a **Forward Polarity Shield** perpendicular to its mouth; approaching from the side, or via a slingshot ricochet, bypasses the outer ring.
* **Corridor Dominance Pressure:** Controlling a connected chain of intermediary Relay Nodes directly weakens the opposing Gate’s shield integrity—creating escalating tug-of-war momentum that forces a retreating team to contest the middle of the arena or be overwhelmed.
* **Frame Rotate ("The Gate Is Down"):** Players can tap a single **Frame Rotate** icon (or two-finger twist) to rotate the entire viewport so the enemy Gate is visually oriented at the bottom ("down") of their screen, preserving clean geometric reading while navigating shifted front lines.

### 3.5 Flux Economy & Module Loadouts

Borrowed directly from *Hades’ Star*, unit builds emphasize **small, meaningful module choices** rather than bloated stat trees.

Each **Hull Class** mounts:
* **1 Primary Weapon** (auto-fires when target is within arc and unobstructed sightline)
* **2 Active Tactical Modules** (triggered manually or via timeline waypoints)
* **1 Passive Frame Mod**

#### Sample Hull Classes

| Hull Class | Role | Base Speed | Integrity | Typical Loadout |
| :--- | :--- | :--- | :--- | :--- |
| **Dart (Scout)** | Fast intercept, Gate runner, sightline breaker | Very High | Light | Rapid Flash-Pin, Grapple Slingshot, Phase Blink |
| **Aegis (Vanguard)** | Mobile cover, shield-push anchor, corridor blocker | Medium | Heavy | Repulsor Pulse, Hardlight Barrier, Tow Tether |
| **Vector (Striker)** | Mid-range suppression, ricochet sniper | High | Medium | Cryo-Lance, Delta-V Overdrive, Ricochet Lens |
| **Tender (Support)** | Fleet logistics, thawing allies, Flux relay | Low | Medium | Thermal Thaw Beam, Flux Transfer, Sensor Flare |
| **Breaker (Siege)** *(Fleet Mode only)* | Capital objective breaker (echoing the M.D. Device) | Very Low | Very Heavy | Resonance Core (AoE cascade), Jump Anchor |

#### Sample Tactical Modules

* **Hardlight Barrier:** Deploys a flat directional wall along the current drift vector for 12 seconds; blocks shots and bounces drifting hulls.
* **Repulsor Pulse:** Emits a radial kinetic shockwave that shoves all nearby units and frozen hulls outward—ideal for knocking enemies off course or weaponizing frozen debris.
* **Tow Tether:** Latches onto a friendly or frozen hull to pull it along your trajectory (turning frozen allies into towed shields or rescuing them into a safe thaw zone).
* **Micro-Warp (Blink):** Consumes significant Flux to teleport a short distance forward along the current vector, bypassing barriers or laser grids.
* **Decoy Flare:** Projects a false sensor signature and slight gravity distortion to draw automated fire or disrupt enemy prediction splines.
* **Resonance Detonator (Fleet Mode):** A delicate, high-risk weapon that chains damage across clustered enemy ships; if detonated inside an enemy shield wall, it disrupts the entire formation—rewarding tactical sacrifice.

---

## 4. Game Modes & Progression Loops

### 4.1 Battle Room Drills (5–7 Minute Live PvP)
* **Format:** 1v1 (each player commands 4 units) or 3v3 (each player commands 2 units) across a **3-node or 5-node Relay Lattice** bridging the two Vector Gates.
* **Pace:** Real-time with **short tactical pauses** or **10-second planning beats** every minute (configurable for ranked vs. casual queues). Alternatively, continuous slow-speed drift (~1/3 typical RTS speed) so mobile touch inputs remain crisp.
* **Dynamic Arena Modifiers:** Procedural "Sim-Master" twists—shifting monolith clusters, localized micro-gravity wells, pre-seeded Relay Modulators, or tilted polarity planes—prevent static meta memorization.

### 4.2 Breach Sectors (10–15 Minute Co-op PvE Extraction)
* Directly inspired by *Hades’ Star*’s Red Stars.
* **Format:** 3–4 players enter an unstable orbital sector overrun by adaptive AI drones ("Formics / Mimic Swarm").
* **Objective:** Harvest high-grade **Core Data** and Flux crystals from derelict Anchor Nodes and tow them back to the extraction Gate before the central star destabilizes.
* **Twist:** Frozen allies can be recovered via Tow Tether by teammates before extraction, fostering strong cooperative rescue moments.

### 4.3 Command School Wars (72-Hour Asynchronous Alliance PvP)
* Directly inspired by *Hades’ Star*’s White Stars, fused with *Ender’s Game*’s Fleet Command hierarchy.
* **Format:** 5v5 or 10v10 Alliances ("Armies") contesting a sprawling multi-ring solar system over 3 real-world days.
* **Time Dilation:** All unit travel speeds and weapon cycles are dilated (e.g., **150× slower** than Battle Room speed). Players log in 2–4 times a day to check trajectories, queue **Time-Machine waypoints** (testing hypothetical future intersections before committing), and coordinate with teammates.
* **Command Hierarchy:**
  * **1 Fleet Commander:** Elected before the match. Cannot manually control individual Toon ships; instead, paints **Strategic Corridors, Priority Targets, and Rally Gates** on the shared holographic map, allocates global **Flux Supply**, sets **System Modulator upgrades** on captured intermediary star systems, and triggers **Army Doctrines** (e.g., brief global thrust boosts or sensor sweeps).
  * **Toon Leaders (Remaining Players):** Each controls 1 Flagship and 1 Support Drone. They see the Commander’s vector overlay and execute local inertial maneuvers, flanking ambushes, and rescue tethers.
  * **Standing Gambits (Offline Insurance):** Players set conditional rules (e.g., *"If hull integrity drops below 40%, trigger Micro-Warp toward nearest friendly Tender"*) so squads remain coherent even when a teammate is asleep.

### 4.4 Persistent Home Sector (Meta-Progression)
* Between matches, players manage a minimalist orbital **Training Station / Academy Sector**.
* **Economy:** Passive Flux generation, orbital relay upgrades, and modular research labs that unlock sidegrades (new modules and hull variants) rather than runaway vertical power inflation.
* **Army / Academy Identity:** Players form **Armies** with custom vector emblems, internal leaderboards, and private **Sim-Room Scrimmages** to test formations.

---

## 5. The "Sim-Master" Adaptive AI

To capture the psychological pressure of Ender’s teachers constantly changing the rules of the Battle Room, *NULL-VECTOR 86* includes a lightweight procedural director called the **Sim-Master** in PvE and Unranked Ladder modes:

* **Pattern Detection:** Tracks player tendencies (e.g., heavy reliance on flank ricochets, tight defensive clustering around Tenders, or aggressive Gate rushing).
* **Rule Twists:** In subsequent matches or escalated waves, the Sim-Master introduces counter-environments (e.g., fragile Anchor Nodes that shatter after two bounces, ion bands that disable teleports, or dual opposing Gates).
* **Post-Match Holographic Replay:** Every match generates a crisp, lightweight **vector replay** (scrubbable timeline) highlighting key inflection points: best ricochet, longest shield-push block, and Flux efficiency rating.

---

## 6. Visual Direction, UX & Mobile/Browser Ergonomics

### Aesthetic Identity
* **Tactical Blueprint Meets Brutalist Sci-Fi:** Deep charcoal/obsidian space background (`#0B0F17`), razor-sharp anti-aliased vector geometry, color-coded team accents (e.g., Cyan `#38BDF8` vs. Amber `#FB923C`), subtle glowing orbital rings, and crisp minimalist icons.
* **Zero Clutter:** No noisy particle overload or heavy 3D shaders. Ships, Relay Node capture rings, and Conduit Overclock links read instantaneously at thumb-scale on a 6-inch smartphone screen and scale razor-sharply on a 4K desktop browser.
* **System Modulator Signifiers:** Each active modulator displays a subtle, distinct geometric aura around its node—dashed fog contours for **Sensor Shroud**, directional chevrons for **Velocity Fields**, pulsing red/blue crosshatching for **Harmonic Amp/Suppressor**, and bright traveling light pulses along **Conduit Overclock** links.

### Core Interaction Model (One-Handed Mobile Friendly)
* **Tap Unit → Drag Trajectory:** Pulls a glowing ballistic vector line from the unit with real-time ricochet preview against Anchor Nodes.
* **Tap Along Spline → Pin Module:** Drop an activation icon (Barrier, Blink, Pulse) at an exact predicted future coordinate along the drift path.
* **Time-Scrubber Preview ("Command Lens"):** A sleek slider at the bottom allows players to scrub +5 to +30 seconds ahead (or +4 hours in Command Wars) to preview how all known friend-and-foe vectors will intersect before confirming orders.
* **Audio Design:** Minimalist tactile clicks, low sub-bass thruster pulses, crisp metallic *ping* on Anchor ricochets, and crystalline *snap-lock* audio cues when a Flash-Freeze lands.

---

## 7. Technical Architecture & Feasibility

### Engine & Rendering
* **Client:** Lightweight **HTML5 / WebGL 2 (PixiJS or Canvas 2D + TypeScript)** compiled natively via **Capacitor** or built with **Godot 4 (Web + iOS + Android export)**. Using a clean 2D vector engine (with subtle parallax/layering to evoke 3D Battle Room elevation) guarantees 60 FPS on mid-tier phones and instant zero-download browser loading.
* **Simulation Core:** Fully **deterministic fixed-timestep physics** (e.g., 20 Hz simulation ticks in Battle Room, 1 Hz logical ticks compressed into scheduled event queues in Command Wars). Deterministic vector physics keeps network payloads tiny—only player *intent commands* (launch vector, target angle, module timestamp) are transmitted over the wire.

### Networking & Persistence
* **Backend:** Authoritative server (Node.js/TypeScript or Go) storing match command logs in PostgreSQL/Redis.
* **Cross-Platform Parity:** Single unified account with WebSockets for live Battle Room Drills and REST/push notifications for asynchronous Command War turns (e.g., *"Alert: Enemy Wing entering Sector B4 in 14 minutes"*).
* **Replay Efficiency:** Because matches consist purely of discrete command events over deterministic initial seeds, full match replays weigh only a few kilobytes.

---

## 8. Monetization & Competitive Integrity

To preserve the prestige and fairness of a *Hades’ Star* / *Ender’s Game* style tactical game:

* **No Pay-to-Win Modules:** Ranked Battle Room Drills normalize hull and module tiers to an equal budget point cap ("Academy Standard").
* **Revenue Pillars:**
  1. **Cosmetic Vector Themes:** Holographic grid styles, thruster trail geometry, custom Gate projections, and Army banners.
  2. **Convenience & Academy Slots:** Additional saved formation presets, expanded replay archives, and parallel research queues in the Home Sector (never accelerating live match power).
  3. **Seasonal "Sim-Pass":** Unlocks curated Battle Room scenario packs, custom arena maps for private scrimmages, and visual awards.

---

## 9. MVP Scope & Prototyping Roadmap

To validate the core "fun factor" quickly before building persistent meta-systems, development should proceed in three focused phases:

1. **Phase 1 — The Inertial Sandbox (Weeks 1–4):**
   * Browser-only prototype with 1 arena, 6 static Anchor Nodes, 2 teams of 3 units, ballistic launching, magnetic grapple, Flash-Freeze state, and solid hull collisions.
   * *Validation Gate:* Does shoving a frozen hull across a lane to block a shot feel clever and deeply satisfying on a touch screen?
2. **Phase 2 — Relay Nodes, Modules & Time Scrubber (Weeks 5–10):**
   * Add the intermediary **Relay Node lattice** (capture bars, **Sensor Shroud**, **Velocity Field**, **Harmonic Amp/Suppressor**, and **Conduit Overclock**), the Vector Gate objective, viewport rotation ("The Gate Is Down"), Flux economy, 4 core modules (Barrier, Repulsor, Tow Tether, Micro-Warp), and the scrubbable intersection preview timeline.
   * Launch closed alpha browser link for 1v1 Battle Room Drills.
3. **Phase 3 — Command Wars Vertical Slice (Weeks 11–18):**
   * Implement the time-dilated Command War loop with 1 Fleet Commander and 3 Toon Leaders per side, Standing Gambits for offline handling, and push notification alerts.
   * Ship mobile wrappers alongside browser client.

---

## 10. Open Design Questions for Next Iteration

* **Elevation / True 3D vs. Layered 2D:** Should *NULL-VECTOR 86* remain strictly planar 2D for effortless mobile readability, or introduce a two-plane "High / Low" toggle (two overlapping tactical layers linked by jump conduits) to evoke the verticality of the Battle Room?
* **Pause Cadence in Live Skirmishes:** Is continuous slow-motion real-time (like *Hades’ Star* Red Stars) preferable, or alternating simultaneous-turn execution ("WeGo" 10-second commit windows like *Frozen Synapse*)?
* **Friendly Fire:** Should Cryo-Flash beams freeze your own teammates if they drift across your firing line, rewarding disciplined crossfire angles, or pass safely through allies?
* **Fog of War vs. Modulator Shroud:** Should default arena visibility be open (making the **Sensor Shroud** modulator a high-impact tactical purchase), or should default fog of war apply everywhere with Sensor Shroud creating near-total blackout?
* **Conduit Stacking Cap:** When two adjacent Relay Nodes are both set to **Conduit Overclock** feeding a third hub, should their bonuses stack linearly, diminish asymptotically, or be capped at one incoming boost per system to prevent snowballing?
* **Elimination vs. Tug-of-War Pacing:** In ranked Battle Room Drills, should captured intermediary nodes grant instant score-bleed against the enemy Gate shield, or should Gate breaches always require physical unit entry?
