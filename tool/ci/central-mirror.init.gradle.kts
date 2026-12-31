// O Maven Central responde 429 aos runners do GitHub. Nos testes do CI, o espelho
// oficial dele no Google vem primeiro. O build do APK não usa este arquivo.
val mirror = "https://maven-central.storage-download.googleapis.com/maven2"
fun RepositoryHandler.central() {
    maven {
        name = "centralMirror"
        url = uri(mirror)
    }
}
beforeSettings {
    pluginManagement.repositories {
        central()
        google()
        gradlePluginPortal()
    }
    // O build incluído do Flutter só aceita repositórios declarados aqui.
    if (settingsDir.path.contains("flutter_tools")) dependencyResolutionManagement.repositories { central() }
}
allprojects {
    if (!rootDir.path.contains("flutter_tools")) {
        buildscript.repositories { central() }
        repositories { central() }
    }
    tasks.withType<Test>().configureEach {
        // O Robolectric baixa o Android durante o teste, por conta própria.
        systemProperty("robolectric.dependency.repo.url", mirror)
    }
}
