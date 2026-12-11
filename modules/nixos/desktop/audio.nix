_: {
  # :: SECURITY {
  security.rtkit.enable = true;
  # :: }

  # :: SERVICES {
  services.pipewire = {
    enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
    pulse.enable = true;
  };
  # :: }
}
