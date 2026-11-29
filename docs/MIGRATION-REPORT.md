# Migration Report - Fabric 1.21.1 Generator

## Scope

`generator-fabric-1.21.1` is a data-only MCreator generator derived from the NeoForge 1.21.1
definition set. Loader-specific NeoForge constructs are replaced with Fabric or vanilla equivalents.
This report records the current architecture, the release alignment and the known limitations.

## Release Alignment

- MCreator: 2026.3.48716 (`supportedversions` includes `202600348716`; the development sentinel
  `202600399999` is kept).
- Minecraft: 1.21.1.
- Fabric Loader: 0.20.1.
- Fabric API: 0.116.18+1.21.1.
- Workspace: Java 25, Gradle 9.9.2.
- Plugin project: Java 25, Gradle 9.9.2.
- Outputted mod: Java 21 bytecode.
- Plugin version: `2026.3-1.1.3.101`.

MCreator matches plugin support by exact `versionlong` value or by the non-snapshot `majorlong`
value. The official 2026.3 build therefore needs the explicit `202600348716` entry; the previous
EAP value alone is not compatible.

## Architecture

- The plugin project lives in `plugin-branch-2026.3/`. Generator sources are under
  `src/main/resources/fabric-1.21.1/`; `plugin.json`, `LICENSE` and `CHANGELOG.md` stay at the
  plugin root.
- The generator imports `datapack-1.21.1` and `neoforge-1.21.1`, excluding `procedures` and
  `triggers`. Every supported element gets a Fabric implementation or a documented marker comment.
- Registration uses `Registry.register` against `BuiltInRegistries`. The generated code contains no
  `DeferredRegister`, `@Mod`, `@EventBusSubscriber` or `net.neoforged` type.
- Block entity inventories use `RandomizableContainerBlockEntity` and `WorldlyContainer`. Energy,
  fluid tanks and item handler capabilities have no Fabric counterpart and remain explicit stubs.
- The workspacebase wrapper points at the public Gradle 9.9.2 distribution, so generated
  workspaces are portable. Build scripts use the local MCreator JDK and the reference Gradle
  distribution without embedding machine-specific absolute paths.

## Trigger Transport

- 62 of the 65 NeoForge triggers are generated. Direct Fabric callbacks are used where one exists;
  the remaining triggers use mixins that publish to a generated trigger bus.
- The trigger bus exposes `eventResult`; the `cancel event` and `set event result` procedure blocks
  write it. Cancellable mixins read it after listeners run.
- `entity_grief`, `block_multiplace` and `village_siege` have no template and are reported as
  unsupported in `TRIGGER-CLASSIFICATION.md`.
- The generated procedure class keeps the single `execute(...)` signature and the custom trigger
  bus. MCreator 2026.3's NeoForge generator uses an additional event-aware overload, but the Fabric
  generator is internally consistent because its trigger templates never pass an event object.
  This is an intentional deviation, not an unimplemented hook.
- The `set event parameter` procedure block is not supported: a Fabric callback cannot mutate an
  already-dispatched event parameter. Every other event control block is adapted.

## Procedure Coverage

`PROCEDURE-COVERAGE.md` covers 561 NeoForge 1.21.1 procedure templates plus the Fabric-only helper
`utils/block_inventory/set_item.java.ftl`, for 562 shipped templates. The current status counts are
486 adapted earlier, 26 adapted in a later porting batch and 50 explicitly unsupported.

## Current Verification

- FreeMarker parsed 764 templates and the MCreator YAML engine loaded 53 definitions with zero failures.
- Include resolution, loader API, stray character, menu call, particle accessor and workspace wrapper
  portability checks pass.
- `buildPlugin` completed with Gradle 9.9.2 and produced an 868-entry archive whose `plugin.json`
  version is `2026.3-1.1.3.101`.
- The archive was installed into MCreator 2026.3 and copied to the QA archive.
- A regenerated `workspace/test-cp-lite` contains `CpLibModFeatures.java` and
  `CpLibModDispenseBehaviors.java`; `compileJava` passes with Gradle 9.9.2 and Java 21 release
  targeting, confirming the initializer fix and the Fabric API 0.116.18 dependency.

## Known Limitations

- `entity_grief`, `block_multiplace` and `village_siege` are unsupported. Procedures using them are
  not generated and will not compile.
- The `set event parameter` block is unsupported for the reason above.
- 50 procedure templates are explicit stubs: block energy storage, fluid tanks, block and entity
  NBT, item handler slots and the event parameter block. They emit an English marker comment and a
  neutral value. `PROCEDURE-COVERAGE.md` lists every row. The item renderer and item container
  templates also emit limitation comments.
- Player lifetime variables use the same persistent attachment as player persistent variables, so
  they currently survive death instead of being reset.
- Custom Java item renderers are not emitted. Custom OBJ item and block models produce no usable
  geometry because the NeoForge OBJ loaders do not exist on Fabric 1.21.1.
- Separate per-context GUI textures are not supported; one texture is used for all display contexts.
- Fluid buckets do not render their contained fluid dynamically without an explicit bucket texture.
- Custom armor models, glow layers, translucency and piglin neutral behaviour are not generated.
- Brewing recipes support potion-to-potion mixes only; arbitrary item inputs are emitted as a marker.
- Boat and raft elements use the vanilla boat models. New wood variants cannot be added because
  `Boat.Type` is a final enum in 1.21.1.
- Shield tools block damage but do not use the vanilla shield blocking pose.
- Non-vanilla key bind categories need a matching language entry; no category translation key is
  generated.
- Ore features generated from a block's `generateFeature` setting still need biome placement; the
  features initializer currently places plant features.
- Stairs, slabs, fences, walls, doors, trapdoors, buttons, pressure plates, fence gates, panes,
  end rods and leaves are checked against their 1.21.1 signatures but are not all present in the
  compiled test workspace.
- NeoForge block hooks without a Fabric equivalent (`canSustainPlant`, `canConnectRedstone`,
  `getEnchantPowerBonus`, `getBeaconColorMultiplier`, `shouldDisplayFluidOverlay`,
  `getBlockPathType`, `canHarvestBlock`) emit marker comments instead of behaviour.
- Flower pot content registration has no public 1.21.1 API, so custom potted plants are not
  generated.
- Stack-aware crafting remainders (`damageOnCrafting`) are not available; only the static recipe
  remainder is generated.
