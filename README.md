# ROAM / FIELD

Roblox urban exploration and photography game. This source snapshot mirrors the 27 Luau scripts in Studio place `116691131614715`, version 126.

## Where to start

1. Follow [PhoneControllerV2](src/StarterPack/RoamPhone/PhoneControllerV2.client.luau#L853) from `cameraPage` to the shutter callbacks. The desktop shortcut enters through [captureNow](src/StarterPack/RoamPhone/PhoneControllerV2.client.luau#L1344).
2. Open [RoamWorldServer](src/ServerScriptService/RoamWorldServer.server.luau#L811) at the phone action handler. Follow a shot into `addDraft`, then read [Gallery.OnServerInvoke](src/ServerScriptService/RoamWorldServer.server.luau#L710) to see the checks before publishing and the first-post reward logic.
3. Inspect [RoamPostArchive](src/ServerScriptService/RoamPostArchive.luau#L27) for `Archive.Append`, feed pagination and deletion. [RoamSceneCapture](src/ServerScriptService/RoamSceneCapture.luau#L34) builds the scene data used in a photo.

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

[studio-scripts.json](studio-scripts.json) records each original instance path, script type, enabled state where applicable, byte length and repository location. Filenames use Roblox Luau conventions. The original game code is unchanged.

Studio holds the world geometry, UI and tool instances, attributes, assets and other non-script dependencies. This export is for code navigation and review. Running the game still requires the original place. Player records and development snapshots are excluded.
