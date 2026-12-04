"""Окно расчёта стоимости заказа на ремонт."""
import tkinter as tk
from tkinter import font, ttk

from models import Заказ, ЗаказНаРемонт, денежная_сумма


class ОкноЗаказа:
    def __init__(self, окно: tk.Tk):
        self.окно = окно
        окно.title("Мастерская — расчёт заказа")
        окно.configure(background="#f3f5f8")
        окно.minsize(630, 510)
        семейство = font.nametofont("TkDefaultFont").actual("family")

        верх = tk.Frame(окно, bg="#17243a")
        верх.pack(fill="x")
        tk.Label(верх, text="Мастерская ремонта техники", bg="#17243a",
                 fg="#ffffff", font=(семейство, 20, "bold")).pack(
                     anchor="w", padx=25, pady=(20, 2))
        tk.Label(верх, text="Расчёт стоимости заказа", bg="#17243a",
                 fg="#cbd6e5", font=(семейство, 11)).pack(
                     anchor="w", padx=25, pady=(0, 20))

        форма = ttk.Frame(окно, padding=(25, 16, 25, 0), style="Form.TFrame")
        форма.pack(fill="both", expand=True)
        форма.columnconfigure(1, weight=1)
        стили = ttk.Style(окно)
        стили.configure("Form.TFrame", background="#f3f5f8")
        стили.configure("Form.TLabel", background="#f3f5f8", foreground="#17243a")
        поля = (
            ("номер", "Номер заказа"),
            ("клиент", "Клиент"),
            ("устройство", "Устройство"),
            ("работы", "Стоимость работ, ₽"),
            ("запчасти", "Стоимость запчастей, ₽"),
        )
        self.поля = {}
        self.ввод = {}
        for строка, (ключ, подпись) in enumerate(поля):
            ttk.Label(форма, text=подпись, style="Form.TLabel").grid(
                row=строка, column=0, sticky="w", pady=6)
            значение = tk.StringVar()
            поле = ttk.Entry(форма, textvariable=значение, width=35)
            поле.grid(row=строка, column=1, sticky="ew", padx=(18, 0), pady=6, ipady=3)
            self.поля[ключ] = значение
            self.ввод[ключ] = поле

        действия = ttk.Frame(форма, style="Form.TFrame")
        действия.grid(row=5, column=0, columnspan=2, sticky="w", pady=(8, 0))
        self.кнопка_расчёта = ttk.Button(действия, text="Рассчитать", command=self.рассчитать)
        self.кнопка_расчёта.pack(side="left")
        ttk.Button(действия, text="Очистить", command=self.очистить).pack(side="left", padx=(10, 0))

        self.сообщение = tk.StringVar()
        tk.Label(форма, textvariable=self.сообщение, bg="#f3f5f8", fg="#a1272e",
                 anchor="w").grid(row=6, column=0, columnspan=2, sticky="ew", pady=(3, 5))

        итог = tk.Frame(форма, bg="#e5edf7")
        итог.grid(row=7, column=0, columnspan=2, sticky="ew", pady=(0, 18))
        self.сумма = tk.StringVar(value="—")
        self.детали = tk.StringVar(value="Введите данные заказа")
        tk.Label(итог, text="Итого", bg="#e5edf7", fg="#354763",
                 font=(семейство, 11, "bold")).pack(anchor="w", padx=14, pady=(9, 0))
        tk.Label(итог, textvariable=self.сумма, bg="#e5edf7", fg="#14294a",
                 font=(семейство, 24, "bold")).pack(anchor="w", padx=14)
        tk.Label(итог, textvariable=self.детали, bg="#e5edf7", fg="#354763").pack(
            anchor="w", padx=14, pady=(1, 10))
        окно.bind("<Return>", lambda событие: self.рассчитать())
        self.ввод["номер"].focus_set()

    def рассчитать(self):
        значения = {ключ: поле.get().strip() for ключ, поле in self.поля.items()}
        for ключ, подпись in (("номер", "номер заказа"), ("клиент", "имя клиента"), ("устройство", "устройство")):
            if not значения[ключ]:
                self.показать_ошибку(f"Укажите {подпись}.", ключ)
                return
        суммы = {}
        for ключ in ("работы", "запчасти"):
            try:
                суммы[ключ] = денежная_сумма(значения[ключ])
            except ValueError as ошибка:
                self.показать_ошибку(str(ошибка), ключ)
                return
        заказ: Заказ = ЗаказНаРемонт(
            значения["номер"], значения["клиент"], суммы["работы"],
            значения["устройство"], суммы["запчасти"],
        )
        стоимость = f"{заказ.рассчитать_стоимость():,.2f}".replace(",", " ").replace(".", ",")
        self.сообщение.set("")
        self.сумма.set(f"{стоимость} ₽")
        self.детали.set(f"Заказ № {заказ.номер} · {значения['устройство']}")

    def показать_ошибку(self, сообщение: str, ключ: str):
        self.сообщение.set(сообщение)
        self.сумма.set("—")
        self.детали.set("Проверьте данные заказа")
        self.ввод[ключ].focus_set()

    def очистить(self):
        for поле in self.поля.values():
            поле.set("")
        self.сообщение.set("")
        self.сумма.set("—")
        self.детали.set("Введите данные заказа")
        self.ввод["номер"].focus_set()


def main():
    окно = tk.Tk()
    ОкноЗаказа(окно)
    окно.mainloop()


if __name__ == "__main__":
    main()
