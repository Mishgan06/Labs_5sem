"""Окно расчёта стоимости заказа на ремонт."""
import tkinter as tk
from tkinter import font, ttk

from models import Order, RepairOrder, parse_amount


class OrderWindow:
    """Форма ввода данных и отображения итоговой стоимости."""

    def __init__(self, window: tk.Tk):
        """Создать поля формы, кнопки и блок результата."""
        self.window = window
        window.title("Мастерская — расчёт заказа")
        window.configure(background="#f3f5f8")
        window.minsize(630, 510)
        font_family = font.nametofont("TkDefaultFont").actual("family")

        header = tk.Frame(window, bg="#17243a")
        header.pack(fill="x")
        tk.Label(header, text="Мастерская ремонта техники", bg="#17243a",
                 fg="#ffffff", font=(font_family, 20, "bold")).pack(
                     anchor="w", padx=25, pady=(20, 2))
        tk.Label(header, text="Расчёт стоимости заказа", bg="#17243a",
                 fg="#cbd6e5", font=(font_family, 11)).pack(
                     anchor="w", padx=25, pady=(0, 20))

        form = ttk.Frame(window, padding=(25, 16, 25, 0), style="Form.TFrame")
        form.pack(fill="both", expand=True)
        form.columnconfigure(1, weight=1)
        styles = ttk.Style(window)
        styles.configure("Form.TFrame", background="#f3f5f8")
        styles.configure("Form.TLabel", background="#f3f5f8", foreground="#17243a")
        fields = (
            ("order_number", "Номер заказа"),
            ("customer_name", "Клиент"),
            ("device", "Устройство"),
            ("labor_cost", "Стоимость работ, ₽"),
            ("parts_cost", "Стоимость запчастей, ₽"),
        )
        # Значения нужны для чтения данных, элементы ввода — для установки фокуса.
        self.fields = {}
        self.entries = {}
        for row, (key, label) in enumerate(fields):
            ttk.Label(form, text=label, style="Form.TLabel").grid(
                row=row, column=0, sticky="w", pady=6)
            value = tk.StringVar()
            field = ttk.Entry(form, textvariable=value, width=35)
            field.grid(row=row, column=1, sticky="ew", padx=(18, 0), pady=6, ipady=3)
            self.fields[key] = value
            self.entries[key] = field

        actions = ttk.Frame(form, style="Form.TFrame")
        actions.grid(row=5, column=0, columnspan=2, sticky="w", pady=(8, 0))
        self.calculate_button = ttk.Button(actions, text="Рассчитать", command=self.calculate)
        self.calculate_button.pack(side="left")
        ttk.Button(actions, text="Очистить", command=self.clear).pack(side="left", padx=(10, 0))

        self.message = tk.StringVar()
        tk.Label(form, textvariable=self.message, bg="#f3f5f8", fg="#a1272e",
                 anchor="w").grid(row=6, column=0, columnspan=2, sticky="ew", pady=(3, 5))

        summary = tk.Frame(form, bg="#e5edf7")
        summary.grid(row=7, column=0, columnspan=2, sticky="ew", pady=(0, 18))
        self.total_text = tk.StringVar(value="—")
        self.details = tk.StringVar(value="Введите данные заказа")
        tk.Label(summary, text="Итого", bg="#e5edf7", fg="#354763",
                 font=(font_family, 11, "bold")).pack(anchor="w", padx=14, pady=(9, 0))
        tk.Label(summary, textvariable=self.total_text, bg="#e5edf7", fg="#14294a",
                 font=(font_family, 24, "bold")).pack(anchor="w", padx=14)
        tk.Label(summary, textvariable=self.details, bg="#e5edf7", fg="#354763").pack(
            anchor="w", padx=14, pady=(1, 10))
        window.bind("<Return>", lambda event: self.calculate())
        self.entries["order_number"].focus_set()

    def calculate(self):
        """Проверить ввод, создать заказ и показать итог из модели."""
        values = {key: field.get().strip() for key, field in self.fields.items()}
        for key, label in (("order_number", "номер заказа"), ("customer_name", "имя клиента"), ("device", "устройство")):
            if not values[key]:
                self.show_error(f"Укажите {label}.", key)
                return
        costs = {}
        for key in ("labor_cost", "parts_cost"):
            try:
                costs[key] = parse_amount(values[key])
            except ValueError as error:
                self.show_error(str(error), key)
                return
        # Формулу выполняет модель заказа. Окно только показывает результат.
        order: Order = RepairOrder(
            values["order_number"], values["customer_name"], costs["labor_cost"],
            values["device"], costs["parts_cost"],
        )
        formatted_total = f"{order.calculate_cost():,.2f}".replace(",", " ").replace(".", ",")
        self.message.set("")
        self.total_text.set(f"{formatted_total} ₽")
        self.details.set(f"Заказ № {order.order_number} · {order.device}")

    def show_error(self, message: str, key: str):
        """Показать ошибку и вернуть фокус в нужное поле."""
        self.message.set(message)
        self.total_text.set("—")
        self.details.set("Проверьте данные заказа")
        self.entries[key].focus_set()

    def clear(self):
        """Сбросить введённые данные, сообщение об ошибке и итог."""
        for field in self.fields.values():
            field.set("")
        self.message.set("")
        self.total_text.set("—")
        self.details.set("Введите данные заказа")
        self.entries["order_number"].focus_set()


def main():
    """Открыть главное окно и запустить цикл событий Tkinter."""
    window = tk.Tk()
    OrderWindow(window)
    window.mainloop()


if __name__ == "__main__":
    main()
