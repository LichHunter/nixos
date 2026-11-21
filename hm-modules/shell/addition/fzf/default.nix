{ config, lib, pkgs, ... }:

with lib;

let cfg = config.dov.shell.addition.fzf;
in {
  options.dov.shell.addition.fzf.enable = mkEnableOption "fzf configuration";

  config = mkIf cfg.enable {
    programs.fzf = {
      enable = cfg.enable;
      enableZshIntegration = config.dov.shell.zsh.enable;
      tmux.enableShellIntegration = config.dov.shell.addition.tmux.enable;
    };

    # fzf colors normally travel via home.sessionVariables, which is sourced
    # only once per environment tree (`__HM_SESS_VARS_SOURCED` guard): shells
    # spawned by a terminal started before a theme-switch keep the previous
    # palette until relogin. Re-exporting from .zshrc applies the active
    # generation's colors to every new shell instead.
    programs.zsh.initContent = mkIf config.dov.shell.zsh.enable
      (let
        fzfOpts = config.home.sessionVariables.FZF_DEFAULT_OPTS or null;
      in
        optionalString (isString fzfOpts) ''
          export FZF_DEFAULT_OPTS=${escapeShellArg fzfOpts}
        '');
  };
}
