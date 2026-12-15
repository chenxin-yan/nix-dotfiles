import unittest
from unittest.mock import Mock

from cleanup import purge


class CleanupTests(unittest.TestCase):
    def test_removes_only_stale_entries(self):
        old, active = Mock(stale=True), Mock(stale=False)
        self.assertEqual(purge([old, active]), [old])
        old.remove.assert_called_once_with()
        active.remove.assert_not_called()
