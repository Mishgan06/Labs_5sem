"""Реализация классов из диаграммы StarUML."""
from decimal import Decimal
import re


def денежная_сумма(value: str) -> Decimal:
    """Прочитать сумму в рублях с точностью до копейки."""
    value = value.strip()
    if not re.fullmatch(r"[0-9]{1,10}(?:[.,][0-9]{1,2})?", value):
        raise ValueError("Введите сумму от 0 до 9 999 999 999,99.")
    return Decimal(value.replace(",", "."))


def _проверить_стоимость(amount: Decimal) -> Decimal:
    if (not amount.is_finite() or not Decimal("0") <= amount <= Decimal("9999999999.99")
            or amount != amount.quantize(Decimal("0.01"))):
        raise ValueError("Стоимость должна быть неотрицательной и задана с точностью до копейки.")
    return amount


class Заказ:
    def __init__(self, order_number: str, customer_name: str, labor_cost: Decimal):
        self.order_number = order_number.strip()
        self.customer_name = customer_name.strip()
        self.__labor_cost = _проверить_стоимость(labor_cost)

    def рассчитать_стоимость(self) -> Decimal:
        return self.__labor_cost


class ЗаказНаРемонт(Заказ):
    def __init__(self, order_number: str, customer_name: str, labor_cost: Decimal,
                 device: str, parts_cost: Decimal):
        super().__init__(order_number, customer_name, labor_cost)
        self.device = device.strip()
        self.__parts_cost = _проверить_стоимость(parts_cost)

    def рассчитать_стоимость(self) -> Decimal:
        return super().рассчитать_стоимость() + self.__parts_cost
