# SnackyShark Game Guide & Enhancements

This document provides a complete guide to playing SnackyShark and tracks all enhancements added to the game.

## 🚀 Recent Major Updates

### Version 2.0 - The Great Enhancement Update
- **🎮 Modern Controls**: Added full horizontal movement (A/D keys, drag controls)
- **🌊 Physics Overhaul**: Reduced gravity by 40% for graceful underwater swimming
- **👹 Enemy Visibility Fix**: Red flashing enemies are now fully visible and functional
- **⚖️ Balance Changes**: Forward boost frequency increased, power-up spawn rates improved
- **💀 Real Threats**: Enemies now actually kill you instead of being just visual effects
- **🎯 Collision System**: Complete collision layer overhaul for proper detection

## 🦈 Game Overview

SnackyShark is an endless swimmer game where you control a hungry shark navigating dangerous waters. Eat fish to score points while avoiding obstacles and enemies. The game features progressive difficulty, AI-driven challenges, and numerous power-ups to help you survive.

### Core Gameplay
- **Objective**: Survive as long as possible while eating fish and avoiding dangers
- **Lives**: You start with 3 lives - lose one each time you hit an obstacle without protection
- **Movement**: Click/tap to swim upward, gravity pulls you down
- **Endless**: The game continues until you lose all lives

## 🎮 Controls

### Basic Controls
- **Mouse Click / Touch** - Make the shark swim upward
- **Space Bar** (Desktop) - Alternative swim control
- **ESC** - Open pause menu
- **A** - Open achievements screen
- **Ctrl+A** - Quick toggle achievements

### NEW: Horizontal Movement Controls (Modern Game Style)
- **A / Left Arrow** - Move backward (escape forward boosts, revisit areas)
- **D / Right Arrow** - Move forward manually
- **Hold Keys** - Continuous movement with acceleration/deceleration
- **Right Mouse** - Quick forward boost
- **Screen Drag** - Swipe left/right for horizontal movement (mobile)

### Movement Physics
- **NEW: Reduced Gravity** - 40% less gravity for more graceful underwater swimming
- **Acceleration** - Smooth speed buildup when holding movement keys (8x multiplier)
- **Drag/Deceleration** - Natural 10% slowdown per frame when not pressing keys  
- **Max Speed** - Capped at 400 units to prevent extreme speeds
- **Velocity Control** - Precise horizontal positioning with smooth physics
- **Comeback Mechanic** - Move backward to revisit areas with more obstacles/collectibles

### Advanced Movement Tips
- **Floaty Feel**: Reduced gravity makes the shark feel like it's swimming underwater instead of falling through air
- **Strategic Positioning**: Use A/D keys to position yourself optimally for upcoming obstacles
- **Escape Mechanics**: When power-ups boost you too far forward, press A to come back
- **Risk/Reward**: Going backward increases obstacle encounters but also opportunities for points

## 🐟 Fish Types (Collectibles)

Eat these to gain points! Different fish have different values:

### Common Fish (Low Points)
- **Blue Fish** - 25 points
- **Green Fish** - 30 points  
- **Brown Fish** - 20 points
- **Grey Fish** - 15 points

### Rare Fish (Medium Points)
- **Orange Fish** - 50 points
- **Pink Fish** - 60 points
- **Red Fish** - 75 points

### Special Fish (High Points)
- **Long Grey Fish A** - 100 points
- **Long Grey Fish B** - 120 points

### Fish Schools
- Groups of small fish that swim together using realistic flocking behavior
- Worth bonus points when you eat multiple fish quickly

## ⚠️ Enemies (Avoid These!)

**NEW**: Enemies are now fully visible and functional with proper collision detection!

### 🐡 Pufferfish (Low Danger)
- **Appearance**: Orange fish sprite that inflates when approached
- **Behavior**: Starts small, inflates to become a larger obstacle when you get close
- **Damage**: Will kill you on contact (unless you have frenzy mode or shield)
- **Warning**: Watch for inflation animation
- **Tip**: Pass by quickly before it fully inflates, or use frenzy mode to destroy it

### 🐬 Dolphin (Medium Danger)  
- **Appearance**: Blue fish sprite with smart movement patterns
- **Behavior**: Swims in calculated paths, tries to intercept your movement
- **Damage**: Lethal on contact
- **AI**: Uses predictive movement to challenge experienced players
- **Tip**: Use horizontal movement (A/D keys) to avoid their calculated paths

### 🐋 Orca (High Danger) - **THE RED FLASHING THREAT!**
- **Appearance**: Red fish sprite with **red warning overlay effects**
- **The Red Flash Explained**: 
  - **Detection Phase**: Red overlay starts pulsing when orca spots you
  - **Warning Phase**: Red flashing intensifies as orca prepares to charge
  - **Attack Phase**: Orca turns fully red, grows larger, and charges at high speed
- **Behavior**: Most dangerous enemy - actively hunts and charges at you
- **Damage**: Instant death on contact (unless protected)
- **Tip**: When you see red flashing, immediately use A/D to move horizontally, or activate shield/frenzy mode

## 🌊 Environmental Obstacles

### Water Currents
- **Appearance**: Flowing blue lines with particles
- **Effect**: Push you horizontally in the current direction
- **Danger**: Can push you into obstacles or enemies
- **Tip**: Swim against the current or avoid current zones

### Whirlpools
- **Appearance**: Spinning circular water formations
- **Effect**: Suck you toward the center with increasing force
- **Danger**: Hard to escape once caught in the center
- **Tip**: Stay away from the edges or swim perpendicular to escape

### Moving Seaweed
- **Appearance**: Green swaying plants
- **Effect**: Slows your movement speed by 30-40%
- **Danger**: Makes it harder to avoid other obstacles
- **Tip**: Swim around or use speed boosts to pass through

## 💪 Power-Ups

### 🔥 Frenzy Mode (Gold)
- **Duration**: 5 seconds
- **Effect**: Become invincible and destroy obstacles on contact
- **Bonus**: Get 50 points for each obstacle destroyed
- **Visual**: Golden glow around shark

### 💨 Speed Dash (Cyan/Blue)
- **Duration**: 3 seconds
- **Effect**: Triple jump speed + 200 units forward momentum
- **NEW**: Now provides forward movement to help escape screen boundary
- **Bonus**: Easier to collect fish, avoid danger, and counter backward drift
- **Visual**: Cyan glow with pulsing effect

### 🧲 Fish Magnet (Purple)
- **Duration**: 6 seconds
- **Effect**: Automatically attract nearby fish
- **Range**: 150 pixel radius
- **Visual**: Purple magnetic field effect

### 📏 Size Growth (Orange)
- **Duration**: 5 seconds
- **Effect**: Grow 50% larger
- **Bonus**: Easier to collect fish, harder to fit through gaps
- **Visual**: Orange tint and increased size

### 🛡️ Shield (Light Blue)
- **Duration**: Until hit once
- **Effect**: Protects from one obstacle hit
- **Bonus**: No life lost when hit
- **Visual**: Blue bubble shield around shark

### 🚀 Forward Boost (Lime Green)
- **Duration**: Instant 300-unit boost + 1.5 second momentum decay
- **Effect**: Moderate forward propulsion to counteract backward forces
- **BALANCED**: Reduced from overpowered 800 to manageable 300 units
- **Frequency**: Now spawns 25-40% of the time (was 10-15%)
- **Bonus**: Escape from screen boundary, whirlpools, currents, or being pushed back
- **Visual**: Bright lime green flash with animated arrow trail showing direction

## 🏆 Scoring System

### Base Points
- Points awarded based on fish type (15-120 points)
- Obstacle destruction in Frenzy Mode: 50 points each

### Combo Multiplier
- Eat fish consecutively to build combo
- Multiplier increases: 1x → 1.5x → 2x → 2.5x → 3x → 3.5x → 4x → 4.5x → 5x
- Combo resets after 3 seconds without eating or if you eat dangerous fish
- Visual feedback with celebration effects at 5+ combo

### Score Multiplier Upgrade
- Permanent multiplier from Upgrade Shop
- Stacks with combo multiplier

## 📈 Progressive Difficulty System

The game adapts to your performance:

### Difficulty Scaling
- Spawn rates increase every 500 points
- Enemy speed increases with score
- Environmental obstacles become more frequent
- More dangerous enemies appear at higher scores

### AI Director
- Monitors your performance in real-time
- Adjusts difficulty based on:
  - Death frequency
  - Fish collection rate
  - Combo maintenance
  - Power-up usage
- Creates "breathing room" after difficult sections

## 🛍️ Upgrade Shop

Spend points on permanent improvements:

1. **Max Health** - Increase lives from 3 to 5
2. **Speed Boost** - Permanent 20% speed increase  
3. **Magnet Range** - Increase collection radius
4. **Score Multiplier** - Permanent 1.5x score boost
5. **Power Duration** - Power-ups last 25% longer
6. **Shield Strength** - Shields can take 2 hits

## 🏅 Achievement System

Unlock achievements and special shark skins:

### Achievement Categories
- **Score Milestones** - Reach certain scores
- **Survival Time** - Survive for X seconds
- **Fish Collection** - Eat specific amounts
- **Combo Master** - Achieve high combos
- **Obstacle Destroyer** - Destroy obstacles in Frenzy
- **Perfect Games** - Complete flawless runs

### Unlockable Shark Skins
- Bronze, Silver, Gold sharks
- Veteran, Deep Sea, Warrior sharks
- Legendary, Crystal, Hunter sharks
- Each with unique visual effects

## 🎨 Visual Effects

### Particle Systems
- **Eating Effect**: Bubble burst when consuming fish
- **Movement Splash**: Water splashes based on speed
- **Destruction Effect**: Explosions when destroying enemies
- **Combo Celebration**: Rainbow bursts for high combos
- **Power-up Activation**: Colored effects matching power type

### Background
- 5-layer parallax scrolling ocean environment
- Dynamic seaweed, rocks, and coral
- Ambient bubble animations
- Atmospheric depth effects

## 🎵 Audio Features

### Dynamic Music System
**NEW**: The ocean's soundtrack adapts to your gameplay in real-time!

**🎼 Music Intensity Levels**:
1. **Calm Swimming** - Peaceful underwater ambience when exploring
2. **Active Hunting** - Rhythmic beats when collecting fish and building combos  
3. **Intense Action** - Fast-paced music during high combos and enemy encounters
4. **Critical Danger** - Urgent themes when health is low or surrounded by enemies
5. **Epic Battle** - Maximum intensity during boss encounters

**🎮 What Affects Music**:
- **Combo Count** - Higher combos = more intense music
- **Nearby Enemies** - More threats = increased tension
- **Player Health** - Low health triggers danger themes
- **Score Progress** - Higher scores gradually intensify soundtrack
- **Boss Battles** - Instant epic music for boss fights

**🎵 Music Features**:
- **Smooth Transitions** - Music flows naturally between intensity levels
- **Event Triggers** - Special musical stings for collecting fish, power-ups
- **Dynamic Pitch/Volume** - Music speeds up and gets louder during action
- **Contextual Adaptation** - Music responds to your current situation

### Sound Effects
- All actions have unique sound effects
- Volume controls in pause menu
- Combo achievement celebration sounds
- Boss battle sound themes

## 💡 Pro Tips

1. **Maintain Middle Altitude** - Easier to react to obstacles
2. **Chain Combos** - Focus on eating fish quickly for multipliers
3. **Learn Enemy Patterns** - Each enemy type has predictable behavior
4. **Use Environment** - Sometimes currents can help you reach fish
5. **Save Power-ups** - Don't waste shields in safe areas
6. **Watch Warnings** - Red indicators always mean danger
7. **Upgrade Wisely** - Health and score multiplier are great first upgrades

## 🔧 Technical Enhancements Implemented

### AI Systems
1. **Smart Enemy Spawning** - Analyzes player patterns for fair challenge
2. **Adaptive Difficulty** - Real-time performance monitoring
3. **Predictive Power-up System** - Context-aware power-up spawning
4. **Fish School AI** - Realistic flocking behavior using boids algorithm

### Core Systems
1. **Progressive Difficulty** - Automatic scaling based on score
2. **Combo Multiplier** - Reward system for skilled play
3. **Upgrade Shop** - Persistent progression between runs
4. **Achievement System** - Goals and unlockable content
5. **Particle Effects Manager** - Optimized visual effects system

### Game Feel
1. **Enemy Behaviors** - Unique patterns for each enemy type
2. **Environmental Obstacles** - Dynamic hazards affecting movement
3. **Parallax Background** - Multi-layer depth perception
4. **Enhanced Visuals** - Particle effects for all interactions
5. **Pause Menu** - Full game control and settings

## 📊 Performance Metrics

The game tracks various metrics for the AI systems:
- Survival time
- Death frequency  
- Fish collection rate
- Combo maintenance
- Power-up effectiveness
- Obstacle avoidance success

These metrics drive the adaptive difficulty and smart spawning systems.

## 🐉 Boss Battle System

**NEW**: Epic boss encounters at score milestones! The ocean's most dangerous predators challenge you!

### 5 Epic Boss Types

**🐙 Kraken Tentacle** (1000 points)
- **Health**: 300 HP | **Reward**: 500 points
- **Behavior**: Tentacle Slam - Moves toward player with periodic slam attacks
- **Appearance**: Large dark green entity with massive tentacles
- **Strategy**: Use horizontal movement (A/D) to dodge slams, attack during frenzy mode

**🐟 Giant Angler** (2500 points) 
- **Health**: 500 HP | **Reward**: 750 points
- **Behavior**: Light Lure - Hovers and dashes at player with hypnotic light
- **Appearance**: Deep sea blue creature with glowing lure
- **Strategy**: Avoid the periodic charge attacks, time your frenzy attacks

**🐋 Leviathan** (5000 points)
- **Health**: 750 HP | **Reward**: 1000 points  
- **Behavior**: Ramming Charge - Direct high-speed charges at player
- **Appearance**: Massive red-tinted sea monster
- **Strategy**: Use modern movement controls to avoid charges, multiple frenzy hits needed

**🦈 Ancient Shark** (10000 points)
- **Health**: 1000 HP | **Reward**: 1500 points
- **Behavior**: Whirlpool Spin - Circles player while closing in
- **Appearance**: Gigantic ancient shark with scarred hide
- **Strategy**: Counter the spiral pattern, use forward boosts to escape

**🐲 Sea Dragon** (20000 points) 
- **Health**: 1500 HP | **Reward**: 2500 points
- **Behavior**: Flame Breath - Stays at distance with periodic fire attacks  
- **Appearance**: Legendary orange dragon of the depths
- **Strategy**: Ultimate challenge requiring all skills and power-ups

### Boss Battle Mechanics

**🎯 How to Fight Bosses**:
- Bosses only take damage when you're in **Frenzy Mode** (Gold power-up)
- Each frenzy hit deals 100 damage to the boss
- Boss health bar appears at top of screen during battles
- Health bar changes color: Green → Yellow → Red as boss weakens

**⚔️ Boss Abilities**:
- Each boss has unique movement and attack patterns
- Bosses can kill you instantly on contact (unless you have shield/frenzy)
- Boss AI adapts to your movement patterns
- Visual feedback with damage flash effects

**🏆 Rewards**:
- Massive point bonuses (500-2500 points per boss)
- Epic celebration particle effects
- Achievement unlocks for boss defeats
- Bragging rights for surviving the ocean's apex predators

**🎮 Strategy Tips**:
1. **Save Frenzy Power-ups** for boss encounters
2. **Use horizontal movement** (A/D) to dodge boss attacks  
3. **Position strategically** - don't get cornered
4. **Combo with other power-ups** - shield for protection, speed for escapes
5. **Learn patterns** - each boss has predictable attack cycles

## 🐟 AI Companion Helper Fish

**NEW**: Meet your loyal underwater buddy - a smart AI fish that helps you survive and thrive!

### 🤖 Companion Features

**🎯 Intelligent Collection**:
- **Auto-Collection** - Swims around collecting fish you can't reach
- **Smart Targeting** - Prioritizes valuable fish and nearby items
- **Bonus Points** - Gives you 50% bonus points for items it collects
- **Efficiency Rating** - Gets better at finding items as you upgrade

**⚠️ Danger Detection**:
- **Enemy Warning** - Flashes red when enemies approach
- **Screen Alerts** - Red flash warns you of incoming threats
- **Protective Positioning** - Moves between you and dangers
- **Early Warning System** - Spots threats from 300 pixels away

**💫 Companion States**:
1. **Following** - Swimming alongside you in formation
2. **Collecting** - Actively pursuing fish to collect for you
3. **Warning** - Flashing red to alert you of danger
4. **Celebrating** - Spinning happily after big combos
5. **Protecting** - Bravely positioning between you and enemies

### 🛍️ Companion Upgrades (Available in Shop)

**AI Companion Loyalty** (4 levels)
- **Effect**: Helper fish earns more points for you
- **Levels**: 1.0x → 1.2x → 1.4x → 1.6x → 2.0x point multiplier
- **Cost**: 150 points (increases with each level)

**AI Companion Speed** (3 levels)  
- **Effect**: Helper fish moves faster to collect items
- **Levels**: 250 → 300 → 375 → 450 movement speed
- **Cost**: 120 points (increases with each level)

**AI Companion Range** (3 levels)
- **Effect**: Helper fish sees items from farther away
- **Levels**: 200 → 275 → 350 → 450 detection range
- **Cost**: 180 points (increases with each level)

### 🎮 Companion Behavior

**🏊 Movement Patterns**:
- **Bobbing Animation** - Natural swimming motion with gentle up/down movement
- **Formation Following** - Stays at comfortable distance behind and beside you
- **Smooth Pursuit** - Graceful acceleration toward targets
- **Obstacle Avoidance** - Smart pathfinding around dangers

**🧠 AI Intelligence**:
- **Performance Tracking** - Learns from your gameplay patterns
- **Priority Targeting** - Focuses on items you might miss
- **Risk Assessment** - Weighs danger vs. reward for collection attempts
- **Adaptive Behavior** - Responds to your playstyle and upgrades

**🎨 Visual Design**:
- **Cyan Coloring** - Distinctive color to differentiate from enemies and food
- **Glow Effects** - Special glowing when collecting items or warning
- **Color Changes** - Gold when collecting, red when warning, normal cyan when following
- **Size Scaling** - Smaller than player shark to show helper role

### 🏆 Pro Tips for Companion Use

1. **Upgrade Loyalty First** - More points = faster progression
2. **Use Range Upgrades** - Helps companion find hidden fish
3. **Trust the Warnings** - Red flashing means real danger nearby
4. **Let It Work** - Don't chase items the companion is already targeting
5. **Build Combos Together** - Companion collections count toward your combo
6. **Strategic Positioning** - Use companion warnings to position yourself safely

## 🌊 Progressive Stage System

**NEW**: Clear objectives, balanced difficulty, and meaningful progression through 8 unique underwater environments!

### 🎯 Stage Progression Overview

**Problem Solved**: The game was too difficult with overwhelming enemy spawns. Now you start easy and progress naturally!

**🏊 Stage 1: Shallow Waters** (Learning Stage)
- **Goal**: Collect 20 fish to learn the basics
- **Duration**: 1 minute maximum
- **Difficulty**: Very low enemy spawns (20%), high power-up frequency (80%)
- **Reward**: 200 points + Speed Upgrade unlock

**🪸 Stage 2: Coral Gardens** (Exploration)
- **Goal**: Reach 500 points while navigating coral
- **Duration**: 90 seconds
- **Difficulty**: Light challenge with beautiful scenery
- **Reward**: 400 points + Magnet Upgrade unlock

**🌿 Stage 3: Kelp Forest** (Survival Challenge)
- **Goal**: Survive for 2 minutes in dense vegetation
- **Duration**: 2 minutes
- **Difficulty**: Moderate enemies, environmental obstacles
- **Reward**: 600 points + Frenzy Upgrade unlock

**🌊 Stage 4: Deep Ocean** (Boss Introduction)
- **Goal**: Defeat your first boss (Kraken Tentacle at 1000 points)
- **Duration**: 2.5 minutes
- **Difficulty**: Real challenge, boss mechanics
- **Reward**: 1000 points + Companion Fish unlock

**⬛ Stage 5: Abyssal Plains** (Skill Mastery)
- **Goal**: Achieve 5x combo multiplier
- **Duration**: 3 minutes
- **Difficulty**: Increased enemy density
- **Reward**: 1500 points + Extra Life unlock

**🔥 Stage 6: Volcanic Vents** (High Challenge)
- **Goal**: Collect 100 fish in dangerous volcanic waters
- **Duration**: 4 minutes
- **Difficulty**: High enemy spawns, environmental hazards
- **Reward**: 2000 points + Shield Upgrade unlock

**❄️ Stage 7: Arctic Waters** (Final Boss)
- **Goal**: Defeat the Sea Dragon (ultimate boss at 20k points)
- **Duration**: 5 minutes
- **Difficulty**: Maximum challenge
- **Reward**: 5000 points + Master Shark Skin unlock

**🏆 Stage 8: Legendary Depths** (Endless Mode)
- **Goal**: Survive endless mode for true masters
- **Duration**: Infinite
- **Difficulty**: Maximum everything
- **Reward**: 10,000 points + Legendary Status

### 🎮 Stage System Features

**📊 Clear Progress Tracking**:
- **Stage Display** - Shows current stage name and goal in HUD
- **Progress Updates** - Real-time tracking of stage objectives
- **Visual Feedback** - Background colors change for each environment
- **Goal Indicators** - Always know what you're working toward

**⚖️ Balanced Difficulty Curve**:
- **Gentle Start** - Stage 1 has only 20% enemy spawns vs 100% in old system
- **Progressive Challenge** - Each stage increases difficulty logically
- **Power-up Balance** - Early stages have 80% power-up frequency vs 15% in late stages
- **Meaningful Goals** - Each stage has a specific, achievable objective

**🏆 Reward System**:
- **Points Bonus** - Substantial point rewards for completing stages
- **Feature Unlocks** - New upgrades and abilities unlock as you progress
- **Cosmetic Rewards** - Special shark skins for major achievements
- **Progression Motivation** - Always something new to work toward

### 🎯 Stage Goals Variety

**Collection Goals**: "Collect 20 fish" - Learn basic mechanics
**Score Goals**: "Reach 500 points" - Master point-earning strategies
**Survival Goals**: "Survive for 2 minutes" - Test endurance skills
**Boss Goals**: "Defeat Kraken Tentacle" - Epic boss encounters
**Skill Goals**: "Achieve 5x combo" - Master advanced techniques

### 🌊 Environmental Progression

Each stage has distinct visual themes:
- **Shallow Waters** - Bright blue, welcoming
- **Coral Gardens** - Orange coral environments
- **Kelp Forest** - Green underwater forests
- **Deep Ocean** - Dark blue mysterious depths
- **Abyssal Plains** - Almost black ocean floor
- **Volcanic Vents** - Red dangerous underwater volcanoes
- **Arctic Waters** - Light blue icy polar seas
- **Legendary Depths** - Purple mystical final realm

### 💡 Pro Tips for Stage Progression

1. **Focus on Stage Goals** - Don't just survive, complete the specific objective
2. **Use Early Stages to Practice** - Master controls in the safer early stages
3. **Save Upgrades** - Spend points on upgrades that help with upcoming stage goals
4. **Learn Boss Patterns** - Boss stages require strategy, not just survival
5. **Master Combos Early** - Stage 5 requires 5x combo, so practice in earlier stages

## 🎯 Future Enhancements

### Planned Features
- AI vs Player race mode
- Daily challenge stages
- Seasonal stage variants
- Multiplayer stage racing

### Technical Improvements
- Performance optimization for mobile
- Cloud save support
- Social media integration
- Procedural content generation

## 🐛 Known Issues & Solutions

### Fixed Issues
1. **Fish Not Disappearing** - ✅ Fixed: Fish now vanish immediately when eaten
2. **No Eating Animation** - ✅ Fixed: Shark shows attack animation when consuming fish
3. **Being Pulled Backward** - ✅ Fixed: Added Forward Boost power-up for propulsion

### Common Problems
1. **"Drifting Backwards"** - Caused by water currents or whirlpools (use Forward Boost!)
2. **"Red Flashing"** - Enemy warnings or damage indicators  
3. **"Sudden Death"** - Environmental hazards or off-screen collision

### Tips for New Players
- Start by focusing on collecting fish, not high scores
- Learn one enemy type at a time
- Use the pause menu to take breaks
- Upgrade health first for more forgiving gameplay
- Practice maintaining altitude in the middle of the screen

## 📝 Credits

- **Original Game**: SnackyShark base game
- **AI Enhancements**: Claude AI Assistant
- **Assets**: Kenney Fish Pack, custom sprites
- **Engine**: Godot 4.4

---

*Last Updated: Current Session*
*Version: 2.0 - Full AI Enhancement Update*