# Feature Parity Report

This report compares the Fabric 1.21.1 generator with the Fabric 26.3 generator that is bundled with the
target MCreator release. It lists the remaining feature gaps, groups them by implementation risk and records
the tier 1 work that is shipped with this release.

Reference packs used for the audit:

- `generator-fabric-26.3-2026.3` (official Fabric generator for MCreator 2026.3, Minecraft 1.21.11).
- `generator-1.21.1` (the base `neoforge-1.21.1` and `datapack-1.21.1` generators imported by this generator).
- `Fabric-Generator-MCreator-1.21.8-2026.1-2.6.1` (community Fabric generator, used to check Fabric specific
  implementations that already exist for a nearby Minecraft version).

## Coverage Snapshot

| Area | Fabric 1.21.1 | Fabric 26.3 | Status |
| --- | --- | --- | --- |
| Element definitions | 36 | 37 | Parity except `specialentity` (tier 3). `keybind` is added by this release. |
| Procedure templates | 562 | 484 files | No procedure block is missing. The 26.3 tree is smaller because shared support templates live once under `utils/`; this generator keeps the 1.21.1 layout with root level templates plus `utils/` duplicates. |
| Trigger templates | 62 | 65 | Three triggers are documented as unsupported: `entity_grief`, `block_multiplace`, `village_siege`. |
| Parsed templates | 758 | - | `CheckTemplates`: 0 failures. |
| YAML definitions | 52 | - | `ValidateYaml`: 0 failures. |

The definition files of an imported generator are not merged into the importing generator, so every element type
that should appear in the workspace must be shipped locally. This is why the element definition list is the first
place to look for missing features, not the inherited template tree.

## Tier 1 - Portable With Native APIs (Delivered)

These items do not need a mixin or an access widener and were implemented and compiled with the test workspace.

### Key bindings (`keybind` element)

- `keybind.definition.yaml` declares the message class, the client init class and the server init class.
- `templates/keybind.java.ftl` emits a `CustomPacketPayload` record with two integer fields (`eventType` and
  `pressedms`) and a `pressAction` method. The action guards chunk loading with
  `world.getChunkSource().hasChunk(...)` before running the press or release procedure.
- `templates/elementinits/keybindings.java.ftl` creates the client `KeyMapping` constants, registers them with
  `KeyBindingHelper.registerKeyBinding`, sends the payload with `ClientPlayNetworking.send` and consumes clicks
  from `ClientTickEvents.END_CLIENT_TICK` while no screen is open.
- `templates/elementinits/keybindings_server.java.ftl` registers the payload with `PayloadTypeRegistry.playC2S()`
  and `ServerPlayNetworking.registerGlobalReceiver`.
- Key values use the GLFW constants (`GLFW.GLFW_KEY_*` and `GLFW.GLFW_MOUSE_BUTTON_*` for mouse bindings) through
  the inherited `keybuttons` mapping. `mod.java.ftl` calls the server loader and `mod_client.java.ftl` calls the
  client loader only when the workspace contains a key bind.

### Natural mob spawning

`livingentity.java.ftl` now emits a `GENERATE_BIOMES` predicate built from `restrictionBiomes` (biome keys or
biome tags) and calls `BiomeModifications.addSpawn(...)` in `init()` with the configured spawn group, weight and
group sizes. Spawning conditions are attached as an additional predicate. `MobCategory.MISC` is skipped because
the Fabric biome API refuses to add spawn entries for it.

Previously only `SpawnPlacements.register(...)` was emitted, so custom mobs never entered biome spawn lists even
though the workspace exposes spawn weight, group size and restriction biome fields.

### Plant biome restrictions

`plant.java.ftl` emitted `BiomeSelectors.byKeys(...)`, which does not exist in the Fabric biome API. The template
now uses `includeByKey(...)` for biome keys and `tag(...)` for biome tags, matching the feature template. This
fixes a compile failure for plants that restrict their generation biomes.

### Enchanting power

Blocks with `enchantPowerBonus > 0` are added to the `minecraft:enchantment_power_provider` block tag by the
block definition. The value is treated as one level of enchanting power; values greater than one are not scaled
because 1.21.1 has no per-block power value in the tag.

## Tier 2 - Mixin Or Additional Assets

These items are feasible but need a mixin, an access widener entry or additional model and texture assets.

- **Sign and hanging sign block models.** The 26.3 generator inherits dedicated sign state and model JSON
  templates from its NeoForge pack. This generator falls back to the generic block state and particle model
  templates, so signs have wrong models and hanging signs are incomplete. Porting the JSON templates plus the
  wood type access widener is the main work.
- **Enchanting power greater than one.** Implementing values above one requires the `EnchantmentMenu` injection
  that the 26.3 generator uses to scale the enchantment list, plus an access widener for
  `EnchantmentMenu#getEnchantmentList`.
- **Dungeon spawning (`spawnInDungeons`).** Requires the `MonsterRoomFeature.randomEntityId` access transformer
  and a data map equivalent; the field is currently ignored.
- **Shears and fishing behaviour.** The 26.3 tool support uses a `SheepMixin` for shears drops and a
  `shouldStopFishing` access widener. Vanilla 1.21.1 has no Fabric event for these paths.
- **Shield blocking model and animation.** Damage blocking works, but the item is rendered as a plain handheld
  item. A vanilla style shield needs a `builtin/entity` model, a shield special renderer and a dedicated texture
  layout.
- **Custom GUI item rendering.** Per item GUI textures rely on the NeoForge model loader; a Fabric replacement
  needs a custom item renderer or a generated GUI texture atlas.
- **Loot modifiers.** Datapack style loot modifiers can be approximated with Fabric `LootTableEvents.MODIFY`, but
  the element model for global loot modifiers is loader specific and needs a dedicated design.

## Tier 3 - High Risk Or Not Reproducible On 1.21.1

- **Special entities (boats).** Minecraft 1.21.1 has no way to extend `Boat.Type` without an enum extension
  system, and a custom boat also needs a matching `BoatItem`, renderer and model. This cannot be delivered with
  the vanilla boat entity.
- **Data driven item models and equipment assets.** The 1.21.2+ equipment asset system, the 1.21.4+ item model
  definitions and the 1.21.11 trim palettes are client resource formats that do not exist in 1.21.1. Their
  templates are version bound and are not ported.
- **Custom armor rendering.** Extra armor layers, glow, translucency and custom armor models need a custom armor
  renderer and are not generated; armor always uses the vanilla humanoid model.
- **OBJ and custom item models.** NeoForge model loaders have no Fabric counterpart in 1.21.1.
- **Dynamic fluid buckets.** Without the NeoForge `fluid_container` model loader, buckets fall back to the
  vanilla bucket icon.
- **Brewing with arbitrary items.** The 1.21.1 brewing builder requires a potion as input; item based brewing
  recipes are rejected by vanilla and are emitted as a marker comment instead.
- **Dimension timelines and skyboxes.** These are 1.21.11 dimension features with no 1.21.1 equivalent.
- **Three unsupported triggers.** `entity_grief`, `block_multiplace` and `village_siege` have no stable Fabric
  or vanilla hook; they are documented in the migration report and their procedures are not generated.

## Intentional Replacements (Not Gaps)

The following 26.3 files are absent because the 1.21.1 generator uses native code registries instead of the
newer data driven systems. They are not missing features:

- `elementinits/flammable.json`, `transformables.json`, `compostable*` and `fuels*` are replaced by
  `FlammableBlockRegistry`, `CompostingChanceRegistry` and `FuelRegistry` calls.
- `potion/potion_recipe.json` is replaced by the Fabric `FabricBrewingRecipeRegistryBuilder` registration.
- The 26.3 shared `utils/` procedure support templates are duplicated at the root of this generator's
  `procedures/` tree.
- `json/model_item*.json.ftl` and the `items/` asset templates belong to the 1.21.4+ item model system.

## Verification

- `CheckTemplates`: 758 templates parsed, 0 failures.
- `ValidateYaml`: 52 YAML files loaded, 0 failures.
- Test workspace: `gradle compileJava` succeeds with generated-shape fixture code for key binds (keyboard and
  mouse), natural mob spawning with a biome tag selector, and a plant biome key selector.
- Resource level behaviour (models, textures, lang keys) is not covered by the fixture and still needs a real
  device test.
