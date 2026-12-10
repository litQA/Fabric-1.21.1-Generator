# Migration Report - Fabric 1.21.1 Generator

## Scope

`generator-fabric-1.21.1` is a data-only MCreator generator derived from the NeoForge 1.21.1
definition set. Loader-specific NeoForge constructs are replaced with Fabric or vanilla equivalents.
This report records the current architecture, the release alignment and the known limitations.

## Release Alignment

- MCreator: 2026.3 stable (`supportedversions` uses the major token `2026003`, covering all stable
  2026.3.x patch releases).
- Minecraft: 1.21.1.
- Fabric Loader: 0.20.1.
- Fabric API: 0.116.18+1.21.1.
- Workspace: Java 25, Gradle 9.9.2.
- Plugin project: Java 25, Gradle 9.9.2.
- Outputted mod: Java 21 bytecode.
- Plugin version: `2026.3-1.1.11.1751-beta`.
- Revision: 1751, the cumulative number of non-Markdown file changes since the first commit
  (`git log --numstat`, unique paths per commit, excluding only Markdown files).

MCreator matches plugin support by exact `versionlong` value or by the non-snapshot `majorlong`
value. The plugin declares `2026003`, the major token for MCreator 2026.3, so every stable 2026.3.x
patch release is accepted. EAP snapshots still require an exact `versionlong` entry.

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
- The workspacebase wrapper points at the public Gradle 9.9.2 distribution with a pinned SHA-256
  checksum, so generated workspaces are portable. Build scripts use the local MCreator JDK and the
  reference Gradle distribution without embedding machine-specific absolute paths.

## Network Profiles

- `gradle/network-profile-settings.gradle` probes public Maven Central, Fabric Maven and the Gradle
  distribution service with two-second timeouts. When all succeed, the `official` profile is used and
  no mirror is contacted.
- When the public endpoint fails, the script probes the China and Russia candidates, chooses the
  fastest reachable mirror, and caches the result for 30 minutes in the Gradle user home.
- The `cn` profile adds Aliyun, Tencent and Huawei Maven Central mirrors and the Aliyun Gradle plugin
  mirror. It also sets the BMCLAPI `loom_libraries_base`, `loom_resources_base` and
  `loom_version_manifests` properties. The `ru` profile adds the GitVerse Maven Central mirror.
- The official Fabric Maven repository remains in every profile because there is no trusted
  third-party Fabric mirror. Official Maven Central and the Gradle Plugin Portal remain as the last
  fallback after each mirror list.
- `tools/build-plugin.ps1` accepts `-NetworkProfile auto|official|cn|ru`; the same value is passed to
  Gradle and can also be supplied through `MCREATOR_NETWORK_PROFILE` or `-PnetworkProfile`.
- Generated workspaces use the same scripts because `workspacebase/settings.gradle` and
  `workspacebase/build.gradle` apply the network profile files copied with the workspace base.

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

## Verification

- `tools/check-templates.ps1` parses 766 templates and loads 55 YAML definitions with zero failures.
- Include resolution, loader API, stray character, menu call, particle accessor and workspace wrapper
  portability checks pass.
- `tools/build-plugin.ps1` completes under the forced `official`, `cn` and `ru` network profiles. The
  `auto` profile exercises the same probe, fallback and cache code path before selecting a profile.
- The Gradle wrapper resolves 9.9.2 and carries the pinned distribution checksum, 30-second timeout
  and three retry settings.
- Maven dependency resolution succeeds for the `cn` and `ru` repository groups.
- `plugin.json` and `gradle.properties` both report `2026.3-1.1.11.1751-beta`, and the build validates
  that the packaged `plugin.json` version matches `plugin_version`.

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
- Stairs, slabs, fences, walls, doors, trapdoors, buttons, pressure plates, fence gates, panes,
  end rods and leaves are checked against their 1.21.1 signatures but are not all covered by
  compile checks.
- NeoForge block hooks without a Fabric equivalent (`canSustainPlant`, `canConnectRedstone`,
  `getEnchantPowerBonus`, `getBeaconColorMultiplier`, `shouldDisplayFluidOverlay`,
  `getBlockPathType`, `canHarvestBlock`) emit marker comments instead of behaviour.
- Flower pot content registration has no public 1.21.1 API, so custom potted plants are not
  generated.
- Stack-aware crafting remainders (`damageOnCrafting`) are not available; only the static recipe
  remainder is generated.
- The generated workspace still downloads its Gradle distribution from the single public wrapper
  URL. Repository and Loom traffic can fail over to mirrors, but the first wrapper download cannot
  switch mirrors without pre-seeding the wrapper cache or replacing the wrapper implementation.
- The `cn` profile keeps the official Fabric Maven repository because no trusted third-party Fabric
  mirror is available.
