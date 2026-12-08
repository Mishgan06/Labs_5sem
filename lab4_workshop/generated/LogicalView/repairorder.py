
# -*- coding: utf-8 -*-

from order import Order


class RepairOrder(Order):
    """Заказ, в котором к стоимости работ прибавляется стоимость запчастей."""
    def __init__(self):
        self.device = None
        self.__parts_cost = None

    def calculate_cost(self, ):
        """Складывает цену работ и цену запчастей."""
        pass
