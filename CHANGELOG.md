# Changelog

Version format: `{mcreator_version}-MAJOR.MINOR.PATCH.REVISION[-TYPE]`. The patch number is incremented once per dialogue round and the revision is incremented for every changed source file.

## 2026.3-1.1.2.97

### New Content
- Added support for the official MCreator 2026.3.48716 release while keeping the development-build version entry.

### Changes
- Updated Fabric API to 0.116.18+1.21.1 and the generated workspace Gradle wrapper to 9.9.2.
- Updated the build and verification scripts to resolve MCreator 2026.3 and Gradle 9.9.2 from the workspace instead of fixed machine paths.
- Updated the trigger classification, procedure coverage and migration report to the current implementation.

### Fixes
Fixed 2 bug(s).
- The supported version list did not include the official 2026.3 build, so MCreator rejected the plugin.
- The procedure coverage document reported the event cancellation and event result blocks as unsupported even though both templates were implemented.


## 1.1.1.94-beta

### New Content
- Blocks with an enchanting power bonus greater than one now provide the full configured power. The bonus is registered in a generated `XModEnchantmentPower` table and `EnchantmentMenuMixin` adds the extra levels while the enchanting table computes its costs.

### Fixes
- Fixed plants with `generateFeature` never being placed in the world. The features initializer was only generated when the workspace contained a `feature` element; it is now a common template that is always generated, and the mod initializer always calls it, so plant features are registered through `BiomeModifications.addFeature`.
- Fixed custom creatures never spawning naturally. The generated spawn placement predicate required a raw brightness above 8 even during chunk generation, when light data is not available yet. The predicate now honours `MobSpawnType.ignoresLightRequirements(reason)` before checking the brightness, matching the vanilla animal spawn rule.

## 1.1.0.93-beta

### Changes
- Bumped the minor version to 1.1 as requested by the user.

### Fixes
- Fixed special entity boat textures still rendering as the magenta and black missing texture. The generated `ResourceLocation` pointed at `textures/entity/boat/<registryname>` without the `.png` extension, but vanilla texture locations are complete file paths and the texture manager does not append an extension. The renderer now uses `textures/entity/boat/<registryname>.png` and `textures/entity/chest_boat/<registryname>.png`.

## 1.0.8.92-beta

### Fixes
- Fixed special entity boats ignoring the uploaded entity texture. The previous renderer wrapped the vanilla `BoatRenderer`, but that renderer keeps the hull texture in a map keyed by `Boat.Type` and reads it in `render`, so overriding `getTextureLocation` had no effect. The generated renderer now draws the vanilla `BoatModel`, `ChestBoatModel`, `RaftModel` or `ChestRaftModel` directly with the uploaded texture, including the vanilla hull transform, damage tilt, bubble angle and water patch.
- Fixed the special entity texture path: MCreator copies the uploaded entity texture to `textures/entity/boat/<registryname>.png` or `textures/entity/chest_boat/<registryname>.png`, and the renderer now uses that path.

## 1.0.8.91-beta

### Fixes
- Fixed a compile failure in workspaces that contain a special entity but no item extension with a dispense behaviour: the mod initializer called the generated `DispenseBehaviors` loader while the initializer class was only generated through the item extension definition. The dispense behaviour initializer is now a common template and is always generated.

## 1.0.8.90-beta

### New Content
- Added the special entity (boat) element. It generates a boat entity that reuses the vanilla boat or raft model, a renderer with the uploaded entity texture, an item that places the boat with the vanilla placement rules, and a dispense behaviour. Boat and chest boat presets are supported; raft presets select the vanilla raft model through `Boat.Type.BAMBOO`.
- The item tag `minecraft:boats` or `minecraft:chest_boats` is generated for the boat item.

### Changes
- `FEATURE-PARITY.md` now records full element parity with the Fabric 26.3 generator and documents the special entity implementation.
- The migration report no longer lists boats as unsupported and instead records the limits of the vanilla boat model approach.

### Fixes
- None.

## 1.0.7.89-beta

### New Content
- Added the key bind element: client key mappings with keyboard and mouse support, a client to server payload for press and release events, and generated procedure hooks for both actions. The mod initializers load the client and server key bind registries only when the workspace contains a key bind.
- Added natural mob spawning for living entities. Custom mobs now register their spawn entry through `BiomeModifications.addSpawn` with the configured spawn group, spawn weight, group sizes, restriction biomes and spawning condition.
- Added the `FEATURE-PARITY.md` report that compares this generator with the Fabric 26.3 generator and groups the remaining gaps into three implementation tiers.
- The enchanting power block field now adds the block to the `minecraft:enchantment_power_provider` block tag.

### Changes
- Plant generation biome restrictions now accept biome tags as well as biome keys, matching the feature element.
- Key binds in the changelog and the migration report are documented as the new element type, and the added limitations are recorded there.

### Fixes
- Fixed a compile failure for plants with restricted biomes: the plant template used `BiomeSelectors.byKeys`, which does not exist in the Fabric biome API, and now uses `includeByKey` or `tag`.
- Fixed the enchanting power block field being silently ignored.
- Fixed the plant biome selector not supporting biome tags.

## 1.0.6.88-beta

### Changes
- Documentation is desensitized: no changelog or migration report entry names a private local workspace, a machine path or a personal folder. Validation entries only refer to a test workspace.
- The migration report now describes the portable Gradle wrapper and the repository layout without machine specific paths.
- The delivery specification document uses placeholders (`<项目根目录>`, `<用户主目录>`) instead of machine specific absolute paths.

### Fixes
- None.

## 1.0.5.86-beta

### Changes
- Generated workspaces now use the standard portable Gradle distribution URL (`https://services.gradle.org/distributions/gradle-9.8.0-bin.zip`) instead of a local absolute path. Offline development should pre-seed the Gradle wrapper cache instead of editing generated workspace files.
- The repository Gradle cache contains a pre-seeded wrapper distribution for the standard URL, so wrapper based builds can run offline from this repository.

### Fixes
- None.
## 1.0.4.85-beta

### Changes
- The generated workspace Gradle wrapper file now marks its hardcoded local distribution path as non-portable and documents how to restore the standard Gradle distribution URL. This only affects plugin development workspaces, not generated mod workspaces.

### Fixes
- None.
## 1.0.3.84-beta

### New Content
- Tools that stay in the crafting grid when crafting are generated again: the item points its vanilla crafting remainder at itself through a small generated accessor interface and a mixin that allows writing the final remainder field.

### Changes
- The damage on crafting checkbox is hidden for tools, because Fabric 1.21.1 makes the crafting remainder component based and the damage variant is not implemented; the migration report documents the limitation.

### Fixes
- None.
## 1.0.2.83-beta

### Fixes
- Variables classes now always generate `loadClient()`, so a workspace that only uses player scoped variables no longer fails to compile the client initializer. The sync payload is registered whenever world, map or player scopes exist, because player variables use the same sync message.
- Custom particles are mapped without the loader accessor, so spawning a custom particle resolves to the particle type constant itself.
- Tools no longer generate the crafting remainder overrides: 1.21.1 makes the crafting remainder component based and `getCraftingRemainingItem()` final, so "stay in grid when crafting" and "damage on crafting" are not generated and are documented as a limitation.
- The template checker now also rejects loader accessor calls on particle types.

## 1.0.1-beta

### Fixes
- Opening a GUI from a procedure, an item or a living entity now uses the vanilla single argument `openMenu(MenuProvider)` call. The loader specific two argument variant and the extra screen closing method were removed, because they failed to compile on Fabric.
- GUI tick procedures now run from the server tick event and iterate the online players instead of using a loader specific player tick event.
- A zero usage count on a tool no longer generates a loader specific component modification; the item is already created without a durability component and is therefore unbreakable.

## 1.0.0-beta

### New Content

#### Generator
- Pure Fabric generator for Minecraft 1.21.1 with Fabric Loader and Fabric API, built for the Java toolchain of the target MCreator release.
- Base templates: mod initializer, client initializer, access widener, mixin configuration and a shared trigger bus.
- Inherits the datapack templates and reuses the loader independent templates of the NeoForge generator.

#### Elements
- Block, item, tool, armor, tab, command, GUI, overlay, particle, potion, potion effect, game rule, attribute, achievement, advancement trim, banner pattern, damage type, enchantment, function, loot table, painting, structure, dimension, biome, feature and item extension.
- Living entity and projectile entity support including attributes, renderers and spawn eggs.
- Plant elements with growth, bonemeal, world generation, tints, render layers and plant block entities.
- Fluid elements with source and flowing fluids, liquid block, bucket item and client fluid rendering.
- Villager professions (point of interest and job site tag) and villager trades for villagers and the wandering trader.
- Recipes: crafting, smelting, blasting, smoking, campfire cooking, stone cutting, smithing and brewing (potion to potion mixes).

#### Procedures and Variables
- Procedure block coverage against the complete NeoForge 1.21.1 baseline. Blocks that cannot exist on Fabric emit an explicit marker and a neutral value instead of silently failing.
- Global variables (session, world and map scopes) with saved data persistence and client synchronisation.
- Player scoped variables through a Fabric data attachment.

#### Commands and Tags
- Fabric command argument templates using the build context argument, the source level getter and the Fabric fake player.
- Tags use `TagKey.create` with the vanilla registries.

#### Triggers
- 62 of 65 triggers generated through Fabric events, mixins and the cancellable trigger bus.
- Cancellable events: crop growth, sapling growth, dimension travel, critical hit, block break, block place, item pickup and related triggers.
- The remaining three triggers (`entity_grief`, `block_multiplace`, `village_siege`) are explicitly unsupported and documented in `MIGRATION-REPORT.md`.

### Changes
- All NeoForge specific code was replaced with Fabric equivalents; the migration report lists architecture decisions, verified behaviour and known limitations.

### Fixes
- Initial release, no fixes yet.
