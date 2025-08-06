-- Arcade Games Addon Initialization
if SERVER then return end

-- Create global namespace
ArcadeGames = ArcadeGames or {}
ArcadeGames.Games = {}
ArcadeGames.ActiveGame = nil
ArcadeGames.UI = nil

-- Load core files directly
print("[Arcade Games] Loading core files directly...")

local function LoadFileDirectly(filePath)
    local content = file.Read("addons/arcade_games/lua/" .. filePath, "GAME")
    if content then
        print("[Arcade Games] Successfully loaded: " .. filePath)
        RunString(content, filePath)
        return true
    else
        print("[Arcade Games] Failed to load: " .. filePath)
        return false
    end
end

LoadFileDirectly("arcade/core/game_base.lua")
LoadFileDirectly("arcade/core/ui_manager.lua")
LoadFileDirectly("arcade/core/arcade_manager.lua")

-- Console command to open arcade
concommand.Add("arcade_open", function()
    if ArcadeGames and ArcadeGames.Manager then
        ArcadeGames.Manager:OpenMenu()
    else
        print("[Arcade Games] Error: Manager not initialized")
    end
end)

print("[Arcade Games] Loaded successfully! Use 'arcade_open' to play.")

--[[


Features Implemented
Modular Game System: Easy to add new games by extending the GameBase class
Performance Optimized: Games only run when active, proper cleanup
Persistent High Scores: Saves high scores to data files
Responsive Controls: Supports both keyboard and mouse input
Scalable UI: Games scale to fit the display panel
Pause/Resume Functionality: All games support pausing
Professional UI: Clean, organized interface with game selection

garrysmod/addons/arcade_games/
├── lua/
│   ├── autorun/
│   │   └── arcade_init.lua
│   ├── arcade/
│   │   ├── core/
│   │   │   ├── arcade_manager.lua
│   │   │   ├── game_base.lua
│   │   │   └── ui_manager.lua
│   │   └── games/
│   │       ├── pacman/
│   │       │   └── pacman.lua
│   │       ├── flappybird/
│   │       │   └── flappybird.lua
│   │       └── templerun/
│   │           └── templerun.lua
├── materials/
│   └── arcade/
│       ├── pacman/
│       │   ├── pacman.png
│       │   ├── ghost.png
│       │   ├── pellet.png
│       │   └── wall.png
│       ├── flappybird/
│       │   ├── bird.png
│       │   ├── pipe.png
│       │   └── background.png
│       └── templerun/
│           ├── runner.png
│           ├── obstacle.png
│           └── ground.png
└── addon.json


]]