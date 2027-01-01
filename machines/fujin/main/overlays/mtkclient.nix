final: prev: {
  # mtkclient's v2.1.4.1 tag still says `version = "2.1.4"` in pyproject.toml,
  # so nixpkgs' new pythonMetadataCheckPhase fails the build (derivation
  # version 2.1.4.1 != .dist-info 2.1.4). pyprojectVersionPatchHook rewrites
  # pyproject.toml to the derivation version. The hook errors out once the
  # versions already match, which is the signal to drop this overlay
  # (i.e. when nixpkgs fixes the package or bumps mtkclient).
  mtkclient = prev.mtkclient.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ])
      ++ [ prev.python3Packages.pyprojectVersionPatchHook ];
  });
}
