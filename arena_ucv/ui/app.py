"""Ventana principal de la aplicación ArenaUCV — Diccionario de Datos.

Incluye:
- Navegación lateral para los 10 requerimientos del enunciado.
- Barra superior con estado en vivo de conexión a SQL Server (`ArenaUCV.juego`).
- Registro modular `VIEW_FACTORIES` para acoplar cada requerimiento sin modificar
  el esqueleto principal.
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any, Callable

import customtkinter as ctk

import config
from db.connection import test_connection
from ui.views.req1_a_4 import REQ1_A_4_FACTORIES
from ui.widgets import DataTable, PlaceholderView


@dataclass(frozen=True)
class RequirementSpec:
    """Metadatos de navegación para cada uno de los 10 requerimientos."""

    number: int
    short_label: str
    title: str
    description: str
    module_hint: str


REQUIREMENTS: list[RequirementSpec] = [
    RequirementSpec(
        1,
        "1. Tablas e índices",
        "Tablas e índices del esquema",
        "Lista todas las tablas e índices definidos en el esquema juego de ArenaUCV.",
        "ui/views/req1_a_4.py",
    ),
    RequirementSpec(
        2,
        "2. Conteo de tablas e índices",
        "Cantidad de tablas e índices",
        "Muestra el total de tablas del esquema y cuántos índices tiene cada tabla.",
        "ui/views/req1_a_4.py",
    ),
    RequirementSpec(
        3,
        "3. Restricciones",
        "Restricciones del esquema",
        "Lista las restricciones PK, FK, UNIQUE, CHECK y DEFAULT junto con su tabla asociada.",
        "ui/views/req1_a_4.py",
    ),
    RequirementSpec(
        4,
        "4. Detalle de índices",
        "Columnas y propiedades de índices",
        "Muestra las columnas en orden de cada índice, unicidad, tipo y origen (PK/UNIQUE).",
        "ui/views/req1_a_4.py",
    ),
    RequirementSpec(
        5,
        "5. Triggers",
        "Triggers del esquema",
        "Muestra nombre, tipo (AFTER / INSTEAD OF), eventos, estado y tabla de cada trigger.",
        "ui/views/req5_a_8.py",
    ),
    RequirementSpec(
        6,
        "6. Tamaño de tablas",
        "Espacio ocupado por cada tabla",
        "Muestra el espacio reservado y utilizado por cada tabla del esquema juego.",
        "ui/views/req5_a_8.py",
    ),
    RequirementSpec(
        7,
        "7. Tamaño de registros",
        "Tamaño estimado de cada registro (bytes)",
        "Calcula el tamaño máximo estimado por fila sumando los bytes de sus columnas.",
        "ui/views/req5_a_8.py",
    ),
    RequirementSpec(
        8,
        "8. Tamaño de columnas",
        "Tamaño de cada columna (bytes)",
        "Lista cada columna del esquema juego con su tipo de dato y tamaño máximo en bytes.",
        "ui/views/req5_a_8.py",
    ),
    RequirementSpec(
        9,
        "9. Factor de bloqueo",
        "Factor de bloqueo de tablas e índices",
        "Calcula registros por página de 8192 bytes para tablas e índices (registros fijos).",
        "ui/views/req9_a_10.py",
    ),
    RequirementSpec(
        10,
        "10. Costo de consulta (=)",
        "Estimador de consulta de igualdad",
        "Determina si existe un índice utilizable y estima accesos a disco y tiempo (17 MB/s).",
        "ui/views/req9_a_10.py",
    ),
]

# Registro de fábricas de vistas por número de requerimiento (1..10).
# Cada fábrica recibe `parent` y devuelve un CTkFrame (preferiblemente con método `.refresh()`).
ViewFactory = Callable[[Any], ctk.CTkFrame]
VIEW_FACTORIES: dict[int, ViewFactory] = {
    **REQ1_A_4_FACTORIES,
}


class ArenaUCVApp(ctk.CTk):
    """Ventana principal de la aplicación de escritorio ArenaUCV."""

    def __init__(self) -> None:
        super().__init__()

        ctk.set_appearance_mode("dark")
        ctk.set_default_color_theme("green")

        self.title("ArenaUCV — Diccionario de Datos (Microsoft SQL Server)")
        self.geometry("1220x740")
        self.minsize(980, 620)

        self._nav_buttons: dict[int, ctk.CTkButton] = {}
        self._views: dict[int, ctk.CTkFrame] = {}
        self._active_req: int | None = None

        self._build_layout()
        self.select_requirement(1)
        self.after(150, self.check_connection)

    def _build_layout(self) -> None:
        """Construye la barra lateral de navegación, barra de estado y contenedor principal."""
        self.grid_columnconfigure(1, weight=1)
        self.grid_rowconfigure(1, weight=1)

        # ---- Barra lateral izquierda ----
        self.sidebar = ctk.CTkFrame(self, width=255, corner_radius=0)
        self.sidebar.grid(row=0, column=0, rowspan=2, sticky="nsew")
        self.sidebar.grid_propagate(False)
        self.sidebar.grid_rowconfigure(2, weight=1)
        self.sidebar.grid_columnconfigure(0, weight=1)

        brand_frame = ctk.CTkFrame(self.sidebar, fg_color="transparent")
        brand_frame.grid(row=0, column=0, sticky="ew", padx=16, pady=(18, 10))

        ctk.CTkLabel(
            brand_frame,
            text="ArenaUCV",
            font=ctk.CTkFont(size=24, weight="bold"),
            anchor="w",
        ).pack(anchor="w")

        ctk.CTkLabel(
            brand_frame,
            text="Diccionario de Datos • SQL Server",
            font=ctk.CTkFont(size=12),
            text_color=("gray35", "gray70"),
            anchor="w",
        ).pack(anchor="w", pady=(2, 0))

        ctk.CTkLabel(
            self.sidebar,
            text="REQUERIMIENTOS",
            font=ctk.CTkFont(size=11, weight="bold"),
            text_color=("gray40", "gray60"),
            anchor="w",
        ).grid(row=1, column=0, sticky="ew", padx=18, pady=(8, 4))

        self.nav_scroll = ctk.CTkScrollableFrame(self.sidebar, fg_color="transparent")
        self.nav_scroll.grid(row=2, column=0, sticky="nsew", padx=8, pady=(0, 8))
        self.nav_scroll.grid_columnconfigure(0, weight=1)

        for idx, spec in enumerate(REQUIREMENTS):
            btn = ctk.CTkButton(
                self.nav_scroll,
                text=spec.short_label,
                anchor="w",
                height=36,
                corner_radius=8,
                font=ctk.CTkFont(size=13),
                fg_color="transparent",
                text_color=("gray15", "gray90"),
                hover_color=("gray82", "gray25"),
                command=lambda n=spec.number: self.select_requirement(n),
            )
            btn.grid(row=idx, column=0, sticky="ew", pady=2)
            self._nav_buttons[spec.number] = btn

        # Controles inferiores de la barra lateral
        footer = ctk.CTkFrame(self.sidebar, fg_color="transparent")
        footer.grid(row=3, column=0, sticky="ew", padx=14, pady=(6, 16))
        footer.grid_columnconfigure(0, weight=1)

        ctk.CTkButton(
            footer,
            text="Probar conexión",
            height=32,
            command=self.check_connection,
        ).grid(row=0, column=0, sticky="ew", pady=(0, 8))

        self.theme_menu = ctk.CTkSegmentedButton(
            footer,
            values=["Oscuro", "Claro"],
            command=self._on_theme_change,
        )
        self.theme_menu.set("Oscuro")
        self.theme_menu.grid(row=1, column=0, sticky="ew")

        # ---- Barra superior de estado ----
        self.status_bar = ctk.CTkFrame(self, height=48, corner_radius=0)
        self.status_bar.grid(row=0, column=1, sticky="ew")
        self.status_bar.grid_columnconfigure(1, weight=1)

        self.status_dot = ctk.CTkLabel(
            self.status_bar,
            text="●",
            font=ctk.CTkFont(size=16),
            text_color="#F39C12",
            width=20,
        )
        self.status_dot.grid(row=0, column=0, padx=(16, 4), pady=10)

        self.status_label = ctk.CTkLabel(
            self.status_bar,
            text=f"Verificando conexión con {config.SERVER} / {config.DATABASE} ({config.SCHEMA})...",
            font=ctk.CTkFont(size=12),
            anchor="w",
        )
        self.status_label.grid(row=0, column=1, sticky="ew", pady=10)

        self.refresh_active_btn = ctk.CTkButton(
            self.status_bar,
            text="Refrescar vista",
            width=130,
            height=30,
            font=ctk.CTkFont(size=12),
            command=self.refresh_current_view,
        )
        self.refresh_active_btn.grid(row=0, column=2, padx=16, pady=9)

        # ---- Contenedor principal de vistas ----
        self.content_area = ctk.CTkFrame(self, fg_color="transparent")
        self.content_area.grid(row=1, column=1, sticky="nsew", padx=20, pady=18)
        self.content_area.grid_rowconfigure(0, weight=1)
        self.content_area.grid_columnconfigure(0, weight=1)

    def _get_or_create_view(self, req_number: int) -> ctk.CTkFrame:
        """Devuelve la vista asociada al requerimiento o crea su placeholder si falta."""
        if req_number not in self._views:
            factory = VIEW_FACTORIES.get(req_number)
            if factory is not None:
                view = factory(self.content_area)
            else:
                spec = next(s for s in REQUIREMENTS if s.number == req_number)
                view = PlaceholderView(
                    self.content_area,
                    req_number=spec.number,
                    title=spec.title,
                    description=spec.description,
                    module_hint=spec.module_hint,
                )
            self._views[req_number] = view
        return self._views[req_number]

    def select_requirement(self, req_number: int) -> None:
        """Muestra la vista del requerimiento elegido y dispara una consulta fresca."""
        if self._active_req is not None and self._active_req in self._views:
            self._views[self._active_req].grid_forget()

        self._active_req = req_number
        self._update_nav_highlight(req_number)

        view = self._get_or_create_view(req_number)
        view.grid(row=0, column=0, sticky="nsew")

        if hasattr(view, "refresh") and callable(getattr(view, "refresh")):
            view.refresh()

    def refresh_current_view(self) -> None:
        """Re-ejecuta las consultas de la vista activa contra el Diccionario de Datos."""
        if self._active_req is None:
            return
        view = self._views.get(self._active_req)
        if view is not None and hasattr(view, "refresh") and callable(getattr(view, "refresh")):
            view.refresh()

    def _update_nav_highlight(self, active_number: int) -> None:
        """Resalta el botón correspondiente al requerimiento activo."""
        for num, btn in self._nav_buttons.items():
            if num == active_number:
                btn.configure(
                    fg_color=("#105E00", "#2E7D20"),
                    text_color="#FFFFFF",
                    hover_color=("#175000", "#3B942A"),
                )
            else:
                btn.configure(
                    fg_color="transparent",
                    text_color=("gray15", "gray90"),
                    hover_color=("gray82", "gray25"),
                )

    def check_connection(self) -> None:
        """Comprueba la conexión con SQL Server y actualiza la barra de estado."""
        ok, message = test_connection()
        if ok:
            self.status_dot.configure(text_color="#2ECC71")
            self.status_label.configure(text=message)
        else:
            first_line = message.splitlines()[0] if message else "Sin conexión"
            self.status_dot.configure(text_color="#E74C3C")
            self.status_label.configure(text=f"Error de conexión — {first_line}")

    def _on_theme_change(self, selection: str) -> None:
        """Alterna entre modo Oscuro y Claro y reestiliza las tablas Treeview."""
        mode = "dark" if selection == "Oscuro" else "light"
        ctk.set_appearance_mode(mode)
        self._reapply_table_themes(self.content_area)

    def _reapply_table_themes(self, widget: Any) -> None:
        """Recorre los widgets hijos para actualizar el tema de cada `DataTable`."""
        if isinstance(widget, DataTable):
            widget.apply_theme()
        for child in widget.winfo_children():
            self._reapply_table_themes(child)
