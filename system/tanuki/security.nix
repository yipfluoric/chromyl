{
  config,
  pkgs,
  lib,
  ...
}: {
  sops = {
    defaultSopsFile = ../../secrets/secrets.yaml;
    age.keyFile = "/persist/var/lib/sops-nix/key.txt";
    secrets.percypasswd = {
      neededForUsers = true;
    };
  };
  users = {
    mutableUsers = false;
    users.percy = {
      isNormalUser = true;
      description = "Percy Van Siclen";
      extraGroups = [
        "input"
        "networkmanager"
        "wheel"
        config.services.seatd.group
        "rtkit"
        "audio"
        "docker"
        "tailscale"
        "nordvpn"
      ];
      shell = pkgs.fish;
      hashedPasswordFile = config.sops.secrets.percypasswd.path;
    };
  };

  #- fish and git
  environment.shells = [pkgs.fish];
  programs = {
    fish.enable = true;
    command-not-found.enable = false;
    nh = {
      enable = true;
      flake = "$HOME/.config/nixos";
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

  #- hardenings
  boot = {
    kernel.sysctl = {
      #- kernel protections
      "kernel.kptr_restrict" = "2";
      "kernel.io_uring_disabled" = 2;

      #- networking protections
      "net.core.bpf_jit_enable" = false;
      "net.ipv4.conf.all.log_martians" = true;
      "net.ipv4.conf.all.rp_filter" = "1";
      "net.ipv4.conf.default.log_martians" = true;
      "net.ipv4.conf.default.rp_filter" = "1";
      "net.ipv4.icmp_echo_ignore_broadcasts" = true;
      "net.ipv4.conf.all.accept_redirects" = false;
      "net.ipv4.conf.all.secure_redirects" = false;
      "net.ipv4.conf.default.accept_redirects" = false;
      "net.ipv4.conf.default.secure_redirects" = false;
      "net.ipv6.conf.all.accept_redirects" = false;
      "net.ipv6.conf.default.accept_redirects" = false;
      "net.ipv4.conf.all.send_redirects" = false;
      "net.ipv4.conf.default.send_redirects" = false;
    };
    blacklistedKernelModules = [
      #- old network protocols
      "ax25"
      "netrom"
      "rose"

      #- really old file systems or insecure ones
      "adfs"
      "affs"
      "bfs"
      "befs"
      "cramfs"
      "efs"
      "erofs"
      "exofs"
      "freevxfs"
      "f2fs"
      "hfs"
      "hpfs"
      "jfs"
      "minix"
      "nilfs2"
      "ntfs"
      "omfs"
      "qnx4"
      "qnx6"
      "sysv"
      "ufs"
    ];
    kernelParams = [
      "slab_nomerge"
      "page_poison=1"
      "page_alloc.shuffle=1"
    ];
  };

  environment.systemPackages = with pkgs; [clamav];
  security = {
    protectKernelImage = true;
    forcePageTableIsolation = true;

    #- auditing
    auditd.enable = true;
    audit = {
      enable = true;
      rules = [
        "-a exit,always -F arch=b64 -S execve"
      ];
    };
    polkit = {
      enable = true;
      extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (subject.isInGroup("wheel"))
            return polkit.Result.YES;
        });
      '';
    };
    sudo-rs = {
      enable = true;
      execWheelOnly = true;
      extraRules = [
        {
          commands = [
            {
              command = "${pkgs.systemd}/bin/systemctl suspend";
              options = ["NOPASSWD"];
            }
            {
              command = "${pkgs.systemd}/bin/reboot";
              options = ["NOPASSWD"];
            }
            {
              command = "${pkgs.systemd}/bin/poweroff";
              options = ["NOPASSWD"];
            }
          ];
          groups = ["wheel"];
        }
      ];
      extraConfig = with pkgs; ''
        Defaults:picloud secure_path="${
          lib.makeBinPath [
            systemd
          ]
        }:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin"
      '';
    };
    rtkit.enable = true;

    pam.services.percy.oo7.enable = true;
  };

  #- ssh gauntlet
  programs = {
    ssh = {
      startAgent = true;
      enableAskPassword = true;
    };
    gnupg = {
      agent = {
        enable = true;
        enableSSHSupport = false;
      };
      dirmngr.enable = true;
    };
  };

  services = {
    gnome.gcr-ssh-agent.enable = lib.mkForce false;
    openssh = {
      enable = true;
      openFirewall = true;
      extraConfig = ''
        AllowTcpForwarding yes
        X11Forwarding no
        AllowAgentForwarding no
        AllowStreamLocalForwarding no
        AuthenticationMethods publickey
      '';
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        ChallengeResponseAuthentication = false;
        PermitRootLogin = "no";
        AllowUsers = ["percy"];
        MaxAuthTries = 3;
        PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
      };
    };
  };
}
