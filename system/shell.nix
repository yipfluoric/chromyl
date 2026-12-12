{
  lib,
  pkgs,
  ...
}: {
  #- fish and git
  environment.shells = [pkgs.fish];
  programs = {
    fish.enable = true;
    command-not-found.enable = false;
    nh = {
      enable = true;
      flake = "$HOME/NixOS";
      clean = {
        enable = true;
        dates = "daily";
        extraArgs = "--keep 5 --optimise";
      };
    };

    git = {
      enable = true;
      lfs.enable = true;
    };
  };

  hjem.users.percy.rum.programs = {
    fish = {
      enable = true;
      config = ''
        set fish_greeting
        microfetch
      '';
      aliases = {
        vi = "micro";
        vim = "micro";
        nano = "micro";
      };
    };

    #- card themed starship
    starship = {
      enable = true;
      integrations.fish.enable = true;
      settings = {
        add_newline = false;
        character = {
          disabled = false;
          error_symbol = "[󱢢](bold fg:red)";
          success_symbol = "[󱢢](bold fg:green)";
        };
        cmd_duration = {
          disabled = false;
          format = "in $duration ";
          min_time = 0;
          show_milliseconds = false;
          show_notifications = false;
          style = "bg:lavender";
        };
        directory = {
          format = "[ $path ]($style)";
          style = "bg:peach fg:crust";
          truncation_length = 3;
          truncation_symbol = "…/";
        };
        format = lib.concatStrings [
          "[󱢩](fg:blue)"
          "$username"
          "$hostname"
          "[ 󱢩 ](fg:green)"
          "$cmd_duration"
          "[󱢩](fg:red)"
          "$directory"
          "$line_break"
          "$character"
        ];
        git_branch = {
          format = "[[ $symbol $branch ](fg:crust bg:yellow)]($style)";
          style = "bg:yellow";
          symbol = "";
        };

        git_status = {
          format = "[[($all_status$ahead_behind )](fg:crust bg:yellow)]($style)";
          style = "bg:yellow";
        };
        hostname = {
          disabled = false;
          format = "[@$hostname]($style)";
          ssh_only = false;
          style = "bg:red fg:crust";
        };
        username = {
          format = "[ $user]($style)";
          show_always = true;
          style_root = "bg:red fg:crust";
          style_user = "bg:red fg:crust";
        };
      };
    };

    tealdeer.enable = true;
  };
}
