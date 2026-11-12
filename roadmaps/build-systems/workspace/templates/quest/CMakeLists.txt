cmake_minimum_required(VERSION 4.0)
project(@ID@ LANGUAGES C)

# Shared modules from the workspace kit, available to every quest.
list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_LIST_DIR}/../../../kit/cmake")

add_executable(app src/main.c)
target_compile_options(app PRIVATE "$<IF:$<C_COMPILER_ID:MSVC>,/W4,-Wall;-Wextra>")
