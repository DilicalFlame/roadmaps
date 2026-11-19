// Shared conventions. The hunter library, the playground and archived quests use a
// flat layout (src/ and test/); projects under projects/ use the standard Maven layout
// and their own build.gradle.kts, but still get the compiler and test settings below.

val javaRelease = 21
val junitVersion = "5.11.4"

subprojects {
    val isQuest = path.startsWith(":quests:") && path.count { it == ':' } == 3
    val flat = path == ":hunter" || path == ":playground" || isQuest

    if (path == ":hunter") apply(plugin = "java-library")
    else if (flat) apply(plugin = "application")

    plugins.withType<JavaPlugin> {
        repositories { mavenCentral() }

        dependencies {
            "testImplementation"(platform("org.junit:junit-bom:$junitVersion"))
            "testImplementation"("org.junit.jupiter:junit-jupiter")
            "testRuntimeOnly"("org.junit.platform:junit-platform-launcher")
        }

        tasks.withType<JavaCompile>().configureEach {
            options.release = javaRelease
            options.encoding = "UTF-8"
            options.compilerArgs.add("-Xlint:all")
        }

        tasks.withType<Test>().configureEach {
            useJUnitPlatform()
            testLogging { events("failed"); exceptionFormat = org.gradle.api.tasks.testing.logging.TestExceptionFormat.FULL }
        }

        if (flat) {
            the<SourceSetContainer>().apply {
                named("main") { java.setSrcDirs(listOf("src")); resources.setSrcDirs(listOf("resources")) }
                named("test") { java.setSrcDirs(listOf("test")); resources.setSrcDirs(listOf("test-resources")) }
            }
        }
    }

    if (flat && path != ":hunter") {
        dependencies { "implementation"(project(":hunter")) }
        configure<JavaApplication> { mainClass = "Main" }
    }
}
