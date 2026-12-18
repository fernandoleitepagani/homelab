# host/streaming

Cloud gaming and remote desktop: use the server as a PC from outside the home network. **Sunshine** (host) streams the Hyprland desktop with the NVIDIA hardware encoder; **Moonlight** (client) plays it. All traffic goes over Tailscale. This runs on the host, not in Docker (it needs the GPU, input devices and the desktop session).

**Status:** running (not currently in use). Sources used: Sunshine/Moonlight docs and community write-ups ([Omarchy discussion #179](https://github.com/basecamp/omarchy/discussions/179), [sunshine-hyprland-virtual-display](https://github.com/jhonsnake/sunshine-hyprland-virtual-display), [Moonlight setup guide](https://github.com/moonlight-stream/moonlight-docs/wiki/Setup-Guide)). Package names, option names and ports were not verified on this machine: confirm against `pacman -Ss sunshine` and Sunshine's own docs.

## Constraints
- **Display:** Sunshine captures through KMS/DRM, which expects a connected display. Options, simplest first: (1) lid open with the laptop screen on; (2) an HDMI dummy plug; (3) a Hyprland headless output (see the project above; fragile, and a black frame after suspend is a known issue).
- **Disk encryption:** after a reboot or power loss the disk passphrase must be typed at the laptop before anything (including Moonlight) works.
- **WiFi only:** jitter shows up as stutter. Tailscale must use a **direct** connection (`tailscale ping omarchy-tower` should not say `via DERP`).
- **GPU:** RTX 3050 Ti, 4 GB VRAM, shared with Jellyfin transcoding.
- **Firewall:** `ufw allow in on tailscale0` already covers every Sunshine port (see `../README.md`). Open nothing on the LAN side.

## Steps (on the server; the laptop is the client)
1. **Install Sunshine** (AUR): `yay -S sunshine-bin` (or the `sunshine` package). Check it ships the udev rule for `/dev/uinput` and the KMS capability; if keyboard or mouse input does not work later, add your user to the `input` group and re-login.
2. **Start it as a user service:** `systemctl --user enable --now sunshine`, then `systemctl --user status sunshine`.
3. **Open the web UI** over Tailscale: `https://omarchy-tower:47990` (accept the self-signed certificate) and create the admin user. If it refuses non-local addresses, check Sunshine's `origin_web_ui_allowed` setting.
4. **Install Moonlight on the laptop:** `sudo pacman -S moonlight-qt`. Phone: the Moonlight app.
5. **Pair:** in Moonlight add the host `omarchy-tower` (or its Tailscale IP). It shows a PIN; enter it in the Sunshine web UI, Pin tab.
6. **First test at home, on the same WiFi:** start a desktop stream (the "Desktop" entry), check video, audio, keyboard and mouse.
7. **Test from outside** (phone hotspot): same host name over Tailscale. Check `tailscale ping omarchy-tower` is direct.
8. **Tune** (Moonlight settings): resolution and bitrate to what the connection sustains (start with 1080p60 at 10-15 Mbit/s over the internet), codec H.264 or HEVC.
9. **Games (optional):** install Steam, put the library on `/srv/games` (create it, owned by your user), and add Steam Big Picture as an application in Sunshine.

## Checklist
- [ ] Sunshine installed and running
- [ ] Web UI reachable, admin user created
- [ ] Moonlight paired from the laptop
- [ ] Desktop stream works at home
- [ ] Stream works from outside, connection direct
- [ ] Display solution chosen (lid open, dummy plug, headless)
- [ ] Autostart after reboot confirmed (after typing the disk passphrase)
- [ ] Steam and `/srv/games` (optional)

## Troubleshooting
- **Black frame or empty desktop:** Sunshine captured the wrong or no output. Restart it (`systemctl --user restart sunshine`), and check the display solution.
- **No keyboard or mouse in the stream:** `/dev/uinput` permission (see step 1).
- **Stutter over Tailscale:** relayed connection or WiFi jitter; lower the bitrate, try 720p.
- **Cannot connect at all:** `systemctl --user status sunshine`, then `sudo ufw status` (the `tailscale0` rule must exist).
