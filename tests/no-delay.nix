{
  name = "Startup without delay tests for NixOS";

  defaults = {
    imports = [
      ./shared.nix
    ];

    services.flatpak = {
      # Dummy delay to simulate package installation.
      preRemotesCommand = "sleep 10s";
      preInstallCommand = "sleep 10s";
      preSwitchCommand = "sleep 10s";
    };
  };

  nodes = {
    no-graphical-no-delay = { };
    yes-graphical-no-delay = {
      systemd.targets."graphical".enable = true;
      services.flatpak.runWithoutGui = false;
    };
  };

  testScript = ''
    no_graphical_no_delay.succeed("systemctl show manage-flatpaks-activation.service -p After | grep -q multi-user.target")
    no_graphical_no_delay.fail("systemctl show manage-flatpaks-activation.service -p Before | grep -q multi-user.target")
    no_graphical_no_delay.wait_for_unit("begin.target")
    no_graphical_no_delay.wait_for_unit("multi-user.target", timeout=10)
    no_graphical_no_delay.require_unit_state("manage-flatpaks-activation.service", "activating")

    yes_graphical_no_delay.succeed("systemctl show manage-flatpaks-activation.service -p After | grep -q graphical.target")
    yes_graphical_no_delay.fail("systemctl show manage-flatpaks-activation.service -p Before | grep -q graphical.target")
    yes_graphical_no_delay.wait_for_unit("multi-user.target")
    yes_graphical_no_delay.require_unit_state("graphical.target", "inactive")
    yes_graphical_no_delay.start_job("graphical.target")
    yes_graphical_no_delay.wait_for_unit("begin.target")
    yes_graphical_no_delay.wait_for_unit("graphical.target", timeout=10)
    yes_graphical_no_delay.require_unit_state("manage-flatpaks-activation.service", "activating")
  '';
}
