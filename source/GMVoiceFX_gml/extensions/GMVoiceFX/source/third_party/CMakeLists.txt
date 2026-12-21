cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: RNNoise 0.1.1 (C, BSD) and Signalsmith Stretch 1.4.0 (headers only, MIT). VERSION.txt names the downloads.
#  - An OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb the static
#    libraries they link. gmvoicefx_names.h gives its names a prefix, so another extension's copy can't clash.
#  - No fused multiply-add and no fast math: results must be the same on every processor.
# =============================================================================

add_library(ext_third_party INTERFACE)

enable_language(C)
set(VF_ROOT "${CMAKE_CURRENT_LIST_DIR}")
file(GLOB VF_FILES "${VF_ROOT}/rnnoise/*.c")
add_library(tp_rnnoise OBJECT ${VF_FILES})
set_target_properties(tp_rnnoise PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden C_STANDARD 99)
target_compile_definitions(tp_rnnoise PRIVATE $<$<NOT:$<CONFIG:Debug>>:NDEBUG>)
if(MSVC)
  target_compile_options(tp_rnnoise PRIVATE /W0 /O2 /fp:precise "/FI${VF_ROOT}/gmvoicefx_names.h")
else()
  target_compile_options(tp_rnnoise PRIVATE -w -O2 -ffp-contract=off "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=." -include "${VF_ROOT}/gmvoicefx_names.h")
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_rnnoise>)
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${VF_ROOT}")
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread dl)
endif()
