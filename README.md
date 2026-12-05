<img width="1000" alt="fabric generator banner 1 21 1" src="https://github.com/user-attachments/assets/9e82a98d-1d8a-4565-8678-bee1d2e14ff2" />

# Minecraft Fabric 1.21.1 Generator

Generator plugin for MCreator 2026.3 that produces Fabric mods for Minecraft 1.21.1.

| Property | Value |
| --- | --- |
| Generator id | `generator-fabric-1.21.1` |
| MCreator | 2026.3.48716 |
| Minecraft | 1.21.1 |
| Fabric Loader | 0.20.1 |
| Fabric API | 0.116.18+1.21.1 |
| Workspace Java / Gradle | Java 25 / Gradle 9.9.2 |
| Plugin project Java / Gradle | Java 25 / Gradle 9.9.2 |
| Outputted mod Java | Java 21 |
| Author | LitQA |
| License | CC BY-NC 4.0 |

## Local Instructions

Run these commands from `plugin-branch-2026.3/`. The scripts resolve MCreator from `MCREATOR_HOME` or `../apps/MCreator20263` and use `../reference_resources/gradle-9.9.2-bin.zip` as the offline Gradle source.

```powershell
# Parse every shipped template and load every shipped YAML definition
pwsh tools/check-templates.ps1

# Compile the generated verification workspace
pwsh tools/build-verification.ps1

# Package the plugin into build/generator-fabric-1.21.1.zip
pwsh tools/build-plugin.ps1

# Package with an explicit network profile
pwsh tools/build-plugin.ps1 -NetworkProfile cn

# Copy the archive into MCreator and the QA plugin archive
pwsh tools/install-plugin.ps1
```

## Network Profiles

The plugin project and generated workspaces resolve dependencies through a network profile. The
public Maven Central, Fabric Maven and Gradle Plugin Portal endpoints are always tried first. If the
public endpoint does not answer within two seconds, the build selects the fastest reachable mirror
group and caches that choice for 30 minutes.

| Profile | Repositories |
| --- | --- |
| `official` | Public Fabric Maven, Maven Central and Gradle Plugin Portal only |
| `cn` | Aliyun, Tencent and Huawei Maven Central mirrors; Aliyun Gradle plugin mirror; BMCLAPI Loom libraries and assets; public endpoints as fallback |
| `ru` | GitVerse Maven Central mirror; public Fabric Maven and Gradle Plugin Portal fallback |
| `auto` | Probes public endpoints, then selects `official`, `cn` or `ru` |

Override the automatic selection with `-PnetworkProfile=official|cn|ru`, the
`MCREATOR_NETWORK_PROFILE` environment variable, or `tools/build-plugin.ps1 -NetworkProfile`.
The plugin build verifies the Gradle 9.9.2 distribution against its SHA-256 checksum and tries the
public, Tencent, Huawei and Aliyun distribution mirrors before falling back to the wrapper. The
generated workspace wrapper pins the same checksum and uses three download retries.

## DSH Empowers Accelerated Plugin Development

<img width="1000" alt="dsh" src="https://github.com/user-attachments/assets/1b0b22c9-5213-48eb-9e51-6de70e852dec" />

This project includes code generated with **DSH (AI)** assistance.

# MCreator - Minecraft Mod Maker

[![MCreator](https://mcreator.net/image/brand/mcreator300s.png)](https://mcreator.net/)

MCreator is an open-source software used to make Minecraft Java Edition mods, Minecraft Bedrock Edition Add-Ons, resource packs, and data packs using an intuitive easy-to-learn interface or with an integrated code editor. It is used worldwide by Minecraft players, aspiring mod developers, for education, online classes, and STEM workshops.

NOT AN OFFICIAL MINECRAFT PRODUCT. NOT APPROVED BY OR ASSOCIATED WITH MOJANG OR MICROSOFT.
