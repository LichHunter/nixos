final: prev: {
  # Cargo 1.100 (pulled in by the 2026-12-28 nixpkgs bump) changed its
  # build-dir layout: build-script output moved from
  #   build/<crate>-<hash>/root-output
  # to
  #   build/<crate>/<hash>/run/root-output
  # Ladybird's 2026-11-01 snapshot only globs the old path, so copying the
  # cbindgen-generated RustFFI.h fails ("Failed to find RustFFI.h in Cargo
  # build output for libtextcodec_rust"). Glob both layouts. substituteInPlace
  # --replace-fail breaks the build once upstream changes that line, which is
  # the signal to drop this overlay.
  ladybird = prev.ladybird.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace Meta/CMake/sync_rust_ffi_header.cmake \
        --replace-fail \
          'file(GLOB root_output_files "''${CARGO_BUILD_SCRIPT_DIR}/''${CRATE_NAME}-*/root-output")' \
          'file(GLOB root_output_files "''${CARGO_BUILD_SCRIPT_DIR}/''${CRATE_NAME}-*/root-output" "''${CARGO_BUILD_SCRIPT_DIR}/''${CRATE_NAME}/*/run/root-output")'
    '';
  });
}
