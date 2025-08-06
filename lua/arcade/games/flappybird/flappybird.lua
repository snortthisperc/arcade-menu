-- Flappy Bird Game Implementation

local FlappyBirdGame = {}
setmetatable(FlappyBirdGame, {__index = ArcadeGames.GameBase})

function FlappyBirdGame:New()
    local game = ArcadeGames.GameBase:New(self, "flappybird", "Flappy Bird")
    setmetatable(game, {__index = self})
    
    -- Load materials from uploaded images
    game.materials = {
        bird = Material("arcade/flappybird/bird"),
        pipe = Material("arcade/flappybird/pipe"),
        background = Material("arcade/flappybird/background")
    }
    
    -- Game specific properties
    game.bird = {
        x = 100,                -- Bird's horizontal position
        y = 300,                -- Bird's vertical position
        velocity = 0,           -- Current vertical velocity
        size = 40,              -- Bird sprite size
        rotation = 0,           -- Current rotation angle
        flapStrength = 0,       -- Visual flap animation strength
        flapTime = 0            -- Time tracking for flap animation
    }
    
    -- Game physics settings
    game.gravity = 1200         -- Gravity strength
    game.jumpForce = -400       -- Jump/flap force
    game.terminalVelocity = 600 -- Maximum falling speed
    
    -- Pipe settings
    game.pipes = {}             -- Array to store pipe objects
    game.pipeSpeed = 180        -- Horizontal pipe movement speed
    game.pipeGap = 170          -- Vertical gap between pipes
    game.pipeWidth = 80         -- Width of pipe sprites
    game.pipeSpacing = 300      -- Horizontal distance between pipe sets
    game.nextPipeX = 500        -- X position for next pipe spawn
    game.minPipeHeight = 80     -- Minimum height for pipe placement
    
    -- Background settings
    game.bgScroll = 0           -- Background scroll position
    game.bgScrollSpeed = 30     -- Background scroll speed
    game.groundHeight = 80      -- Height of ground area
    game.groundScroll = 0       -- Ground scroll position
    
    -- Game difficulty settings
    game.difficultyTimer = 0    -- Time tracker for difficulty increases
    game.difficultyInterval = 10 -- Seconds between difficulty increases
    game.maxDifficulty = 5      -- Maximum difficulty level
    game.currentDifficulty = 1  -- Current difficulty level
    
    -- Sound effects (if you add them later)
    game.sounds = {
        flap = nil,             -- Jump/flap sound
        score = nil,            -- Point scoring sound
        hit = nil               -- Collision sound
    }
    
    -- Game state
    game.gameStarted = false    -- Whether actual gameplay has started
    game.tutorialMode = true    -- Show tutorial on first load
    game.deathAnimation = false -- Death animation playing
    game.deathTimer = 0         -- Time tracking for death animation
    
    return game
end

function FlappyBirdGame:OnStart()
    self.bird.y = 300
    self.bird.velocity = 0
    self.pipes = {}
    self.nextPipeX = 400
end

function FlappyBirdGame:OnThink(deltaTime)
    -- Update bird physics
    self.bird.velocity = self.bird.velocity + self.gravity * deltaTime
    self.bird.y = self.bird.y + self.bird.velocity * deltaTime
    
    -- Check ground/ceiling collision
    if self.bird.y > self.gameHeight - self.bird.size or self.bird.y < self.bird.size then
        self:Stop()
        return
    end
    
    -- Spawn pipes
    if self.nextPipeX <= self.gameWidth then
        local gapY = math.random(100, self.gameHeight - 200)
        table.insert(self.pipes, {
            x = self.nextPipeX,
            gapY = gapY,
            passed = false
        })
        self.nextPipeX = self.nextPipeX + 300
    end
    
    -- Update pipes
    for i = #self.pipes, 1, -1 do
        local pipe = self.pipes[i]
        pipe.x = pipe.x - self.pipeSpeed * deltaTime
        
        -- Check if bird passed pipe
        if not pipe.passed and pipe.x + self.pipeWidth < self.bird.x then
            pipe.passed = true
            self.score = self.score + 1
        end
        
        -- Remove off-screen pipes
        if pipe.x + self.pipeWidth < 0 then
            table.remove(self.pipes, i)
        end
        
        -- Check collision
        if self:CheckPipeCollision(pipe) then
            self:Stop()
            return
        end
    end
    
    -- Reset pipe spawning when needed
    if #self.pipes == 0 or self.pipes[#self.pipes].x < self.gameWidth - 300 then
        self.nextPipeX = math.max(self.nextPipeX, self.gameWidth)
    end
end

function FlappyBirdGame:CheckPipeCollision(pipe)
    local birdLeft = self.bird.x - self.bird.size/2
    local birdRight = self.bird.x + self.bird.size/2
    local birdTop = self.bird.y - self.bird.size/2
    local birdBottom = self.bird.y + self.bird.size/2
    
    local pipeLeft = pipe.x
    local pipeRight = pipe.x + self.pipeWidth
    
    -- Check if bird is horizontally aligned with pipe
    if birdRight > pipeLeft and birdLeft < pipeRight then
        -- Check if bird is in the gap
        if birdTop < pipe.gapY or birdBottom > pipe.gapY + self.pipeGap then
            return true
        end
    end
    
    return false
end

function FlappyBirdGame:OnPaint(w, h)
    -- Draw background with your background.png
    surface.SetMaterial(self.materials.background)
    surface.SetDrawColor(255, 255, 255, 255)
    
    -- Calculate aspect ratio to maintain the background's appearance
    local bgAspect = 1.5 -- Adjust based on your image's aspect ratio
    local bgHeight = h
    local bgWidth = bgHeight * bgAspect
    
    -- Draw background, potentially tiled if needed
    surface.DrawTexturedRect(0, 0, w, h)
    
    -- Draw pipes with your pipe.png
    surface.SetMaterial(self.materials.pipe)
    surface.SetDrawColor(255, 255, 255, 255)
    for _, pipe in ipairs(self.pipes) do
        -- Top pipe (flipped)
        surface.DrawTexturedRectUV(
            pipe.x, 0, 
            self.pipeWidth, pipe.gapY,
            0, 1, 1, 0 -- Flip UV coordinates
        )
        
        -- Bottom pipe
        surface.DrawTexturedRect(
            pipe.x, 
            pipe.gapY + self.pipeGap, 
            self.pipeWidth, 
            h - (pipe.gapY + self.pipeGap)
        )
    }
    
    -- Draw bird with your bird.png
    surface.SetMaterial(self.materials.bird)
    surface.SetDrawColor(255, 255, 255, 255)
    
    -- Calculate bird rotation based on velocity
    self.bird.rotation = math.Clamp(self.bird.velocity * 0.1, -30, 30)
    
    -- Save the current render state
    local mat = Matrix()
    mat:Translate(Vector(self.bird.x, self.bird.y, 0))
    mat:Rotate(Angle(0, 0, self.bird.rotation))
    mat:Translate(Vector(-self.bird.size/2, -self.bird.size/2, 0))
    
    cam.PushModelMatrix(mat)
    surface.DrawTexturedRect(0, 0, self.bird.size, self.bird.size)
    cam.PopModelMatrix()
end

function FlappyBirdGame:OnKeyPress(key)
    if key == KEY_SPACE or key == KEY_W or key == KEY_UP then
        self.bird.velocity = self.jumpForce
    end
end

function FlappyBirdGame:OnMousePress(mouseCode, x, y)
    if mouseCode == MOUSE_LEFT then
        self.bird.velocity = self.jumpForce
    end
end

-- Register the game
local flappyBirdGame = FlappyBirdGame:New()
ArcadeGames.Manager:RegisterGame(flappyBirdGame)