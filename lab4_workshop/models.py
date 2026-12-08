"""Реализация классов из диаграммы StarUML."""
from decimal import Decimal
import re


def parse_amount(value: str) -> Decimal:
    """Прочитать сумму в рублях с точностью до копейки."""
    value = value.strip()
    if not re.fullmatch(r"[0-9]{1,10}(?:[.,][0-9]{1,2})?", value):
        raise ValueError("Введите сумму от 0 до 9 999 999 999,99.")
    return Decimal(value.replace(",", "."))


def _validate_cost(amount: Decimal) -> Decimal:
    """Проверить диапазон суммы и точность до копейки."""
    if (not amount.is_finite() or not Decimal("0") <= amount <= Decimal("9999999999.99")
            or amount != amount.quantize(Decimal("0.01"))):
        raise ValueError("Стоимость должна быть неотрицательной и задана с точностью до копейки.")
    return amount


class Order:
    """Базовый заказ со стоимостью работ."""

    def __init__(self, order_number: str, customer_name: str, labor_cost: Decimal):
        """Сохранить реквизиты заказа и проверить стоимость работ."""
        self.order_number = order_number.strip()
        self.customer_name = customer_name.strip()
        self.__labor_cost = _validate_cost(labor_cost)

    def calculate_cost(self) -> Decimal:
        """Вернуть стоимость работ."""
        return self.__labor_cost


class RepairOrder(Order):
    """Заказ на ремонт с учётом устройства и стоимости запчастей."""

    def __init__(self, order_number: str, customer_name: str, labor_cost: Decimal,
                 device: str, parts_cost: Decimal):
        """Инициализировать базовый заказ и добавить данные о ремонте."""
        super().__init__(order_number, customer_name, labor_cost)
        self.device = device.strip()
        self.__parts_cost = _validate_cost(parts_cost)

    def calculate_cost(self) -> Decimal:
        """Прибавить стоимость запчастей к стоимости работ из базового класса."""
        return super().calculate_cost() + self.__parts_cost
