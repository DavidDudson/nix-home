{
  config,
  lib,
  pkgs,
  overbridge,
  ...
}:

let
  # The overbridge marketplace shipped in the pinned flake input. A directory
  # source tracks flake.lock exactly and is the same registration overbridge
  # itself uses, so `overbridge start` finds no mismatched marketplace.
  overbridgeMarketplace = "${
    overbridge.packages.${pkgs.stdenv.hostPlatform.system}.default
  }/share/overbridge";

  # Status line configuration for Claude Code. The script itself is installed by
  # home/home.nix as `.claude/statusline.sh`; keep the two in step.
  statusLineConfig = {
    statusLine = {
      type = "command";
      command = "bash ${config.home.homeDirectory}/.claude/statusline.sh";
      padding = 0;
    };
  };

  # User-scope MCP servers, loaded in every session. Deliberately empty: each
  # server's tool names and instructions cost context in every session, and the
  # old set only duplicated built-ins (gh/git via Bash, Read/Edit, WebFetch,
  # file memory, extended thinking, claude-in-chrome). Add one only for a
  # capability Claude Code lacks, and prefer `optInServers`.
  userServers = { };

  # Opt-in servers, each written to ~/.claude/mcp/<name>.json and loaded only
  # where needed: `claude --mcp-config ~/.claude/mcp/gameart.json`. Kept out of
  # user scope so their tools cost nothing in sessions that never use them.
  optInServers = {
    # Game-art wrapper: tuned ComfyUI workflows exposed as discrete tools.
    # Backgrounds/panels run Z-Image-Turbo (8 steps, ~3s), sprites and icons
    # stay on SDXL where the style LoRAs are, generate_layered emits real RGBA
    # layers via Qwen-Image-Layered, generate_text_art runs Ideogram 4 for
    # legible in-image text, and generate_best/critique let qwen3-vl pick the
    # winner out of a batch. Requires the `comfyui` launcher on :8188 and, for
    # the judge, ollama on :11434. `health` reports which weights are present.
    # See home/local-ai/gameart-mcp for the implementation.
    gameart = {
      command = "gameart-mcp";
      env = {
        COMFY_URL = "http://127.0.0.1:8188";
        GAMEART_OUTPUT_DIR = "\${HOME}/.local/share/gameart-mcp/output";
        # Civitai's game-icon-institute LoRA is geo-blocked in AU. Substitute
        # an HF-hosted 3d-icon SDXL LoRA (8glabs/3d-icon-sdxl-lora).
        GAMEART_ICON_LORA = "3d-icon-sdxl-lora.safetensors";
        # Comfy-Org/BiRefNet in models/background_removal/ -- gives icons and
        # sprites a real alpha channel instead of a keyed dark backdrop.
        GAMEART_BG_REMOVAL_MODEL = "birefnet.safetensors";
        # Local vision model that scores candidate renders (generate_best).
        GAMEART_VLM_MODEL = "qwen3-vl:8b";
        OLLAMA_URL = "http://127.0.0.1:11434";
      };
    };
  };

  # Plugins Nix guarantees. Merged into settings.json, so plugins installed at
  # runtime via /plugin survive; Claude Code fetches the marketplace on start.
  pluginsConfig = {
    extraKnownMarketplaces.humanizer.source = {
      source = "github";
      repo = "blader/humanizer";
    };
    extraKnownMarketplaces.overbridge.source = {
      source = "directory";
      path = overbridgeMarketplace;
    };
    enabledPlugins = {
      "humanizer@humanizer" = true;
      "overbridge@overbridge" = true;
      "overbridge-review@overbridge" = true;
      # Off: the old ws plugin; its ws:ship-pr, ws:workspace and ws:workspace-admin
      # skills duplicate the overbridge: ones and cost listing tokens every session.
      "ws@ws" = false;
      # Off: duplicates of built-ins (/code-review, /simplify, gh via Bash) or
      # unused, and each lists its skills and agents in every session.
      "github@claude-plugins-official" = false;
      "context7@claude-plugins-official" = false;
      "code-review@claude-plugins-official" = false;
      "code-simplifier@claude-plugins-official" = false;
      "feature-dev@claude-plugins-official" = false;
      # Off: no invocations in 168 h of `overbridge history --by skills`.
      "frontend-design@claude-plugins-official" = false;
      "claude-md-management@claude-plugins-official" = false;
    };
  };

  # Plugins force-installed and force-updated on every switch, so the
  # overbridge skills always match the pinned overbridge. Marketplace name ->
  # `claude plugin marketplace add` source; plugin ids are `name@marketplace`.
  syncPluginsConfig = {
    marketplaces = {
      humanizer = "blader/humanizer";
      overbridge = overbridgeMarketplace;
    };
    plugins = [
      "humanizer@humanizer"
      "overbridge@overbridge"
      "overbridge-review@overbridge"
    ];
  };

  # Usage: Opus 5.6 plans, Sonnet 5.6 executes (opusplan). The alias env vars pin
  # opus, sonnet and opusplan to the 5.6 ids, so a Claude Code bump cannot move them.
  # claude.ai connectors (Gmail, Drive,
  # Calendar, Docs) stay on claude.ai and out of Claude Code sessions.
  usageConfig = {
    model = import ./claude-model.nix;
    # Built-in Concise style: -29% output tokens vs default in the caveman audit,
    # without per-prompt hook injection.
    outputStyle = "Concise";
    # Compact at 300k tokens: 30% of the 1M window. settings.json takes tokens, not a percent.
    autoCompactWindow = 300000;
    env = {
      ENABLE_CLAUDEAI_MCP_SERVERS = "false";
      ANTHROPIC_DEFAULT_OPUS_MODEL = "claude-opus-5-6";
      ANTHROPIC_DEFAULT_SONNET_MODEL = "claude-sonnet-5-6";
    };
    # Skill listing was ~6.8k tokens per session. Drop claude.ai account skills
    # (anthropic-skills:*: docx, pdf, widgets, morning, ...) and the bundled
    # skills with no invocations in 168 h. Kept: code-review (used by mob-review).
    syncClaudeAiSkills = false;
    skillOverrides = {
      claude-api = "off";
      init = "off";
      keybindings-help = "off";
      loop = "off";
      plugin-authoring = "off";
      run = "off";
      schedule = "off";
      security-review = "off";
      simplify = "off";
      update-config = "off";
    };
  };

  # Top-level ~/.claude.json keys (besides mcpServers) that Nix owns.
  claudeJsonConfig = {
    claudeInChromeDefaultEnabled = true;
  };

  # Permission rules for Claude Code.
  permissionsConfig = {
    permissions = {
      allow = [
        "Bash(sudo nixos-rebuild switch)"
        "Bash(sudo nixos-rebuild switch --upgrade)"
        # Read-only inspection. ls and plain git status/log/diff are already
        # built-in read-only, so they are not listed. Flags that execute or
        # write are denied below.
        "Bash(bat *)"
        "Bash(eza *)"
        "Bash(fd *)"
        "Bash(rg *)"
        "Bash(git branch)"
        "Bash(git branch --show-current)"
        "Bash(git branch --list *)"
        "Bash(git branch -a)"
        "Bash(git branch -r)"
        "Bash(git branch -vv)"
        "Bash(git fetch origin)"
        "Bash(git fetch origin *)"
        "Bash(gh issue view *)"
        "Bash(gh issue list *)"
        "Bash(gh pr checks *)"
        "Bash(gh pr diff *)"
        "Bash(gh pr list *)"
        "Bash(gh pr view *)"
        "Bash(gh run list *)"
        "Bash(gh run view *)"
        "Bash(overbridge history *)"
        "Bash(overbridge pr-checks *)"
        "Bash(overbridge status *)"
        "Bash(overbridge whoami *)"
        # Workspace agents reach these as native tools; the guard sends their CLI
        # form back, so the read-only ones need their own entries.
        "mcp__overbridge__gh_issues"
        "mcp__overbridge__history"
        "mcp__overbridge__pr_checks"
        "mcp__overbridge__pr_status"
        "mcp__overbridge__status"
        "mcp__overbridge__whoami"
      ];
      deny = [
        "Bash(sudo *)"
        # Allowed tools whose flags run programs or write files.
        "Bash(bat * --pager*)"
        "Bash(fd * -x *)"
        "Bash(fd * -X *)"
        "Bash(fd * --exec*)"
        "Bash(rg * --pre*)"
        "Bash(git fetch * --upload-pack*)"
        "Bash(git fetch * -u *)"
      ];
    };
  };

  # Claude Code splits its configuration across two files, and which key belongs
  # where is not negotiable:
  #
  #   ~/.claude.json           user-scope `mcpServers` (plus project state)
  #   ~/.claude/settings.json  statusLine, permissions, model, plugins, ...
  #
  # `mcpServers` is not a settings.json key at all -- writing it there is
  # silently ignored, which is exactly how this config sat inert.

  mcpServersJson = pkgs.writeText "claude-mcp-servers.json" (
    builtins.toJSON { mcpServers = userServers; }
  );

  # The keys that genuinely belong in settings.json.
  settingsJson = pkgs.runCommand "claude-settings.json" { nativeBuildInputs = [ pkgs.jq ]; } ''
    jq -s 'reduce .[] as $part ({}; . * $part)' \
      ${pkgs.writeText "statusline.json" (builtins.toJSON statusLineConfig)} \
      ${pkgs.writeText "permissions.json" (builtins.toJSON permissionsConfig)} \
      ${pkgs.writeText "plugins.json" (builtins.toJSON pluginsConfig)} \
      ${pkgs.writeText "usage.json" (builtins.toJSON usageConfig)} \
      > $out
  '';

  claudeJsonExtra = pkgs.writeText "claude-json-extra.json" (builtins.toJSON claudeJsonConfig);

  mergeScript = pkgs.writeShellApplication {
    name = "claude-config-merge";
    runtimeInputs = [
      pkgs.jq
      pkgs.coreutils
    ];
    text = builtins.readFile ./claude-config-merge.sh;
  };

  syncPluginsScript = pkgs.writeShellApplication {
    name = "claude-plugins-sync";
    runtimeInputs = [
      pkgs.jq
      pkgs.coreutils
    ];
    text = builtins.readFile ./claude-plugins-sync.sh;
  };

in
{
  home = {
    # Merge rather than symlink: Claude Code writes to both target files at
    # runtime, so a read-only store symlink would break it. See the script for the
    # ownership rules and how servers removed from Nix get cleaned up.
    activation.claudeConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      $DRY_RUN_CMD ${lib.getExe mergeScript} ${mcpServersJson} ${settingsJson} ${claudeJsonExtra}
    '';

    # Runs after the settings merge. Needs `claude` on PATH; warns and carries on
    # when it is missing or offline, so a switch never fails on it.
    activation.claudePlugins = lib.hm.dag.entryAfter [ "claudeConfig" ] ''
      $DRY_RUN_CMD ${lib.getExe syncPluginsScript} ${pkgs.writeText "claude-sync-plugins.json" (builtins.toJSON syncPluginsConfig)}
    '';

    file = lib.mapAttrs' (
      name: server:
      lib.nameValuePair ".claude/mcp/${name}.json" {
        source = pkgs.writeText "claude-mcp-${name}.json" (
          builtins.toJSON { mcpServers.${name} = server; }
        );
      }
    ) optInServers;
  };
}
