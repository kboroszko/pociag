# Task: Implement Game UI and First Three Train Carriages

Read the existing README first. It describes the current game architecture, technical setup, controls, and implemented mechanics.

Your task is to implement the visual design, mobile UI, and first three playable train carriages described below.

Do not unnecessarily rebuild existing systems. Reuse the current architecture, player controller, interaction system, inventory, object logic, and scene management wherever possible.

# 1. Overall Visual Direction

Create a stylized, low-poly 3D game with an isometric 2D presentation.

The visual inspiration is a combination of:
- Vintage Orient Express luxury train.
- Low-poly 3D adventure games.
- Block-like characters and objects.
- Vibrant, warm colors.
- Atmospheric environmental storytelling.

### Art direction

**Environment:**
- Luxurious vintage train interiors.
- Dark mahogany wooden walls.
- Red velvet sofas and chairs.
- Golden brass decorations and lamps.
- Large windows with blue curtains.
- Ornamental carpets with red and gold patterns.
- Wooden tables and luggage racks.
- Decorative wall panels and vintage fixtures.

**Characters:**
- Block-like bodies and proportions.
- Small, stylized human characters.
- Simple geometric heads and faces.
- Low-poly appearance.
- Clearly readable silhouettes.

**Objects:**
- Chunky, low-poly geometry.
- Vibrant but cohesive colors.
- Objects should be visually distinguishable.
- Interactive objects should have subtle visual highlights when approached.

**Lighting:**
- Warm yellow lighting in normal environments.
- Soft shadows.
- Ambient occlusion where supported.
- Dramatic contrast in darker environments.
- Consistent visual style throughout the game.

The camera should provide a fixed isometric perspective, looking down at approximately 35–45 degrees.

The player should be able to see most of the carriage while moving around.

The game should run in landscape mobile orientation.

# 2. Mobile UI Design

The UI should be elegant, minimal and consistent with the vintage train aesthetic.

Use a dark translucent background, subtle golden borders, cream-colored text and simple icons.

Avoid large modern-looking interface elements that distract from the environment.

## Top-left corner: Objective panel

Display:
- Current carriage name.
- Current objective.

Example:

Carriage 1 — The Awakening
Find a way to the next carriage.

The panel should be relatively small and partially transparent.

Update the objective as the player progresses.

## Top-right corner: Menu buttons

Two small buttons:
- Help / Hints.
- Settings.

Keep them visually subtle.

## Bottom-left corner: Movement joystick

Implement a virtual joystick suitable for touchscreen controls.

Requirements:
- Four-direction movement.
- Semi-transparent circular background.
- Clearly visible joystick handle.
- Responsive touch controls.
- Must not obstruct important parts of the environment.

## Bottom-center: Inventory

Create a horizontal inventory bar containing exactly five item slots.

Requirements:
- Five visible slots.
- Each slot displays an item icon.
- Empty slots remain visible.
- Selected item has a bright golden border.
- Only one item can be selected at a time.
- The selected item should visually appear in the player's hand.
- Inventory should remain visible during gameplay.

When the player collects an object, its icon appears in the first available slot.

When the player selects another object, the held object changes accordingly.

Do not display unnecessary inventory information.

## Bottom-right: Interaction button

Create a large circular contextual interaction button.

It should display an appropriate icon depending on the nearby interaction.

Examples:
- Hand: interact, pick up or use.
- Magnifying glass: inspect.
- Open hand: push or pull.

The button should be easy to reach with a thumb.

Only display relevant interaction prompts when the player is close enough to an interactive object.

## Interaction feedback

When approaching an interactive object:
- Highlight it subtly.
- Show a small contextual icon above it.
- Allow the player to interact using the interaction button.

When inspecting an object, display an elegant information panel with:
- Object image or close-up.
- Object name.
- Short description.
- Close button.

Use the same UI style throughout all carriages.

# 3. Level Design

Implement the first three train carriages as separate playable environments.

All three should use the same camera, character proportions, visual style and UI.

Each carriage should have:
- An entrance door.
- An exit door.
- Interactive objects.
- Environmental storytelling.
- A clearly defined progression objective.
- A puzzle that must be solved before proceeding.

The train should feel wide and open, inspired by the Orient Express. Avoid narrow corridors and excessively cramped rooms.

---

# CARRIAGE 1 — THE AWAKENING

### Atmosphere

A beautiful, luxurious but completely empty passenger carriage.

Warm lighting, red velvet furniture, mahogany walls, blue curtains and golden decorations.

The environment should initially feel peaceful but slightly mysterious.

### Environment layout

Place:
- Several red velvet sofas.
- Small wooden tables.
- Large windows with blue curtains.
- Decorative lamps.
- A glass display cabinet.
- Several suitcases scattered around.
- An ornamental carpet.
- A locked door at the opposite end.

The carriage should be wide enough to allow unrestricted exploration.

### Interactive objects

1. Suitcases:
   - Several suitcases can be opened.
   - Some contain useless objects.
   - One contains a screwdriver.

2. Glass cabinet:
   - Contains an interesting decorative object.
   - Initially locked.
   - Player cannot open it yet.

3. Loose wooden wall panel:
   - Player can discover it through inspection.
   - Can be removed using the screwdriver.
   - Contains a small key.

4. Exit door:
   - Locked initially.
   - Can be opened with the discovered key.

### Environmental storytelling

Include:
- Two coffee cups on a table.
- An old newspaper with an unreadable date.
- A stopped wristwatch.
- A photograph with someone's face scratched out.

These objects should be inspectable and have short, mysterious descriptions.

### Progression

1. Player wakes up on the floor.
2. Player learns to move around.
3. Player explores and opens suitcases.
4. Player finds the screwdriver.
5. Player discovers the loose wooden panel.
6. Player removes it and finds the key.
7. Player unlocks the exit door.
8. Transition to Carriage 2.

---

# CARRIAGE 2 — THE LIGHTS

### Atmosphere

The next carriage is almost completely dark.

Use the same luxury interior design, but make the environment difficult to navigate.

Most of the room should be hidden in darkness.

Use small emergency lights, window lighting and subtle environmental illumination.

The atmosphere should feel suspenseful.

### Environment layout

Place:
- Passenger seats and sofas.
- Suitcases and luggage racks.
- A fuse box mounted on the wall.
- A glass display cabinet.
- Several decorative objects.
- An exit door.

### Interactive objects

1. Fuse box:
   - Mounted on the wall.
   - Missing one fuse.
   - Can be inspected.

2. Suitcases:
   - Searchable.
   - One contains a replacement fuse.

3. Glass cabinet:
   - Contains a key.
   - Cannot be opened normally.
   - Must be broken using a heavy object.

4. Heavy object:
   - Place a suitable heavy object nearby.
   - Player can pick it up and use it to smash the glass.

5. Exit door:
   - Locked.
   - Opens after obtaining the key.

### Environmental storytelling

Include:
- Passenger silhouettes briefly appearing in windows.
- A ticket with its destination crossed out.
- A seat engraved with the player's name.
- A reflection that remains visible briefly after the player moves away.

### Progression

1. Player enters the dark carriage.
2. Player explores using limited visibility.
3. Player discovers the fuse box.
4. Player searches luggage and finds a fuse.
5. Player restores electricity.
6. Lights turn on.
7. The key becomes visible inside the glass cabinet.
8. Player finds a heavy object.
9. Player breaks the glass.
10. Player collects the key and unlocks the exit.

---

# CARRIAGE 3 — THE BAGGAGE CAR

### Atmosphere

A cluttered storage carriage filled with luggage and wooden crates.

Compared with the first two carriages, this environment should feel more industrial.

Use:
- Wooden walls.
- Metal details.
- Luggage racks.
- Industrial lamps.
- Wooden crates.
- Large vintage suitcases.
- Heavy trunks.

Keep the environment colorful and visually interesting.

### Environment layout

Place:
- Multiple wooden crates.
- Large luggage trunks.
- Suitcases of different sizes.
- A luggage trolley.
- A hidden lever.
- A pressure-sensitive floor platform.
- An exit door.

### Interactive objects

1. Wooden crates:
   - Can be pushed and pulled.
   - Some are movable.
   - Some are too heavy.

2. Luggage trolley:
   - Can be moved around.
   - Used to transport heavy luggage.

3. Heavy trunk:
   - Cannot be moved manually.
   - Can be transported using the trolley.
   - Hides a lever behind it.

4. Lever:
   - Activates a mechanical mechanism connected to the exit.

5. Pressure platform:
   - Located on the floor.
   - Activates only when sufficient weight is placed on it.
   - Requires a suitable crate.

6. Exit door:
   - Remains locked until the puzzle is completed.

### Environmental storytelling

Include luggage labels:
- Personal Belongings.
- Confiscated Items.
- Unclaimed Luggage.
- Evidence.

Include:
- A heavy trunk containing a child's drawing.
- Drawing text: "Daddy said we would get off together."
- An old conductor's uniform inside another trunk.

### Progression

1. Player enters the baggage carriage.
2. Player discovers movable crates.
3. Player learns to push and pull objects.
4. Player discovers the luggage trolley.
5. Player uses the trolley to move the heavy trunk.
6. Player discovers and activates the hidden lever.
7. Player discovers the pressure platform.
8. Player places a suitable crate on the platform.
9. The mechanism activates.
10. Exit door unlocks.

---

# 4. General UI and Visual Requirements

Apply these requirements to all three carriages:

- Consistent isometric camera.
- Consistent player model.
- Consistent lighting and rendering quality.
- Consistent inventory UI.
- Consistent interaction UI.
- Smooth movement and animations.
- Clearly visible interactive objects.
- Subtle highlights when objects can be interacted with.
- Smooth door-opening animations.
- Smooth transitions between carriages.

The UI must scale correctly across different mobile screen sizes.

Prioritize touchscreen usability.

Do not let UI elements cover important interactive objects.

# 5. Implementation Priorities

Implement in this order:

1. Establish the final visual style and camera.
2. Build Carriage 1 completely.
3. Implement and polish the mobile UI.
4. Build Carriage 2.
5. Build Carriage 3.
6. Add environmental storytelling objects.
7. Add visual and interaction polish.
8. Test the complete progression from Carriage 1 to Carriage 3.

Make sure all puzzles are actually playable, not just visually represented.

Do not create decorative objects that look interactive but have no functionality unless they are clearly intended as background decoration.

Do not implement all three carriages as one generic room with different decorations. Each should have its own recognizable layout and atmosphere.

**Final objective:** Deliver a cohesive, playable mobile game prototype with three visually distinct train carriages, an elegant inventory-based UI, and functional puzzles.
