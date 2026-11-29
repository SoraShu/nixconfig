{...}: {
  programs.nh = {
    enable = true;
    # Pass the checkout explicitly via just, or use `nh home switch .`.
    clean.enable = true;
  };
}
