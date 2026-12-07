plugins {
    id("org.jetbrains.kotlin.multiplatform")
    id("co.touchlab.skie")
}

kotlin {
    listOf(iosArm64(), iosSimulatorArm64()).forEach { target ->
        target.binaries.framework {
            baseName = "Shared"
            isStatic = true
        }
    }
}
