#!/usr/bin/env python3
"""Baltity Settings: appearance and Baltity component updates."""
import json
import os
import subprocess
import tempfile
import threading
import urllib.request
import urllib.error
import gi

gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, GLib, Gdk

APP_VERSION = "0.1.0"
REPO = "Heyhello358/Baltity-Kernel"
API = f"https://api.github.com/repos/{REPO}/releases/latest"
GREEN = "#9BEA45"
DARK = "#111611"
CARD = "#1b241c"

CSS = """
window { background: #111611; color: #edf4e9; }
.sidebar { background: #151d16; padding: 18px 12px; }
.brand { color: #9bea45; font-size: 22px; font-weight: 800; padding: 8px 10px 24px; }
.nav button { background: transparent; color: #bdc9b8; border: 0; border-radius: 9px; padding: 12px; text-align: left; }
.nav button:hover, .nav button:checked { background: #263426; color: #9bea45; }
h1 { font-size: 27px; font-weight: 750; color: #f3f8ef; }
h2 { font-size: 17px; font-weight: 700; color: #f3f8ef; }
.muted { color: #9aa895; }
.panel { background: #1b241c; border: 1px solid #2b3b2c; border-radius: 14px; padding: 18px; }
button.action { background: #9bea45; color: #14200f; border: 0; border-radius: 9px; padding: 10px 16px; font-weight: 700; }
button.action:hover { background: #b2f36b; }
button:disabled { opacity: 0.55; }
label { color: #edf4e9; }
"""

def installed_version():
    try:
        with open("/etc/baltity-release", encoding="utf-8") as f:
            for line in f:
                if line.lower().startswith("version="):
                    return line.split("=", 1)[1].strip()
    except OSError:
        pass
    return APP_VERSION

def version_tuple(value):
    parts = []
    for item in value.lstrip("v").split("."):
        digits = "".join(c for c in item if c.isdigit())
        parts.append(int(digits or 0))
    return tuple(parts)

class BaltitySettings(Gtk.Window):
    def __init__(self):
        super().__init__(title="Baltity Settings")
        self.set_default_size(900, 590)
        self.set_border_width(0)
        self.latest = None
        self.asset = None
        self.checking = False
        provider = Gtk.CssProvider()
        provider.load_from_data(CSS.encode())
        Gtk.StyleContext.add_provider_for_screen(Gdk.Screen.get_default(), provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)

        root = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=0)
        self.add(root)
        sidebar = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        sidebar.get_style_context().add_class("sidebar")
        sidebar.set_size_request(205, -1)
        root.pack_start(sidebar, False, False, 0)
        brand = Gtk.Label(label="BALTITY\nKERNEL")
        brand.set_xalign(0)
        brand.get_style_context().add_class("brand")
        sidebar.pack_start(brand, False, False, 0)

        self.stack = Gtk.Stack()
        self.stack.set_transition_type(Gtk.StackTransitionType.CROSSFADE)
        self.stack.set_transition_duration(130)
        for name, title in [("overview","Overview"),("appearance","Appearance"),("updates","Updates"),("about","About")]:
            button = Gtk.Button(label=title)
            button.get_style_context().add_class("nav")
            button.connect("clicked", lambda _b, n=name: self.stack.set_visible_child_name(n))
            sidebar.pack_start(button, False, False, 0)
            if name == "updates":
                self.updates_nav = button
        root.pack_start(self.stack, True, True, 0)

        self.stack.add_named(self.make_overview(), "overview")
        self.stack.add_named(self.make_appearance(), "appearance")
        self.stack.add_named(self.make_updates(), "updates")
        self.stack.add_named(self.make_about(), "about")
        self.show_all()

    def page(self, title, subtitle):
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=18)
        box.set_border_width(30)
        heading = Gtk.Label()
        heading.set_markup(f"<span size='xx-large' weight='bold'>{GLib.markup_escape_text(title)}</span>")
        heading.set_xalign(0)
        box.pack_start(heading, False, False, 0)
        sub = Gtk.Label(label=subtitle)
        sub.set_xalign(0)
        sub.get_style_context().add_class("muted")
        box.pack_start(sub, False, False, 0)
        return box

    def panel(self, parent, title, description):
        frame = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        frame.get_style_context().add_class("panel")
        h = Gtk.Label()
        h.set_markup(f"<b>{GLib.markup_escape_text(title)}</b>")
        h.set_xalign(0)
        frame.pack_start(h, False, False, 0)
        d = Gtk.Label(label=description)
        d.set_xalign(0)
        d.set_line_wrap(True)
        d.get_style_context().add_class("muted")
        frame.pack_start(d, False, False, 0)
        parent.pack_start(frame, False, False, 0)
        return frame

    def make_overview(self):
        p = self.page("Welcome to Baltity", "A cleaner Linux Mint Cinnamon experience.")
        self.panel(p, "Your desktop, your way", "Baltity Kernel brings a simple green-accented desktop, curated utilities and its own wallpapers.")
        self.panel(p, "System version", f"Baltity Kernel {installed_version()}  •  Linux Mint Cinnamon")
        return p

    def make_appearance(self):
        p = self.page("Appearance", "Personalise the Baltity desktop.")
        frame = self.panel(p, "Desktop wallpapers", "Choose one of the included Baltity backgrounds in System Settings → Backgrounds. They are stored in /usr/share/backgrounds/baltity/.")
        b = Gtk.Button(label="Open Backgrounds settings")
        b.get_style_context().add_class("action")
        b.connect("clicked", lambda *_: subprocess.Popen([" cinnamon-settings", "backgrounds"]) if False else subprocess.Popen(["cinnamon-settings", "backgrounds"]))
        frame.pack_start(b, False, False, 8)
        self.panel(p, "Accent colour", "Baltity's visual accent is lime green. More Cinnamon theme and icon customisation is planned.")
        return p

    def make_updates(self):
        p = self.page("Updates", "Check for new Baltity components.")
        self.update_status = Gtk.Label(label=f"Installed version: {installed_version()}\nLatest version: not checked")
        self.update_status.set_xalign(0)
        self.update_status.set_line_wrap(True)
        frame = self.panel(p, "Baltity updater", "Checks the project's official GitHub releases. Updates are only installed after you press Install update and approve the system password prompt.")
        frame.pack_start(self.update_status, False, False, 6)
        row = Gtk.Box(spacing=10)
        self.check_button = Gtk.Button(label="Check for updates")
        self.check_button.get_style_context().add_class("action")
        self.check_button.connect("clicked", self.check_updates)
        row.pack_start(self.check_button, False, False, 0)
        self.install_button = Gtk.Button(label="Install update")
        self.install_button.set_sensitive(False)
        self.install_button.connect("clicked", self.install_update)
        row.pack_start(self.install_button, False, False, 0)
        frame.pack_start(row, False, False, 8)
        self.update_detail = Gtk.Label(label="Updates for Linux Mint itself are managed by Update Manager.")
        self.update_detail.set_xalign(0)
        self.update_detail.set_line_wrap(True)
        self.update_detail.get_style_context().add_class("muted")
        frame.pack_start(self.update_detail, False, False, 0)
        return p

    def make_about(self):
        p = self.page("About Baltity Kernel", "An independent desktop remix built on Linux Mint.")
        self.panel(p, "Baltity Kernel", f"Version {installed_version()}\nBased on Linux Mint Cinnamon\nProject: github.com/{REPO}")
        self.panel(p, "Update scope", "The Baltity updater updates Baltity's settings app and desktop components. Linux Mint system and security updates continue to come from Update Manager.")
        return p

    def check_updates(self, *_):
        if self.checking:
            return
        self.checking = True
        self.check_button.set_sensitive(False)
        self.update_status.set_text("Checking GitHub for the latest release…")
        threading.Thread(target=self._check_worker, daemon=True).start()

    def _check_worker(self):
        try:
            req = urllib.request.Request(API, headers={"Accept":"application/vnd.github+json","User-Agent":"Baltity-Kernel-Updater"})
            with urllib.request.urlopen(req, timeout=15) as response:
                release = json.loads(response.read().decode("utf-8"))
            tag = release.get("tag_name", "").lstrip("v")
            assets = release.get("assets", [])
            asset = next((a for a in assets if a.get("name") == "baltity-settings.deb"), None)
            current = installed_version()
            if not tag:
                raise ValueError("The latest release has no version tag.")
            GLib.idle_add(self._check_done, current, tag, asset, release.get("html_url", ""))
        except Exception as exc:
            GLib.idle_add(self._check_error, str(exc))

    def _check_error(self, message):
        self.checking = False
        self.check_button.set_sensitive(True)
        self.update_status.set_text("Could not check for updates.")
        self.update_detail.set_text(message + "\nA release may not have been published yet.")
        self.install_button.set_sensitive(False)
        return False

    def _check_done(self, current, latest, asset, url):
        self.checking = False
        self.check_button.set_sensitive(True)
        self.latest = latest
        self.asset = asset
        if version_tuple(latest) > version_tuple(current):
            self.update_status.set_text(f"Installed: {current}\nLatest: {latest}\nA Baltity update is available.")
            if asset and asset.get("browser_download_url", "").startswith("https://github.com/"):
                self.update_detail.set_text("The update package is ready. Press Install update to download it and approve installation.")
                self.install_button.set_sensitive(True)
            else:
                self.update_detail.set_text("A newer release exists, but its baltity-settings.deb package is missing.")
                self.install_button.set_sensitive(False)
        else:
            self.update_status.set_text(f"Installed: {current}\nLatest: {latest}\nYou're up to date.")
            self.update_detail.set_text("Linux Mint system updates are managed separately by Update Manager.")
            self.install_button.set_sensitive(False)
        return False

    def install_update(self, *_):
        if not self.asset:
            return
        self.install_button.set_sensitive(False)
        self.update_detail.set_text("Downloading the signed-off project release package…")
        threading.Thread(target=self._download_worker, daemon=True).start()

    def _download_worker(self):
        try:
            url = self.asset.get("browser_download_url", "")
            if not url.startswith("https://github.com/"):
                raise ValueError("Unexpected update download host.")
            fd, path = tempfile.mkstemp(suffix=".deb", prefix="baltity-update-")
            os.close(fd)
            req = urllib.request.Request(url, headers={"User-Agent":"Baltity-Kernel-Updater"})
            with urllib.request.urlopen(req, timeout=60) as response, open(path, "wb") as out:
                out.write(response.read())
            GLib.idle_add(self._install_package, path)
        except Exception as exc:
            GLib.idle_add(self._check_error, str(exc))

    def _install_package(self, path):
        self.update_detail.set_text("Opening the system installer. Approve the password prompt to install.")
        try:
            subprocess.Popen(["pkexec", "apt-get", "install", "-y", path])
        except Exception as exc:
            self.update_detail.set_text(f"Could not start the installer: {exc}")
            self.install_button.set_sensitive(True)
        return False

if __name__ == "__main__":
    win = BaltitySettings()
    win.connect("destroy", Gtk.main_quit)
    Gtk.main()
