import unittest
from decimal import Decimal
from equities14 import us,br,display

def html(*cells):
    return '<tr>'+''.join('<td>'+s+'</td>' for s in cells)+'</tr>'

class EquityCalendar(unittest.TestCase):
    def test_dates_and_multiplicity(self):
        left=html('Jan 2, 2025','$0.125','Jan 2, 2025','Feb 3, 2025')
        right=html('2025-01-02','2025-02-03','$0.1250','')
        self.assertEqual(us(left,'stockanalysis.com'),us(right,'dividendhistory.org'))
        self.assertNotEqual(us(left*2,'stockanalysis.com'),us(right,'dividendhistory.org'))
        self.assertFalse(us(right.replace('<td></td>','<td>unconfirmed/estimated</td>'),'dividendhistory.org'))

    def test_display_is_not_original_rate(self):
        amount=Decimal('0.12345')
        self.assertEqual(display(amount),Decimal('0.1235'))
        self.assertNotEqual(amount,display(amount))
        row=html('02/01/2025','03/02/2025','JCP','R$ 0,1235')
        self.assertEqual(br(row)['2025-02'][0][2],'JCP')
        self.assertFalse(br(row.replace('03/02/2025','–')))
