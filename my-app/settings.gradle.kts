pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "ShelfScan"

// app モジュールは Phase 1 で作る。作る前でも Gradle が動くよう、ディレクトリがあるときだけ含める。
if (file("app/build.gradle.kts").exists()) {
    include(":app")
}
