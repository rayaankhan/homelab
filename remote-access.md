# Remote access from Android

Control this Ubuntu desktop from an Android phone. The screen uses the Windows App. A shell uses SSH. On the home Wi-Fi the phone uses the laptop's `192.168.1.x` address. Away from home it uses the Tailscale address. Setup for Tailscale itself is in the Jellyfin guide: [Away from home with Tailscale](jellyfin/README.md#5-away-from-home-with-tailscale).

This laptop is Ubuntu 26.04 with GNOME on Wayland. `gnome-remote-desktop` is already installed. The laptop has to stay awake. Sleep stops the Wi-Fi, so neither mode answers while the machine is suspended. Idle suspend is off on battery and on AC. Closing the lid still suspends.

## 1. Turn on desktop sharing

On the laptop, open **Settings → System → Remote Desktop** and turn on **Desktop Sharing**. Set a username and password there. Those are the remote-desktop credentials. On this machine the username is `rayaan`.

Remote desktop then listens on port `3389`.

## 2. Allow the home network through the firewall

`ufw` is on, and its default is to drop incoming connections. Remote desktop can be listening and the phone still gets error `0x204`, which means the phone never reached port `3389`.

Allow that port from the home subnet only:

```bash
sudo ufw allow from 192.168.1.0/24 to any port 3389 proto tcp
```

This does not turn the firewall off. Devices on `192.168.1.1`–`192.168.1.254` can open port `3389`. Everyone else stays blocked. Check the laptop's current address with `ip -4 -br addr show wlp2s0`. It was `192.168.1.11` when this was set up. DHCP can change the last number.

The phone has to be on this same Wi-Fi, not on mobile data, and not on a VPN. Its address needs to start with `192.168.1.`.

## 3. Connect with Windows App

Install **Windows App** from the Play Store. The sign-in screen is for a work or school account. Skip it. A personal Microsoft account cannot sign in, and a PC connection does not need one.

Tap **+** and choose **PC connection**:

| Field | Value |
|---|---|
| PC name | `192.168.1.11`, or whatever `ip` shows now |
| User account | `rayaan` |
| Friendly name | anything, for example `Ubuntu` |
| Admin mode | off |
| Swap mouse buttons | off |
| Gateway | No gateway |
| Don't use for local address | off |

Leave device, audio, and display settings as they are. The password is the one from **Settings → System → Remote Desktop**, entered when the app asks.

## 4. Touch controls

The app turns a few touches into mouse actions. It has no gesture for changing windows.

| Touch | What the laptop does |
|---|---|
| One finger tap | Left click |
| One finger tap and hold | Right click |
| Two finger drag | Scroll |
| Two finger pinch | Zoom the view on the phone |

To switch windows, open the connection bar at the top of the session and tap the keyboard icon. Hold **Alt** and tap **Tab**. The **Windows** key on that row opens the GNOME overview.

## 5. Away from home

Follow [Away from home with Tailscale](jellyfin/README.md#5-away-from-home-with-tailscale) so both devices are on the same Tailscale network. On this laptop that is `sudo tailscale up`, then the Tailscale app on the phone with the same account.

The home-network firewall rule does not match a Tailscale address. A phone on Tailscale arrives as `100.x.x.x` on the `tailscale0` interface, so `0x204` comes back until this rule exists:

```bash
sudo ufw allow in on tailscale0 to any port 3389 proto tcp
```

That allows port `3389` only for traffic that comes in through Tailscale.

In Windows App, set the PC name to the address from `tailscale ip -4`. On this laptop that is `100.126.237.124`. Leave the user as `rayaan`. Keep the `192.168.1.11` entry for the home Wi-Fi.

Do not forward port `3389` on the router. Tailscale is the path from outside the home network.

## 6. Terminal

SSH is a shell on the laptop, not the desktop. The login is the Linux user `rayaan` and that account's password, not the remote-desktop password from step 1.

**Settings → System → Secure Shell** is only an on/off switch for a service that is already installed. Turning it on does not install anything. With the package missing, the switch stayed on and port `22` was still closed. Leave that switch off. The terminal commands below are what made Termux work.

Install the server and allow port `22` from the home subnet and from Tailscale. Installing `openssh-server` also starts the service. Do not open `22` to the rest of the internet, and do not forward it on the router.

```bash
sudo apt install -y openssh-server
sudo systemctl enable --now ssh
sudo ufw allow from 192.168.1.0/24 to any port 22 proto tcp
sudo ufw allow in on tailscale0 to any port 22 proto tcp
```

On the phone, install **Termux**. Inside Termux:

```bash
pkg install openssh
ssh rayaan@192.168.1.11
```

Away from home, with Tailscale connected on the phone:

```bash
ssh rayaan@100.126.237.124
```

The first connection asks you to accept the laptop's host key. Type `yes`, then the Linux password. `exit` closes the session. This worked from Termux with Secure Shell left off.

## 7. Desktop Sharing and Remote Login

Both switches are under **Settings → System → Remote Desktop**. Both start GNOME Remote Desktop on this laptop. The phone does not run Ubuntu. It sends taps and keystrokes and receives a picture of a session running here. The firewall rules above still apply. These switches do not open port `3389`.

| | Desktop Sharing | Remote Login |
|---|---|---|
| What the phone sees | The desktop already on the laptop screen | A new login, as if you sat down at the laptop |
| When it works | `rayaan` is already logged in | `rayaan` is logged out, and the laptop is awake at the login screen |
| What starts it | A service inside the logged-in session | A system service that is up before anyone signs in |

Ubuntu allows one graphical session for `rayaan`. If you are logged in on the laptop, Remote Login shows **Session Already Running**. Choose **Cancel**. **Force Stop** quits the open apps and can lose unsaved work. Log out from the power menu when you actually want Remote Login.

If both switches are on, Remote Login keeps port `3389` and Desktop Sharing moves to another port, usually `3390`. The Windows App entry for `3389` then opens the login screen instead of the current desktop. Turn Remote Login off to put Desktop Sharing back on `3389`.

### Turn Remote Login on

In **Settings → System → Remote Desktop → Remote Login**, unlock the panel and switch **Remote Login** on. Use the username and password shown there. They can differ from the Desktop Sharing credentials.

Save your work and log out. Leave the laptop open on the login screen. In Windows App, connect to `192.168.1.11` or, with Tailscale, `100.126.237.124`, and enter those Remote Login credentials. The phone shows the Ubuntu login screen. Sign in as `rayaan`.

The same thing from a terminal, with your own password in place of the placeholder:

```bash
sudo grdctl --system rdp set-credentials 'rayaan' 'the-password'
sudo grdctl --system rdp enable
sudo systemctl enable --now gnome-remote-desktop
```

Desktop Sharing from a terminal:

```bash
grdctl rdp set-credentials 'rayaan' 'the-password'
grdctl rdp enable
systemctl --user enable --now gnome-remote-desktop
```

### Sound

Windows App on Android does not receive the sound. Each connection logs `Client cannot handle graphics and audio simultaneously. Disabling audio output redirection`. The app can draw the desktop, and GNOME Remote Desktop then refuses to attach audio to that connection. **Play sound on this device** does not change it, and `grdctl` has no audio switch. The video keeps playing on the laptop, and the sound stays there.

## 8. Phone as a mouse

This uses the laptop screen in front of you. It is not the Windows App session. The laptop runs the GSConnect extension. The phone runs the KDE Connect app.

```bash
sudo apt install -y gnome-shell-extension-gsconnect
sudo ufw allow from 192.168.1.0/24 to any port 1714:1764 proto udp
sudo ufw allow from 192.168.1.0/24 to any port 1714:1764 proto tcp
sudo ufw allow in on tailscale0 to any port 1714:1764 proto udp
sudo ufw allow in on tailscale0 to any port 1714:1764 proto tcp
```

Log out of the Ubuntu desktop and back in, then:

```bash
gnome-extensions enable gsconnect@andyholmes.github.io
```

On the phone, install **KDE Connect**. The laptop does not appear in the list by itself. Use **Add device by IP**.

It works over Tailscale. Tailscale has to be connected on both devices. Add `100.126.237.124`. Accept the pair request from the notification list on the laptop (click the clock). The GSConnect icon then shows in the top bar. In the phone app, open the paired laptop and use the mouse and keyboard control. Slide to move the pointer, tap to click.

It does not work on the home Wi-Fi. Adding `192.168.1.11` can report that the ping succeeded, and the laptop still does not show under connected devices. The reason is not known yet. The firewall was not the cause: this was also tried with `ufw` inactive. Use the Tailscale address.

## 9. Lid close

Not tested. Kept here so the commands are written down. Idle suspend is already off. These would also stop a closed lid from suspending.

For the logged-in session:

```bash
gsettings set org.gnome.settings-daemon.plugins.power lid-close-ac-action 'nothing'
gsettings set org.gnome.settings-daemon.plugins.power lid-close-battery-action 'nothing'
```

At the login screen, before anyone has signed in, systemd can still suspend on lid close:

```bash
sudo mkdir -p /etc/systemd/logind.conf.d
sudo tee /etc/systemd/logind.conf.d/lid.conf >/dev/null <<'EOF'
[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
EOF
sudo systemctl restart systemd-logind
```
