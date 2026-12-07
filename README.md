# SKIE 0.10.16 with Kotlin 2.5.0: repro

Companion repo for the article "Kotlin 2.5.0 Stable Is Out. Don't Move Your SKIE App Off the Objective-C Framework Yet". The same project gives two outcomes: Kotlin 2.5.0 + SKIE 0.10.16 fails, and Kotlin 2.4.21 + SKIE 0.10.16 builds.

As of 7 December 2026, SKIE 0.10.16 is the newest SKIE on Maven Central and its supported list ends at Kotlin 2.4.21. Kotlin 2.5.0 was released on 2 December 2026.

## Results

| Kotlin | Where it ran | Task | Result |
|--------|--------------|------|--------|
| 2.5.0 | Linux amd64, JDK 17.0.21 | `:shared:tasks` | BUILD FAILED in 5s |
| 2.4.21 | Linux amd64, JDK 17.0.21 | `:shared:tasks` | BUILD SUCCESSFUL in 8s |
| 2.5.0 | GitHub Actions, macOS | `:shared:linkDebugFrameworkIosSimulatorArm64` | BUILD FAILED in 24s |
| 2.4.21 | GitHub Actions, macOS | `:shared:linkDebugFrameworkIosSimulatorArm64` | BUILD SUCCESSFUL in 1m 5s |

## Project

Kotlin Multiplatform module `:shared` with the SKIE Gradle plugin (`co.touchlab.skie` 0.10.16). It has `iosArm64` and `iosSimulatorArm64` static frameworks named `Shared`, and one sealed interface `Shape` with `Circle` and `Rectangle` in `shared/src/commonMain`. Gradle 9.8.0 wrapper, JDK 17 (Temurin).

The Kotlin version is picked with `-PkotlinVersion` (default 2.4.21 in `gradle.properties`), read in the `pluginManagement` block of `settings.gradle.kts`.

## Reproduce

```
./gradlew -PkotlinVersion=2.5.0 :shared:tasks
./gradlew -PkotlinVersion=2.4.21 :shared:tasks
```

On macOS, to link the framework:

```
./gradlew -PkotlinVersion=<2.4.21 or 2.5.0> :shared:linkDebugFrameworkIosSimulatorArm64
```

`scripts/check.sh <kotlinVersion> <pass|fail> <task...>` runs Gradle, saves logs to `logs/`, and asserts the result. For `fail` it expects a non-zero exit and the SKIE error line.

## Real output

Linux, Kotlin 2.5.0, `:shared:tasks` (BUILD FAILED in 5s, exit 1):

```
A problem occurred configuring project ':shared'.
> Error: SKIE 0.10.16 does not support Kotlin 2.5.0.
  Supported versions are: [2.0.0, 2.0.10, 2.0.20, 2.0.21, 2.1.0, 2.1.10, 2.1.20, 2.1.21, 2.2.0, 2.2.10, 2.2.20, 2.2.21, 2.3.0, 2.3.10, 2.3.20, 2.3.21, 2.4.0, 2.4.10, 2.4.20, 2.4.21].
```

macOS, Kotlin 2.4.21:

```
> Task :shared:linkDebugFrameworkIosSimulatorArm64
...
BUILD SUCCESSFUL in 1m 5s
```

macOS, Kotlin 2.5.0:

```
> Error: SKIE 0.10.16 does not support Kotlin 2.5.0.
...
BUILD FAILED in 24s
```

The error message also says to remove or disable SKIE with `skie { isEnabled = false }` to proceed, and that SKIE can't be used until the error is resolved.

CI run: https://github.com/synchz/skie-kotlin-2.5.0-repro/actions/runs/47810012762 (macOS image `macos-26-arm64`).

## What ran where

- Linux (no Mac, no Xcode): configuration only, with `:shared:tasks`. The iOS targets are disabled there through `kotlin.native.ignoreDisabledTargets=true`.
- macOS: the actual Kotlin/Native link, `:shared:linkDebugFrameworkIosSimulatorArm64`, which needs macOS.

`.github/workflows/repro.yml` has two jobs, `linux-config` (ubuntu-latest) and `macos-link` (macos-latest). Each asserts both outcomes with `scripts/check.sh` and uploads logs. In the run above, the ubuntu job passed too (both assertions).

## Not verified

Swift generation, and running the framework in an app. There's no Xcode project and no simulator run. Only the Gradle link of the debug framework for the iOS simulator was checked.

## Other branch

This is the swift-export branch. The main branch is the plain repro, without the Swift export block.

## License

Apache-2.0

## swift-export branch

This branch is main plus one block in `shared/build.gradle.kts`, inside `kotlin {}`:

```
export { @OptIn(ExperimentalSwiftExportDsl::class) swift { moduleName = "Shared" } }
```

It needs `import org.jetbrains.kotlin.gradle.swiftexport.ExperimentalSwiftExportDsl`. SKIE is applied unless you pass `-PuseSkie=false`. The `iosArm64` and `iosSimulatorArm64` framework targets from main are kept.

All runs were on Linux with `:shared:tasks --all`, so configuration only. Local and CI results were the same (CI run 47810032990 passed: https://github.com/synchz/skie-kotlin-2.5.0-repro/actions/runs/47810032990).

| Kotlin | SKIE | Result |
|--------|------|--------|
| 2.5.0 | on (default) | BUILD FAILED, exit 1 |
| 2.5.0 | off (`-PuseSkie=false`) | BUILD SUCCESSFUL, exit 0 |
| 2.4.21 | on | BUILD FAILED, exit 1 |

Kotlin 2.5.0 with SKIE on is the same error as on main, so adding the Swift export block does not change it:

```
> Error: SKIE 0.10.16 does not support Kotlin 2.5.0.
```

Kotlin 2.5.0 with `-PuseSkie=false`: the `export { swift {} }` block with the opt-in is accepted at configuration time. The task list contains:

```
exportSwiftExportMetadataForIosArm64ApiElements
exportSwiftExportMetadataForIosSimulatorArm64ApiElements
```

`embedSwiftExportForXcode` is not in the task list, because the block has no `xcodeIntegration {}`.

Kotlin 2.4.21 fails because the new DSL does not exist there:

```
e: ... shared/build.gradle.kts:19:5: Unresolved reference 'export'.
```

It also reports `Unresolved reference 'swift'` and `Unresolved reference 'moduleName'`.

### Reproduce

`scripts/try.sh <kotlinVersion> <args>` records the Gradle output into `logs/` and exits 0. `scripts/assert-swift-export.sh` asserts the three outcomes.

```
scripts/try.sh 2.5.0 :shared:tasks --all
scripts/try.sh 2.5.0 :shared:tasks --all -PuseSkie=false
scripts/try.sh 2.4.21 :shared:tasks --all
```

Not run: any Swift export build or link on macOS, any Swift code, any XCTest. This branch only shows what Gradle accepts at configuration time.
