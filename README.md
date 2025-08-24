# Snacky Shark - Setup Instructions

## Project Overview
Snacky Shark is a 2D endless runner mobile game built with Godot Engine 4.2+. The player controls a shark swimming through underwater obstacles with simple tap controls.

## Setup Instructions

### Prerequisites
- Godot Engine 4.2 or newer
- Basic familiarity with the Godot editor

### Getting Started

1. **Open the Project**
   - Launch Godot Engine
   - Click "Import" and select the `project.godot` file in the SnackyShark directory
   - The project will load with the correct settings

2. **Project Structure**
   ```
   SnackyShark/
   ├── project.godot     # Main project configuration
   ├── Game.tscn         # Main game scene
   └── Game.gd          # Main game script
   ```

3. **Run the Game**
   - Press F5 or click the "Play" button
   - Select `Game.tscn` as the main scene when prompted
   - The game window will open in portrait mode (480x854) with ocean blue background

### Current Features
- ✅ Mobile portrait display configuration (480x854 resolution)
- ✅ Ocean blue background color (#49C1E9)
- ✅ Basic game loop structure
- ✅ ESC key exit functionality
- ✅ Main game scene setup

### Project Settings Summary
- **Display**: Portrait orientation, 480x854 resolution
- **Rendering**: Mobile renderer optimized for performance
- **Window**: Fixed size, non-resizable
- **Main Scene**: Game.tscn

### Controls
- **ESC**: Exit the game

The foundation is now ready for adding the shark character, physics, and gameplay mechanics!