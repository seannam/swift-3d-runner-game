# Space Runner

> **Status:** This app builds and runs, but it is not stable. It is not production quality and may crash or behave unexpectedly during gameplay. Expect to restart the app frequently.

A 3D infinite runner game for iOS built entirely with Swift, SceneKit, and SwiftUI. All 3D models, textures, sound effects, and music are generated programmatically -- no external asset files required.

## Gameplay

You play as an astronaut sprinting through a futuristic neon corridor. Swipe to dodge obstacles, collect coins and gems, and survive as long as possible while the speed ramps up.

- 3 lanes with swipe-to-change controls
- Jump over barriers and gaps, slide under low bars
- Collect coins, gems, and power-ups (magnet, shield, double score, speed boost)
- Laser gates that toggle on/off and moving patrol obstacles
- Difficulty increases over distance across 4 tiers

## Tech Stack

- **SceneKit** for 3D rendering, wrapped in SwiftUI via `UIViewRepresentable`
- **SwiftUI** overlays for all menus, HUD, and shop UI
- **@Observable** (iOS 17+) for reactive state management
- **AVAudioEngine** with PCM buffer synthesis for all audio
- **CoreHaptics** for tactile feedback
- **StoreKit 2** for in-app purchases
- **GameKit** for Game Center leaderboards and achievements
- **Google AdMob** (stubbed -- compiles without the SDK)

## Architecture

The world scrolls toward a stationary player to avoid floating-point precision issues. Corridors are built from reusable 50-unit chunks selected from a template library, with object pools for obstacles and collectibles to minimize runtime allocation.

```
SpaceRunner/
  App/            -- Entry point, AppDelegate
  Assets/
    Audio/        -- AudioEngine, SoundSynthesizer, MusicGenerator
    ProceduralAssets/ -- CharacterBuilder, EnvironmentBuilder, ObstacleBuilder, etc.
  Core/
    Engine/       -- GameEngine, GameState, GameConfig, DifficultyManager
    Player/       -- InputHandler, PlayerController, PlayerAnimator
    World/        -- WorldGenerator, Chunk, ChunkTemplate, LaneDefinition
    Obstacles/    -- ObstacleTypes, ObstaclePool, LaserGate, MovingObstacle
    Collectibles/ -- CollectibleTypes, CollectiblePool, PowerUpManager
    Physics/      -- PhysicsCategories, CollisionHandler
    Scene/        -- GameScene, SceneCoordinator, CameraController
  Services/
    Ads/          -- AdMob integration (stubbed)
    IAP/          -- StoreKit 2 products and purchases
    GameCenter/   -- Leaderboards, achievements
    Persistence/  -- PlayerProfile, SettingsStore, DailyRewardTracker
  UI/
    Screens/      -- MainMenu, Gameplay, GameOver, Shop, Settings, DailyReward
    Components/   -- HUD, CountdownOverlay, CurrencyDisplay, PowerUpIndicator
    Navigation/   -- AppRouter, RootView
  Utilities/      -- Constants, Logger, Extensions, HapticsManager
```

## Requirements

- iOS 17.0+
- Xcode 15+
- No external dependencies required (AdMob SDK is stubbed)

## Building

```bash
xcodebuild build -project SpaceRunner.xcodeproj -scheme SpaceRunner \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

Or open `SpaceRunner.xcodeproj` in Xcode and run on a simulator.
