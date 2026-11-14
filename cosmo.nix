# GNU patch via cosmoStaticCross for Windows-x86_64.
#
# patch 2.8 added a POSIX symlink-attack sandbox (src/safe.c + safe.h) on top
# of the gnulib openat/fts machinery. mingw has none of that and its bundled
# gnulib ships no sys/resource.h replacement, so a pure-mingw cross dead-ends.
# cosmocc carries the POSIX layer (the same route e2fsprogs takes), and builds
# the upstream source with a couple of small portability fixes.
#
# Fixes vs the Linux/macOS build:
#
#  1–2. Source portability (DIRFD_INVALID constant expression, `makedirs`
#     name collision with cosmo libc) — see ./cosmo-portability.patch.
#
#  3. **gnulib inline multiple-definition** — gnulib's headers (timespec.h,
#     …) declare functions like `timespec_cmp` with `_GL_INLINE`, expecting
#     classic gnu89 `extern inline` semantics where exactly one TU emits the
#     external copy. Under cosmocc's default C-std the test resolves to plain
#     external definitions, so every includer emits the symbol → "multiple
#     definition" at link. `-fgnu89-inline` restores the one-copy semantics.
{ unpins-lib }:
pkgs:
let
  cosmoPkgs = unpins-lib.lib.cosmoStaticCross pkgs;
in
cosmoPkgs.gnupatch.overrideAttrs (oa: {
  env = (oa.env or { }) // {
    NIX_CFLAGS_COMPILE = builtins.concatStringsSep " " [
      (oa.env.NIX_CFLAGS_COMPILE or "")
      "-fgnu89-inline"
    ];
  };
  patches = (oa.patches or [ ]) ++ [ ./cosmo-portability.patch ];
})
