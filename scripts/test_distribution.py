"""Prevent regression to terminal-based Windows installation. No network or installers run here."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parent.parent


class DistributionTests(unittest.TestCase):
    def test_source_launcher_is_not_a_script_installer(self):
        cmd = (ROOT / 'install-windows.cmd').read_text().lower()
        self.assertNotIn('powershell', cmd); self.assertNotIn('\npause', cmd)
        self.assertIn('justsayit-windows-setup.exe', cmd)
        ps = (ROOT / 'install-windows.ps1').read_text()
        for forbidden in ['ExecutionPolicy Bypass', 'Stop-Process', 'Unblock-File', 'Expand-Archive', 'Invoke-WebRequest']:
            self.assertNotIn(forbidden, ps)

    def test_setup_has_no_elevation_and_logs(self):
        setup = (ROOT / 'windows/installer/JustSayIt.iss').read_text()
        self.assertIn('PrivilegesRequired=lowest', setup)
        self.assertIn('PrivilegesRequiredOverridesAllowed=\n', setup)
        self.assertIn('SetupLogging=yes', setup)
        self.assertNotIn('CloseApplications=force', setup)
        self.assertRegex(setup, r'Name: "localai";[^\n]*Flags: unchecked')

    def test_gui_subsystem_and_stable_download(self):
        project = (ROOT / 'windows/JustSayIt/JustSayIt.csproj').read_text()
        self.assertIn('<OutputType>WinExe</OutputType>', project)
        self.assertIn('<SelfContained>true</SelfContained>', project)
        flow = (ROOT / '.github/workflows/windows.yml').read_text()
        self.assertIn('JustSayIt-Windows-Setup.exe', flow)
        self.assertIn('$subsystem -ne 2', flow)

    def test_release_versions_align(self):
        version = re.search(r'<Version>([0-9.]+)</Version>', (ROOT / 'windows/JustSayIt/JustSayIt.csproj').read_text())[1]
        for name, expected in [('windows/installer/JustSayIt.iss', 'AppVersion "' + version + '"'), ('linux/core.py', "VERSION = '" + version + "'"), ('linux/build-user-installer.sh', 'VERSION=' + version)]:
            self.assertIn(expected, (ROOT / name).read_text(), name)

    def test_publishing_keeps_verified_release_bytes(self):
        for name in ('windows', 'linux'):
            flow = (ROOT / '.github/workflows' / (name + '.yml')).read_text()
            self.assertNotIn('--clobber', flow)
            self.assertIn('gh release view', flow)
            self.assertIn('.assets[].name', flow)


if __name__ == '__main__': unittest.main()
