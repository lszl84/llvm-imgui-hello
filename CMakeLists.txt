cmake_minimum_required(VERSION 3.20)
project(LLVM_ImGui_Hello LANGUAGES C CXX)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)

include(FetchContent)

# GLFW
FetchContent_Declare(glfw
    GIT_REPOSITORY https://github.com/glfw/glfw.git
    GIT_TAG 3.4
    GIT_SHALLOW TRUE)

# ImGui
FetchContent_Declare(imgui
    GIT_REPOSITORY https://github.com/ocornut/imgui.git
    GIT_TAG v1.91.6
    GIT_SHALLOW TRUE)

# dcimgui
FetchContent_Declare(dcimgui
    GIT_REPOSITORY https://github.com/floooh/dcimgui.git
    GIT_TAG v1.91.6
    GIT_SHALLOW TRUE)

set(GLFW_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(GLFW_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(GLFW_BUILD_DOCS OFF CACHE BOOL "" FORCE)
set(GLFW_BUILD_INSTALL OFF CACHE BOOL "" FORCE)

FetchContent_MakeAvailable(imgui dcimgui glfw)

find_package(OpenGL REQUIRED)

# Use OpenGL2 backend (no loader needed)
add_library(imgui_backends STATIC
    ${imgui_SOURCE_DIR}/backends/imgui_impl_glfw.cpp
    ${imgui_SOURCE_DIR}/backends/imgui_impl_opengl2.cpp)
target_include_directories(imgui_backends PUBLIC
    ${imgui_SOURCE_DIR}
    ${imgui_SOURCE_DIR}/backends)
target_link_libraries(imgui_backends PUBLIC glfw)

# LLVM IR compilation
set(IR_SOURCE ${CMAKE_CURRENT_SOURCE_DIR}/hello_imgui.ll)
set(IR_OBJECT ${CMAKE_CURRENT_BINARY_DIR}/hello_imgui.o)

add_custom_command(
    OUTPUT ${IR_OBJECT}
    COMMAND llc -filetype=obj ${IR_SOURCE} -o ${IR_OBJECT}
    DEPENDS ${IR_SOURCE}
    COMMENT "Compiling LLVM IR to object file"
)

add_executable(hello_imgui ${IR_OBJECT})
set_target_properties(hello_imgui PROPERTIES LINKER_LANGUAGE C)

target_link_libraries(hello_imgui PRIVATE
    imgui
    imgui_backends
    glfw
    OpenGL::GL
    ${CMAKE_DL_LIBS}
    m
    pthread
    X11
)

target_link_options(hello_imgui PRIVATE -no-pie)
