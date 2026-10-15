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
subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    val configureProject: () -> Unit = {
        val android = project.extensions.findByName("android")
        if (android != null) {
            try {
                val setCompileSdk = android.javaClass.methods.firstOrNull {
                    it.name in listOf("compileSdkVersion", "setCompileSdk", "setCompileSdkVersion") && it.parameterTypes.size == 1
                }
                setCompileSdk?.invoke(android, 36)
            } catch (_: Exception) {}
        }
        project.tasks.matching { it.name.contains("AarMetadata") }.configureEach {
            enabled = false
        }
    }

    if (project.state.executed) {
        configureProject()
    } else {
        project.afterEvaluate {
            configureProject()
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
