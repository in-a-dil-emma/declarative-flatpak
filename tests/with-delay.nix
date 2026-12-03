{
  name = "Startup delay tests for NixOS";

  defaults = {
    imports = [
      ./shared.nix
    ];

    services.flatpak = {
      # Dummy delay to simulate package installation.
      preRemotesCommand = "sleep 10s";
      preInstallCommand = "sleep 10s";
      preSwitchCommand = "sleep 10s";
      delayStartup = true;
    };
  };

  nodes = {
    no-graphical-yes-delay = { };
    yes-graphical-yes-delay = {
      systemd.targets."graphical".enable = true;
      services.flatpak.runWithoutGui = false;
    };
  };

  testScript = ''
    no_graphical_yes_delay.fail("systemctl show manage-flatpaks-activation.service -p After | grep -q multi-user.target")
    no_graphical_yes_delay.succeed("systemctl show manage-flatpaks-activation.service -p Before | grep -q systemd-user-sessions.service")
    no_graphical_yes_delay.wait_for_unit("begin.target")
    no_graphical_yes_delay.wait_for_unit("multi-user.target", timeout=120)
    no_graphical_yes_delay.require_unit_state("manage-flatpaks-activation.service", "inactive")

    yes_graphical_yes_delay.fail("systemctl show manage-flatpaks-activation.service -p After | grep -q graphical.target")
    yes_graphical_yes_delay.succeed("systemctl show manage-flatpaks-activation.service -p Before | grep -q display-manager.service")
    yes_graphical_yes_delay.wait_for_unit("multi-user.target")
    yes_graphical_yes_delay.require_unit_state("graphical.target", "inactive")
    yes_graphical_yes_delay.start_job("graphical.target")
    yes_graphical_yes_delay.wait_for_unit("begin.target")
    yes_graphical_yes_delay.wait_for_unit("graphical.target", timeout=120)
    yes_graphical_yes_delay.require_unit_state("manage-flatpaks-activation.service", "inactive")
  '';
}
