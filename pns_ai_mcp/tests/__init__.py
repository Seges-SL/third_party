# -*- coding: utf-8 -*-
# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2025-2026 Patanegra Soft <https://patanegra.com>
"""Odoo TransactionCase / HttpCase suite for pns_ai_mcp."""

from . import _offline
from . import test_bundle_locale
from . import test_mcp_http
from . import test_mcp_agent
from . import test_agent_context_inheritance
from . import test_knowledge_ownership
from . import test_skill_capture_replace
from . import test_set_skill_parameters
from . import test_context_unlink
from . import test_required_context_pin
from . import test_identity_pack_isolation
from . import test_factory_defaults_keep
from . import test_knowledge_composition
from . import test_context_type_tokens
from . import test_relaxaicode_render_locale
from . import test_relaxaicode_model_stamp
from . import test_relaxaicode_imports
from . import test_relaxaicode_sandbox_escapes_e2e
from . import test_skill_box_a
from . import test_sandbox_live_handles
from . import test_required_fields_live
from . import test_safe_plan_atomicity
from . import test_paap_core
from . import test_friendly_skill_error
from . import test_presentation_mode
from . import test_system_action
from . import test_pending_cards
from . import test_change_journal
from . import test_change_journal_menu
from . import test_session_download
from . import test_flow_legend
from . import test_server_identity_detection
from . import test_sandbox_secret_read
from . import test_one_company_live
from . import test_key_of_settings_admin
# Seges: tests de la fase 2 en la 17, tanda T0 (no regresión de los parches 7 a 10, 13, 14,
# 23, 30 y 31, retirados, y anexo de PNS-26, sin parche). Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_rpc_access
from . import test_seges_safe_operation
from . import test_seges_e4p
from . import test_seges_facade_class
from . import test_seges_format_guard
from . import test_seges_sandbox_env
from . import test_seges_verify_execute_40001
# Seges: tests de la fase 2 en la 17, tanda T1 (parches 12, 32, 16, 17, 19 y 33, y el 40, F1-2).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_user_groups
from . import test_seges_verification
from . import test_seges_change_journal
from . import test_seges_fetch_redirect
from . import test_seges_display_name
# Seges: tests de la fase 2 en la 17, tanda T2 (parches 21 y 36).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_import_preview
from . import test_seges_review_views
# Seges: tests de la fase 2 en la 17, tanda T3 (parches 24 y 18, con P-22).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_identity_su
from . import test_seges_box_a_vias
from . import test_seges_sandbox_credentials
# Seges: tests de la fase 2 en la 17, tanda T4 (parches 22, 39 y 41, E3).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_sandbox_side_effects
# Seges: tests de la fase 2 en la 17, tanda T7 (parches 42, F1-6; 43, SSE; y 44,
# session_file; y la decisión 185). Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_mcp_routes
from . import test_seges_session_file
# Seges: tests de la fase 2 en la 17, tanda T9 (parche 47, F1-8).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_safe_plan_views
# Seges: tests de la fase 2 en la 17, tanda T10a (parche 49, F1-12).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_safe_plan_describe
# Seges: tests de la fase 2 en la 17, tanda T10b (parche 51, ack_record_card).
# Ver docs/pendiente/parches_pns_ai.md
from . import test_seges_ack_record_card
