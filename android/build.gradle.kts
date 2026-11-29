// إتاحة دعم jcenter لحزم مثل flutter_qiblah في Gradle 9 والتوجيه لـ mavenCentral تلقائياً
fun org.gradle.api.artifacts.dsl.RepositoryHandler.jcenter() = mavenCentral()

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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
