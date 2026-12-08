
# -*- coding: utf-8 -*-

class Заказ:
    """Базовый заказ с номером, клиентом и ценой работ."""
    def __init__(self):
        self.order_number = None
        self.customer_name = None
        self.__labor_cost = None

    def рассчитать_стоимость(self, ):
        """Возвращает цену работ."""
        pass
