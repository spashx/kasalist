allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// DEC-MED-013 (RQ-MED-013): receive_sharing_intent 1.9.0 declares compileSdk 37, which
// AGP 8.11 cannot resolve against the installed android-37.0 platform; the plugin is
// compiled against the application compile SDK (flutter.compileSdkVersion = 36).
val sharedIntentPlugin = "receive_sharing_intent"
val sharedIntentCompileSdk = 36
subprojects {
    if (name == sharedIntentPlugin) {
        afterEvaluate {
            extensions.configure<com.android.build.gradle.LibraryExtension>("android") {
                compileSdk = sharedIntentCompileSdk
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
