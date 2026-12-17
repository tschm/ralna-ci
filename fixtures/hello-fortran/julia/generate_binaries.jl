# Packaging script of the self-test fixture, following the ralna packages'
# generate_binaries.jl: products/<name>.v<version>.<platform>.tar.gz
#   -> <package>_binaries.<tag>.<platform>.tar.gz (.zip on Windows)
haskey(ENV, "HELLO_RELEASE") || error("The environment variable HELLO_RELEASE is not defined.")
version = VersionNumber(ENV["HELLO_RELEASE"])
version2 = ENV["HELLO_RELEASE"]
package = "HELLO"

for tarball in readdir("products")
  m = match(r"^HELLO\.v\d+\.\d+\.\d+\.(.+-libgfortran\d)\.tar\.gz$", tarball)
  m === nothing && continue
  platform = m.captures[1]
  dir = "products/$platform/$(package)_binaries.$version2"
  mkpath(dir)
  run(`tar -xzf products/$tarball -C $dir`)
  cd("products/$platform")
  if occursin("mingw32", platform)
    run(`zip -r --symlinks ../../$(package)_binaries.$version2.$platform.zip $(package)_binaries.$version2`)
  else
    run(`tar -czf ../../$(package)_binaries.$version2.$platform.tar.gz $(package)_binaries.$version2`)
  end
  cd("../..")
  rm("products/$platform", recursive=true)
end
