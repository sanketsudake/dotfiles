# Use the same upstream release for the CLI, Copilot marketplace and skills.
# When updating, also bump the Pi npm package in packages/pi/agent/settings.json.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  skill =
    lib.findFirst (s: s.name == "plannotator-review") null
      (lib.importTOML ../../sources.toml).skill;
  version = lib.removePrefix "v" skill.ref;
  source = pkgs.fetchFromGitHub {
    owner = "backnotprop";
    repo = "plannotator";
    rev = skill.commit;
    hash = "sha256-uYgWrzTXDBLY/eXdTSg0hWjvlFn4VOFxTU1PzRMEIkE=";
  };
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  defaults = {
    PLANNOTATOR_AI = "disabled";
    PLANNOTATOR_REMOTE = "0";
    PLANNOTATOR_SHARE = "disabled";
  }
  // lib.optionalAttrs isDarwin { PLANNOTATOR_BROWSER = "Helium"; };
  # Release asset per nix system; the hash is the asset's .sha256 in SRI form.
  assets = {
    aarch64-darwin = {
      name = "plannotator-darwin-arm64";
      hash = "sha256-8z4RRFH9GWv/xGqiF0kvxyT+FYKM6GAHYJz+vAitUwQ=";
    };
    x86_64-linux = {
      name = "plannotator-linux-x64";
      hash = "sha256-79sz9OCqFNZufwNYdzoRzEb1tfwiVwnW6sTZ6Nllo1U=";
    };
  };
  asset = assets.${pkgs.stdenv.hostPlatform.system};
  plannotator = pkgs.stdenvNoCC.mkDerivation {
    pname = "plannotator";
    inherit version;
    src = pkgs.fetchurl {
      url = "https://github.com/backnotprop/plannotator/releases/download/v${version}/${asset.name}";
      inherit (asset) hash;
    };
    dontUnpack = true;
    # Bun single-file executable: strip would corrupt the embedded payload;
    # skip fixup too, so the installed bytes match the release asset.
    dontStrip = true;
    dontFixup = true;
    # Safe defaults live in a binary wrapper, so the hook and the /plannotator-*
    # skills get them however Claude Code was started, not only from zsh.
    # --set-default: a value already in the environment still wins.
    #   BROWSER=Helium  -> `open -a Helium <url>`; also skips Glimpse (macOS
    #                      only; Linux falls back to xdg-open)
    #   SHARE=disabled  -> no share links to share.plannotator.ai / paste service
    #   REMOTE=0        -> always bind 127.0.0.1; the server has no auth (#956)
    #   AI=disabled     -> no Ask AI / review agents shelling out to `claude`
    nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
    installPhase = ''
      install -Dm755 $src $out/bin/plannotator
      wrapProgram $out/bin/plannotator ${
        lib.concatStringsSep " " (
          lib.mapAttrsToList (name: value: "--set-default ${name} ${value}") defaults
        )
      }
    '';
    meta.platforms = builtins.attrNames assets;
  };
in
{
  home = {
    packages = [ plannotator ];
    # The Copilot hook calls this exact path. Its marketplace is a local directory.
    file = {
      ".local/bin/plannotator".source = "${plannotator}/bin/plannotator";
      ".local/share/plannotator".source = source;
    };

    # Pi serves its review UI in-process. Give terminal sessions the wrapper defaults.
    sessionVariablesExtra = lib.concatStringsSep "\n" (
      lib.mapAttrsToList (name: value: "export ${name}=\"\${${name}-${value}}\"") defaults
    );

    activation.plannotatorCodexHook = lib.mkIf config.dotfiles.harnesses.codex.enable (
      lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        run ${pkgs.python3}/bin/python3 ${../../scripts/configure-plannotator-hook.py} \
          "''${CODEX_HOME:-$HOME/.codex}/hooks.json" "$HOME/.local/bin/plannotator"
      ''
    );
  };
}
