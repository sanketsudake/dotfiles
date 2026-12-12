# coffee wraps macOS caffeinate; Omarchy has its own idle toggle.
{ config, lib, ... }:
{
  home.file = {
    ".local/bin/wt" = {
      source = ../../packages/bin/dot-local/bin/wt;
      executable = true;
    };
    ".local/bin/project" = {
      source = ../../packages/bin/dot-local/bin/project;
      executable = true;
    };
    ".local/bin/browser-endpoint" = {
      source = ../../packages/claude/scripts/browser-endpoint.sh;
      executable = true;
    };
  }
  // lib.optionalAttrs (!config.dotfiles.omarchy) {
    ".local/bin/coffee" = {
      source = ../../packages/bin/dot-local/bin/coffee;
      executable = true;
    };
  };
}
