{
  config,
  lib,
  pkgs,
  ...
}: {
  #- enable initial nvidia driver and cuda
  nixpkgs.config.cudaSupport = true;
  services.xserver.videoDrivers = ["nvidia"];

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        monado-vulkan-layers
        low-latency-layer
      ];
    };

    #- alot of these are taken from another flake with some extras or removals
    #-- https://gitlab.com/fazzi/nixohess/-/blob/main/modules/hardware/nvidia.nix
    #--- highly recommend looking at this at least for the vram fix. memory leaks <<< no memory leaks

    nvidia = {
      #- patch driver with niceities/necessities from aur/cachyos
      #-- one could fetchpatch these, but shas are a pita, localize them
      package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
        version = "580.196.11";
        sha256_64bit = "sha256-/8mehS0xzA0B0kajU3TI/xgDW0rbMo6tTNBu+HjaxX4=";
        sha256_aarch64 = "sha256-OEmotMtzovJ/jjGL6z+Dm9ClpbVqyS89yykymgvGzAQ=";
        openSha256 = "sha256-A2N5vzN2ytANW/XN7JxdnGeGK3hl/TTJTwr7NdUPg+E=";
        usePersistenced = false;
        useSettings = false;
        patchFlags = [
          "-Np1"
          "-d kernel"
        ];
        patches = [
          ./580xx-patches/0001-Enable-atomic-kernel-modesetting-by-default.patch
          ./580xx-patches/0002-fix-hw-cursor-kde.patch
          #- break glass incase nvidia breaks after december 20th
          # ./580xx-patches/0003-Fix-build-on-Linux-7.4.patch
          ./580xx-patches/0005-uvm-Guard-bottom-half-queue-flush-on-suspend.patch
        ];
      };
      open = false;

      powerManagement.enable = true;
      nvidiaSettings = false;
      moduleParams = {
        nvidia = {
          "NVreg_RegistryDwords=RmEnableAggressiveVblank" = 1;
          "NVreg_EnablePCIeGen3" = 1;
          "NVreg_UsePageAttributeTable" = 1;
        };
        nvidia-modeset.disable_vrr_memclk_switch = 1;
      };
    };
  };
  environment = {
    variables = {
      #- shader cache
      __GL_SHADER_DISK_CACHE = 1;
      __GL_SHADER_DISK_CACHE_SIZE = 24 * 1024 * 1024 * 1024;
      __GL_SHADER_DISK_CACHE_PATH = "$HOME/.cache/nv";

      #- cuda cache
      CUDA_CACHE_PATH = "$HOME/.cache/nv";
      CUDA_DISABLE_PERF_BOOST = 1;

      #- fix hw acceleration
      __EGL_VENDOR_LIBRARY_CONFIG_DIRS = "/run/opengl-driver/share/glvnd/egl_vendor.d/";
      __EGL_EXTERNAL_PLATFORM_CONFIG_DIRS = "/run/opengl-driver/share/egl/egl_external_platform.d/";
    };

    etc = {
      "nvidia/nvidia-application-profiles-rc.d/50-vram-alloc-fixes.json".text = let
        apps = [
          "noctalia"
          "wlroots"
          "umbriel"
          "kitty"
          "electron"
          "vivaldi-bin"
          "obs"
          "steam"
          "mocktail"
          "zed-editor"
          "celluloid"
        ];
        #- wrapped variant creation. read above nix flake
        names =
          lib.concatMap (n: [
            n
            ".${n}-wrapped"
          ])
          apps;
      in
        builtins.toJSON {
          rules = [
            {
              pattern = {
                op = "or";
                sub =
                  map (matches: {
                    feature = "procname";
                    inherit matches;
                  })
                  names;
              };
              profile = "No VidMem Reuse";
            }
          ];
        };

      "nvidia/nvidia-application-profiles-rc.d/51-dont-nerf-cuda-perf.json".text = builtins.toJSON {
        rules = [
          {
            pattern = [];
            profile = "CudaNoStablePerfLimit";
          }
        ];
      };
    };
  };

  #- wivrn variables
  services.wivrn.monadoEnvironment = {
    XRT_COMPOSITOR_FORCE_NVIDIA_DISPLAY = "NVIDIA";
    XRT_COMPOSITOR_USE_PRESENT_WAIT = "1";
    XRT_COMPOSITOR_FORCE_WAYLAND_DIRECT = "1";
    U_PACING_COMP_TIME_FRACTION_PERCENT = "90";
  };

  #- force plymouth to work
  boot.initrd.kernelModules = [
    "nvidia"
    "nvidia-drm"
    "nvidia-uvm"
    "nvidia-modeset"
  ];
}
