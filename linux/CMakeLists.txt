cmake_minimum_required(VERSION 3.10)

project(moja_bremenost LANGUAGES CXX)

set(BINARY_NAME "moja_bremenost")

cmake_policy(SET CMP0063 NEW)

set(CMAKE_INSTALL_RPATH "$ORIGIN/lib")

# Include the flutter/ directory.
add_subdirectory(flutter)

# Create the executable.
add_executable(${BINARY_NAME}
  "runner/main.cc"
  "runner/my_application.cc"
  "runner/my_application.h"
  "${FLUTTER_MANAGED_SOURCES}"
)

# Apply settings from the flutter/ directory.
apply_standard_settings(${BINARY_NAME})
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_TARGET_BUNDLE_ID=\"com.moja.bremenost\"")

# Add the Flutter library and any plugins.
target_link_libraries(${BINARY_NAME} PRIVATE flutter)
target_link_libraries(${BINARY_NAME} PRIVATE flutter_wrapper_app)

# The following lines are used to add plugins to the build.
# The `flutter_plugin_name_plugin` target is defined in the plugin's CMakeLists.txt.
# You can find the target name in the build output of `flutter build linux`.
# Example: target_link_libraries(${BINARY_NAME} PRIVATE some_plugin_plugin)

# Set the install location.
install(TARGETS ${BINARY_NAME} DESTINATION "${CMAKE_INSTALL_PREFIX}" COMPONENT Runtime)
install(FILES "${FLUTTER_ICU_DATA_FILE}" DESTINATION "${CMAKE_INSTALL_PREFIX}/data" COMPONENT Runtime)
install(DIRECTORY "${FLUTTER_LIB_DIR}/" DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" COMPONENT Runtime)
install(DIRECTORY "${PROJECT_BUILD_DIR}/flutter_assets" DESTINATION "${CMAKE_INSTALL_PREFIX}/data" COMPONENT Runtime)
