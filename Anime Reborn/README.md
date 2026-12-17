# Anime Reborn — AR Unified Suite v3.0

Unified Luau script suite for **Anime Reborn** (`PlaceId 17046374415` Lobby / `87213590469285` Match), compiled with `--!optimize 2`, `cloneref` service isolation, `Thread Identity 2` module safety, **Midnight Slate** draggable UI (`_AR_PROTECTED_GUI`), widget pooling, and zero-leak cleanup.

---

## Scripts & Raw `loadstring` URLs

### 1. Farming & Raid / Event Automation

| Script | Description | Cleanup / Hotkeys |
| :--- | :--- | :--- |
| **`AnimeRebornSmart.lua`** | Culling Games (`Hard 35W` / `Extreme 100W`) Turbo Auto-Farm + Ghost-Shell FPS Boost + PoloskaHub Webhook | `_CG_EXTREME_CLEANUP()` · `[INS]` / `[END]` |
| **`KaijuCityFarm.lua`** | Kaiju City (Beast Trials) `175/175` Daily Beast Rerolls (`125 NM + 50 NR`) Merged-Trunk Killbox + 4h Gold Shop | `_KAIJU_CITY_FARM_CLEANUP()` · `[INS]` / `[END]` |
| **`AntPortalT6.lua`** | Ruined Ant Cave Tier 6 Portal Looper & Tier 7 / Shiny Beru Hunter (100% In-Game Macro Compatible) | `_ANT_PORTAL_T6_CLEANUP()` · `[INS]` / `[END]` |

```lua
-- Culling Games (Hard 35W / Extreme 100W)
getgenv().webhook = "https://discord.com/api/webhooks/..."
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/AnimeRebornSmart.lua"))()
```

```lua
-- Kaiju City (Beast Trials 175/175 Daily Rerolls)
getgenv().webhook = "https://discord.com/api/webhooks/..."
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/KaijuCityFarm.lua"))()
```

```lua
-- Ruined Ant Cave Tier 6 Portal Looper
getgenv().webhook = "https://discord.com/api/webhooks/..."
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/AntPortalT6.lua"))()
```

---

### 2. Reroll & Save-Lock Automation

| Script | Description | Cleanup / Hotkeys |
| :--- | :--- | :--- |
| **`TraitRollback.lua`** | Instant `<20ms` Pooled Trait Auto-Roll + UTF-8 Save-Lock Rollback + Auto Server-Hop | `_AR_TRAIT_ROLLBACK_CLEANUP()` · `[INS]` `[F6]` `[F7]` `[F8]` `[END]` |
| **`JJKOpener.lua`** | JJK Banner (`50x`) + JJK Capsule (`50x`) Turbo Opener + Smart Auto-Sell & Pity Tracker | `_JJK_OPENER_CLEANUP()` · `[INS]` / `[END]` |
| **`JJKOpenerRollback.lua`** | JJK Shiny Yuta / Geto Hunter + UTF-8 Save-Lock + Auto MegaLuck & Shiny Potion Craft/Drink | `_JJK_ROLLBACK_CLEANUP()` · `[INS]` `[F6]` `[F7]` `[F8]` `[END]` |
| **`JJKUgphoneShinyYuta.lua`** | Headless UGPhone Twink Shiny Yuta Hunter + Same-Server Rollback + Lobby Ultra-FPS Purge | `_JJK_UG_CLEANUP()` · `[F6]` `[F7]` `[F8]` `[F9]` `[END]` |

```lua
-- Trait Auto-Roll + Rollback
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/TraitRollback.lua"))()
```

```lua
-- JJK Banner & Capsule Opener (No Rollback)
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/JJKOpener.lua"))()
```

```lua
-- JJK Shiny Hunter + Rollback
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/JJKOpenerRollback.lua"))()
```

```lua
-- UGPhone Headless Shiny Yuta Hunter + Lobby Ultra-FPS
getgenv().webhook = "https://discord.com/api/webhooks/..."
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/JJKUgphoneShinyYuta.lua"))()
```

---

### 3. FPS & Memory Optimization

| Script | Description | Cleanup / Hotkeys |
| :--- | :--- | :--- |
| **`FpsBoost.lua`** | Safe Match & Lobby VFX/Particle/Aura Stripper + Match Turbo Wave-Skip (Rollback-Safe) | `_AR_FPS_BOOST_STOP()` |
| **`UltraFps.lua`** | Match Ghost-Shell Enemy & Unit Stripper + 3D Render Toggle | `_AR_ULTRA_FPS_STOP()` · `[F8]` 3D · `[END]` |
| **`LobbyRerollUltraFps.lua`** | Extreme Lobby Reroll RAM/CPU Purge (`AssetWarmupOff` + Unused GUI/3D Purge, Rollback-Safe) | `_AR_LOBBY_ULTRA_FPS_STOP()` · `[F9]` 3D · `[END]` |

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/FpsBoost.lua"))()
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/UltraFps.lua"))()
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/LobbyRerollUltraFps.lua"))()
```

---

### 4. HUD Tools & Diagnostics

| Script | Description | Cleanup / Hotkeys |
| :--- | :--- | :--- |
| **`TraitPityGui.lua`** | Live Pooled Unit & Beast Trait Pity Progress Bar HUD (`0` instance churn) | `_AR_PITY_GUI_STOP()` · `[INS]` / `[END]` |
| **`RerollStats.lua`** | Full Reroll Pity, Currencies, Save-Lock Integrity & Shiny Inventory Audit HUD | `_AR_STATS_CLOSE()` · `[INS]` / `[END]` |

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/TraitPityGui.lua"))()
loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/RerollStats.lua"))()
```
