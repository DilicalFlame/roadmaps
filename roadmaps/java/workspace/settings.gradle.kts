// The hunter workspace: your library, the playground, every archived quest and
// every project. Quests and projects are found on disk, so ./q never edits this file.
rootProject.name = "java-hunter"

include("hunter", "playground")

file("quests").listFiles()?.filter { it.isDirectory }?.sorted()?.forEach { rank ->
    rank.listFiles()?.filter { File(it, "src").isDirectory }?.sorted()?.forEach { quest ->
        include("quests:${rank.name}:${quest.name}")
    }
}

file("projects").listFiles()?.filter { File(it, "build.gradle.kts").isFile }?.sorted()?.forEach { project ->
    include("projects:${project.name}")
}
