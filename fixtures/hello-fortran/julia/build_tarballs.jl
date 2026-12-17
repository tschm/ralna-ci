# BinaryBuilder recipe of the self-test fixture; it follows the recipes of the
# ralna packages (e.g. GALAHAD/.github/julia/build_tarballs_int32.jl)
using BinaryBuilder, Pkg

haskey(ENV, "HELLO_RELEASE") || error("The environment variable HELLO_RELEASE is not defined.")
haskey(ENV, "HELLO_COMMIT") || error("The environment variable HELLO_COMMIT is not defined.")
haskey(ENV, "HELLO_URL") || error("The environment variable HELLO_URL is not defined.")

name = "HELLO"
version = VersionNumber(ENV["HELLO_RELEASE"])

sources = [
    GitSource(ENV["HELLO_URL"], ENV["HELLO_COMMIT"]),
]

script = raw"""
cp ${host_prefix}/bin/ninja /usr/bin/ninja
cd ${WORKSPACE}/srcdir/ralna-ci/fixtures/hello-fortran
meson setup builddir --cross-file=${MESON_TARGET_TOOLCHAIN%.*}_gcc.meson --prefix=$prefix
meson compile -C builddir
meson install -C builddir
"""

platforms = expand_gfortran_versions(supported_platforms())

products = [
    ExecutableProduct("hello", :hello),
]

dependencies = [
    HostBuildDependency(PackageSpec(name="Ninja_jll", uuid="76642167-d241-5cee-8c94-7a494e8cb7b7")),
    Dependency(PackageSpec(name="CompilerSupportLibraries_jll", uuid="e66e0078-7015-5450-92f7-15fbd957f2ae")),
]

build_tarballs(ARGS, name, version, sources, script, platforms, products, dependencies; preferred_gcc_version=v"9.1.0", julia_compat="1.6")
