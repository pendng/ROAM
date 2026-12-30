# ROAM / FIELD

Roblox urban exploration and photography game. This source snapshot mirrors the 27 Luau scripts in Studio place `116691131614715`, version 134.

## Where to start

1. [PhoneControllerV2](src/StarterPack/RoamPhone/PhoneControllerV2.client.luau#L964) opens the full-screen viewfinder. Tap Ctrl to interact with the phone and tap it again to look around. F switches between World and Selfie. G opens Gallery. The shutter, Q and gamepad X use [PhoneControllerV2](src/StarterPack/RoamPhone/PhoneControllerV2.client.luau#L880). The camera hides the ROAM interface for a full frame before capturing the image and restores the previous visibility afterward.
2. [RoamWorldServer](src/ServerScriptService/RoamWorldServer.server.luau#L832) validates framing and capture requests. The gallery handler checks drafts before publishing and awards first-post rewards.
3. [RoamSceneCapture](src/ServerScriptService/RoamSceneCapture.luau#L35) samples visible surfaces and nearby details at shutter time. Saved scenes keep lens angle and aspect ratio, with defaults for older photos. [RoamPostArchive](src/ServerScriptService/RoamPostArchive.luau) handles posts, pagination and deletion.

## Photo storage and performance

The local camera keeps up to six recent screenshot references matched to server-approved shots. Save Original opens the Roblox Captures prompt for an available draft image. Temporary image IDs stay on that device. Other players and later sessions use a bounded 3D reconstruction, so lighting, distant scenery and moving subjects can differ.

The live camera has no second scene to render. Pedestrians spawn in batches and the apartment light updates only while inside. Small decorative shadow changes are stored in the Studio place.

## Runtime relationships

Solid arrows show module imports. Dotted arrows represent client requests via Roblox remotes. The diagram is a selected source reading guide. It omits engine objects and event subscriptions outside these flows.

```mermaid
flowchart LR
    PhoneControllerV2 -. PhoneAction and Gallery .-> RoamWorldServer
    PhoneControllerV2 -. GetPosts and DeletePost .-> RoamPostArchive
    RoamWorldServer --> RoamPostArchive
    RoamWorldServer --> RoamSceneCapture
    RoamWorldServer --> RoamAvatarSnapshot
    RoamWorldServer --> RoamFieldNotes
    RoamWorldServer --> RoamPedestrianRoutes
    RoamWorldServer --> RoamClockSettings
    RoamDaylight --> RoamClockSettings
    PhoneControllerV2 --> RoamAvatarSnapshot
    PhoneControllerV2 --> RoamFieldNotes
    PhoneControllerV2 --> RoamPedestrianRig
    RoamPedestrians --> RoamPedestrianRoutes
    RoamPedestrians --> RoamPedestrianRig
    RoamPedestrianRoutes --> RoamStreetMotion
    RoamPedestrianRig --> RoamStreetMotion
```

## Source layout

| Path | Responsibility |
| --- | --- |
| [ServerScriptService](src/ServerScriptService) | Player state, progression, remote handlers, sprint, interaction stations, phone grip and archive |
| [ReplicatedStorage](src/ReplicatedStorage) | Shared clock, field notes, avatar capture and pedestrian modules |
| [StarterPack/RoamPhone](src/StarterPack/RoamPhone) | Phone UI and camera tool |
| [StarterPlayerScripts](src/StarterPlayer/StarterPlayerScripts) | GPS, pedestrians, ambience, lighting, status and player controls |
| [legacy](legacy) | Two scripts disabled in Studio. Keep them disabled when importing. |

[studio-scripts.json](studio-scripts.json) records each original instance path, script type, enabled state where applicable, byte length and repository location. Filenames use Roblox Luau conventions. The exported scripts match Studio Edit.

Studio holds the world geometry, UI and tool instances, attributes, assets and other non-script dependencies. This export is for code navigation and review. Running the game still requires the original place. Player records and development snapshots are excluded.
