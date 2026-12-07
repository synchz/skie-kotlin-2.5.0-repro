pluginManagement {
    val kotlinVersion = providers.gradleProperty("kotlinVersion").get()

    repositories {
        mavenCentral()
        gradlePluginPortal()
        google()
    }

    plugins {
        id("org.jetbrains.kotlin.multiplatform") version kotlinVersion
        id("co.touchlab.skie") version "0.10.16"
    }
}
dependencyResolutionManagement {
    repositories {
        mavenCentral()
        google()
    }
}
rootProject.name = "skie-kotlin-repro"
include(":shared")
