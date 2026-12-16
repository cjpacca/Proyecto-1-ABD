"""Vistas gráficas para los Requerimientos 1, 2, 3 y 4 del Proyecto ArenaUCV.

Cada vista consulta el Diccionario de Datos de SQL Server en tiempo real
mediante `db.queries_diccionario` cada vez que se abre o se presiona "Actualizar".
"""

from __future__ import annotations

from typing import Any

import customtkinter as ctk

import config
from db.connection import DatabaseConnectionError
from db.queries_diccionario import (
    req1_listar_indices,
    req1_listar_tablas,
    req2_indices_por_tabla,
    req2_total_indices,
    req2_total_tablas,
    req3_listar_restricciones,
    req4_detalle_indices,
)
from ui.widgets import DataTable, ErrorBanner, StatCard, ViewHeader


class _BaseRequirementView(ctk.CTkFrame):
    """Clase base con manejo común del banner de error."""

    def __init__(self, master: Any, **kwargs: Any) -> None:
        super().__init__(master, fg_color="transparent", **kwargs)
        self.error_banner = ErrorBanner(self)

    def _show_error(self, message: str, row: int = 1, columnspan: int = 1) -> None:
        self.error_banner.set_message(message)
        self.error_banner.grid(
            row=row,
            column=0,
            columnspan=columnspan,
            sticky="ew",
            pady=(0, 12),
        )

    def _hide_error(self) -> None:
        self.error_banner.grid_forget()


# ============================================================================
# REQUERIMIENTO 1: Tablas e índices existentes en el esquema `juego`
# ============================================================================

class Req1TablasIndicesView(_BaseRequirementView):
    """Muestra las tablas y los índices definidos en el esquema `juego`."""

    def __init__(self, master: Any, **kwargs: Any) -> None:
        super().__init__(master, **kwargs)
        self.grid_columnconfigure(0, weight=2)
        self.grid_columnconfigure(1, weight=3)
        self.grid_rowconfigure(2, weight=1)

        self.header = ViewHeader(
            self,
            title="Requerimiento 1 — Tablas e índices",
            subtitle=(
                f"Listado en tiempo real de las tablas y los índices existentes "
                f"en el esquema '{config.SCHEMA}'."
            ),
            on_refresh=self.refresh,
        )
        self.header.grid(row=0, column=0, columnspan=2, sticky="ew", pady=(0, 12))

        self.tables_grid = DataTable(self, title="Tablas del esquema", height=16)
        self.tables_grid.grid(row=2, column=0, sticky="nsew", padx=(0, 10))

        self.indexes_grid = DataTable(self, title="Índices del esquema", height=16)
        self.indexes_grid.grid(row=2, column=1, sticky="nsew", padx=(10, 0))

    def refresh(self) -> None:
        self._hide_error()
        try:
            t_cols, t_rows = req1_listar_tablas()
            i_cols, i_rows = req1_listar_indices()
            self.tables_grid.set_data(t_cols, t_rows)
            self.indexes_grid.set_data(i_cols, i_rows)
        except DatabaseConnectionError as exc:
            self.tables_grid.clear()
            self.indexes_grid.clear()
            self._show_error(str(exc), row=1, columnspan=2)


# ============================================================================
# REQUERIMIENTO 2: Cantidad total de tablas y cantidad de índices por tabla
# ============================================================================

class Req2ConteoView(_BaseRequirementView):
    """Muestra el total de tablas y la cantidad de índices definidos por cada tabla."""

    def __init__(self, master: Any, **kwargs: Any) -> None:
        super().__init__(master, **kwargs)
        self.grid_columnconfigure(0, weight=1)
        self.grid_rowconfigure(3, weight=1)

        self.header = ViewHeader(
            self,
            title="Requerimiento 2 — Cantidad de tablas e índices",
            subtitle=(
                f"Resumen numérico de tablas en el esquema '{config.SCHEMA}' y "
                "cantidad de índices asociados a cada una."
            ),
            on_refresh=self.refresh,
        )
        self.header.grid(row=0, column=0, sticky="ew", pady=(0, 12))

        cards_frame = ctk.CTkFrame(self, fg_color="transparent")
        cards_frame.grid(row=2, column=0, sticky="ew", pady=(0, 14))
        cards_frame.grid_columnconfigure((0, 1, 2), weight=1)

        self.card_total_tablas = StatCard(
            cards_frame,
            label="Total de tablas",
            value="—",
            detail=f"Esquema {config.SCHEMA}",
        )
        self.card_total_tablas.grid(row=0, column=0, sticky="ew", padx=(0, 8))

        self.card_total_indices = StatCard(
            cards_frame,
            label="Total de índices",
            value="—",
            detail="Clustered y Nonclustered",
        )
        self.card_total_indices.grid(row=0, column=1, sticky="ew", padx=8)

        self.card_promedio = StatCard(
            cards_frame,
            label="Promedio de índices / tabla",
            value="—",
            detail="Calculado en tiempo real",
        )
        self.card_promedio.grid(row=0, column=2, sticky="ew", padx=(8, 0))

        self.table = DataTable(self, title="Índices definidos por tabla", height=14)
        self.table.grid(row=3, column=0, sticky="nsew")

    def refresh(self) -> None:
        self._hide_error()
        try:
            total_tablas = req2_total_tablas()
            total_indices = req2_total_indices()
            cols, rows = req2_indices_por_tabla()

            promedio = (total_indices / total_tablas) if total_tablas > 0 else 0.0
            self.card_total_tablas.set_value(total_tablas)
            self.card_total_indices.set_value(total_indices)
            self.card_promedio.set_value(f"{promedio:.2f}")

            self.table.set_data(
                cols,
                rows,
                alignments={"Cantidad de índices": "center"},
            )
        except DatabaseConnectionError as exc:
            self.card_total_tablas.set_value("—")
            self.card_total_indices.set_value("—")
            self.card_promedio.set_value("—")
            self.table.clear()
            self._show_error(str(exc), row=1)


# ============================================================================
# REQUERIMIENTO 3: Restricciones (PK, FK, UNIQUE, CHECK, DEFAULT)
# ============================================================================

class Req3RestriccionesView(_BaseRequirementView):
    """Lista las restricciones del esquema con resumen por tipo y filtros interactivos."""

    TIPOS_RESTRICCION = [
        "Todos",
        "Clave primaria",
        "Clave foránea",
        "UNIQUE",
        "CHECK",
        "DEFAULT",
    ]

    def __init__(self, master: Any, **kwargs: Any) -> None:
        super().__init__(master, **kwargs)
        self.grid_columnconfigure(0, weight=1)
        self.grid_rowconfigure(4, weight=1)

        self._all_cols: list[str] = []
        self._all_rows: list[tuple[Any, ...]] = []

        self.header = ViewHeader(
            self,
            title="Requerimiento 3 — Restricciones del esquema",
            subtitle=(
                "Restricciones PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK y DEFAULT "
                f"definidas en '{config.SCHEMA}'."
            ),
            on_refresh=self.refresh,
        )
        self.header.grid(row=0, column=0, sticky="ew", pady=(0, 12))

        # Tarjetas de resumen por tipo
        cards_frame = ctk.CTkFrame(self, fg_color="transparent")
        cards_frame.grid(row=2, column=0, sticky="ew", pady=(0, 10))
        cards_frame.grid_columnconfigure((0, 1, 2, 3, 4, 5), weight=1)

        self._type_cards: dict[str, StatCard] = {}
        card_specs = [
            ("Total", "Total"),
            ("Clave primaria", "PK"),
            ("Clave foránea", "FK"),
            ("UNIQUE", "UNIQUE"),
            ("CHECK", "CHECK"),
            ("DEFAULT", "DEFAULT"),
        ]
        for idx, (key, label) in enumerate(card_specs):
            card = StatCard(cards_frame, label=label, value="—")
            padx = (0, 6) if idx == 0 else ((6, 0) if idx == len(card_specs) - 1 else 6)
            card.grid(row=0, column=idx, sticky="ew", padx=padx)
            self._type_cards[key] = card

        # Barra de filtros dinámicos
        filter_bar = ctk.CTkFrame(self, corner_radius=8)
        filter_bar.grid(row=3, column=0, sticky="ew", pady=(0, 10))

        ctk.CTkLabel(
            filter_bar,
            text="Filtrar por tipo:",
            font=ctk.CTkFont(size=12, weight="bold"),
        ).pack(side="left", padx=(12, 6), pady=8)

        self.tipo_filter = ctk.CTkOptionMenu(
            filter_bar,
            values=self.TIPOS_RESTRICCION,
            width=165,
            command=lambda _: self._apply_filters(),
        )
        self.tipo_filter.set("Todos")
        self.tipo_filter.pack(side="left", padx=(0, 18), pady=8)

        ctk.CTkLabel(
            filter_bar,
            text="Filtrar por tabla:",
            font=ctk.CTkFont(size=12, weight="bold"),
        ).pack(side="left", padx=(0, 6), pady=8)

        self.tabla_filter = ctk.CTkOptionMenu(
            filter_bar,
            values=["Todas"],
            width=185,
            command=lambda _: self._apply_filters(),
        )
        self.tabla_filter.set("Todas")
        self.tabla_filter.pack(side="left", padx=(0, 12), pady=8)

        self.table = DataTable(self, title="Restricciones registradas", height=13)
        self.table.grid(row=4, column=0, sticky="nsew")

    def refresh(self) -> None:
        self._hide_error()
        try:
            cols, rows = req3_listar_restricciones()
            self._all_cols = cols
            self._all_rows = rows

            # Actualizar conteos en tarjetas
            counts = {k: 0 for k in self._type_cards}
            counts["Total"] = len(rows)
            for row in rows:
                tipo = str(row[2])
                if tipo in counts:
                    counts[tipo] += 1
            for key, card in self._type_cards.items():
                card.set_value(counts[key])

            # Actualizar lista dinámica de tablas
            tablas = sorted({str(r[1]) for r in rows})
            opciones_tabla = ["Todas", *tablas]
            current_tabla = self.tabla_filter.get()
            self.tabla_filter.configure(values=opciones_tabla)
            if current_tabla not in opciones_tabla:
                self.tabla_filter.set("Todas")

            self._apply_filters()
        except DatabaseConnectionError as exc:
            self._all_rows = []
            for card in self._type_cards.values():
                card.set_value("—")
            self.table.clear()
            self._show_error(str(exc), row=1)

    def _apply_filters(self) -> None:
        selected_tipo = self.tipo_filter.get()
        selected_tabla = self.tabla_filter.get()

        filtered = [
            row
            for row in self._all_rows
            if (selected_tipo == "Todos" or str(row[2]) == selected_tipo)
            and (selected_tabla == "Todas" or str(row[1]) == selected_tabla)
        ]
        self.table.set_data(self._all_cols, filtered)


# ============================================================================
# REQUERIMIENTO 4: Detalle de columnas y propiedades de cada índice
# ============================================================================

class Req4DetalleIndicesView(_BaseRequirementView):
    """Muestra columnas ordenadas, unicidad, tipo y origen de cada índice del esquema."""

    FILTROS_RAPIDOS = [
        "Todos",
        "Solo compuestos (>1 columna)",
        "Solo únicos",
        "Clave primaria (PK)",
        "Restricción UNIQUE",
        "Índice explícito",
    ]

    def __init__(self, master: Any, **kwargs: Any) -> None:
        super().__init__(master, **kwargs)
        self.grid_columnconfigure(0, weight=1)
        self.grid_rowconfigure(3, weight=1)

        self._all_cols: list[str] = []
        self._all_rows: list[tuple[Any, ...]] = []

        self.header = ViewHeader(
            self,
            title="Requerimiento 4 — Detalle de índices",
            subtitle=(
                "Columnas que conforman cada índice (en su orden si es compuesto), "
                "unicidad, tipo (CLUSTERED / NONCLUSTERED) y origen (PK, UNIQUE o explícito)."
            ),
            on_refresh=self.refresh,
        )
        self.header.grid(row=0, column=0, sticky="ew", pady=(0, 12))

        filter_bar = ctk.CTkFrame(self, corner_radius=8)
        filter_bar.grid(row=2, column=0, sticky="ew", pady=(0, 10))

        ctk.CTkLabel(
            filter_bar,
            text="Vista:",
            font=ctk.CTkFont(size=12, weight="bold"),
        ).pack(side="left", padx=(12, 6), pady=8)

        self.quick_filter = ctk.CTkOptionMenu(
            filter_bar,
            values=self.FILTROS_RAPIDOS,
            width=220,
            command=lambda _: self._apply_filters(),
        )
        self.quick_filter.set("Todos")
        self.quick_filter.pack(side="left", padx=(0, 18), pady=8)

        ctk.CTkLabel(
            filter_bar,
            text="Tabla:",
            font=ctk.CTkFont(size=12, weight="bold"),
        ).pack(side="left", padx=(0, 6), pady=8)

        self.tabla_filter = ctk.CTkOptionMenu(
            filter_bar,
            values=["Todas"],
            width=185,
            command=lambda _: self._apply_filters(),
        )
        self.tabla_filter.set("Todas")
        self.tabla_filter.pack(side="left", padx=(0, 12), pady=8)

        self.table = DataTable(self, title="Propiedades detalladas de índices", height=15)
        self.table.grid(row=3, column=0, sticky="nsew")

    def refresh(self) -> None:
        self._hide_error()
        try:
            cols, rows = req4_detalle_indices()
            self._all_cols = cols
            self._all_rows = rows

            tablas = sorted({str(r[0]) for r in rows})
            opciones_tabla = ["Todas", *tablas]
            current_tabla = self.tabla_filter.get()
            self.tabla_filter.configure(values=opciones_tabla)
            if current_tabla not in opciones_tabla:
                self.tabla_filter.set("Todas")

            self._apply_filters()
        except DatabaseConnectionError as exc:
            self._all_rows = []
            self.table.clear()
            self._show_error(str(exc), row=1)

    def _apply_filters(self) -> None:
        quick = self.quick_filter.get()
        selected_tabla = self.tabla_filter.get()

        filtered = []
        for row in self._all_rows:
            if selected_tabla != "Todas" and str(row[0]) != selected_tabla:
                continue
            num_cols = int(row[3])
            es_unico = str(row[4])
            origen = str(row[6])

            if quick == "Solo compuestos (>1 columna)" and num_cols <= 1:
                continue
            if quick == "Solo únicos" and es_unico != "Sí":
                continue
            if quick in ("Clave primaria (PK)", "Restricción UNIQUE", "Índice explícito"):
                if origen != quick:
                    continue
            filtered.append(row)

        self.table.set_data(
            self._all_cols,
            filtered,
            alignments={
                "N° columnas": "center",
                "Único": "center",
                "Tipo": "center",
                "Estado": "center",
            },
        )


REQ1_A_4_FACTORIES = {
    1: Req1TablasIndicesView,
    2: Req2ConteoView,
    3: Req3RestriccionesView,
    4: Req4DetalleIndicesView,
}
