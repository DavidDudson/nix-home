{
  config,
  lib,
  pkgs,
  overbridge,
  ...
}:

let
  ob = overbridge.packages.${pkgs.stdenv.hostPlatform.system};
  yaml = pkgs.formats.yaml { };

  rootConfig = {
    version = 1;

    # @prs and @reviews only search these owners.
    github-orgs = [ "DavidDudson" ];

    skill-extensions = [ "~/.config/overbridge/skill-extensions" ];

    prices = {
      claude-fable-5-1 = {
        input = 10;
        output = 50;
        cache-write-5m = 12.5;
        cache-write-1h = 20;
        cache-read = 0.25;
      };
      claude-fable-5-2 = {
        input = 8;
        output = 40;
        cache-write-5m = 10;
        cache-write-1h = 16;
        cache-read = 0.2;
      };
      claude-haiku-5-5 = {
        input = 0.1;
        output = 0.5;
        cache-write-5m = 0.125;
        cache-write-1h = 0.2;
        cache-read = 0.01;
      };
      claude-opus-5-5 = {
        input = 4;
        output = 20;
        cache-write-5m = 5;
        cache-write-1h = 8;
        cache-read = 0.2;
      };
      claude-opus-5-6 = {
        input = 4;
        output = 20;
        cache-write-5m = 5;
        cache-write-1h = 8;
        cache-read = 0.2;
      };
      claude-sonnet-5-5 = {
        input = 2;
        output = 10;
        cache-write-5m = 2.5;
        cache-write-1h = 4;
        cache-read = 0.1;
      };
      claude-sonnet-5-6 = {
        input = 2;
        output = 10;
        cache-write-5m = 2.5;
        cache-write-1h = 4;
        cache-read = 0.1;
      };
    };

    # Push events, delivered by modules/services/overbridge-webhook.nix. The
    # file is written by fetch-secrets.
    watch = {
      nudge-thaw = true;

      webhooks = {
        enabled = true;
        secret-command = [
          "${pkgs.coreutils}/bin/cat"
          "${config.home.homeDirectory}/.config/secrets/overbridge_webhook_secret"
        ];
      };
    };

    agent-gate.max-running = 10;
    armada.max-parallel = 6;
    max-workspaces = "off";

    sandbox = {
      web-ports = [
        "47821"
        "4200-4207"
        "3000-3007"
        "54329-54336"
      ];
      rules = [
        {
          id = "git-remote";
          kind = "net";
          match = [
            "git-remote"
          ];
          action = "allow";
        }
        {
          id = "gh-through-ob";
          kind = "exec";
          match = [
            "gh"
          ];
          action = "prompt";
          reason = "use overbridge gh";
        }
        {
          id = "crates";
          kind = "net";
          match = [
            "crates.io"
            "index.crates.io"
            "static.crates.io"
          ];
          action = "allow";
        }
        {
          id = "docs";
          kind = "net";
          match = [
            "doc.rust-lang.org"
            "docs.rs"
            "docs.github.com"
            "code.claude.com"
            "platform.claude.com"
            "web-search"
          ];
          action = "allow";
        }
        {
          id = "files";
          kind = "exec";
          match = [
            "cp"
            "mv"
            "mkdir"
            "rmdir"
            "touch"
            "mktemp"
            "chmod"
            "cmp"
            "readlink"
            "du"
          ];
          action = "allow";
        }
        {
          id = "inspect";
          kind = "exec";
          match = [
            "ps"
            "pgrep"
            "uptime"
            "nproc"
            "free"
          ];
          action = "allow";
        }
        {
          id = "dev-tools";
          kind = "exec";
          match = [
            "rustfmt"
            "taplo"
            "nixfmt"
            "deadnix"
            "statix"
            "magick"
          ];
          action = "allow";
        }
        {
          id = "dep-sources";
          kind = "fs";
          match = [
            "~/.cargo/registry/src"
            "~/.cargo/git/checkouts"
          ];
          action = "allow";
        }
        {
          id = "tool-results";
          kind = "fs";
          match = [
            "~/.claude/projects/-home-ddudson-workspaces-*/tool-results/*"
          ];
          action = "allow";
        }
        {
          id = "loadavg";
          kind = "fs";
          match = [
            "/proc/loadavg"
          ];
          action = "allow";
        }
        {
          id = "artifacts-read";
          kind = "tool";
          match = [
            "mcp__claude-artifacts__guide"
            "mcp__claude-artifacts__describe_type"
            "mcp__claude-artifacts__list_artifacts"
            "mcp__claude-artifacts__read_artifact"
            "mcp__claude-artifacts__get_artifact"
            "mcp__claude-artifacts__list_files"
            "mcp__claude-artifacts__read_file"
            "mcp__plugin_claude-platform_docs__*"
          ];
          action = "allow";
        }
        {
          id = "artifacts-publish";
          kind = "tool";
          match = [
            "mcp__claude-artifacts__publish_files"
            "mcp__claude-artifacts__publish_version"
            "mcp__claude-artifacts__create_from_type"
            "mcp__claude-artifacts__upload_asset"
            "mcp__claude-artifacts__edit_version"
          ];
          action = "allow";
        }
        {
          id = "desktop-input";
          kind = "exec";
          match = [
            "wtype"
            "xdotool"
            "ydotool"
            "pkill"
          ];
          action = "block";
          reason = "types into the desktop or kills other agents' processes";
        }
      ];
    };

    # Applies to every workspace's Claude. Activation is for the user.
    guard.deny = [
      {
        pattern = ''(^|[;&|(])\s*sudo\b'';
        reason = "sudo needs a password; hand the command to the user to run";
      }
    ];

    # Per-repo dev shells beat the direnv default below.
    repos = {
      nix-home.shell = "nix develop -f shell.nix --command";
      overbridge = {
        shell = "nix develop --command";
        # /loop-item workspaces approve their own plans.
        loop.approve = "auto";
        agent.approvals.comments = false;
        check-scope.full-suite-recipes = [
          "rs-test"
          "rs-check"
          "check"
        ];
      };
    };

    defaults = {
      shell = "direnv exec .";

      # Applies to repos without their own overbridge.yml.
      ide = "zed";

      # 28 cores: the stock limits (70% load, 180s) would kill long nix
      # builds and leave most of the machine idle.
      check-queue = {
        max-load-percent = 200;
        max-cpu-percent = 90;
        max-parallel = 12;
        # Heavy checks (nx, tsc, test runners) were the head of the queue:
        # 4 x 4096 MB heap fits the 62 GB machine; 3 more cores at 1 thread each.
        heavy-max-parallel = 4;
        timeout-seconds = 1800;
        stall-seconds = 900;
        wait-seconds = 3600;
      };

      # Sidebar hint only; nothing is iceboxed automatically.
      icebox.idle-days = 7;

      hooks = {
        post-add = "if [ -f .envrc ]; then direnv allow; fi";

        # Refuse to remove a workspace holding commits that exist on no remote.
        # Scoped to HEAD: workspaces share one bare repo, so --branches would
        # include every other workspace's unpushed branches.
        # A HEAD that GitHub holds as a PR head is safe even after the
        # merged branch is deleted. `overbridge rm --force` overrides.
        pre-remove = ''
          unpushed=$(git log HEAD --not --remotes --oneline)
          if [ -n "$unpushed" ] && ! git ls-remote origin 'refs/pull/*/head' | grep -q "^$(git rev-parse HEAD)"; then
            echo "$OVERBRIDGE_REPO has unpushed commits:" >&2
            echo "$unpushed" >&2
            exit 1
          fi
        '';

        post-pr = ''notify-send "overbridge" "$OVERBRIDGE_REPO: PR #$OVERBRIDGE_PR recorded for $OVERBRIDGE_NAME"'';
      };

      buttons = [
        {
          id = "pr";
          label = "PR";
          side = "left";
          url = "https://github.com/DavidDudson/{repo}/pull/{pr}";
          # Hidden until the branch has a PR.
          status = ''[ -n "$OVERBRIDGE_PR" ] && echo "#$OVERBRIDGE_PR"'';
        }
        {
          id = "ci";
          label = "CI";
          side = "left";
          url = "https://github.com/DavidDudson/{repo}/pull/{pr}/checks";
          status = ''
            [ -n "$OVERBRIDGE_PR" ] || exit 0
            gh pr checks "$OVERBRIDGE_PR" --json bucket --jq '
              if any(.[]; .bucket == "fail") then {text: "failing", color: "red"}
              elif any(.[]; .bucket == "pending") then {text: "running", color: "yellow"}
              elif length > 0 then {text: "passing", color: "green"}
              else empty end'
          '';
        }
        {
          id = "check";
          label = "Check";
          run = ''
            cmd=$(overbridge config get commands.lint || overbridge config get commands.test) || exit 0
            if overbridge check -- sh -c "$cmd"; then
              notify-send "overbridge check" "$OVERBRIDGE_REPO passed"
            else
              notify-send -u critical "overbridge check" "$OVERBRIDGE_REPO failed"
            fi
          '';
        }
      ];
    };
  };
in
{
  home = {
    # Multi-repo workspaces (github.com/DavidDudson/overbridge; `ws` is an alias),
    # plus the native window `overbridge gui` opens (`ob-gui`, Linux only).
    packages = [ ob.default ] ++ lib.optional (ob ? gui) ob.gui;

    sessionVariables = {
      OVERBRIDGE_MUX = "tmux";
      # `overbridge` on PATH is a makeWrapper script, so overbridge's own lookup
      # (the folder above the canonical binary that holds .claude-plugin) lands
      # in a store path with no plugins. Name the package outright.
      OVERBRIDGE_PACKAGE = "${ob.default}/share/overbridge";
    };

    # The GUI is off until `[gui] enabled` is true in repos.toml, which
    # `overbridge repo add` also writes, so it cannot be a read-only store file.
    # Append the table once and leave an existing [gui] (and its theme) alone.
    activation.overbridgeGui = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      repos="''${OVERBRIDGE_ROOT:-$HOME/workspaces}/repos.toml"
      if [ -f "$repos" ] && ! ${pkgs.gnugrep}/bin/grep -q '^\[gui\]' "$repos"; then
        printf '\n[gui]\nenabled = true\n' >> "$repos"
      fi
    '';

    # Root config for overbridge workspaces (OVERBRIDGE_ROOT defaults to ~/workspaces).
    file.".local/bin/overbridge-webhook-hooks" = {
      source = ./webhook-hooks.sh;
      executable = true;
    };
    file."workspaces/config.yml".source = yaml.generate "overbridge-config.yml" rootConfig;
  };

  # Skill extensions kept in the dots; see ext/README.md.
  xdg.configFile."overbridge/skill-extensions".source = ./ext;
}
