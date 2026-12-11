# -*- coding: utf-8 -*-
# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026 Patanegra Soft <https://patanegra.com>
"""Odoo TransactionCase suite for pns_ai_chatboo."""

from . import test_chat_agent_composition
from . import test_chatboo_perimeter
# Seges: tests de la fase 2 en la 17, tanda T0 (esqueleto de E0′ y no regresión del
# parche 23, retirado). Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_chatboo_smoke
from . import test_seges_skill_env
# Seges: tests de la fase 2 en la 17, tanda T4 (parche 15).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_chatboo_export
# Seges: tests de la fase 2 en la 17, tanda T5a (parches 11, 25, 26 y 28).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_chatboo_access
from . import test_seges_chatboo_canvas
# Seges: tests de la fase 2 en la 17, tanda T6 (parche 20).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_chart_collision
# Seges: tests de la fase 2 en la 17, tanda T8 (parches 45 y 46).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_chatboo_providers
from . import test_seges_chatboo_errors
# Seges: tests de la fase 2 en la 17, tanda T10a (parche 48, F1-11).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_chatboo_marks
# Seges: tests de la fase 2 en la 17, tanda T10b (parche 50, F1-9).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_chatboo_sanitizer
