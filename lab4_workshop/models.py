"""Реализация классов из диаграммы StarUML."""
from decimal import Decimal
import re


def денежная_сумма(значение: str) -> Decimal:
    """Прочитать сумму в рублях с точностью до копейки."""
    значение = значение.strip()
    if not re.fullmatch(r"[0-9]{1,10}(?:[.,][0-9]{1,2})?", значение):
        raise ValueError("Введите сумму от 0 до 9 999 999 999,99.")
    return Decimal(значение.replace(",", "."))


def _проверить_стоимость(цена: Decimal) -> Decimal:
    if (not цена.is_finite() or not Decimal("0") <= цена <= Decimal("9999999999.99")
            or цена != цена.quantize(Decimal("0.01"))):
        raise ValueError("Стоимость должна быть неотрицательной и задана с точностью до копейки.")
    return цена


class Заказ:
    def __init__(self, номер: str, клиент: str, цена_работ: Decimal):
        self.номер = номер.strip()
        self.клиент = клиент.strip()
        self.__цена_работ = _проверить_стоимость(цена_работ)

    def рассчитать_стоимость(self) -> Decimal:
        return self.__цена_работ


class ЗаказНаРемонт(Заказ):
    def __init__(self, номер: str, клиент: str, цена_работ: Decimal,
                 устройство: str, цена_запчастей: Decimal):
        super().__init__(номер, клиент, цена_работ)
        self.устройство = устройство.strip()
        self.__цена_запчастей = _проверить_стоимость(цена_запчастей)

    def рассчитать_стоимость(self) -> Decimal:
        return super().рассчитать_стоимость() + self.__цена_запчастей
