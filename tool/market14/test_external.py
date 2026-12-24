from decimal import Decimal
from unittest import TestCase
from external import verdict,prices,dividends

class External(TestCase):
    def test_all_installments_and_precision(self):
        x=[('2024-03-15','2024-04-05',Decimal('0.770979'))]
        y=[('2024-03-15','2024-04-05',Decimal('0.771'))]
        self.assertEqual(verdict(x,x,x),'two_calendars')
        self.assertEqual(verdict(x,x,[]),'one_calendar')
        self.assertEqual(verdict(x,y,x),'conflict')
        self.assertEqual(verdict(x,x+x,x),'conflict')
        self.assertEqual(verdict([],[],[]),'unresolved')
    def test_date_order(self):
        text='<tr><td>01/02/2025</td><td>03/03/2025</td><td>Rendimento</td><td>R$ 1,2345</td></tr>'
        self.assertEqual(dividends(text,'cb')['2025-03'],[('2025-02-01','2025-03-03',Decimal('1.2345'))])
    def test_real_close(self):
        def table(rows):
            return ''.join('<tr>'+''.join('<td>'+x+'</td>' for x in row)+'</tr>' for row in rows)
        monthly=table([['May 2026','$20.00','$25.00']])
        daily=table([[f'2026-05-{i:02}','0','0','0','25.00'] for i in range(1,30)])
        self.assertFalse(prices(monthly,daily)[0])
        daily+=table([['2026-06-01','0','0','0','22.00']])
        self.assertEqual(prices(monthly,daily)[0]['2026-05']['price'],'25.00')
        self.assertFalse(prices(monthly,daily.replace('25.00','20.00'))[0])
