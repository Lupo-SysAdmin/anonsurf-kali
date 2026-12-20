"""Check actual systemd preset resolution without changing the host manager."""
import pathlib
import shutil
import subprocess
import tempfile
import unittest

SOURCE = pathlib.Path(__file__).resolve().parents[1]


class RecoveryPresetTests(unittest.TestCase):
    def check_preset(self, admin_disable=False):
        with tempfile.TemporaryDirectory(prefix='anonsurf-preset-') as directory:
            root = pathlib.Path(directory)
            units = root / 'usr/lib/systemd/system'
            presets = root / 'usr/lib/systemd/system-preset'
            units.mkdir(parents=True)
            presets.mkdir(parents=True)
            for name in ['anonsurf-recovery.service', 'anonsurfd.service']:
                shutil.copyfile(SOURCE / 'sys-units' / name, units / name)
            shutil.copyfile(SOURCE / 'sys-units/90-anonsurf.preset', presets / '90-anonsurf.preset')
            (presets / '99-default.preset').write_text('disable *.service\n')
            if admin_disable:
                admin = root / 'etc/systemd/system-preset'
                admin.mkdir(parents=True)
                (admin / '00-admin.preset').write_text('disable anonsurf-recovery.service\n')
            subprocess.run(['systemctl', '--root=' + directory, '--preset-mode=enable-only',
                            'preset', 'anonsurf-recovery.service', 'anonsurfd.service'],
                           check=True, capture_output=True, text=True)
            links = root / 'etc/systemd/system/multi-user.target.wants'
            self.assertEqual((links / 'anonsurf-recovery.service').is_symlink(), not admin_disable)
            self.assertFalse((links / 'anonsurfd.service').is_symlink())

    def test_recovery_enabled_but_routing_remains_disabled(self):
        self.check_preset()

    def test_earlier_administrator_policy_takes_precedence(self):
        self.check_preset(admin_disable=True)


if __name__ == '__main__':
    unittest.main()
