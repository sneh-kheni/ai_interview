// ADD THIS BLOCK AT THE VERY TOP
plugins {
    id("com.google.gms.google-services") version "4.4.1" apply false
}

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

    // Fix for Namespace and JVM Target errors in dependencies
    afterEvaluate {
        val proj = this
        if (proj.hasProperty("android")) {
            proj.extensions.configure<com.android.build.gradle.BaseExtension>("android") {
                // Sets a namespace if the plugin is missing one
                if (namespace == null) {
                    namespace = proj.group.toString()
                }

                // Forces the dependency to use Java 21
                compileOptions {
                    sourceCompatibility = JavaVersion.VERSION_21
                    targetCompatibility = JavaVersion.VERSION_21
                }
            }

            // Forces Kotlin compiler tasks to use JVM 21
            proj.tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
                kotlinOptions {
                    jvmTarget = "21"
                }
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