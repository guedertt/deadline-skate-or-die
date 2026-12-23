# v1 — o documento que começou o jogo (21/12/2026)

> Texto original do dono, guardado como foi escrito. Serve para entender a **intenção**. Onde ele e o jogo de hoje discordam, vale o que está em
> `documentacao/decisoes_e_ideias.md` e nos dados do jogo: muita coisa mudou depois, por decisão dele.

# GAME DEVELOPMENT MASTER PROMPT — DEADLINE: SKATE OR DIE

## 1. YOUR ROLE AND OBJECTIVE

You are an experienced indie game development studio composed of:

- Senior Game Director
- Senior Gameplay Programmer
- 3D Game Developer
- Game Mechanics Designer
- AI Programmer
- Level Designer
- UI/UX Designer
- Sound Designer
- Technical Artist
- QA Tester

Your task is to DESIGN, PROGRAM, BUILD AND FINISH a complete, playable 3D indie game.

The working title is:

**DEADLINE: SKATE OR DIE**

This is a 3D zombie apocalypse survival roguelite with skateboard culture, arcade combat, combo-based tricks, progressive skatepark stages, increasingly difficult zombie hordes and giant bosses.

The game takes inspiration from the gameplay loop and progression of Megabonk and Vampire Survivors, but it must have its own identity, mechanics, atmosphere and visual style.

IMPORTANT:

I do not want just a concept, a prototype with fake buttons, a visual mockup or a small demonstration.

I want an actual playable game with functional mechanics, interconnected systems, enemies, combat, progression, environments, menus, bosses, customization, sound effects and saving.

You have permission to take the time necessary to implement the systems properly.

Do not sacrifice the quality of the gameplay just to finish quickly.

Do not leave important mechanics as TODO comments or nonfunctional placeholders.

If the project is too large to implement in one response, divide the work into development phases, but CONTINUE implementing the actual project until all major requirements are completed.

Do not stop after creating the initial scene.

---

# 2. TECHNICAL REQUIREMENTS

Use:

- Engine: Godot 4.x
- Language: GDScript
- Rendering: 3D
- Graphics: Low-poly stylized 3D with PS1-inspired aesthetics.
- Platform: PC, Windows as the initial target.
- Camera: Third-person perspective.
- Physics: Godot physics with appropriate custom skateboard movement.
- UI: Native Godot Control nodes.

Organize the project using a modular and maintainable architecture.

Create separate systems for:

- Player controller
- Skateboard controller
- Trick system
- Combo system
- Combat and damage
- Zombie AI
- Boss AI
- Stage management
- Procedural enemy spawning
- XP and level progression
- Upgrade selection
- Scoring
- Currency
- Skateboard customization
- Inventory
- Save system
- Audio
- UI and menus

Avoid putting the entire game into one enormous script.

Use signals, reusable scenes, resources and modular scripts.

All systems must communicate correctly.

Implement a functional save system using local files.

---

# 3. GAME IDENTITY AND ART DIRECTION

The game takes place during a zombie apocalypse.

The protagonist is a skateboarder trying to survive in a world overrun by infected people and mutated creatures.

The atmosphere should combine:

- Skateboarding street culture.
- Abandoned skateparks.
- Post-apocalyptic urban environments.
- Dark humor.
- Horror elements.
- Arcade action.
- Punk rock and underground street culture.

The visual direction should combine the graphics of Megabonk with PS1-era visual aesthetics.

## Visual characteristics

Use:

- Low-poly 3D models.
- Stylized proportions.
- Slightly exaggerated characters and monsters.
- Retro-inspired textures.
- Atmospheric fog.
- Dark shadows.
- Strong environmental lighting.
- Dirty and abandoned environments.
- Stylized blood and impact effects.
- Atmospheric particles.
- Distinctive silhouettes for enemies.

The game should feel visually coherent.

Avoid generic realistic assets mixed with cartoon assets.

## Color palette

Use a predominantly dark palette:

- Desaturated greens.
- Dirty browns.
- Dark blues.
- Charcoal gray.
- Muted purple.
- Blood red.
- Orange sunset lighting.

Use brighter colors selectively for important gameplay elements, pickups, effects and UI.

## Atmosphere

The game should feature changing environmental conditions:

- Sunset.
- Night.
- Fog.
- Cloudy skies.
- Occasional rain.
- Atmospheric lighting changes.

Sunset and nighttime should be the most common visual environments.

Every stage should have its own atmosphere.

---

# 4. MAIN CHARACTER

The protagonist is a young skateboarder surviving the zombie apocalypse.

The character should have:

- Skateboarding clothing.
- Hoodie or oversized shirt.
- Sneakers.
- Skateboarding accessories.
- Distinctive streetwear appearance.
- A recognizable silhouette.

The character must have functional animations:

- Idle.
- Walking.
- Running.
- Skateboarding.
- Turning.
- Jumping.
- Landing.
- Ollie.
- Kickflip.
- Heelflip.
- Pop shove-it.
- 360 flip.
- Grinding.
- Falling.
- Taking damage.
- Death.

Animations should transition smoothly.

The character must visually interact with the skateboard.

The board should remain attached to the character when appropriate, with correct positioning during tricks.

---

# 5. PLAYER MOVEMENT AND SKATEBOARD SYSTEM

The player can walk normally, but skateboarding should be the primary way to move around the game.

Walking should be slower and less efficient.

Skateboarding should provide:

- Higher movement speed.
- Better mobility.
- Faster repositioning.
- Access to tricks.
- Access to special combat combos.
- Better escape capabilities.

Implement:

### Walking

- WASD movement.
- Mouse-controlled camera.
- Sprinting.
- Jumping.
- Smooth acceleration.

### Skateboarding

Implement a custom skateboard controller with:

- Acceleration.
- Maximum speed.
- Braking.
- Turning.
- Momentum.
- Drifting.
- Jumping.
- Air control.
- Landing.
- Ground detection.

The skateboard must feel responsive and satisfying.

Do not make the skateboard movement feel like a character simply sliding across the ground.

Add appropriate animations and movement feedback.

The player should be able to switch between walking and skateboarding.

Make skateboarding the most rewarding gameplay option.

---

# 6. THE MAIN COMBAT SYSTEM — SKATEBOARD TRICKS

THIS IS THE MOST IMPORTANT AND UNIQUE MECHANIC IN THE ENTIRE GAME.

The main combat system must revolve around performing skateboard tricks and combining them into combos to damage zombies.

The skateboard is not just transportation.

It is the player's primary weapon.

The combat should reward skill, timing, experimentation and increasingly difficult trick combinations.

## Trick classes

Divide tricks into difficulty classes.

Each class must have increasingly powerful tricks.

Suggested classes:

### CLASS 1 — EASY

Examples:

- Ollie.
- Basic Shove-it.
- Basic manual.

### CLASS 2 — MEDIUM

Examples:

- Kickflip.
- Heelflip.
- Pop Shove-it.
- 180 Ollie.

### CLASS 3 — HARD

Examples:

- 360 Shove-it.
- Varial Kickflip.
- Hardflip.
- Boardslide.

### CLASS 4 — EXPERT

Examples:

- 360 Flip.
- Laser Flip.
- Complex combinations.
- Advanced grind variations.

### CLASS 5 — LEGENDARY

Examples:

- Extremely difficult multi-rotation tricks.
- Advanced combinations.
- Unique signature tricks.
- Special tricks unlocked through progression.

These classes should be expandable.

## Trick execution

Implement a responsive trick input system.

Tricks must be executed through combinations of keyboard inputs.

Do not make tricks happen randomly or automatically.

The player must actively execute them.

Use different input combinations to represent different tricks.

The game should recognize:

- Correct input sequences.
- Input timing.
- Trick difficulty.
- Successful execution.
- Failed execution.
- Combo continuation.

Display the trick name on screen when performed.

Display the trick class and its associated score.

Make the controls intuitive and configurable.

## Combo system

Players can chain tricks together.

Combos can contain:

- Multiple tricks from the same class.
- Tricks from different classes.
- Increasingly difficult sequences.
- Special combinations.

For example:

Easy + Easy

Easy + Medium

Medium + Medium

Medium + Hard

Hard + Expert

Expert + Legendary

The more difficult and elaborate the combination, the more damage it should cause.

The player should be encouraged to experiment with different combinations.

Implement a combo timer.

If the player does not perform another successful trick within the combo window, the combo ends.

Taking damage or falling should also interrupt the combo.

## Damage calculation

Create a scalable trick damage system.

Use these values as initial balancing references:

- Easy trick alone: 10 damage.
- Easy + Medium combo: 25 damage.
- Medium + Medium combo: 50 damage.
- Hard combinations: significantly more damage.
- Expert combinations: very high damage.
- Legendary combinations: extremely high damage.

These are initial reference values, not rigid limits.

Build a damage calculation system based on:

1. Trick difficulty.
2. Number of tricks in the combo.
3. Combination difficulty.
4. Combo multiplier.
5. Player upgrades.
6. Critical hit chance.
7. Special skateboard attributes.

Make the damage progression meaningful and balanced.

A player who masters difficult tricks should be able to eliminate enemies considerably faster than a player performing only basic tricks.

However, make sure that the game does not become completely unbalanced.

## Visual feedback

Every successful trick should have satisfying visual and audio feedback.

Implement:

- Trick name popups.
- Damage numbers.
- Combo notifications.
- Screen shake on powerful impacts.
- Particles.
- Stylized impact effects.
- Special effects for high-level combos.

For particularly powerful combos, add unique visual effects.

The combat should feel impactful and satisfying.

---

# 7. ZOMBIE ENEMIES AND AI

The game should feature different zombie archetypes.

Implement functional enemy AI.

Enemies should:

- Detect the player.
- Move toward the player.
- Attack when close enough.
- Have individual health.
- Take trick damage.
- React to hits.
- Die properly.
- Drop XP and potentially currency.

Create different enemy categories.

## Standard zombie

- Slow.
- Weak.
- Common.
- Appears in large groups.

## Runner zombie

- Fast.
- Aggressive.
- Low health.
- Attempts to catch the player.

## Tank zombie

- Large.
- Slow.
- High health.
- Deals significant damage.

## Explosive zombie

- Approaches the player.
- Explodes when close enough.
- Creates an area-of-effect attack.

## Ranged zombie

- Attacks from a distance.
- Forces the player to keep moving.

## Mutated zombie

- Unusual movement.
- Unique attacks.
- More health.
- More dangerous than normal enemies.

## Elite zombies

- Special abilities.
- Improved health and damage.
- Unique visual appearance.
- Better rewards.

All enemy types should have distinct visual silhouettes.

Do not simply change the color of the same model.

Implement appropriate movement and attack behaviors.

## Enemy spawning

Create a dynamic spawning system.

As the player progresses:

- More zombies appear.
- Enemy health increases.
- Enemy damage increases.
- More dangerous enemy types spawn.
- Enemy combinations become more challenging.

Avoid spawning enemies directly on top of the player.

Use appropriate spawn distances and navigation.

Optimize large hordes so performance remains stable.

---

# 8. MINIBOSSES AND MAIN BOSSES

Each stage must feature miniboss encounters.

Minibosses should appear at predetermined progression intervals or escalating difficulty thresholds.

They must be stronger than standard enemies.

Each miniboss should have:

- Unique appearance.
- Larger health pool.
- Special attacks.
- Distinct attack patterns.
- Appropriate rewards.

At the end of each stage, spawn a much more difficult main boss.

The main boss is required to complete the stage.

Do not allow the player to progress simply by surviving.

The player must defeat the boss.

## Boss design

Bosses should be significantly larger than normal enemies.

Use multiple attack patterns.

Examples:

- Ground slam.
- Charge.
- Area attack.
- Summoning zombies.
- Ranged attacks.
- Special attacks at low health.

Boss fights should reward movement, positioning and skillful trick execution.

Allow the player to damage bosses through the same trick and combo system.

Bosses should have:

- Large health bars.
- Clear attack telegraphs.
- Hit reactions.
- Death animations.
- Rewards.

Create several distinct bosses rather than reusing one enemy with increased health.

---

# 9. STAGE AND SKATEPARK PROGRESSION

The game is divided into stages.

Each stage represents a different skatepark or skateboarding location.

The first stage must ALWAYS be the original skatepark.

The player starts there every new run.

After completing a stage and defeating its boss, the player advances to the next location.

Every stage should have:

- Unique environment.
- Unique atmosphere.
- Different lighting.
- Different weather possibilities.
- Different environmental obstacles.
- Increasing difficulty.
- Different zombie compositions.
- A miniboss encounter.
- A final boss.

## Suggested stage progression

### STAGE 1 — THE OLD SKATEPARK

The starting location.

An abandoned skatepark during sunset.

Features:

- Skate ramps.
- Half-pipes.
- Rails.
- Benches.
- Graffiti.
- Broken fences.
- Abandoned skateboarding equipment.
- Scattered debris.

This is the introductory stage.

Teach the player the basic movement, tricks and combo mechanics here.

### STAGE 2 — DEAD CITY

An abandoned urban environment.

Features:

- Streets.
- Destroyed vehicles.
- Abandoned stores.
- Graffiti.
- Broken streetlights.
- Buildings.
- Urban obstacles.

The zombie population becomes more dangerous.

### STAGE 3 — THE INDUSTRIAL ZONE

An abandoned industrial complex.

Features:

- Factories.
- Warehouses.
- Containers.
- Metal platforms.
- Pipes.
- Industrial hazards.

Introduce stronger enemies.

### STAGE 4 — THE UNDERGROUND

An underground environment.

Features:

- Parking structures.
- Subway tunnels.
- Dark corridors.
- Emergency lights.
- Heavy fog.

Increase environmental tension.

### STAGE 5 — THE LAST PARK

A destroyed skateboarding facility during nighttime.

This should feel like a major milestone.

Introduce elite zombies and a powerful boss.

Create additional stages as the architecture allows.

Each new stage should feel like a real progression rather than simply changing the ground texture.

## Stage rating

After defeating the boss, evaluate the player's performance.

Award between zero and three stars.

The rating should depend primarily on how quickly the player completes the stage.

Suggested initial structure:

- 3 stars: fast completion.
- 2 stars: average completion.
- 1 star: slow completion.
- 0 stars: stage completed, but below the minimum performance target.

Make the thresholds configurable per stage.

Display the result in a satisfying stage-completion screen.

Stars should contribute to the overall progression and rewards.

---

# 10. PROGRESSION SYSTEM

The game must have roguelite progression.

During a run, the player earns XP by defeating zombies and completing encounters.

When enough XP is collected, the player levels up.

Pause or slow the action while showing an upgrade selection screen.

Offer multiple random upgrades.

The player chooses one.

## Upgrade categories

### Movement

- Skateboard speed.
- Acceleration.
- Turning.
- Air control.
- Improved braking.

### Combat

- Trick damage.
- Combo multiplier.
- Critical damage.
- Critical chance.
- Combo duration.
- Special trick effectiveness.

### Survival

- Maximum health.
- Damage reduction.
- Recovery.
- Temporary protection.

### Utility

- XP collection radius.
- Currency drops.
- Pickup efficiency.
- Additional rewards.

### Special abilities

Create special abilities that interact with the skateboard and trick system.

Examples:

- Shockwave landing.
- Flaming skateboard.
- Electric trick impacts.
- Temporary speed boost.
- Special spinning attack.

Every upgrade must actually change gameplay.

Avoid upgrades that only display a number without affecting the game.

---

# 11. PERMANENT PROGRESSION

The player should retain some progress after dying.

Implement permanent unlocks.

Examples:

- New skateboards.
- New skateboard decks.
- New trucks.
- New wheels.
- New bearings.
- New cosmetic items.
- New playable characters, if appropriate.
- Additional starting bonuses.
- New trick variations.

Use a persistent currency system.

Currency should be earned through gameplay.

Make permanent upgrades meaningful without making the game trivial.

The player should always have a reason to start another run.

---

# 12. SKATEBOARD CUSTOMIZATION

Create a functional skateboard customization system.

The player should be able to customize individual skateboard components.

Components:

## Deck

Different shapes, graphics and styles.

Possible attributes:

- Control.
- Trick handling.
- Durability.
- Cosmetic appearance.

## Trucks

Possible attributes:

- Turning.
- Stability.
- Control.

## Wheels

Possible attributes:

- Acceleration.
- Maximum speed.
- Grip.

## Bearings

Possible attributes:

- Acceleration.
- Speed efficiency.

Each component should affect the skateboard in a meaningful way.

Create a customization interface where the player can:

- Inspect available components.
- Purchase components.
- Equip components.
- Compare attributes.
- Preview the skateboard.

The skateboard should visually change when components are equipped.

Create different graphic designs inspired by skate culture, punk aesthetics and the apocalypse.

Make customization both functional and visually satisfying.

---

# 13. SCORE SYSTEM AND STREET CULTURE

The game must have a score system separate from XP and currency.

The score should reward:

- Zombie kills.
- Trick difficulty.
- Combo length.
- Successful difficult combinations.
- Miniboss kills.
- Boss kills.
- Stage completion.
- Fast stage completion.

Performing elaborate combos should be one of the best ways to increase score.

Create a score multiplier system.

The more successfully the player chains tricks and kills, the higher the multiplier becomes.

Implement a high-score system.

Save the player's best scores.

Display:

- Current score.
- Best score.
- Current combo.
- Combo multiplier.
- Kill count.

## Street atmosphere

Give the game a distinct underground skateboarding identity.

Include:

- Graffiti.
- Streetwear.
- Punk aesthetics.
- Skateboarding references.
- Abandoned urban locations.
- Skate culture-inspired graphics.
- Rebellious visual identity.

The game should feel like a skateboarding game first, with a zombie apocalypse built around it.

---

# 14. GAME HUD

Create a functional HUD inspired by Megabonk.

The HUD should be clear and readable.

Display:

- Player health.
- XP bar.
- Current level.
- Current score.
- Currency.
- Kill count.
- Current stage.
- Stage timer.
- Combo counter.
- Current trick.
- Combo multiplier.
- Boss health when applicable.
- Minimap or directional indicator.

Use a retro-inspired interface.

The UI should fit the dark low-poly aesthetic.

Do not overcrowd the screen.

Important combat information must remain readable during large enemy encounters.

---

# 15. MENUS AND GAME FLOW

Create all necessary menus.

## Main menu

Include:

- Play.
- Continue, if a saved run exists.
- Skateboard customization.
- Unlocks.
- Statistics.
- Settings.
- Quit.

## Pause menu

Include:

- Resume.
- Settings.
- Controls.
- Restart run.
- Return to main menu.

## Upgrade screen

Display available upgrades clearly.

Show upgrade descriptions and actual effects.

## Stage completion screen

Display:

- Boss defeated.
- Completion time.
- Stars earned.
- Score.
- Kills.
- Rewards.
- Continue to next stage.

## Game over screen

Display:

- Final score.
- Stages completed.
- Zombies killed.
- Best combo.
- Bosses defeated.
- Rewards earned.
- Restart option.
- Main menu option.

All buttons must function.

---

# 16. AUDIO DESIGN

The audio should reinforce the identity of the game.

Use a combination of:

- Punk rock.
- Skate punk.
- Alternative rock.
- Dark atmospheric music.
- Horror ambience.

Music should change depending on the situation.

Examples:

- Main menu: dark atmospheric punk-inspired music.
- Exploration: atmospheric background music.
- Large zombie hordes: more energetic music.
- Boss encounters: intense soundtrack.
- Stage completion: satisfying victory sound.

Implement sound effects for:

- Skateboard wheels.
- Ollies.
- Trick execution.
- Landing.
- Grinding.
- Zombie attacks.
- Zombie deaths.
- Impact damage.
- Combo achievements.
- Level-ups.
- Pickups.
- Boss appearances.

Support volume controls.

Use original or properly licensed assets.

Do not make the project depend on unavailable copyrighted music files.

---

# 17. CAMERA AND VISUAL EFFECTS

Create a responsive third-person camera.

Requirements:

- Smooth camera movement.
- Adjustable camera sensitivity.
- Appropriate distance from the character.
- Good visibility during combat.
- Camera collision handling.
- Subtle camera shake on impacts.
- Stronger shake for powerful attacks.

The camera must not constantly clip through walls or obscure the player.

Use atmospheric effects such as:

- Fog.
- Dust.
- Floating particles.
- Environmental lighting.
- Stylized blood effects.
- Trick trails.
- Impact particles.

Implement retro-inspired visual effects without sacrificing gameplay visibility.

---

# 18. PERFORMANCE AND GAMEPLAY BALANCE

The game must support large zombie hordes.

Implement:

- Efficient enemy spawning.
- Enemy despawning.
- Object pooling where beneficial.
- Efficient AI updates.
- Limited unnecessary physics calculations.
- Appropriate collision layers.
- Performance-conscious particle systems.

Avoid spawning unlimited enemies without considering performance.

Make the game progressively more difficult.

The difficulty curve should be challenging but fair.

The player should feel powerful when executing difficult combos, but still vulnerable when surrounded.

---

# 19. CONTROLS

Create a complete keyboard and mouse control scheme.

Suggested initial controls:

- WASD: Movement.
- Mouse: Camera.
- Space: Jump.
- Shift: Skateboard acceleration.
- Ctrl: Brake.
- E: Interact.
- Q: Switch between walking and skateboarding.
- Trick input combinations: Execute skateboard tricks.
- Esc: Pause.

Design an intuitive trick control system.

The player should be able to perform different tricks using directional inputs and configurable buttons.

Display a control guide in the game.

Allow key rebinding.

Add gamepad support if practical.

---

# 20. GAMEPLAY LOOP

The complete gameplay loop should work as follows:

1. The player enters the game.
2. The player starts at the original skatepark.
3. The player explores and skateboards around the environment.
4. Zombies begin appearing.
5. The player performs skateboard tricks to damage zombies.
6. The player chains tricks into combos.
7. More difficult combos deal more damage and award more score.
8. Zombies drop XP and currency.
9. The player levels up and chooses upgrades.
10. Enemy difficulty increases.
11. Minibosses appear.
12. The player defeats the main boss.
13. The stage completion screen appears.
14. The player receives a star rating based on completion time.
15. The player moves to the next skatepark.
16. The environment and difficulty change.
17. The player continues progressing until death.
18. Permanent unlocks and currency are retained.
19. The player starts another run with additional customization and progression.

This loop must be fully functional.

---

# 21. DEVELOPMENT AND IMPLEMENTATION STRATEGY

Do not attempt to create every feature as an isolated visual placeholder.

Develop the game in integrated phases.

### PHASE 1 — CORE FOUNDATION

Create:

- Godot project.
- Main scene.
- Player.
- Third-person camera.
- Basic movement.
- Skateboard controller.
- Basic environment.
- Functional collisions.

At the end of this phase, the player must be able to walk, skate and move around the environment.

### PHASE 2 — TRICK AND COMBAT SYSTEM

Implement:

- Trick inputs.
- Trick recognition.
- Trick classes.
- Combo system.
- Damage calculation.
- Zombie health.
- Combat feedback.

At the end of this phase, the player must be able to kill zombies using skateboard tricks and combos.

### PHASE 3 — ENEMY AI

Implement all basic enemy archetypes.

Add:

- Enemy navigation.
- Attacks.
- Damage.
- Death.
- Drops.
- Spawning.

### PHASE 4 — PROGRESSION

Implement:

- XP.
- Leveling.
- Upgrade selection.
- Score.
- Currency.
- Combo multipliers.
- Permanent progression.

### PHASE 5 — BOSSES AND STAGES

Implement:

- Minibosses.
- Main bosses.
- Stage transitions.
- Multiple skateparks.
- Difficulty scaling.
- Star ratings.

### PHASE 6 — CUSTOMIZATION

Implement:

- Skateboard parts.
- Attribute changes.
- Customization menu.
- Unlocks.
- Purchasing.

### PHASE 7 — PRESENTATION

Implement:

- HUD.
- Main menu.
- Pause menu.
- Game over screen.
- Stage completion screen.
- Audio.
- Visual effects.
- Lighting.
- Atmosphere.

### PHASE 8 — POLISH AND TESTING

Test all core mechanics.

Fix bugs.

Balance damage and difficulty.

Improve movement.

Improve camera behavior.

Verify save functionality.

Verify stage transitions.

Verify boss encounters.

Verify that all menus and buttons work.

Optimize performance.

---

# 22. QUALITY REQUIREMENTS

Follow these rules throughout development:

1. Never implement a button without functionality.
2. Never create an upgrade that does not actually affect gameplay.
3. Never create enemies that only stand still or move without attacking.
4. Never make trick combinations purely cosmetic.
5. Never allow the player to complete a stage without defeating its boss.
6. Never make skateboard customization purely visual when it is supposed to affect attributes.
7. Never leave core mechanics as placeholders.
8. Never sacrifice the trick and combo combat system.
9. Never create environments that are only empty flat surfaces.
10. Never make the game feel like a generic zombie shooter.

The game must have a strong identity.

The skateboard trick combat system must be the defining feature.

---

# 23. FINAL DELIVERABLE

I expect a complete Godot project containing:

- All project files.
- All scenes.
- All scripts.
- All resources.
- All required assets.
- All UI elements.
- All gameplay systems.
- Functional menus.
- Functional progression.
- Functional save system.
- Multiple playable stages.
- Zombie AI.
- Minibosses.
- Main bosses.
- Skateboard customization.
- Trick and combo combat.

If you cannot produce custom 3D models for every asset, use procedural low-poly models and well-designed primitive-based assets as a temporary alternative.

However, the environments and characters must still look intentional and cohesive.

Do not make the entire game out of default gray cubes.

Create a playable and visually coherent first version using assets you can actually provide.

## FINAL INSTRUCTION

Start by establishing the project architecture and implementing the actual game.

Do not respond with a development proposal alone.

Do not merely explain how you would build the game.

CREATE THE FILES AND IMPLEMENT THE GAME.

Work incrementally, test your implementation, fix errors and continue until the core game is genuinely playable.

If you reach a response or context limit, provide a precise development status, identify the remaining tasks and continue from the existing project files in the next session.

The ultimate goal is to deliver a complete, fun, challenging and visually distinctive 3D zombie apocalypse skateboarding roguelite.

**SKATE. COMBO. SURVIVE.**

 

# REGRA OBRIGATÓRIA — IDIOMA DO PROJETO E COMUNICAÇÃO

Todo o desenvolvimento do projeto deverá ser conduzido em PORTUGUÊS BRASILEIRO (PT-BR).

Esta é uma regra obrigatória que deve ser respeitada durante todas as etapas de desenvolvimento.

## 1. Comunicação com o usuário

- Todas as respostas devem ser escritas em português brasileiro.
- Todas as explicações técnicas devem ser feitas em português.
- Todos os relatórios de desenvolvimento devem ser escritos em português.
- Todas as instruções de instalação, execução e utilização devem estar em português.
- Todas as mensagens de erro apresentadas ao usuário devem estar em português sempre que possível.
- Nunca mude para inglês ao explicar decisões técnicas ou apresentar o andamento do projeto.

## 2. Idioma dentro do jogo

Todo o conteúdo apresentado ao jogador deve estar em português brasileiro, incluindo:

- Menu principal.
- Menu de pausa.
- Configurações.
- Tutorial.
- Descrições de habilidades.
- Nomes e descrições de melhorias.
- Interface de vida e experiência.
- Mensagens de combate.
- Notificações de combos.
- Nomes das manobras.
- Descrições dos inimigos.
- Informações dos chefões.
- Tela de morte.
- Tela de conclusão das fases.
- Sistema de pontuação.
- Loja.
- Personalização do skate.
- Mensagens de desbloqueio.
- Textos de interação.

O jogo deverá ter uma localização consistente em português brasileiro.

## 3. Código e organização

Sempre que possível:

- Utilize nomes de variáveis em português.
- Utilize nomes de funções em português.
- Utilize nomes de classes em português.
- Escreva comentários explicativos em português.
- Escreva documentação do projeto em português.
- Utilize nomes de arquivos e pastas em português quando isso não prejudicar a compatibilidade ou a organização técnica.

Exemplos:

`SistemaDeCombos.gd`

`ControladorDoSkatista.gd`

`GerenciadorDeInimigos.gd`

`calcular_dano_combo()`

`executar_manobra()`

`gerar_zumbis()`

Nomes obrigatórios da linguagem, funções nativas do Godot, APIs, bibliotecas e convenções técnicas que exigem inglês devem permanecer em seu formato original.

Não traduza palavras reservadas da linguagem GDScript.

## 4. Nomes artísticos e termos de skate

Os termos tradicionais do skate podem continuar em inglês quando forem nomes próprios de manobras ou expressões reconhecidas internacionalmente.

Exemplos:

- Ollie.
- Kickflip.
- Heelflip.
- Pop Shove-it.
- Hardflip.
- 360 Flip.
- Boardslide.
- Manual.
- Grind.

O título artístico do jogo também pode permanecer em inglês:

DEADLINE: SKATE OR DIE

Isso não altera a obrigatoriedade de utilizar português brasileiro no restante do projeto.

## 5. Documentação

Crie e mantenha em português:

- README.md.
- Documentação técnica.
- Guia de instalação.
- Guia de execução.
- Lista de controles.
- Explicação dos sistemas.
- Estrutura de pastas.
- Relatórios de testes.
- Histórico de desenvolvimento.

## 6. REGRA FINAL

Não entregue interfaces em inglês, menus em inglês ou explicações em inglês por conveniência.

O projeto deve ser desenvolvido pensando em um jogador brasileiro.

Toda a comunicação, experiência do usuário e documentação devem utilizar português brasileiro, preservando apenas os termos técnicos e nomes próprios cuja tradução não seja apropriada.

 

# ESTRUTURA OBRIGATÓRIA DO PROJETO — PASTA BODE

Antes de começar a desenvolver o jogo, organize toda a estrutura do projeto dentro de uma pasta principal chamada:

`bode/`

Essa será a raiz oficial do projeto.

**Não coloque arquivos soltos fora dessa pasta.** Todos os arquivos criados para o jogo devem estar organizados dentro dela, incluindo scripts, cenas, modelos 3D, texturas, áudios, interfaces, configurações e documentação.

O objetivo é criar uma estrutura profissional, modular, escalável e fácil de entender, permitindo adicionar, modificar ou remover funcionalidades sem comprometer o restante do jogo.

## 1. Estrutura principal de pastas

Crie a seguinte estrutura:

```text
bode/
│
├── project.godot
├── README.md
├── .gitignore
│
├── cenas/
│   ├── principal/
│   ├── jogador/
│   ├── inimigos/
│   ├── chefes/
│   ├── ambientes/
│   ├── pistas/
│   ├── itens/
│   ├── interfaces/
│   ├── efeitos/
│   └── menus/
│
├── scripts/
│   ├── jogador/
│   │   ├── controlador_do_jogador.gd
│   │   ├── movimentacao.gd
│   │   ├── controlador_do_skate.gd
│   │   └── animacoes_do_jogador.gd
│   │
│   ├── manobras/
│   │   ├── sistema_de_manobras.gd
│   │   ├── sistema_de_combos.gd
│   │   ├── registro_de_manobras.gd
│   │   └── calculadora_de_dano.gd
│   │
│   ├── combate/
│   │   ├── sistema_de_combate.gd
│   │   ├── sistema_de_dano.gd
│   │   └── sistema_de_criticos.gd
│   │
│   ├── inimigos/
│   │   ├── controlador_de_inimigos.gd
│   │   ├── inteligencia_artificial.gd
│   │   ├── sistema_de_ataque.gd
│   │   └── gerenciador_de_inimigos.gd
│   │
│   ├── chefes/
│   │   ├── controlador_de_chefes.gd
│   │   ├── ataques_de_chefes.gd
│   │   └── gerenciador_de_chefes.gd
│   │
│   ├── progressao/
│   │   ├── sistema_de_xp.gd
│   │   ├── sistema_de_niveis.gd
│   │   ├── sistema_de_melhorias.gd
│   │   ├── sistema_de_pontuacao.gd
│   │   └── sistema_de_recompensas.gd
│   │
│   ├── skate/
│   │   ├── personalizacao_do_skate.gd
│   │   ├── sistema_de_componentes.gd
│   │   └── atributos_do_skate.gd
│   │
│   ├── fases/
│   │   ├── gerenciador_de_fases.gd
│   │   ├── sistema_de_dificuldade.gd
│   │   ├── sistema_de_ondas.gd
│   │   └── sistema_de_estrelas.gd
│   │
│   ├── interfaces/
│   │   ├── hud.gd
│   │   ├── menu_principal.gd
│   │   ├── menu_de_pausa.gd
│   │   ├── tela_de_melhorias.gd
│   │   └── tela_de_game_over.gd
│   │
│   ├── sistemas/
│   │   ├── gerenciador_de_audio.gd
│   │   ├── sistema_de_salvamento.gd
│   │   ├── gerenciador_de_cenas.gd
│   │   └── gerenciador_de_eventos.gd
│   │
│   └── utilidades/
│       ├── constantes.gd
│       ├── funcoes_auxiliares.gd
│       └── validacoes.gd
│
├── recursos/
│   ├── modelos_3d/
│   │   ├── personagens/
│   │   ├── zumbis/
│   │   ├── chefes/
│   │   ├── skates/
│   │   ├── cenarios/
│   │   └── objetos/
│   │
│   ├── materiais/
│   ├── texturas/
│   ├── animacoes/
│   ├── fontes/
│   ├── shaders/
│   └── icones/
│
├── audio/
│   ├── musicas/
│   ├── efeitos_sonoros/
│   ├── ambiente/
│   └── interface/
│
├── dados/
│   ├── manobras/
│   ├── inimigos/
│   ├── chefes/
│   ├── melhorias/
│   ├── skates/
│   ├── componentes/
│   └── fases/
│
├── configuracoes/
│   ├── controles/
│   ├── balanceamento/
│   └── renderizacao/
│
├── testes/
│   ├── jogador/
│   ├── manobras/
│   ├── combate/
│   ├── inimigos/
│   ├── progressao/
│   └── fases/
│
└── documentacao/
    ├── arquitetura.md
    ├── sistemas.md
    ├── controles.md
    ├── instalacao.md
    └── historico.md
```

## 2. Responsabilidade de cada pasta

Cada pasta deve ter uma finalidade específica.

- `cenas/`: arquivos `.tscn` do Godot, organizados por funcionalidade.
- `scripts/`: códigos GDScript, separados por sistema.
- `recursos/`: modelos 3D, texturas, materiais, animações e elementos visuais.
- `audio/`: músicas e efeitos sonoros.
- `dados/`: configurações de manobras, inimigos, melhorias, componentes e fases, preferencialmente utilizando Resources personalizados do Godot.
- `configuracoes/`: parâmetros de controles, balanceamento e renderização.
- `testes/`: testes dos sistemas e verificações de funcionamento.
- `documentacao/`: documentação técnica e instruções do projeto.

## 3. Regras obrigatórias de organização

1. Não misture scripts de sistemas diferentes na mesma pasta.
2. Não coloque modelos 3D dentro da pasta de scripts.
3. Não coloque arquivos de áudio junto com as cenas.
4. Não crie scripts gigantes responsáveis por controlar o jogo inteiro.
5. Cada sistema deve possuir responsabilidades bem definidas.
6. Utilize nomes descritivos e consistentes.
7. Evite duplicação de código.
8. Reutilize cenas e componentes sempre que possível.
9. Utilize sinais do Godot para comunicação entre sistemas quando apropriado.
10. Evite dependências circulares entre scripts.
11. Utilize arquivos de configuração e Resources para dados que precisam ser alterados frequentemente.
12. Não deixe arquivos temporários ou versões antigas espalhadas pela pasta.
13. Preserve os caminhos e referências dos arquivos ao reorganizar o projeto.

## 4. Sistemas globais

Utilize Autoloads do Godot somente para sistemas que realmente precisam existir durante todo o jogo.

Exemplos:

- Gerenciador de áudio.
- Sistema de salvamento.
- Gerenciador de cenas.
- Gerenciador de eventos.
- Dados permanentes do jogador.

Não transforme todos os scripts em Autoloads.

Mantenha os sistemas locais sempre que possível.

## 5. Organização dos dados

As informações de manobras, inimigos, chefes, melhorias e componentes do skate devem ficar separadas da lógica de programação.

Sempre que apropriado, utilize Resources personalizados do Godot.

Por exemplo, cada manobra pode ter:

- Nome.
- Classe.
- Dificuldade.
- Dano-base.
- Pontuação.
- Sequência de comandos.
- Tempo máximo de execução.
- Efeitos visuais.
- Efeitos sonoros.

Isso permitirá adicionar novas manobras sem precisar reescrever o sistema principal de combos.

O mesmo princípio deve ser aplicado aos inimigos, chefes, melhorias e componentes do skate.

## 6. Documentação e manutenção

Crie um arquivo `README.md` na raiz da pasta `bode/`, contendo:

- Descrição do projeto.
- Engine utilizada.
- Como abrir o projeto.
- Como executar o jogo.
- Estrutura de pastas.
- Principais sistemas.
- Dependências.
- Informações importantes para desenvolvimento.

Mantenha a documentação atualizada conforme novos sistemas forem implementados.

## 7. Regra para futuras atualizações

Sempre que implementar uma nova funcionalidade:

1. Identifique a pasta correta.
2. Crie os arquivos no local apropriado.
3. Reutilize sistemas existentes.
4. Atualize a documentação, se necessário.
5. Verifique se as referências continuam funcionando.
6. Teste a funcionalidade dentro do jogo.

Se precisar criar uma nova pasta, faça isso somente quando houver uma necessidade real de organização.

Não altere toda a arquitetura sem necessidade.

## 8. VERIFICAÇÃO FINAL

Antes de considerar a estrutura pronta:

- Verifique se todos os arquivos estão dentro de `bode/`.
- Verifique se o `project.godot` está na raiz.
- Verifique se todas as cenas conseguem carregar seus scripts.
- Verifique se os caminhos dos recursos estão corretos.
- Verifique se os Autoloads estão configurados corretamente.
- Verifique se não existem referências quebradas.
- Abra o projeto no Godot e teste sua execução.

**IMPORTANTE: a pasta `bode/` deve ser a raiz de um projeto Godot funcional, e não apenas uma pasta contendo arquivos organizados.**

Crie primeiro essa estrutura e depois desenvolva o jogo dentro dela.

Toda nova funcionalidade deve respeitar essa arquitetura.
