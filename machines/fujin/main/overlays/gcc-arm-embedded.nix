final: prev: {
  # The pinned nixpkgs patches the prebuilt ARM toolchain with
  # `patchelf --set-interpreter` BEFORE `--set-rpath`, which corrupts the
  # new binutils-2.45 ELF layout of the 15.3.rel2 binaries (overlapping
  # PT_LOAD segments) — every arm-none-eabi-* binary then segfaults at
  # startup, breaking gcc-arm-embedded consumers like mtkclient's stage1
  # payload build. Upstream patchelf fixed the ordering (rpath first),
  # see https://github.com/NixOS/patchelf/issues/674. nixpkgs briefly
  # bumped patchelf to 0.19.2 (2026-10-01) but reverted it on 2026-10-30
  # (https://github.com/NixOS/nixpkgs/issues/577387), so even latest
  # unstable still ships 0.15.2 — a flake update alone won't fix this.
  # Drop this overlay once nixpkgs ships patchelf with #674 fixed.
  gcc-arm-embedded-15 = prev.gcc-arm-embedded-15.overrideAttrs (_: {
    preFixup = prev.lib.optionalString prev.stdenv.hostPlatform.isLinux ''
      find $out -type f | while read f; do
        patchelf "$f" > /dev/null 2>&1 || continue
        # RPATH before interpreter (patchelf#674 ordering)
        patchelf --set-rpath ${
        prev.lib.makeLibraryPath [
          "$out"
          prev.stdenv.cc.cc
          prev.ncurses6
          prev.libxcrypt-legacy
          prev.xz
          prev.zstd
        ]
      } "$f" || true
        patchelf --set-interpreter $(cat ${prev.stdenv.cc}/nix-support/dynamic-linker) "$f" || true
      done
    '';
  });
}
