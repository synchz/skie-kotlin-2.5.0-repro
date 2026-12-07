import org.jetbrains.kotlin.gradle.swiftexport.ExperimentalSwiftExportDsl

plugins {
    id("org.jetbrains.kotlin.multiplatform")
}

if (providers.gradleProperty("useSkie").getOrElse("true") != "false") {
    apply(plugin = "co.touchlab.skie")
}

kotlin {
    listOf(iosArm64(), iosSimulatorArm64()).forEach { target ->
        target.binaries.framework {
            baseName = "Shared"
            isStatic = true
        }
    }

    export {
        @OptIn(ExperimentalSwiftExportDsl::class)
        swift {
            moduleName = "Shared"
        }
    }
}
