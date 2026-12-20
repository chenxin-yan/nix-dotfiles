import unittest

from invoices import csv_text


class ExportTest(unittest.TestCase):
    def test_one_row(self):
        self.assertEqual(csv_text([(1, 30)]), "id,total\n1,30\n")
