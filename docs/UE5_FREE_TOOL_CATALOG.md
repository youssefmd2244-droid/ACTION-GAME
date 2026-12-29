# Free UE5 tools and project integrations

This catalogue separates tools that can be prepared for Cairo Shadows from sample
projects that are useful references but should not be copied wholesale. The current
project descriptor does not pin an Unreal minor version, so the RoadForge installer
checks the actual runner's Engine/Build/Build.version before changing project settings.

## Integrated conditionally: RoadForge

- Source: https://github.com/YuuhenR/roadforge-osm-ue5-procedural-city
- License: MIT (the upstream LICENSE is copied alongside the plugin).
- Pinned source revision: `781cb046483cc1887e80085aacf0fb2951f4746d`.
- Validated upstream target: Unreal Engine 5.7.0; the upstream README specifies a
  Windows development environment.
- Function: C++ procedural roads, sidewalks, lane markings, curbs, bridges,
  simple building massing, street lamps, and OSM/Overpass import.
- Cairo Shadows integration: the Windows UE build workflow calls
  `tools/prepare_roadforge.py`. It installs and enables the plugin only when
  the detected engine is exactly UE 5.7. Other engine versions are left
  unchanged. The Linux Android workflow does not enable this Windows-editor
  tool.
- Limits: the buildings are simple extrusions, not final architectural assets.
  OSM generation requires an editor action and map data/network access; this
  automation does not fetch OSM data or claim a generated Cairo level.
- Attribution: OpenStreetMap data is ODbL; retain required attribution and
  review ODbL obligations before distributing derived map data.

## Official reference project: City Sample PCG

- Documentation: https://dev.epicgames.com/documentation/unreal-engine/city-sample-pcg-for-unreal-engine
- Download: https://www.fab.com/listings/4898e707-7855-404b-af0e-a505ee690e68
- Availability: Epic lists the sample as free.
- Engine generation: the updated PCG sample is for UE 5.8 and includes
  procedural roads, sidewalks, buildings, vegetation, and multiple PCG graphs.
- Why it is not copied into this project: it is a substantial sample project
  with engine-version and content dependencies. It is a reference for a later
  UE 5.8 migration, not a drop-in plugin for an engine version that has not
  been identified. The PCG demo also does not include the original mass traffic
  and pedestrian simulation.

## Editor-only candidate: Seele Scatter Regions

- Source: https://github.com/SeeleAI/seele-scatter-regions
- License: MIT.
- Validated packages: UE 5.5 and UE 5.8, Windows/Win64.
- Function: seeded generation of villages, farms, and cemeteries from project
  Static Mesh recipes.
- Why it is not enabled: version 0.1.2 generates in the Unreal Editor; its
  published compatibility matrix is Windows-only. It is not a runtime Android
  world-generation dependency and the project's UE minor version is not yet
  confirmed.

## Existing optional preview path: Awaken

Awaken receives an asset-only ZIP for browser inspection. It is not the game's
runtime and does not convert Unreal C++, maps, Blueprints, or Android packaging.

## Build boundary

A real UE5 Android APK still requires a Windows or Linux runner with a matching
Unreal Engine installation and Android SDK/NDK/JDK. The free preflight and
static CI checks do not replace that environment. No paid cloud service,
account authorization, or billing setup is performed by this integration.
