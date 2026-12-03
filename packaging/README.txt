Surf Ace compositor for x86-64 GNU/Linux
========================================

The compositor uses the appliance's systemd user session, seatd and runtime
libraries for DRM/GBM, libinput, libseat, libudev and xkbcommon. The package is
built against the Ubuntu 24.04 userspace.

The archive contains the following files and suggested user install paths:

  surf-ace-compositor          ~/.local/bin/surf-ace-compositor
  launch-host-seatd.sh          ~/.local/libexec/surf-ace-compositor/launch-host-seatd.sh
  surf-ace-compositor.service  ~/.config/systemd/user/surf-ace-compositor.service
  compositor.env.example      ~/.config/surf-ace/compositor.env

On an existing appliance, keep its service, seatd launcher and client settings
and point the existing launcher at the newly staged binary. For a new setup,
edit the example config for the installed Surf Ace executable, Wayland display
and client port before starting the service. The account must have access to
the seatd socket. The launcher inherits the user session's XDG_RUNTIME_DIR.
