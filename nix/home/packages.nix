# CLI packages from nixpkgs (was homebrew brews), migrated in batches —
# see the Nix migration plan. Grouped to mirror the old Brewfile sections.
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  # Own CLIs, built from the flake each repo now exposes. They used to be
  # sanketsudake/tap Homebrew casks (goreleaser-published binaries); nix builds
  # them from the pinned source instead. The inputs track each repo's default
  # branch, not its release tags, so `nix flake update <input>` moves to main
  # HEAD — which may sit ahead of the last tag. Pinning an input to a tag
  # becomes possible once a release carries flake.nix.
  home.packages = [
    inputs.go-portless.packages.${system}.default
  ]
  ++ lib.optional config.dotfiles.harnesses.claude.enable inputs.cc-proxy.packages.${system}.default
  ++ (with pkgs; [
    # --- core CLI (batch 1) ---
    # GNU tools install unprefixed here (brew kept them g-prefixed/off-PATH
    # except grep/make), so sed/find/ls flip to GNU-by-default — deliberate,
    # matching the Brewfile's curated GNU set.
    bash
    coreutils
    findutils
    gnused
    gnugrep
    gnumake
    moreutils
    ripgrep
    tree
    wget

    # --- AI-harness prereqs ---
    jq
    gh

    # --- shell & everyday tools ---
    atuin
    btop
    git-lfs

    # --- modern CLI ---
    fzf
    zoxide
    eza
    bat
    fd
    delta
    yq-go
    jless
    glow
    dust
    lazygit

    # --- media/docs (batch 2) ---
    ffmpeg
    pandoc
    poppler
    qpdf

    # --- Go & build (batch 3) ---
    # comby was dropped entirely (broken in nixpkgs on darwin, unused).
    go
    golangci-lint
    gomplate
    goreleaser
    mage
    protobuf
    jdk
    maven
    sbt
    libpq
    uv
    pipx
    virtualenv
    python314
    rustup # toolchains live in ~/.rustup; run `rustup default stable` once
    nodejs # the node on both hosts (mise's is removed on Omarchy); npm -g installs go to ~/.npm-globals (NPM_CONFIG_PREFIX)
  ])
  # macOS only (here and below): the colima-backed docker client — on Omarchy
  # pacman's docker provides client + engine — and GUI apps with no Linux
  # build. Spliced in at their original positions so the Mac's package order,
  # and with it its home-path derivation, stays unchanged.
  ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin (
    with pkgs;
    [
      colima
      docker-client # brew's "docker" formula is the client too; engine runs in colima
      docker-buildx
    ]
  )
  ++ (with pkgs; [
    # --- containers & kubernetes + cloud (batch 4) ---
    cosign
    kubernetes-helm
    k9s
    kind
    vcluster # virtual Kubernetes clusters inside a host cluster (loft-sh)
    ko
    kustomize
    devspace # devspace.sh: in-cluster dev loops (dev/deploy/enter) over kubectl
    skaffold
    skopeo
    stern
    k6
    mkcert
    kubectx # kubectx + kubens; fuzzy pickers with fzf installed
    kubectl # the client itself; kubecolor shells out to it, so it is required
    kubecolor # colorized kubectl output (aliased to kubectl)
    dive # layer-by-layer container image explorer
    trivy # CVE/misconfig scanner for images, IaC, clusters
    dyff # YAML-aware structural diff (helm/k8s manifests)
    viddy # modern watch with diff highlighting + time travel
    kubeconform # fast k8s manifest schema validation
    lazydocker
    cloudflared
    hugo
  ])
  ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin (
    with pkgs;
    [
      # --- GUI apps (small tools where nixpkgs update lag is harmless;
      # the rest stay casks for timely self-updates) ---
      itsycal
      raycast # launcher + clipboard history + window snapping + extensions
    ]
  )
  ++ (with pkgs; [
    # --- go tools (was manifests/go-tools.txt; the unpackaged rest stays
    # there via make go-install) ---
    delve
    gopls
    gotools # goimports, stringer, deadcode, ...
    gotestsum
    go-mockery
    go-tools # staticcheck
    govulncheck
    go-licenses
    protoc-gen-go
    protoc-gen-go-grpc
  ]);
}
