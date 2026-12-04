"""Реализация классов из диаграммы StarUML."""
from decimal import Decimal
import re


def денежная_сумма(значение: str) -> Decimal:
    """Прочитать сумму в рублях с точностью до копейки."""
    значение = значение.strip()
    if not re.fullmatch(r"[0-9]{1,10}(?:[.,][0-9]{1,2})?", значение):
        raise ValueError("Введите сумму от 0 до 9 999 999 999,99.")
    return Decimal(значение.replace(",", "."))


class Заказ:
    def __init__(self, номер: str, клиент: str, цена_работ: Decimal):
        self.номер = номер.strip()
        self.клиент = клиент.strip()
        self.цена_работ = цена_работ

    def рассчитать_стоимость(self) -> Decimal:
        return self.цена_работ


class ЗаказНаРемонт(Заказ):
    def __init__(self, номер: str, клиент: str, цена_работ: Decimal,
                 устройство: str, цена_запчастей: Decimal):
        super().__init__(номер, клиент, цена_работ)
        self.устройство = устройство.strip()
        self.цена_запчастей = цена_запчастей

    def рассчитать_стоимость(self) -> Decimal:
        return super().рассчитать_стоимость() + self.цена_запчастей
