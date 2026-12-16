"""Componentes reutilizables de interfaz gráfica (CustomTkinter + ttk.Treeview).
"""

from __future__ import annotations

from tkinter import ttk
from typing import Any, Callable, Sequence

import customtkinter as ctk


class ViewHeader(ctk.CTkFrame):
    """Encabezado estándar para cada vista de requerimiento con botón de recarga."""

    def __init__(
        self,
        master: Any,
        title: str,
        subtitle: str = "",
        on_refresh: Callable[[], None] | None = None,
        **kwargs: Any,
    ) -> None:
        super().__init__(master, fg_color="transparent", **kwargs)
        self.grid_columnconfigure(0, weight=1)

        text_box = ctk.CTkFrame(self, fg_color="transparent")
        text_box.grid(row=0, column=0, sticky="w")

        self.title_label = ctk.CTkLabel(
            text_box,
            text=title,
            font=ctk.CTkFont(size=20, weight="bold"),
            anchor="w",
        )
        self.title_label.pack(anchor="w")

        if subtitle:
            self.subtitle_label = ctk.CTkLabel(
                text_box,
                text=subtitle,
                font=ctk.CTkFont(size=12),
                text_color=("gray35", "gray70"),
                anchor="w",
                wraplength=760,
                justify="left",
            )
            self.subtitle_label.pack(anchor="w", pady=(2, 0))

        if on_refresh is not None:
            self.refresh_btn = ctk.CTkButton(
                self,
                text="Actualizar consulta",
                width=160,
                height=34,
                font=ctk.CTkFont(size=13, weight="bold"),
                command=on_refresh,
            )
            self.refresh_btn.grid(row=0, column=1, sticky="e", padx=(12, 0))


class StatCard(ctk.CTkFrame):
    """Tarjeta compacta para mostrar métricas destacadas (totales, costos, etc.)."""

    def __init__(
        self,
        master: Any,
        label: str,
        value: str = "—",
        detail: str = "",
        **kwargs: Any,
    ) -> None:
        super().__init__(master, corner_radius=10, **kwargs)
        self.label_widget = ctk.CTkLabel(
            self,
            text=label,
            font=ctk.CTkFont(size=12),
            text_color=("gray35", "gray70"),
            anchor="w",
        )
        self.label_widget.pack(anchor="w", padx=14, pady=(10, 2))

        self.value_widget = ctk.CTkLabel(
            self,
            text=value,
            font=ctk.CTkFont(size=24, weight="bold"),
            anchor="w",
        )
        self.value_widget.pack(anchor="w", padx=14, pady=(0, 4))

        self.detail_widget: ctk.CTkLabel | None = None
        if detail:
            self.detail_widget = ctk.CTkLabel(
                self,
                text=detail,
                font=ctk.CTkFont(size=11),
                text_color=("gray40", "gray65"),
                anchor="w",
            )
            self.detail_widget.pack(anchor="w", padx=14, pady=(0, 10))
        else:
            self.value_widget.pack_configure(pady=(0, 10))

    def set_value(self, value: Any, detail: str | None = None) -> None:
        """Actualiza el valor mostrado en la tarjeta."""
        self.value_widget.configure(text=str(value))
        if detail is not None and self.detail_widget is not None:
            self.detail_widget.configure(text=detail)


class DataTable(ctk.CTkFrame):
    """Tabla reutilizable basada en `ttk.Treeview` con scroll y ordenamiento.

    Permite cargar columnas y filas dinámicamente desde cualquier consulta SQL.
    """

    _style_counter = 0

    def __init__(
        self,
        master: Any,
        title: str = "",
        height: int = 12,
        **kwargs: Any,
    ) -> None:
        super().__init__(master, corner_radius=10, **kwargs)
        DataTable._style_counter += 1
        self._style_name = f"ArenaTable{DataTable._style_counter}.Treeview"
        self._sort_state: dict[str, bool] = {}
        self._columns: list[str] = []

        self.grid_rowconfigure(1, weight=1)
        self.grid_columnconfigure(0, weight=1)

        # Barra superior opcional con título y contador de filas
        top_bar = ctk.CTkFrame(self, fg_color="transparent")
        top_bar.grid(row=0, column=0, columnspan=2, sticky="ew", padx=12, pady=(10, 6))
        top_bar.grid_columnconfigure(0, weight=1)

        self.title_label = ctk.CTkLabel(
            top_bar,
            text=title,
            font=ctk.CTkFont(size=14, weight="bold"),
            anchor="w",
        )
        if title:
            self.title_label.grid(row=0, column=0, sticky="w")

        self.count_label = ctk.CTkLabel(
            top_bar,
            text="0 registros",
            font=ctk.CTkFont(size=12),
            text_color=("gray35", "gray70"),
            anchor="e",
        )
        self.count_label.grid(row=0, column=1, sticky="e")

        # Contenedor del Treeview
        self.style = ttk.Style()
        self.tree = ttk.Treeview(
            self,
            show="headings",
            height=height,
            style=self._style_name,
            selectmode="browse",
        )
        self.tree.grid(row=1, column=0, sticky="nsew", padx=(12, 0), pady=(0, 0))

        self.y_scroll = ctk.CTkScrollbar(self, orientation="vertical", command=self.tree.yview)
        self.y_scroll.grid(row=1, column=1, sticky="ns", padx=(4, 8), pady=(0, 0))

        self.x_scroll = ctk.CTkScrollbar(self, orientation="horizontal", command=self.tree.xview)
        self.x_scroll.grid(row=2, column=0, sticky="ew", padx=(12, 0), pady=(4, 10))

        self.tree.configure(yscrollcommand=self.y_scroll.set, xscrollcommand=self.x_scroll.set)
        self.apply_theme()

    def apply_theme(self) -> None:
        """Ajusta los colores del `ttk.Treeview` al modo Claro u Oscuro activo."""
        mode = ctk.get_appearance_mode().lower()
        if mode == "dark":
            bg = "#0C2B03"
            fg = "#EAEAEA"
            odd_bg = "#0A2C01"
            even_bg = "#122706"
            heading_bg = "#4BB430"
            heading_fg = "#FFFFFF"
            select_bg = "#73C514"
        else:
            bg = "#FFFFFF"
            fg = "#2A4100"
            odd_bg = "#EEF5EC"
            even_bg = "#F7FBF6"
            heading_bg = "#105E00"
            heading_fg = "#FFFFFF"
            select_bg = "#175000"

        try:
            self.style.theme_use("clam")
        except Exception:
            pass

        self.style.configure(
            self._style_name,
            background=bg,
            foreground=fg,
            fieldbackground=bg,
            rowheight=28,
            borderwidth=0,
            font=("TkDefaultFont", 10),
        )
        self.style.map(
            self._style_name,
            background=[("selected", select_bg)],
            foreground=[("selected", "#FFFFFF")],
        )
        self.style.configure(
            f"{self._style_name}.Heading",
            background=heading_bg,
            foreground=heading_fg,
            relief="flat",
            padding=(8, 6),
            font=("TkDefaultFont", 10, "bold"),
        )
        self.style.map(
            f"{self._style_name}.Heading",
            background=[("active", select_bg)],
        )

        self.tree.tag_configure("odd", background=odd_bg)
        self.tree.tag_configure("even", background=even_bg)

    def clear(self) -> None:
        """Elimina todas las filas actuales de la tabla."""
        for item_id in self.tree.get_children():
            self.tree.delete(item_id)
        self.count_label.configure(text="0 registros")

    def set_data(
        self,
        columns: Sequence[str],
        rows: Sequence[Sequence[Any]],
        alignments: dict[str, str] | None = None,
    ) -> None:
        """Carga nuevas columnas y filas en la tabla ajustando los anchos."""
        self.clear()
        self._columns = list(columns)
        self._sort_state.clear()

        self.tree["columns"] = self._columns
        alignments = alignments or {}

        for col_idx, col_name in enumerate(self._columns):
            self.tree.heading(
                col_name,
                text=col_name,
                command=lambda c=col_name: self._sort_by_column(c),
            )
            sample_max = len(str(col_name))
            for row in rows[:200]:
                if col_idx < len(row) and row[col_idx] is not None:
                    sample_max = max(sample_max, len(str(row[col_idx])))
            width = max(95, min(sample_max * 9 + 24, 340))
            anchor = alignments.get(col_name, "w")
            self.tree.column(col_name, width=width, minwidth=70, anchor=anchor, stretch=True)

        for idx, row in enumerate(rows):
            formatted = ["" if val is None else str(val) for val in row]
            tag = "even" if idx % 2 == 0 else "odd"
            self.tree.insert("", "end", values=formatted, tags=(tag,))

        total = len(rows)
        suffix = "registro" if total == 1 else "registros"
        self.count_label.configure(text=f"{total} {suffix}")

    def _sort_by_column(self, col_name: str) -> None:
        """Ordena la tabla al hacer clic en un encabezado (numérico o alfabético)."""
        descending = self._sort_state.get(col_name, False)
        items = [(self.tree.set(item_id, col_name), item_id) for item_id in self.tree.get_children("")]

        def sort_key(pair: tuple[str, str]) -> tuple[int, Any]:
            raw = pair[0].strip()
            try:
                return (0, float(raw.replace(",", "")))
            except ValueError:
                return (1, raw.lower())

        items.sort(key=sort_key, reverse=descending)
        for idx, (_, item_id) in enumerate(items):
            self.tree.move(item_id, "", idx)
            self.tree.item(item_id, tags=("even" if idx % 2 == 0 else "odd",))

        self._sort_state[col_name] = not descending


class ErrorBanner(ctk.CTkFrame):
    """Panel discreto para mostrar errores de conexión o consulta dentro de una vista."""

    def __init__(self, master: Any, **kwargs: Any) -> None:
        super().__init__(
            master,
            corner_radius=8,
            fg_color=("#FADBD8", "#4A1C1C"),
            border_width=1,
            border_color=("#E74C3C", "#C0392B"),
            **kwargs,
        )
        self.label = ctk.CTkLabel(
            self,
            text="",
            text_color=("#922B21", "#F5B7B1"),
            font=ctk.CTkFont(size=12),
            justify="left",
            anchor="w",
            wraplength=820,
        )
        self.label.pack(fill="x", padx=12, pady=10)

    def set_message(self, message: str) -> None:
        self.label.configure(text=message)


class PlaceholderView(ctk.CTkFrame):
    """Vista temporal para requerimientos aún pendientes de integrar."""

    def __init__(
        self,
        master: Any,
        req_number: int,
        title: str,
        description: str,
        module_hint: str = "ui/views/",
        **kwargs: Any,
    ) -> None:
        super().__init__(master, fg_color="transparent", **kwargs)
        self.grid_rowconfigure(1, weight=1)
        self.grid_columnconfigure(0, weight=1)

        header = ViewHeader(
            self,
            title=f"Requerimiento {req_number} — {title}",
            subtitle=description,
        )
        header.grid(row=0, column=0, sticky="ew", pady=(0, 16))

        card = ctk.CTkFrame(self, corner_radius=12)
        card.grid(row=1, column=0, sticky="nsew")
        card.grid_rowconfigure(0, weight=1)
        card.grid_columnconfigure(0, weight=1)

        inner = ctk.CTkFrame(card, fg_color="transparent")
        inner.grid(row=0, column=0)

        ctk.CTkLabel(
            inner,
            text="Vista lista para integración",
            font=ctk.CTkFont(size=18, weight="bold"),
        ).pack(pady=(0, 8))

        ctk.CTkLabel(
            inner,
            text=(
                f"Este espacio corresponde al Requerimiento {req_number}.\n"
                f"Para conectarlo, crea su vista en `{module_hint}` y regístrala\n"
                "en el diccionario `VIEW_FACTORIES` dentro de `ui/app.py`."
            ),
            font=ctk.CTkFont(size=13),
            text_color=("gray35", "gray70"),
            justify="center",
        ).pack()

    def refresh(self) -> None:
        """Método estándar llamado por la app principal al abrir esta vista."""
        return
