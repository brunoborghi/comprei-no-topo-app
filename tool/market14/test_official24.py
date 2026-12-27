import unittest
from official24 import eligible


class OfficialRecordTests(unittest.TestCase):
    def test_filing_does_not_need_trade_on_record_date(self):
        row = dict(Ticker="ABC11", Record="2021-09-10", Pay="2021-09-17",
                   Source="fundosnet", Rate=1)
        isin = "BRABC1CTF000"
        filing = {("ABC11", row["Record"]): [["issuer", isin]]}
        self.assertTrue(eligible([row], isin, {}, filing))
        self.assertFalse(eligible([row], isin, {}, {}))
        self.assertFalse(eligible([row], isin, {("ABC11", "20210910"): {"other"}}, filing))
        self.assertFalse(eligible([dict(row, Pay="2021-09-09")], isin, {}, filing))
        self.assertFalse(eligible([dict(row, Rate=0)], isin, {}, filing))
        filing["ABC11", row["Record"]].append(["other", isin])
        self.assertFalse(eligible([row], isin, {}, filing))

    def test_equity_needs_identification_when_filing_does_not_carry_isin(self):
        row = dict(Ticker="ABC3", Record="2021-09-10", Pay="2021-09-17",
                   Source="cvm-ipe", Rate=1)
        isin = "BRABC1ACNOR0"
        self.assertFalse(eligible([row], isin, {}, {}))
        self.assertTrue(eligible([row], isin, {("ABC3", "20210910"): {isin}}, {}))
