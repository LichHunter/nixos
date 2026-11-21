{ config, lib, pkgs, ... }:

with lib;

let
  cfg = config.dov.ollama;
in {
  options.dov.ollama = {
    enable = mkEnableOption "ollama with Open WebUI (local LLM stack)";

    loadModels = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "richardyoung/qwen3-14b-abliterated:iq4_xs" ];
      description = "Models pulled automatically after ollama starts.";
    };

    webuiPort = mkOption {
      type = types.port;
      default = 8080;
      description = "Port for Open WebUI (bound to 127.0.0.1).";
    };

    package = mkPackageOption pkgs "ollama-cuda" { };
  };

  config = mkIf cfg.enable {
    services.ollama = {
      enable = true;
      inherit (cfg) package loadModels;
    };

    services.open-webui = {
      enable = true;
      port = cfg.webuiPort;
      environment = {
        OLLAMA_BASE_URL = "http://127.0.0.1:11434";
        ENABLE_OLLAMA_API = "True";
        # Web search (agentic search_web/fetch_url tools); duckduckgo needs no
        # API key. Names per open-webui 0.13 config. The default ddgs backend
        # ("duckduckgo") gets 202 anti-bot responses from html.duckduckgo.com;
        # "lite" (lite.duckduckgo.com) passes.
        ENABLE_WEB_SEARCH = "True";
        WEB_SEARCH_ENGINE = "duckduckgo";
        DDGS_BACKEND = "lite";
      };
    };
  };
}
