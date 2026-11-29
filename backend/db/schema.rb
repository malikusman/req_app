# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2026_11_27_100000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pgcrypto"
  enable_extension "plpgsql"
  enable_extension "vector"

  create_table "agentic_ideas", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "title", null: false
    t.text "summary"
    t.text "system_fit"
    t.text "value_time"
    t.text "value_efficiency"
    t.text "value_cost"
    t.string "approx_timeline"
    t.string "estimated_cost"
    t.float "confidence", default: 0.5, null: false
    t.string "status", default: "draft", null: false
    t.string "source", default: "generated", null: false
    t.jsonb "related_signal_ids", default: [], null: false
    t.jsonb "related_pattern_ids", default: [], null: false
    t.jsonb "related_stack_ids", default: [], null: false
    t.bigint "solution_catalog_entry_id"
    t.string "created_by_type"
    t.bigint "created_by_id"
    t.string "updated_by_type"
    t.bigint "updated_by_id"
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "status"], name: "index_agentic_ideas_on_company_id_and_status"
    t.index ["company_id", "title"], name: "index_agentic_ideas_on_company_id_and_title"
    t.index ["company_id"], name: "index_agentic_ideas_on_company_id"
    t.index ["created_by_type", "created_by_id"], name: "index_agentic_ideas_on_created_by"
    t.index ["solution_catalog_entry_id"], name: "index_agentic_ideas_on_solution_catalog_entry_id"
  end

  create_table "ai_runs", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id"
    t.string "subject_type"
    t.bigint "subject_id"
    t.string "stage", null: false
    t.string "prompt_version"
    t.string "model"
    t.integer "latency_ms"
    t.integer "input_tokens"
    t.integer "output_tokens"
    t.string "finish_reason"
    t.string "status", null: false
    t.string "fallback_reason"
    t.jsonb "context_classes", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "created_at"], name: "index_ai_runs_on_company_id_and_created_at"
    t.index ["stage", "created_at"], name: "index_ai_runs_on_stage_and_created_at"
    t.index ["subject_type", "subject_id"], name: "index_ai_runs_on_subject"
  end

  create_table "benchmark_rates", force: :cascade do |t|
    t.string "version", null: false
    t.string "market", default: "AE", null: false
    t.string "role_family", null: false
    t.string "currency", default: "AED", null: false
    t.decimal "hourly_rate_min", precision: 10, scale: 2, null: false
    t.decimal "hourly_rate_max", precision: 10, scale: 2, null: false
    t.text "source"
    t.date "effective_from", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["version", "market", "role_family"], name: "index_benchmark_rates_on_version_and_market_and_role_family", unique: true
  end

  create_table "catalog_candidates", force: :cascade do |t|
    t.bigint "catalog_source_record_id"
    t.string "name", null: false
    t.string "vendor"
    t.string "entity_type", default: "tool", null: false
    t.text "description"
    t.string "website_url"
    t.float "confidence", default: 0.0, null: false
    t.string "review_status", default: "pending", null: false
    t.bigint "suggested_catalog_entry_id"
    t.bigint "reviewed_by_platform_user_id"
    t.datetime "reviewed_at"
    t.text "review_note"
    t.jsonb "provenance", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "analysis_status", default: "pending", null: false
    t.datetime "analyzed_at"
    t.datetime "published_at"
    t.jsonb "industries", default: [], null: false
    t.jsonb "topics", default: [], null: false
    t.text "summary"
    t.index ["analysis_status"], name: "index_catalog_candidates_on_analysis_status"
    t.index ["catalog_source_record_id"], name: "index_catalog_candidates_on_catalog_source_record_id"
    t.index ["entity_type"], name: "index_catalog_candidates_on_entity_type"
    t.index ["published_at"], name: "index_catalog_candidates_on_published_at"
    t.index ["review_status"], name: "index_catalog_candidates_on_review_status"
  end

  create_table "catalog_endorsements", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "report_id"
    t.bigint "consultant_user_id", null: false
    t.bigint "solution_catalog_entry_id"
    t.string "disposition", null: false
    t.text "rationale"
    t.string "source_url"
    t.boolean "publishable", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_catalog_endorsements_on_company_id"
    t.index ["consultant_user_id"], name: "index_catalog_endorsements_on_consultant_user_id"
    t.index ["report_id"], name: "index_catalog_endorsements_on_report_id"
    t.index ["solution_catalog_entry_id"], name: "index_catalog_endorsements_on_solution_catalog_entry_id"
  end

  create_table "catalog_entry_aliases", force: :cascade do |t|
    t.bigint "solution_catalog_entry_id", null: false
    t.string "alias_text", null: false
    t.string "normalized_alias", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["normalized_alias"], name: "index_catalog_entry_aliases_on_normalized_alias"
    t.index ["solution_catalog_entry_id"], name: "index_catalog_entry_aliases_on_solution_catalog_entry_id"
  end

  create_table "catalog_pricing_snapshots", force: :cascade do |t|
    t.bigint "solution_catalog_entry_id", null: false
    t.string "pricing_model"
    t.string "currency"
    t.string "unit"
    t.decimal "amount", precision: 12, scale: 2
    t.datetime "effective_at"
    t.string "source_url"
    t.text "raw_text"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["solution_catalog_entry_id"], name: "index_catalog_pricing_snapshots_on_solution_catalog_entry_id"
  end

  create_table "catalog_source_records", force: :cascade do |t|
    t.bigint "catalog_source_id", null: false
    t.bigint "catalog_sync_run_id"
    t.string "external_id", null: false
    t.string "fingerprint", null: false
    t.string "title"
    t.string "url"
    t.jsonb "raw_payload", default: {}, null: false
    t.datetime "fetched_at", null: false
    t.string "parse_status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["catalog_source_id", "external_id"], name: "idx_catalog_source_records_unique_external", unique: true
    t.index ["catalog_source_id"], name: "index_catalog_source_records_on_catalog_source_id"
    t.index ["catalog_sync_run_id"], name: "index_catalog_source_records_on_catalog_sync_run_id"
  end

  create_table "catalog_sources", force: :cascade do |t|
    t.string "name", null: false
    t.string "source_type", null: false
    t.string "endpoint_url"
    t.string "sync_cron"
    t.datetime "last_sync_at"
    t.string "last_sync_status"
    t.integer "trust_score", default: 50, null: false
    t.boolean "active", default: true, null: false
    t.jsonb "config", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "catalog_sync_runs", force: :cascade do |t|
    t.bigint "catalog_source_id", null: false
    t.datetime "started_at", null: false
    t.datetime "finished_at"
    t.string "status", default: "running", null: false
    t.integer "records_fetched", default: 0, null: false
    t.integer "candidates_created", default: 0, null: false
    t.integer "embedding_calls", default: 0, null: false
    t.integer "llm_tokens", default: 0, null: false
    t.jsonb "error_details", default: [], null: false
    t.jsonb "budget", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["catalog_source_id"], name: "index_catalog_sync_runs_on_catalog_source_id"
  end

  create_table "clarification_requests", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "left_source_id", null: false
    t.bigint "right_source_id", null: false
    t.string "pair_key", null: false
    t.string "status", null: false
    t.integer "version", null: false
    t.jsonb "details", null: false
    t.jsonb "history", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "pair_key"], name: "index_clarification_requests_on_company_id_and_pair_key", unique: true
    t.index ["company_id"], name: "index_clarification_requests_on_company_id"
    t.index ["left_source_id"], name: "index_clarification_requests_on_left_source_id"
    t.index ["right_source_id"], name: "index_clarification_requests_on_right_source_id"
  end

  create_table "companies", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "display_name"
    t.string "logo_storage_key"
    t.string "locale", default: "en", null: false
    t.datetime "portal_onboarding_completed_at"
    t.datetime "pin_rotated_at"
    t.float "report_readiness_score", default: 0.0, null: false
    t.jsonb "settings", default: {}, null: false
    t.jsonb "report_readiness_breakdown", default: {}, null: false
    t.jsonb "intelligence_snapshot", default: {}, null: false
    t.jsonb "security_snapshot", default: {}, null: false
    t.integer "employee_count", default: 0, null: false
    t.integer "conversation_count", default: 0, null: false
    t.integer "invited_count", default: 0, null: false
    t.integer "completed_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "company_profile", default: {}, null: false
    t.string "approval_status", default: "approved", null: false
    t.datetime "approved_at"
    t.datetime "rejected_at"
    t.jsonb "questionnaire_answers", default: {}, null: false
    t.datetime "questionnaire_completed_at"
    t.integer "questionnaire_step", default: 1, null: false
    t.datetime "docs_profile_stale_at"
    t.datetime "intelligence_updated_at"
    t.string "website_url"
    t.jsonb "profile_provenance", default: {}, null: false
    t.jsonb "legacy_profile", default: {}, null: false
    t.index ["approval_status"], name: "index_companies_on_approval_status"
    t.index ["slug"], name: "index_companies_on_slug", unique: true
  end

  create_table "company_catalog_matches", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "solution_catalog_entry_id", null: false
    t.bigint "recommendation_id"
    t.float "score", default: 0.0, null: false
    t.text "why_it_fits"
    t.jsonb "evidence_used", default: [], null: false
    t.jsonb "assumptions", default: [], null: false
    t.jsonb "risks", default: [], null: false
    t.string "estimated_effort"
    t.text "validate_next"
    t.string "catalog_version"
    t.datetime "matched_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "added_by_consultant_id"
    t.index ["added_by_consultant_id"], name: "index_company_catalog_matches_on_added_by_consultant_id"
    t.index ["company_id", "solution_catalog_entry_id"], name: "idx_company_catalog_matches_unique", unique: true
    t.index ["company_id"], name: "index_company_catalog_matches_on_company_id"
    t.index ["recommendation_id"], name: "index_company_catalog_matches_on_recommendation_id"
    t.index ["solution_catalog_entry_id"], name: "index_company_catalog_matches_on_solution_catalog_entry_id"
  end

  create_table "company_clarification_questions", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "document_analysis_run_id"
    t.text "body", null: false
    t.string "status", default: "open", null: false
    t.text "answer"
    t.string "answer_source"
    t.jsonb "citations", default: [], null: false
    t.bigint "answered_by_company_user_id"
    t.bigint "dismissed_by_consultant_user_id"
    t.datetime "answered_at"
    t.datetime "dismissed_at"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "status"], name: "index_company_clarification_questions_on_company_id_and_status"
    t.index ["company_id"], name: "index_company_clarification_questions_on_company_id"
    t.index ["document_analysis_run_id"], name: "idx_on_document_analysis_run_id_0dfb5e96c7"
  end

  create_table "company_knowledge_entries", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "document_analysis_run_id"
    t.string "entry_type", default: "other", null: false
    t.string "title", null: false
    t.text "content", null: false
    t.float "confidence", default: 0.5, null: false
    t.string "department"
    t.string "status", default: "active", null: false
    t.string "content_hash"
    t.bigint "source_document_ids", default: [], null: false, array: true
    t.bigint "source_chunk_ids", default: [], null: false, array: true
    t.vector "embedding", limit: 768
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "content_hash"], name: "index_company_knowledge_entries_on_company_id_and_content_hash"
    t.index ["company_id", "entry_type"], name: "index_company_knowledge_entries_on_company_id_and_entry_type"
    t.index ["company_id", "status"], name: "index_company_knowledge_entries_on_company_id_and_status"
    t.index ["company_id"], name: "index_company_knowledge_entries_on_company_id"
    t.index ["document_analysis_run_id"], name: "index_company_knowledge_entries_on_document_analysis_run_id"
  end

  create_table "company_memory_facts", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "employee_id"
    t.bigint "conversation_id"
    t.string "fact_type", default: "finding", null: false
    t.string "department"
    t.text "content", null: false
    t.float "confidence"
    t.string "source_agent"
    t.vector "embedding", limit: 768
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "conversation_id, md5(content)", name: "index_memory_facts_on_conversation_and_content", unique: true
    t.index ["company_id", "department"], name: "index_company_memory_facts_on_company_id_and_department"
    t.index ["company_id", "fact_type"], name: "index_company_memory_facts_on_company_id_and_fact_type"
    t.index ["company_id"], name: "index_company_memory_facts_on_company_id"
    t.index ["conversation_id"], name: "index_company_memory_facts_on_conversation_id"
    t.index ["employee_id"], name: "index_company_memory_facts_on_employee_id"
  end

  create_table "company_registrations", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "company_user_id", null: false
    t.bigint "reviewed_by_platform_user_id"
    t.string "company_name", null: false
    t.string "admin_name", null: false
    t.string "admin_email", null: false
    t.string "role_title"
    t.text "notes"
    t.string "status", default: "pending", null: false
    t.text "review_note"
    t.datetime "reviewed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "admin_phone"
    t.index ["admin_email"], name: "index_company_registrations_on_admin_email"
    t.index ["company_id"], name: "index_company_registrations_on_company_id"
    t.index ["company_user_id"], name: "index_company_registrations_on_company_user_id"
    t.index ["reviewed_by_platform_user_id"], name: "index_company_registrations_on_reviewed_by_platform_user_id"
    t.index ["status"], name: "index_company_registrations_on_status"
  end

  create_table "company_signals", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "label", null: false
    t.string "signal_type", null: false
    t.float "strength", default: 0.0, null: false
    t.string "departments", default: [], array: true
    t.integer "evidence_count", default: 1, null: false
    t.string "status", default: "emerging", null: false
    t.datetime "first_seen_at", null: false
    t.datetime "last_updated_at", null: false
    t.jsonb "strength_history", default: [], null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "signal_type", "label"], name: "index_company_signals_unique_label", unique: true
    t.index ["company_id"], name: "index_company_signals_on_company_id"
  end

  create_table "company_systems", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "name", null: false
    t.string "normalized_name", null: false
    t.string "category", default: "other", null: false
    t.string "source", default: "manual", null: false
    t.float "confidence", default: 1.0, null: false
    t.boolean "active", default: true, null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "active"], name: "index_company_systems_on_company_id_and_active"
    t.index ["company_id", "normalized_name"], name: "index_company_systems_on_company_id_and_normalized_name", unique: true
    t.index ["company_id"], name: "index_company_systems_on_company_id"
  end

  create_table "company_users", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "name", null: false
    t.string "role", default: "company_admin", null: false
    t.string "status", default: "active", null: false
    t.bigint "invited_by_id"
    t.string "invitation_token"
    t.datetime "invitation_accepted_at"
    t.datetime "onboarding_completed_at"
    t.string "jti", null: false
    t.jsonb "notification_preferences", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "phone"
    t.string "job_title"
    t.string "preferred_language"
    t.index ["company_id", "email"], name: "index_company_users_on_company_id_and_email", unique: true
    t.index ["company_id"], name: "index_company_users_on_company_id"
    t.index ["invited_by_id"], name: "index_company_users_on_invited_by_id"
    t.index ["jti"], name: "index_company_users_on_jti", unique: true
  end

  create_table "consent_text_versions", force: :cascade do |t|
    t.string "version", null: false
    t.string "locale", default: "en", null: false
    t.text "body", null: false
    t.string "confirmation_keywords", default: ["YES", "I AGREE"], array: true
    t.boolean "active", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["locale", "active"], name: "index_consent_text_versions_on_locale_and_active"
  end

  create_table "consultancy_opportunities", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "synthesis_run_id"
    t.string "opportunity_key", null: false
    t.integer "version", default: 1, null: false
    t.bigint "parent_version_id"
    t.string "status", default: "PROPOSED", null: false
    t.string "level", null: false
    t.string "category", null: false
    t.string "title", null: false
    t.text "problem_statement", null: false
    t.text "evidence_summary"
    t.string "affected_cluster_keys", default: [], null: false, array: true
    t.bigint "affected_finding_ids", default: [], null: false, array: true
    t.string "affected_departments", default: [], null: false, array: true
    t.string "root_cause_key"
    t.text "capacity_reference"
    t.string "other_value", default: [], null: false, array: true
    t.text "intervention_direction"
    t.string "ai_relevance"
    t.text "ai_note"
    t.text "management_alignment"
    t.text "planned_initiative_conflict"
    t.jsonb "dependencies", default: [], null: false
    t.string "recommended_next_action", null: false
    t.text "priority_reason"
    t.string "management_importance"
    t.string "platform_priority"
    t.string "platform_priority_rule_version"
    t.bigint "strategic_finding_ids", default: [], null: false, array: true
    t.string "confidence", null: false
    t.jsonb "evidence", default: [], null: false
    t.string "origin", default: "AI", null: false
    t.string "prompt_version"
    t.string "schema_version", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_consultancy_opportunities_on_company_id"
    t.index ["engagement_id", "opportunity_key", "version"], name: "idx_opportunities_key_version", unique: true
    t.index ["engagement_id", "status"], name: "index_consultancy_opportunities_on_engagement_id_and_status"
    t.index ["engagement_id"], name: "index_consultancy_opportunities_on_engagement_id"
    t.index ["synthesis_run_id"], name: "index_consultancy_opportunities_on_synthesis_run_id"
  end

  create_table "consultant_assignments", force: :cascade do |t|
    t.bigint "consultant_user_id", null: false
    t.bigint "company_id", null: false
    t.bigint "assigned_by_platform_user_id", null: false
    t.string "status", default: "active", null: false
    t.datetime "assigned_at", null: false
    t.datetime "removed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["assigned_by_platform_user_id"], name: "index_consultant_assignments_on_assigned_by_platform_user_id"
    t.index ["company_id", "consultant_user_id"], name: "index_consultant_assignments_active_unique", unique: true, where: "((status)::text = 'active'::text)"
    t.index ["company_id"], name: "index_consultant_assignments_on_company_id"
    t.index ["consultant_user_id"], name: "index_consultant_assignments_on_consultant_user_id"
  end

  create_table "consultant_chat_messages", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "sender_consultant_user_id", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "created_at"], name: "index_consultant_chat_messages_on_company_id_and_created_at"
    t.index ["company_id"], name: "index_consultant_chat_messages_on_company_id"
    t.index ["sender_consultant_user_id"], name: "index_consultant_chat_messages_on_sender_consultant_user_id"
  end

  create_table "consultant_experiences", force: :cascade do |t|
    t.bigint "consultant_user_id", null: false
    t.string "organization", null: false
    t.string "title", null: false
    t.integer "start_year", null: false
    t.integer "end_year"
    t.string "summary", limit: 200
    t.integer "sort_order", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["consultant_user_id", "sort_order"], name: "idx_on_consultant_user_id_sort_order_631171add7"
    t.index ["consultant_user_id"], name: "index_consultant_experiences_on_consultant_user_id"
  end

  create_table "consultant_info_replies", force: :cascade do |t|
    t.bigint "consultant_info_request_id", null: false
    t.bigint "message_id", null: false
    t.text "body", null: false
    t.datetime "received_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["consultant_info_request_id"], name: "index_consultant_info_replies_on_consultant_info_request_id"
    t.index ["message_id"], name: "index_consultant_info_replies_on_message_id"
  end

  create_table "consultant_info_requests", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "report_id"
    t.bigint "consultant_user_id", null: false
    t.bigint "employee_id", null: false
    t.bigint "conversation_id", null: false
    t.text "body", null: false
    t.string "status", default: "draft", null: false
    t.string "meta_message_id"
    t.datetime "sent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "message_id"
    t.bigint "review_discussion_id"
    t.string "channel", default: "whatsapp", null: false
    t.string "reply_token_digest"
    t.datetime "email_sent_at"
    t.index ["company_id"], name: "index_consultant_info_requests_on_company_id"
    t.index ["consultant_user_id"], name: "index_consultant_info_requests_on_consultant_user_id"
    t.index ["conversation_id"], name: "index_consultant_info_requests_on_conversation_id"
    t.index ["employee_id", "status"], name: "index_consultant_info_requests_awaiting_reply", where: "((status)::text = 'awaiting_reply'::text)"
    t.index ["employee_id"], name: "index_consultant_info_requests_on_employee_id"
    t.index ["message_id"], name: "index_consultant_info_requests_on_message_id"
    t.index ["reply_token_digest"], name: "index_consultant_info_requests_on_reply_token_digest", unique: true, where: "(reply_token_digest IS NOT NULL)"
    t.index ["report_id"], name: "index_consultant_info_requests_on_report_id"
    t.index ["review_discussion_id"], name: "index_consultant_info_requests_on_review_discussion_id"
  end

  create_table "consultant_outreach_replies", force: :cascade do |t|
    t.bigint "consultant_outreach_id", null: false
    t.string "channel", null: false
    t.text "body", null: false
    t.bigint "message_id"
    t.bigint "company_user_id"
    t.datetime "received_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["consultant_outreach_id"], name: "index_consultant_outreach_replies_on_consultant_outreach_id"
  end

  create_table "consultant_outreaches", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "report_id"
    t.bigint "consultant_user_id", null: false
    t.string "recipient_type", null: false
    t.bigint "recipient_id"
    t.bigint "employee_id"
    t.bigint "conversation_id"
    t.string "purpose", default: "clarification", null: false
    t.string "channel", default: "whatsapp", null: false
    t.string "status", default: "draft", null: false
    t.text "body", null: false
    t.text "reason"
    t.string "section_key"
    t.string "anchor_type"
    t.string "anchor_id"
    t.datetime "requested_deadline_at"
    t.bigint "approved_by_company_user_id"
    t.datetime "approved_at"
    t.datetime "declined_at"
    t.text "admin_note"
    t.text "edited_body"
    t.string "reply_token_digest"
    t.datetime "sent_at"
    t.string "meta_message_id"
    t.bigint "message_id"
    t.bigint "consultant_info_request_id"
    t.jsonb "audit_trail", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_consultant_outreaches_on_company_id"
    t.index ["consultant_user_id"], name: "index_consultant_outreaches_on_consultant_user_id"
    t.index ["conversation_id"], name: "index_consultant_outreaches_on_conversation_id"
    t.index ["employee_id"], name: "index_consultant_outreaches_on_employee_id"
    t.index ["reply_token_digest"], name: "index_consultant_outreaches_on_reply_token_digest", unique: true, where: "(reply_token_digest IS NOT NULL)"
    t.index ["report_id"], name: "index_consultant_outreaches_on_report_id"
    t.index ["status"], name: "index_consultant_outreaches_on_status"
  end

  create_table "consultant_requirements", force: :cascade do |t|
    t.bigint "consultant_user_id", null: false
    t.bigint "discovery_package_id", null: false
    t.bigint "employee_id", null: false
    t.bigint "company_id", null: false
    t.text "statement", null: false
    t.string "status", default: "open", null: false
    t.integer "max_questions", default: 3, null: false
    t.string "satisfaction_basis"
    t.datetime "satisfied_at"
    t.jsonb "missing_aspects", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_consultant_requirements_on_company_id"
    t.index ["consultant_user_id"], name: "index_consultant_requirements_on_consultant_user_id"
    t.index ["discovery_package_id", "status"], name: "idx_on_discovery_package_id_status_6dfae56fd4"
    t.index ["discovery_package_id"], name: "index_consultant_requirements_on_discovery_package_id"
    t.index ["employee_id", "status"], name: "index_consultant_requirements_on_employee_id_and_status"
    t.index ["employee_id"], name: "index_consultant_requirements_on_employee_id"
  end

  create_table "consultant_users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "name", null: false
    t.string "status", default: "active", null: false
    t.string "jti", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "avatar_storage_key"
    t.string "headline", limit: 120
    t.text "bio"
    t.string "linkedin_url"
    t.string "website_url"
    t.string "location"
    t.string "timezone"
    t.string "languages", default: [], null: false, array: true
    t.string "expertise_tags", default: [], null: false, array: true
    t.string "industries", default: [], null: false, array: true
    t.integer "years_experience"
    t.jsonb "credentials", default: [], null: false
    t.string "profile_status", default: "draft", null: false
    t.datetime "profile_completed_at"
    t.datetime "platform_verified_at"
    t.datetime "approved_at"
    t.datetime "rejected_at"
    t.text "application_notes"
    t.text "expertise_summary"
    t.jsonb "questionnaire_answers", default: {}, null: false
    t.integer "questionnaire_step", default: 1, null: false
    t.datetime "questionnaire_completed_at"
    t.string "cv_storage_key"
    t.index ["email"], name: "index_consultant_users_on_email", unique: true
    t.index ["jti"], name: "index_consultant_users_on_jti", unique: true
    t.index ["profile_status"], name: "index_consultant_users_on_profile_status"
  end

  create_table "conversation_insights", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.bigint "employee_id", null: false
    t.bigint "company_id", null: false
    t.bigint "message_id"
    t.integer "turn_number", null: false
    t.string "insight_type", default: "turn_summary", null: false
    t.text "summary"
    t.jsonb "structured_data", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_conversation_insights_on_company_id"
    t.index ["conversation_id", "turn_number"], name: "index_conversation_insights_on_conversation_id_and_turn_number"
    t.index ["conversation_id"], name: "index_conversation_insights_on_conversation_id"
    t.index ["employee_id"], name: "index_conversation_insights_on_employee_id"
    t.index ["message_id"], name: "index_conversation_insights_on_message_id"
  end

  create_table "conversation_sessions", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "engagement_participant_id", null: false
    t.string "session_type", default: "KEY_PERSON", null: false
    t.string "state", default: "NOT_STARTED", null: false
    t.jsonb "state_history", default: [], null: false
    t.string "modality", default: "TEXT", null: false
    t.string "language", default: "en", null: false
    t.jsonb "state_snapshot", default: {}, null: false
    t.jsonb "limits", default: {}, null: false
    t.integer "turn_count", default: 0, null: false
    t.string "close_reason"
    t.boolean "needs_review", default: false, null: false
    t.jsonb "review_reasons", default: [], null: false
    t.integer "version", default: 1, null: false
    t.datetime "started_at"
    t.datetime "last_activity_at"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_conversation_sessions_on_company_id"
    t.index ["engagement_id"], name: "index_conversation_sessions_on_engagement_id"
    t.index ["engagement_participant_id", "version"], name: "idx_on_engagement_participant_id_version_48fc5a358c", unique: true
  end

  create_table "conversation_turns", force: :cascade do |t|
    t.bigint "conversation_session_id", null: false
    t.integer "turn_index", null: false
    t.string "direction", null: false
    t.text "text", null: false
    t.text "translation"
    t.string "input_mode", default: "TEXT", null: false
    t.string "mode"
    t.string "targeted_slot"
    t.jsonb "routing_decision", default: {}, null: false
    t.string "slots_filled", default: [], null: false, array: true
    t.jsonb "capture"
    t.boolean "is_system_notice", default: false, null: false
    t.string "fallback_reason"
    t.string "client_message_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_session_id", "client_message_id"], name: "idx_on_conversation_session_id_client_message_id_8735f65ff0", unique: true, where: "(client_message_id IS NOT NULL)"
    t.index ["conversation_session_id", "turn_index"], name: "idx_on_conversation_session_id_turn_index_14c66a96a5", unique: true
  end

  create_table "conversations", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.bigint "company_id", null: false
    t.string "status", default: "onboarding", null: false
    t.uuid "langgraph_thread_id"
    t.integer "question_count", default: 0, null: false
    t.datetime "started_at"
    t.datetime "completed_at"
    t.datetime "last_activity_at"
    t.datetime "abandoned_at"
    t.string "abandon_reason"
    t.jsonb "state_snapshot", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "discovery_revision", default: 0, null: false
    t.bigint "discovery_state_version", default: 0, null: false
    t.index ["company_id"], name: "index_conversations_on_company_id"
    t.index ["employee_id"], name: "index_conversations_on_employee_id"
  end

  create_table "deep_dive_plan_revisions", force: :cascade do |t|
    t.bigint "deep_dive_plan_id", null: false
    t.bigint "consultant_user_id", null: false
    t.integer "version", null: false
    t.string "action", null: false
    t.text "reason", null: false
    t.jsonb "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["consultant_user_id"], name: "index_deep_dive_plan_revisions_on_consultant_user_id"
    t.index ["deep_dive_plan_id", "version"], name: "idx_on_deep_dive_plan_id_version_cf83aba3ba", unique: true
    t.index ["deep_dive_plan_id"], name: "index_deep_dive_plan_revisions_on_deep_dive_plan_id"
    t.check_constraint "version > 0 AND (action::text = ANY (ARRAY['generated'::character varying, 'edited'::character varying, 'approved'::character varying]::text[]))", name: "deep_dive_plan_revision_valid"
  end

  create_table "deep_dive_plans", force: :cascade do |t|
    t.bigint "task_selection_revision_id", null: false
    t.string "task_key", null: false
    t.string "status", null: false
    t.string "generation_token", null: false
    t.text "generation_error"
    t.jsonb "context", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["task_selection_revision_id", "task_key"], name: "idx_on_task_selection_revision_id_task_key_30b2bb5409", unique: true
    t.index ["task_selection_revision_id"], name: "index_deep_dive_plans_on_task_selection_revision_id"
    t.check_constraint "status::text = ANY (ARRAY['queued'::character varying, 'generating'::character varying, 'failed'::character varying, 'draft'::character varying, 'approved'::character varying]::text[])", name: "deep_dive_plan_status"
  end

  create_table "demo_requests", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "company_name", null: false
    t.string "role"
    t.text "notes"
    t.string "source", default: "marketing", null: false
    t.string "status", default: "new", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_demo_requests_on_email"
    t.index ["status"], name: "index_demo_requests_on_status"
  end

  create_table "discovery_followup_questions", force: :cascade do |t|
    t.bigint "discovery_package_id", null: false
    t.text "body", null: false
    t.text "rationale"
    t.string "status", default: "drafted", null: false
    t.integer "queue_position", default: 0, null: false
    t.bigint "sent_message_id"
    t.bigint "answered_message_id"
    t.jsonb "source_parked_ref", default: {}, null: false
    t.datetime "sent_at"
    t.datetime "answered_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "consultant_requirement_id"
    t.bigint "consultant_info_request_id"
    t.index ["answered_message_id"], name: "index_discovery_followup_questions_on_answered_message_id"
    t.index ["consultant_info_request_id"], name: "idx_on_consultant_info_request_id_a0460ab2ae"
    t.index ["consultant_requirement_id"], name: "idx_on_consultant_requirement_id_05b81c72b1"
    t.index ["discovery_package_id", "queue_position"], name: "index_followup_questions_on_package_position"
    t.index ["discovery_package_id"], name: "index_discovery_followup_questions_on_discovery_package_id"
    t.index ["sent_message_id"], name: "index_discovery_followup_questions_on_sent_message_id"
    t.index ["status"], name: "index_discovery_followup_questions_on_status"
  end

  create_table "discovery_package_items", force: :cascade do |t|
    t.bigint "discovery_package_id", null: false
    t.string "kind", null: false
    t.string "title"
    t.text "body"
    t.string "impact"
    t.jsonb "evidence_refs", default: [], null: false
    t.string "origin", default: "agent", null: false
    t.string "status", default: "proposed", null: false
    t.bigint "linked_item_id"
    t.integer "ordinal", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["discovery_package_id", "kind", "ordinal"], name: "index_package_items_on_package_kind_ordinal"
    t.index ["discovery_package_id"], name: "index_discovery_package_items_on_discovery_package_id"
    t.index ["linked_item_id"], name: "index_discovery_package_items_on_linked_item_id", where: "(linked_item_id IS NOT NULL)"
  end

  create_table "discovery_packages", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.bigint "employee_id", null: false
    t.bigint "company_id", null: false
    t.integer "version", default: 1, null: false
    t.string "status", default: "generating", null: false
    t.text "recommendation"
    t.text "recommendation_rationale"
    t.float "confidence"
    t.jsonb "agent_payload", default: {}, null: false
    t.string "generated_by"
    t.text "error_message"
    t.datetime "generated_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "status"], name: "index_discovery_packages_on_company_id_and_status"
    t.index ["company_id"], name: "index_discovery_packages_on_company_id"
    t.index ["conversation_id", "version"], name: "index_discovery_packages_on_conversation_id_and_version", unique: true
    t.index ["conversation_id"], name: "index_discovery_packages_on_conversation_id"
    t.index ["employee_id"], name: "index_discovery_packages_on_employee_id"
  end

  create_table "discovery_playbooks", force: :cascade do |t|
    t.string "department", null: false
    t.integer "version", null: false
    t.text "prompt_block", null: false
    t.boolean "active", default: false, null: false
    t.text "notes"
    t.bigint "created_by_platform_user_id"
    t.datetime "activated_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_by_platform_user_id"], name: "index_discovery_playbooks_on_created_by_platform_user_id"
    t.index ["department", "active"], name: "index_discovery_playbooks_on_department_and_active"
  end

  create_table "discovery_question_feedbacks", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "message_id", null: false
    t.bigint "company_user_id", null: false
    t.string "feedback", null: false
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_discovery_question_feedbacks_on_company_id"
    t.index ["company_user_id"], name: "index_discovery_question_feedbacks_on_company_user_id"
    t.index ["message_id", "company_user_id"], name: "index_discovery_question_feedbacks_unique", unique: true
    t.index ["message_id"], name: "index_discovery_question_feedbacks_on_message_id"
  end

  create_table "discovery_turns", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.bigint "source_message_id", null: false
    t.string "identity", null: false
    t.text "user_message", null: false
    t.string "status", default: "queued", null: false
    t.bigint "base_revision"
    t.string "state_digest"
    t.string "lease_token"
    t.datetime "lease_until"
    t.datetime "deadline_at"
    t.datetime "retry_at"
    t.integer "attempts", default: 0, null: false
    t.string "error_code"
    t.jsonb "result", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "reply_message_id"
    t.index ["conversation_id"], name: "idx_one_processing_discovery_turn", unique: true, where: "((status)::text = 'processing'::text)"
    t.index ["conversation_id"], name: "index_discovery_turns_on_conversation_id"
    t.index ["identity"], name: "index_discovery_turns_on_identity", unique: true
    t.index ["reply_message_id"], name: "index_discovery_turns_on_reply_message_id"
    t.index ["source_message_id"], name: "index_discovery_turns_on_source_message_id", unique: true
    t.index ["status", "retry_at"], name: "index_discovery_turns_on_status_and_retry_at"
  end

  create_table "document_analysis_events", force: :cascade do |t|
    t.bigint "document_analysis_run_id", null: false
    t.string "agent_name", null: false
    t.string "event_type", default: "step", null: false
    t.string "phase"
    t.text "message"
    t.jsonb "payload", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["document_analysis_run_id", "created_at"], name: "index_doc_analysis_events_on_run_and_created"
    t.index ["document_analysis_run_id"], name: "index_document_analysis_events_on_document_analysis_run_id"
  end

  create_table "document_analysis_runs", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "triggered_by_company_user_id"
    t.string "run_kind", default: "full", null: false
    t.string "status", default: "queued", null: false
    t.string "phase"
    t.string "model_tier", default: "fast"
    t.bigint "document_ids", default: [], null: false, array: true
    t.jsonb "profile_snapshot", default: {}, null: false
    t.jsonb "summary", default: {}, null: false
    t.jsonb "counters", default: {}, null: false
    t.text "error_message"
    t.datetime "started_at"
    t.datetime "finished_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "created_at"], name: "index_document_analysis_runs_on_company_id_and_created_at"
    t.index ["company_id", "status"], name: "index_document_analysis_runs_on_company_id_and_status"
    t.index ["company_id"], name: "index_document_analysis_runs_on_company_id"
    t.index ["company_id"], name: "index_document_analysis_runs_one_active_per_company", unique: true, where: "((status)::text = ANY ((ARRAY['queued'::character varying, 'running'::character varying])::text[]))"
    t.index ["triggered_by_company_user_id"], name: "index_document_analysis_runs_on_triggered_by_company_user_id"
  end

  create_table "document_chunks", force: :cascade do |t|
    t.bigint "document_id", null: false
    t.integer "chunk_index", null: false
    t.text "content", null: false
    t.vector "embedding", limit: 768
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["document_id", "chunk_index"], name: "index_document_chunks_on_document_id_and_chunk_index", unique: true
    t.index ["document_id"], name: "index_document_chunks_on_document_id"
  end

  create_table "document_requests", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "conversation_session_id", null: false
    t.text "requested_item", null: false
    t.text "reason", null: false
    t.string "status", default: "REQUESTED", null: false
    t.string "evidence", default: [], null: false, array: true
    t.datetime "reminded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_document_requests_on_company_id"
    t.index ["conversation_session_id"], name: "index_document_requests_on_conversation_session_id"
  end

  create_table "documents", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "employee_id"
    t.bigint "conversation_id"
    t.bigint "message_id"
    t.bigint "uploaded_by_company_user_id"
    t.string "source", default: "company_portal_upload", null: false
    t.string "department"
    t.string "filename", null: false
    t.string "content_type"
    t.bigint "byte_size", default: 0, null: false
    t.string "storage_key", null: false
    t.string "status", default: "pending", null: false
    t.text "processing_error"
    t.jsonb "insights_preview", default: {}, null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "document_type"
    t.string "sensitivity", default: "internal"
    t.boolean "consultant_visible", default: true, null: false
    t.date "effective_date"
    t.integer "version_number", default: 1, null: false
    t.datetime "retained_until"
    t.datetime "purged_at"
    t.bigint "document_request_id"
    t.index ["company_id", "status"], name: "index_documents_on_company_id_and_status"
    t.index ["company_id"], name: "index_documents_on_company_id"
    t.index ["conversation_id"], name: "index_documents_on_conversation_id"
    t.index ["document_request_id"], name: "index_documents_on_document_request_id"
    t.index ["employee_id"], name: "index_documents_on_employee_id"
    t.index ["message_id"], name: "index_documents_on_message_id"
    t.index ["uploaded_by_company_user_id"], name: "index_documents_on_uploaded_by_company_user_id"
  end

  create_table "effort_normalizations", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "synthesis_cluster_id", null: false
    t.decimal "raw_min", precision: 10, scale: 1
    t.decimal "raw_max", precision: 10, scale: 1
    t.decimal "dedup_min", precision: 10, scale: 1
    t.decimal "dedup_max", precision: 10, scale: 1
    t.decimal "waiting_hours_max", precision: 10, scale: 1
    t.jsonb "overlap_adjustments", default: [], null: false
    t.boolean "conservative_adjustment", default: false, null: false
    t.boolean "double_count_warning", default: false, null: false
    t.text "warning_reason"
    t.boolean "duplication_flag", default: false, null: false
    t.bigint "participants_counted", default: [], null: false, array: true
    t.string "method_version", null: false
    t.string "confidence"
    t.decimal "consultant_min", precision: 10, scale: 1
    t.decimal "consultant_max", precision: 10, scale: 1
    t.text "override_rationale"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_effort_normalizations_on_company_id"
    t.index ["engagement_id"], name: "index_effort_normalizations_on_engagement_id"
    t.index ["synthesis_cluster_id"], name: "index_effort_normalizations_on_synthesis_cluster_id", unique: true
  end

  create_table "employee_invitations", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "employee_id", null: false
    t.bigint "company_user_id"
    t.string "phone_e164", null: false
    t.uuid "batch_id"
    t.string "whatsapp_template_name"
    t.string "delivery_status", default: "queued", null: false
    t.string "meta_message_id"
    t.datetime "sent_at"
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_employee_invitations_on_company_id"
    t.index ["company_user_id"], name: "index_employee_invitations_on_company_user_id"
    t.index ["employee_id"], name: "index_employee_invitations_on_employee_id"
  end

  create_table "employee_market_alerts", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.bigint "company_id", null: false
    t.bigint "catalog_candidate_id", null: false
    t.float "fit_score", default: 0.0, null: false
    t.text "fit_rationale"
    t.jsonb "email_body", default: {}, null: false
    t.string "status", default: "draft", null: false
    t.string "period_month", null: false
    t.datetime "sent_at"
    t.string "delivery_status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["catalog_candidate_id"], name: "index_employee_market_alerts_on_catalog_candidate_id"
    t.index ["company_id"], name: "index_employee_market_alerts_on_company_id"
    t.index ["employee_id", "catalog_candidate_id"], name: "idx_employee_market_alerts_unique_candidate", unique: true
    t.index ["employee_id", "period_month"], name: "index_employee_market_alerts_on_employee_id_and_period_month"
    t.index ["employee_id"], name: "index_employee_market_alerts_on_employee_id"
    t.index ["status"], name: "index_employee_market_alerts_on_status"
  end

  create_table "employee_nudges", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.bigint "company_user_id"
    t.bigint "conversation_id"
    t.string "channel", default: "whatsapp_template", null: false
    t.string "meta_message_id"
    t.datetime "sent_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "delivery_status", default: "queued", null: false
    t.text "error_message"
    t.string "whatsapp_status"
    t.string "email_status"
    t.index ["company_user_id"], name: "index_employee_nudges_on_company_user_id"
    t.index ["conversation_id"], name: "index_employee_nudges_on_conversation_id"
    t.index ["employee_id"], name: "index_employee_nudges_on_employee_id"
  end

  create_table "employee_submissions", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.string "submission_id", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id", "submission_id"], name: "idx_employee_submission_identity", unique: true
    t.index ["conversation_id"], name: "index_employee_submissions_on_conversation_id"
  end

  create_table "employee_value_digests", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.bigint "company_id", null: false
    t.string "status", default: "draft", null: false
    t.string "period_key", null: false
    t.jsonb "content", default: {}, null: false
    t.jsonb "source_refs", default: [], null: false
    t.string "model_version"
    t.string "prompt_version"
    t.datetime "generated_at"
    t.datetime "reviewed_at"
    t.datetime "sent_at"
    t.datetime "opened_at"
    t.string "delivery_status"
    t.jsonb "feedback", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_employee_value_digests_on_company_id"
    t.index ["employee_id", "period_key"], name: "index_employee_value_digests_on_employee_id_and_period_key", unique: true
    t.index ["employee_id"], name: "index_employee_value_digests_on_employee_id"
  end

  create_table "employee_value_preferences", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.boolean "email_opt_in", default: false, null: false
    t.string "frequency", default: "monthly", null: false
    t.string "locale", default: "en"
    t.string "interests", default: [], array: true
    t.datetime "unsubscribed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_employee_value_preferences_on_employee_id", unique: true
  end

  create_table "employee_web_sessions", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.bigint "company_id", null: false
    t.string "token_digest", null: false
    t.datetime "expires_at", null: false
    t.datetime "verified_at"
    t.datetime "last_seen_at"
    t.string "ip_address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_employee_web_sessions_on_company_id"
    t.index ["employee_id", "expires_at"], name: "index_employee_web_sessions_on_employee_id_and_expires_at"
    t.index ["employee_id"], name: "index_employee_web_sessions_on_employee_id"
    t.index ["token_digest"], name: "index_employee_web_sessions_on_token_digest", unique: true
  end

  create_table "employees", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "phone_e164", null: false
    t.string "display_name"
    t.string "department"
    t.string "role_title"
    t.string "seniority"
    t.string "preferred_language"
    t.string "participation_status", default: "invited", null: false
    t.string "onboarding_step", default: "awaiting_name", null: false
    t.datetime "consent_given_at"
    t.string "consent_text_version"
    t.datetime "invited_at"
    t.datetime "started_at"
    t.datetime "completed_at"
    t.datetime "verified_at"
    t.datetime "last_active_at"
    t.datetime "last_nudged_at"
    t.bigint "invited_by_company_user_id"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "email"
    t.string "preferred_channel", default: "whatsapp", null: false
    t.index ["company_id"], name: "index_employees_on_company_id"
    t.index ["email"], name: "index_employees_on_email", where: "(email IS NOT NULL)"
    t.index ["invited_by_company_user_id"], name: "index_employees_on_invited_by_company_user_id"
    t.index ["phone_e164"], name: "index_employees_on_phone_e164", unique: true
  end

  create_table "engagement_departments", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.string "name", null: false
    t.string "normalized_name", null: false
    t.string "parent_unit"
    t.string "boundary_note"
    t.string "status", default: "proposed", null: false
    t.string "source", null: false
    t.bigint "created_by_participant_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_engagement_departments_on_company_id"
    t.index ["created_by_participant_id"], name: "index_engagement_departments_on_created_by_participant_id"
    t.index ["engagement_id", "normalized_name"], name: "idx_on_engagement_id_normalized_name_5c2b4d5db2", unique: true
    t.index ["engagement_id"], name: "index_engagement_departments_on_engagement_id"
  end

  create_table "engagement_participants", force: :cascade do |t|
    t.bigint "engagement_id", null: false
    t.bigint "company_id", null: false
    t.string "participant_type", null: false
    t.string "name", null: false
    t.string "role_title"
    t.string "department"
    t.string "scope"
    t.string "email"
    t.string "phone_e164"
    t.string "preferred_language"
    t.boolean "nominated_by_client", default: true, null: false
    t.boolean "added_after_pricing", default: false, null: false
    t.string "source", default: "ONBOARDING", null: false
    t.bigint "employee_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "persona"
    t.string "participation_status", default: "NOT_INVITED", null: false
    t.bigint "company_user_id"
    t.datetime "invited_at"
    t.string "access_token_digest"
    t.datetime "access_token_expires_at"
    t.datetime "consent_recorded_at"
    t.string "consent_text_version"
    t.integer "reminder_count", default: 0, null: false
    t.datetime "last_reminded_at"
    t.text "consultant_focus"
    t.index ["access_token_digest"], name: "index_engagement_participants_on_access_token_digest", unique: true
    t.index ["company_id"], name: "index_engagement_participants_on_company_id"
    t.index ["company_user_id"], name: "index_engagement_participants_on_company_user_id"
    t.index ["employee_id"], name: "index_engagement_participants_on_employee_id"
    t.index ["engagement_id", "participant_type"], name: "idx_on_engagement_id_participant_type_7c38bdc612"
    t.index ["engagement_id", "phone_e164"], name: "index_engagement_participants_on_engagement_id_and_phone_e164", unique: true, where: "(phone_e164 IS NOT NULL)"
    t.index ["engagement_id"], name: "index_engagement_participants_on_engagement_id"
  end

  create_table "engagements", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "status", default: "SET_UP", null: false
    t.jsonb "status_history", default: [], null: false
    t.string "scope_type", default: "COMPANY", null: false
    t.text "departments_in_scope", default: [], null: false, array: true
    t.bigint "key_user_id"
    t.bigint "lead_consultant_id"
    t.text "languages", default: ["en"], null: false, array: true
    t.string "proposal_reference"
    t.datetime "confidentiality_acknowledged_at"
    t.bigint "confidentiality_acknowledged_by_id"
    t.datetime "onboarding_submitted_at"
    t.jsonb "planned_departments", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "confidentiality_text_version"
    t.string "prefill_status", default: "not_started", null: false
    t.string "prefill_error"
    t.text "prefill_entity_note"
    t.datetime "prefill_finished_at"
    t.string "currency", default: "AED", null: false
    t.string "management_questionnaire_version"
    t.index ["company_id", "status"], name: "index_engagements_on_company_id_and_status"
    t.index ["company_id"], name: "index_engagements_on_company_id"
    t.index ["confidentiality_acknowledged_by_id"], name: "index_engagements_on_confidentiality_acknowledged_by_id"
    t.index ["key_user_id"], name: "index_engagements_on_key_user_id"
    t.index ["lead_consultant_id"], name: "index_engagements_on_lead_consultant_id"
  end

  create_table "estimate_overrides", force: :cascade do |t|
    t.bigint "quote_id", null: false
    t.string "kind", null: false
    t.decimal "original_total", precision: 12, scale: 2, null: false
    t.decimal "adjusted_total", precision: 12, scale: 2, null: false
    t.string "structured_reason", null: false
    t.text "free_text"
    t.bigint "actor_id", null: false
    t.datetime "created_at", null: false
    t.index ["actor_id"], name: "index_estimate_overrides_on_actor_id"
    t.index ["quote_id"], name: "index_estimate_overrides_on_quote_id"
  end

  create_table "findings", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "employee_id"
    t.bigint "conversation_id"
    t.string "source_key", null: false
    t.string "department"
    t.string "role_title"
    t.string "area", null: false
    t.string "title"
    t.text "what_happens_now"
    t.text "friction"
    t.string "frequency_as_said"
    t.decimal "frequency_min", precision: 10, scale: 2
    t.decimal "frequency_max", precision: 10, scale: 2
    t.string "frequency_unit"
    t.string "duration_as_said"
    t.decimal "duration_min", precision: 10, scale: 2
    t.decimal "duration_max", precision: 10, scale: 2
    t.string "duration_unit"
    t.string "effort_type", default: "unknown", null: false
    t.integer "annual_hours_min"
    t.integer "annual_hours_max"
    t.jsonb "hours_basis", default: {}, null: false
    t.string "basis", default: "discovery", null: false
    t.string "confidence", default: "medium", null: false
    t.boolean "single_occupant_role", default: false, null: false
    t.string "status", default: "draft", null: false
    t.bigint "merged_into_id"
    t.jsonb "evidence", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "consultant_title"
    t.text "consultant_what_happens_now"
    t.text "consultant_friction"
    t.text "consultant_note"
    t.bigint "reviewed_by_id"
    t.datetime "reviewed_at"
    t.jsonb "consultant_effort", default: {}, null: false
    t.text "cause"
    t.boolean "cause_stated", default: false, null: false
    t.string "intervention_type"
    t.text "direction"
    t.string "draft_digest"
    t.text "consultant_cause"
    t.boolean "consultant_cause_stated"
    t.string "consultant_intervention_type"
    t.text "consultant_direction"
    t.text "dependency"
    t.text "consultant_dependency"
    t.bigint "depends_on_ids", default: [], null: false, array: true
    t.bigint "consultant_depends_on_ids", array: true
    t.index ["company_id", "source_key"], name: "index_findings_on_company_id_and_source_key", unique: true
    t.index ["company_id", "status"], name: "index_findings_on_company_id_and_status"
    t.index ["company_id"], name: "index_findings_on_company_id"
    t.index ["conversation_id"], name: "index_findings_on_conversation_id"
    t.index ["employee_id"], name: "index_findings_on_employee_id"
    t.index ["merged_into_id"], name: "index_findings_on_merged_into_id"
    t.index ["reviewed_by_id"], name: "index_findings_on_reviewed_by_id"
  end

  create_table "impersonation_sessions", force: :cascade do |t|
    t.bigint "platform_user_id", null: false
    t.bigint "company_user_id", null: false
    t.bigint "company_id", null: false
    t.string "token_jti", null: false
    t.datetime "expires_at", null: false
    t.datetime "ended_at"
    t.string "ip_address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_impersonation_sessions_on_company_id"
    t.index ["company_user_id"], name: "index_impersonation_sessions_on_company_user_id"
    t.index ["platform_user_id", "ended_at"], name: "index_impersonation_sessions_on_platform_user_id_and_ended_at"
    t.index ["platform_user_id"], name: "index_impersonation_sessions_on_platform_user_id"
    t.index ["token_jti"], name: "index_impersonation_sessions_on_token_jti", unique: true
  end

  create_table "insight_timeline_events", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "event_type", null: false
    t.string "target_type"
    t.bigint "target_id"
    t.string "title", null: false
    t.text "summary"
    t.datetime "occurred_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "occurred_at"], name: "index_insight_timeline_events_on_company_id_and_occurred_at"
    t.index ["company_id"], name: "index_insight_timeline_events_on_company_id"
  end

  create_table "management_discovery_contexts", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "engagement_participant_id", null: false
    t.bigint "conversation_session_id", null: false
    t.integer "version", default: 1, null: false
    t.bigint "parent_version_id"
    t.string "status", null: false
    t.string "persona"
    t.string "scope"
    t.string "schema_version", null: false
    t.string "prompt_version"
    t.jsonb "content", default: {}, null: false
    t.jsonb "neutral_employee_context", default: [], null: false
    t.jsonb "unknowns", default: [], null: false
    t.jsonb "contradictions", default: [], null: false
    t.jsonb "completion", default: {}, null: false
    t.jsonb "coverage_state", default: {}, null: false
    t.jsonb "consultant_private", default: {}, null: false
    t.string "fallback_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_management_discovery_contexts_on_company_id"
    t.index ["conversation_session_id"], name: "index_management_discovery_contexts_on_conversation_session_id", unique: true
    t.index ["engagement_id"], name: "index_management_discovery_contexts_on_engagement_id"
    t.index ["engagement_participant_id", "version"], name: "idx_on_engagement_participant_id_version_2e610d2200", unique: true
  end

  create_table "management_discovery_profiles", force: :cascade do |t|
    t.uuid "profile_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "snapshot_id", null: false
    t.string "questionnaire_version", null: false
    t.integer "version", default: 1, null: false
    t.string "status", default: "pending", null: false
    t.jsonb "payload"
    t.string "prompt_version"
    t.bigint "reviewed_by_id"
    t.datetime "reviewed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_management_discovery_profiles_on_company_id"
    t.index ["engagement_id"], name: "index_management_discovery_profiles_on_engagement_id"
    t.index ["profile_id"], name: "index_management_discovery_profiles_on_profile_id", unique: true
    t.index ["reviewed_by_id"], name: "index_management_discovery_profiles_on_reviewed_by_id"
    t.index ["snapshot_id", "version"], name: "index_management_discovery_profiles_on_snapshot_id_and_version", unique: true
    t.index ["snapshot_id"], name: "index_management_discovery_profiles_on_snapshot_id"
    t.check_constraint "status::text = ANY (ARRAY['pending'::character varying, 'ready'::character varying, 'needs_review'::character varying, 'failed'::character varying, 'consultant_reviewed'::character varying]::text[])", name: "mdp_status"
  end

  create_table "management_questionnaire_answer_drafts", force: :cascade do |t|
    t.bigint "session_id", null: false
    t.string "question_id", null: false
    t.jsonb "payload", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["session_id", "question_id"], name: "idx_mq_drafts_session_question", unique: true
    t.index ["session_id"], name: "index_management_questionnaire_answer_drafts_on_session_id"
  end

  create_table "management_questionnaire_answers", force: :cascade do |t|
    t.uuid "answer_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "session_id", null: false
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "engagement_participant_id", null: false
    t.string "question_id", null: false
    t.integer "revision", null: false
    t.string "questionnaire_version", null: false
    t.string "scope_mode"
    t.text "scope_ids", default: [], null: false, array: true
    t.string "variant", null: false
    t.string "status", null: false
    t.string "language", null: false
    t.text "input_channels", default: [], null: false, array: true
    t.text "raw_answer"
    t.text "selected_option_ids", default: [], null: false, array: true
    t.jsonb "selected_option_labels", default: {}, null: false
    t.jsonb "other_text_by_option", default: {}, null: false
    t.jsonb "structured_input_values", default: {}, null: false
    t.jsonb "fields", default: {}, null: false
    t.jsonb "field_evidence", default: [], null: false
    t.text "conflict_ids", default: [], null: false, array: true
    t.boolean "clarification_used", default: false, null: false
    t.string "extraction_status", default: "not_run", null: false
    t.string "client_request_id", null: false
    t.bigint "superseded_by_id"
    t.datetime "saved_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["answer_id"], name: "index_management_questionnaire_answers_on_answer_id", unique: true
    t.index ["company_id"], name: "index_management_questionnaire_answers_on_company_id"
    t.index ["engagement_id"], name: "index_management_questionnaire_answers_on_engagement_id"
    t.index ["engagement_participant_id"], name: "idx_on_engagement_participant_id_f0863e97cb"
    t.index ["session_id", "client_request_id"], name: "idx_mq_answers_idempotency", unique: true
    t.index ["session_id", "question_id", "revision"], name: "idx_mq_answers_session_question_revision", unique: true
    t.index ["session_id"], name: "index_management_questionnaire_answers_on_session_id"
    t.index ["superseded_by_id"], name: "index_management_questionnaire_answers_on_superseded_by_id"
    t.check_constraint "extraction_status::text = ANY (ARRAY['not_run'::character varying, 'pending'::character varying, 'extracted'::character varying, 'failed'::character varying, 'needs_review'::character varying]::text[])", name: "mq_answers_extraction_status"
    t.check_constraint "status::text = ANY (ARRAY['answered'::character varying, 'partial'::character varying, 'unknown'::character varying, 'not_applicable'::character varying, 'skipped'::character varying]::text[])", name: "mq_answers_status"
  end

  create_table "management_questionnaire_registry_entries", force: :cascade do |t|
    t.bigint "session_id", null: false
    t.string "registry", null: false
    t.string "ref_id", null: false
    t.string "kind", null: false
    t.string "name", null: false
    t.string "option_id"
    t.string "source_question_id", null: false
    t.uuid "source_answer_id", null: false
    t.string "source_path", null: false
    t.text "scope_ids", default: [], null: false, array: true
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["session_id", "ref_id"], name: "idx_mq_registry_session_ref", unique: true
    t.index ["session_id", "registry", "status"], name: "idx_mq_registry_session_registry"
    t.index ["session_id"], name: "index_management_questionnaire_registry_entries_on_session_id"
  end

  create_table "management_questionnaire_sessions", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "engagement_participant_id", null: false
    t.string "questionnaire_id", null: false
    t.string "questionnaire_version", null: false
    t.integer "revision", default: 1, null: false
    t.bigint "parent_session_id"
    t.string "state", default: "A_IN_PROGRESS", null: false
    t.string "cursor_question_id", default: "A01", null: false
    t.datetime "paused_at"
    t.string "language", default: "en", null: false
    t.string "scope_mode"
    t.text "scope_ids", default: [], null: false, array: true
    t.jsonb "scope_departments", default: [], null: false
    t.string "variant", default: "COMMON", null: false
    t.string "scope_status", default: "unconfirmed", null: false
    t.string "awaiting_reason"
    t.jsonb "assigned_boundary", default: {}, null: false
    t.string "authority_status", default: "not_required", null: false
    t.jsonb "authority_request", default: {}, null: false
    t.string "authority_decided_by_type"
    t.bigint "authority_decided_by_id"
    t.datetime "authority_decided_at"
    t.text "authority_reason"
    t.jsonb "clarification_counts", default: {}, null: false
    t.jsonb "state_history", default: [], null: false
    t.integer "lock_version", default: 0, null: false
    t.datetime "started_at"
    t.datetime "last_activity_at"
    t.datetime "completed_at"
    t.datetime "superseded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_management_questionnaire_sessions_on_company_id"
    t.index ["engagement_id"], name: "index_management_questionnaire_sessions_on_engagement_id"
    t.index ["engagement_participant_id", "revision"], name: "idx_mq_sessions_participant_revision", unique: true
    t.index ["engagement_participant_id"], name: "idx_mq_sessions_one_open_per_participant", unique: true, where: "((state)::text <> 'SUPERSEDED'::text)"
    t.index ["engagement_participant_id"], name: "idx_on_engagement_participant_id_3886f86188"
    t.index ["parent_session_id"], name: "index_management_questionnaire_sessions_on_parent_session_id"
    t.check_constraint "authority_status::text = ANY (ARRAY['not_required'::character varying, 'pending'::character varying, 'approved'::character varying, 'rejected'::character varying]::text[])", name: "mq_sessions_authority_status"
    t.check_constraint "state::text = ANY (ARRAY['A_IN_PROGRESS'::character varying, 'AWAITING_SCOPE'::character varying, 'B_IN_PROGRESS'::character varying, 'AB_COMPLETE'::character varying, 'SUPERSEDED'::character varying]::text[])", name: "mq_sessions_state"
  end

  create_table "management_questionnaire_snapshots", force: :cascade do |t|
    t.uuid "snapshot_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "session_id", null: false
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "engagement_participant_id", null: false
    t.string "questionnaire_version", null: false
    t.string "scope_mode", null: false
    t.text "scope_ids", default: [], null: false, array: true
    t.string "variant", null: false
    t.jsonb "answer_ids", default: {}, null: false
    t.jsonb "payload", default: {}, null: false
    t.string "checksum", null: false
    t.datetime "created_at", null: false
    t.index ["company_id"], name: "index_management_questionnaire_snapshots_on_company_id"
    t.index ["engagement_id"], name: "index_management_questionnaire_snapshots_on_engagement_id"
    t.index ["engagement_participant_id"], name: "idx_on_engagement_participant_id_fd466b687f"
    t.index ["session_id"], name: "index_management_questionnaire_snapshots_on_session_id", unique: true
    t.index ["snapshot_id"], name: "index_management_questionnaire_snapshots_on_snapshot_id", unique: true
  end

  create_table "management_validations", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "synthesis_run_id"
    t.bigint "strategic_finding_id", null: false
    t.integer "strategic_finding_version", null: false
    t.integer "version", default: 1, null: false
    t.bigint "parent_version_id"
    t.string "status", default: "PROPOSED", null: false
    t.text "management_view", null: false
    t.text "what_evidence_shows"
    t.string "relationship", null: false
    t.boolean "material", default: false, null: false
    t.text "note"
    t.jsonb "evidence", default: [], null: false
    t.text "resolution"
    t.string "origin", default: "AI", null: false
    t.string "prompt_version"
    t.string "schema_version", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_management_validations_on_company_id"
    t.index ["engagement_id", "status"], name: "index_management_validations_on_engagement_id_and_status"
    t.index ["engagement_id"], name: "index_management_validations_on_engagement_id"
    t.index ["strategic_finding_id"], name: "index_management_validations_on_strategic_finding_id"
    t.index ["synthesis_run_id"], name: "index_management_validations_on_synthesis_run_id"
  end

  create_table "margin_floor_versions", force: :cascade do |t|
    t.integer "version", null: false
    t.decimal "value", precision: 5, scale: 4, null: false
    t.datetime "effective_from", null: false
    t.text "reason", null: false
    t.string "changed_by_type"
    t.bigint "changed_by_id"
    t.datetime "created_at", null: false
    t.index ["changed_by_type", "changed_by_id"], name: "index_margin_floor_versions_on_changed_by"
    t.index ["version"], name: "index_margin_floor_versions_on_version", unique: true
  end

  create_table "media_attachments", force: :cascade do |t|
    t.bigint "message_id", null: false
    t.bigint "company_id", null: false
    t.bigint "employee_id", null: false
    t.bigint "conversation_id", null: false
    t.string "attachment_type", null: false
    t.string "mime_type"
    t.string "storage_key"
    t.string "meta_media_id"
    t.string "status", default: "pending", null: false
    t.text "extracted_text"
    t.text "processing_error"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "caption"
    t.jsonb "structured_insights", default: {}, null: false
    t.float "confidence"
    t.integer "duration_ms"
    t.string "language"
    t.bigint "document_id"
    t.index ["company_id"], name: "index_media_attachments_on_company_id"
    t.index ["conversation_id"], name: "index_media_attachments_on_conversation_id"
    t.index ["document_id"], name: "index_media_attachments_on_document_id"
    t.index ["employee_id"], name: "index_media_attachments_on_employee_id"
    t.index ["message_id"], name: "index_media_attachments_on_message_id"
    t.index ["meta_media_id"], name: "index_media_attachments_on_meta_media_id", unique: true, where: "(meta_media_id IS NOT NULL)"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.string "direction", null: false
    t.string "channel", default: "whatsapp", null: false
    t.string "message_type", null: false
    t.text "body"
    t.jsonb "raw_payload", default: {}, null: false
    t.string "external_id"
    t.string "processing_status", default: "ready", null: false
    t.boolean "is_discovery_question", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "consultant_followup", default: false, null: false
    t.string "agent_id"
    t.jsonb "routing_decision", default: {}, null: false
    t.string "track", null: false
    t.string "track_ref_type"
    t.bigint "track_ref_id"
    t.bigint "employee_submission_id"
    t.bigint "reply_to_message_id"
    t.string "delivery_status"
    t.datetime "delivery_lease_until"
    t.string "delivery_token"
    t.index ["agent_id"], name: "index_messages_on_agent_id", where: "(agent_id IS NOT NULL)"
    t.index ["conversation_id", "consultant_followup", "created_at"], name: "index_messages_on_conversation_followup"
    t.index ["conversation_id", "track", "created_at"], name: "index_messages_on_conversation_track"
    t.index ["conversation_id"], name: "index_messages_on_conversation_id"
    t.index ["employee_submission_id"], name: "index_messages_on_employee_submission_id", unique: true
    t.index ["external_id"], name: "index_messages_on_external_id", unique: true, where: "(external_id IS NOT NULL)"
    t.index ["reply_to_message_id"], name: "index_messages_on_reply_to_message_id", unique: true
    t.index ["track_ref_type", "track_ref_id"], name: "index_messages_on_track_ref", where: "(track_ref_type IS NOT NULL)"
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "company_id"
    t.string "recipient_type", null: false
    t.bigint "recipient_id", null: false
    t.string "notification_type", null: false
    t.string "title", null: false
    t.text "body", null: false
    t.string "action_url"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "read_at"
    t.datetime "emailed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_notifications_on_company_id"
    t.index ["recipient_type", "recipient_id"], name: "index_notifications_on_recipient_type_and_recipient_id"
  end

  create_table "patterns", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "title", null: false
    t.text "description"
    t.float "confidence", default: 0.0, null: false
    t.string "departments", default: [], array: true
    t.string "status", default: "emerging", null: false
    t.jsonb "linked_signal_ids", default: [], null: false
    t.datetime "first_seen_at", null: false
    t.datetime "last_updated_at", null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "confidence_history", default: [], null: false
    t.index ["company_id", "title"], name: "index_patterns_on_company_id_and_title", unique: true
    t.index ["company_id"], name: "index_patterns_on_company_id"
  end

  create_table "planned_initiatives", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "management_discovery_context_id", null: false
    t.string "initiative_type", null: false
    t.text "description", null: false
    t.string "timing"
    t.string "status", null: false
    t.string "affected_areas", default: [], null: false, array: true
    t.string "evidence", default: [], null: false, array: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_planned_initiatives_on_company_id"
    t.index ["engagement_id"], name: "index_planned_initiatives_on_engagement_id"
    t.index ["management_discovery_context_id"], name: "index_planned_initiatives_on_management_discovery_context_id"
  end

  create_table "platform_audit_logs", force: :cascade do |t|
    t.bigint "platform_user_id", null: false
    t.string "action", null: false
    t.string "target_type"
    t.bigint "target_id"
    t.jsonb "metadata", default: {}, null: false
    t.string "ip_address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_platform_audit_logs_on_created_at"
    t.index ["platform_user_id"], name: "index_platform_audit_logs_on_platform_user_id"
    t.index ["target_type", "target_id"], name: "index_platform_audit_logs_on_target_type_and_target_id"
  end

  create_table "platform_users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "name", null: false
    t.string "role", default: "super_admin", null: false
    t.string "jti", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_platform_users_on_email", unique: true
    t.index ["jti"], name: "index_platform_users_on_jti", unique: true
  end

  create_table "prefill_candidates", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.string "target_field", null: false
    t.jsonb "value", null: false
    t.text "display_text"
    t.string "confidence", null: false
    t.string "source_url", null: false
    t.text "evidence_excerpt", null: false
    t.string "status", default: "PROPOSED", null: false
    t.string "website_url", null: false
    t.string "prompt_version", null: false
    t.datetime "extracted_at", null: false
    t.string "decided_by_type"
    t.bigint "decided_by_id"
    t.datetime "decided_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_prefill_candidates_on_company_id"
    t.index ["decided_by_type", "decided_by_id"], name: "index_prefill_candidates_on_decided_by"
    t.index ["engagement_id", "status"], name: "index_prefill_candidates_on_engagement_id_and_status"
    t.index ["engagement_id"], name: "index_prefill_candidates_on_engagement_id"
  end

  create_table "process_cluster_memberships", force: :cascade do |t|
    t.bigint "process_cluster_revision_id", null: false
    t.bigint "task_source_id", null: false
    t.jsonb "effort_observations", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["process_cluster_revision_id", "task_source_id"], name: "index_process_cluster_memberships_on_revision_and_source", unique: true
    t.index ["process_cluster_revision_id"], name: "idx_on_process_cluster_revision_id_1102843480"
    t.index ["task_source_id"], name: "index_process_cluster_memberships_on_task_source_id"
  end

  create_table "process_cluster_revisions", force: :cascade do |t|
    t.bigint "process_cluster_id", null: false
    t.integer "number", null: false
    t.string "status", null: false
    t.string "confidence", null: false
    t.text "rationale", null: false
    t.string "fingerprint", null: false
    t.jsonb "relationships", default: [], null: false
    t.jsonb "effort_summary", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["process_cluster_id", "number"], name: "idx_on_process_cluster_id_number_451f5bf844", unique: true
    t.index ["process_cluster_id"], name: "index_process_cluster_revisions_on_process_cluster_id"
  end

  create_table "process_clusters", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "anchor_key", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "anchor_key"], name: "index_process_clusters_on_company_id_and_anchor_key", unique: true
    t.index ["company_id"], name: "index_process_clusters_on_company_id"
  end

  create_table "process_relationships", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "synthesis_run_id"
    t.bigint "from_finding_id", null: false
    t.bigint "to_finding_id", null: false
    t.string "pair_digest", null: false
    t.integer "version", default: 1, null: false
    t.bigint "parent_version_id"
    t.string "status", default: "CURRENT", null: false
    t.string "relationship_type", null: false
    t.string "confidence", null: false
    t.string "recommendation", null: false
    t.string "same_execution", default: "UNKNOWN", null: false
    t.jsonb "tests", default: {}, null: false
    t.jsonb "variant_assessment", default: {}, null: false
    t.jsonb "evidence_for", default: [], null: false
    t.jsonb "evidence_against", default: [], null: false
    t.text "effort_note"
    t.text "rationale"
    t.text "clarification"
    t.string "origin", default: "AI", null: false
    t.string "prompt_version"
    t.string "schema_version", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_process_relationships_on_company_id"
    t.index ["engagement_id", "pair_digest"], name: "index_process_relationships_on_engagement_id_and_pair_digest"
    t.index ["engagement_id", "status"], name: "index_process_relationships_on_engagement_id_and_status"
    t.index ["engagement_id"], name: "index_process_relationships_on_engagement_id"
    t.index ["from_finding_id"], name: "index_process_relationships_on_from_finding_id"
    t.index ["synthesis_run_id"], name: "index_process_relationships_on_synthesis_run_id"
    t.index ["to_finding_id"], name: "index_process_relationships_on_to_finding_id"
  end

  create_table "profile_changes", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "field", null: false
    t.jsonb "from_value"
    t.jsonb "to_value"
    t.string "source", null: false
    t.string "actor_type"
    t.bigint "actor_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "created_at"], name: "index_profile_changes_on_company_id_and_created_at"
  end

  create_table "quote_events", force: :cascade do |t|
    t.bigint "quote_id", null: false
    t.string "event", null: false
    t.string "actor_type"
    t.bigint "actor_id"
    t.jsonb "detail", default: {}, null: false
    t.datetime "created_at", null: false
    t.index ["actor_type", "actor_id"], name: "index_quote_events_on_actor"
    t.index ["quote_id", "event"], name: "index_quote_events_on_quote_id_and_event"
    t.index ["quote_id"], name: "index_quote_events_on_quote_id"
  end

  create_table "quotes", force: :cascade do |t|
    t.bigint "engagement_id", null: false
    t.bigint "company_id", null: false
    t.string "quote_stage", null: false
    t.integer "version", null: false
    t.bigint "parent_quote_id"
    t.string "status", default: "PROPOSED", null: false
    t.string "currency", null: false
    t.bigint "rate_card_version_id", null: false
    t.bigint "margin_floor_version_id", null: false
    t.jsonb "inputs", default: {}, null: false
    t.jsonb "estimate", default: {}, null: false
    t.jsonb "line_items", default: [], null: false
    t.decimal "subtotal", precision: 12, scale: 2, null: false
    t.decimal "tax_rate", precision: 5, scale: 4, default: "0.0", null: false
    t.decimal "tax_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "total", precision: 12, scale: 2, null: false
    t.decimal "additional_participant_rate", precision: 12, scale: 2, null: false
    t.integer "participants_included", null: false
    t.integer "deep_dives_included", null: false
    t.jsonb "internal", default: {}, null: false
    t.decimal "margin_percent", precision: 6, scale: 2, null: false
    t.boolean "below_floor", default: false, null: false
    t.date "valid_until"
    t.jsonb "admin_explanation", default: {}, null: false
    t.jsonb "client_scope", default: {}, null: false
    t.string "explanation_source", default: "TEMPLATE", null: false
    t.bigint "approved_by_id"
    t.datetime "approved_at"
    t.datetime "issued_at"
    t.datetime "first_viewed_at"
    t.bigint "accepted_by_id"
    t.datetime "accepted_at"
    t.bigint "declined_by_id"
    t.datetime "declined_at"
    t.text "decline_reason"
    t.bigint "rejected_by_id"
    t.datetime "rejected_at"
    t.text "rejection_note"
    t.string "pdf_storage_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["accepted_by_id"], name: "index_quotes_on_accepted_by_id"
    t.index ["approved_by_id"], name: "index_quotes_on_approved_by_id"
    t.index ["company_id"], name: "index_quotes_on_company_id"
    t.index ["declined_by_id"], name: "index_quotes_on_declined_by_id"
    t.index ["engagement_id", "quote_stage", "version"], name: "index_quotes_on_engagement_id_and_quote_stage_and_version", unique: true
    t.index ["engagement_id", "quote_stage"], name: "index_quotes_one_accepted_per_stage", unique: true, where: "((status)::text = 'ACCEPTED'::text)"
    t.index ["engagement_id", "quote_stage"], name: "index_quotes_one_open_per_stage", unique: true, where: "((status)::text = ANY ((ARRAY['PROPOSED'::character varying, 'ISSUED'::character varying])::text[]))"
    t.index ["engagement_id"], name: "index_quotes_on_engagement_id"
    t.index ["margin_floor_version_id"], name: "index_quotes_on_margin_floor_version_id"
    t.index ["parent_quote_id"], name: "index_quotes_on_parent_quote_id"
    t.index ["rate_card_version_id"], name: "index_quotes_on_rate_card_version_id"
    t.index ["rejected_by_id"], name: "index_quotes_on_rejected_by_id"
    t.index ["status"], name: "index_quotes_on_status"
  end

  create_table "rate_card_versions", force: :cascade do |t|
    t.integer "version", null: false
    t.datetime "effective_from", null: false
    t.string "currency", default: "AED", null: false
    t.jsonb "rates", default: {}, null: false
    t.jsonb "stage1", default: {}, null: false
    t.boolean "placeholder", default: false, null: false
    t.text "reason", null: false
    t.string "changed_by_type"
    t.bigint "changed_by_id"
    t.datetime "created_at", null: false
    t.index ["changed_by_type", "changed_by_id"], name: "index_rate_card_versions_on_changed_by"
    t.index ["version"], name: "index_rate_card_versions_on_version", unique: true
  end

  create_table "recommendation_feedbacks", force: :cascade do |t|
    t.bigint "recommendation_id", null: false
    t.bigint "company_user_id", null: false
    t.string "feedback", null: false
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_user_id"], name: "index_recommendation_feedbacks_on_company_user_id"
    t.index ["recommendation_id"], name: "index_recommendation_feedbacks_on_recommendation_id"
  end

  create_table "recommendations", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "title", null: false
    t.text "description"
    t.text "implementation_outline"
    t.string "priority", default: "medium"
    t.string "status", default: "published", null: false
    t.jsonb "catalog_matches", default: [], null: false
    t.jsonb "related_signal_ids", default: [], null: false
    t.jsonb "related_pattern_ids", default: [], null: false
    t.string "company_feedback", default: "no_response", null: false
    t.text "company_feedback_note"
    t.datetime "company_feedback_at"
    t.bigint "company_feedback_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_feedback_by_id"], name: "index_recommendations_on_company_feedback_by_id"
    t.index ["company_id", "title"], name: "index_recommendations_on_company_id_and_title"
    t.index ["company_id"], name: "index_recommendations_on_company_id"
  end

  create_table "report_artifacts", force: :cascade do |t|
    t.bigint "report_id", null: false
    t.string "variant", null: false
    t.string "storage_key"
    t.string "content_type", default: "application/pdf"
    t.integer "page_count"
    t.datetime "generated_at"
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "reader_storage_key"
    t.index ["report_id", "variant"], name: "index_report_artifacts_on_report_id_and_variant", unique: true
    t.index ["report_id"], name: "index_report_artifacts_on_report_id"
  end

  create_table "report_review_comments", force: :cascade do |t|
    t.bigint "report_review_id", null: false
    t.bigint "consultant_user_id", null: false
    t.string "section_key", null: false
    t.text "body", null: false
    t.boolean "resolved", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["consultant_user_id"], name: "index_report_review_comments_on_consultant_user_id"
    t.index ["report_review_id", "section_key"], name: "index_report_review_comments_on_review_and_section"
    t.index ["report_review_id"], name: "index_report_review_comments_on_report_review_id"
  end

  create_table "report_review_findings", force: :cascade do |t|
    t.bigint "report_review_id", null: false
    t.bigint "consultant_user_id", null: false
    t.string "finding_type", null: false
    t.string "section_key"
    t.string "target_type"
    t.bigint "target_id"
    t.string "disposition"
    t.string "severity", default: "info", null: false
    t.text "body", null: false
    t.jsonb "evidence_refs", default: [], null: false
    t.boolean "publishable", default: true, null: false
    t.string "resolution_status", default: "open", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["consultant_user_id"], name: "index_report_review_findings_on_consultant_user_id"
    t.index ["report_review_id", "finding_type"], name: "idx_on_report_review_id_finding_type_37d951f5e0"
    t.index ["report_review_id"], name: "index_report_review_findings_on_report_review_id"
  end

  create_table "report_review_section_states", force: :cascade do |t|
    t.bigint "report_review_id", null: false
    t.string "section_key", null: false
    t.string "status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["report_review_id", "section_key"], name: "index_report_review_section_states_unique", unique: true
    t.index ["report_review_id"], name: "index_report_review_section_states_on_report_review_id"
  end

  create_table "report_reviews", force: :cascade do |t|
    t.bigint "report_id", null: false
    t.bigint "consultant_user_id", null: false
    t.bigint "company_id", null: false
    t.string "status", default: "pending", null: false
    t.text "overall_note"
    t.datetime "submitted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "opportunity_amount"
    t.string "opportunity_unit"
    t.text "opportunity_basis"
    t.index ["company_id"], name: "index_report_reviews_on_company_id"
    t.index ["consultant_user_id"], name: "index_report_reviews_on_consultant_user_id"
    t.index ["report_id", "consultant_user_id"], name: "index_report_reviews_on_report_id_and_consultant_user_id", unique: true
    t.index ["report_id"], name: "index_report_reviews_on_report_id"
  end

  create_table "report_section_overrides", force: :cascade do |t|
    t.bigint "report_id", null: false
    t.bigint "consultant_user_id", null: false
    t.string "action", null: false
    t.string "section_key"
    t.string "anchor_section"
    t.string "title"
    t.text "body"
    t.integer "position", default: 0, null: false
    t.boolean "published", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["consultant_user_id"], name: "index_report_section_overrides_on_consultant_user_id"
    t.index ["report_id", "action"], name: "index_report_section_overrides_on_report_id_and_action"
    t.index ["report_id", "section_key"], name: "index_report_section_overrides_on_report_id_and_section_key"
    t.index ["report_id"], name: "index_report_section_overrides_on_report_id"
  end

  create_table "report_share_accesses", force: :cascade do |t|
    t.bigint "report_id", null: false
    t.string "share_token", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "accessed_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "variant"
    t.index ["report_id", "accessed_at"], name: "index_report_share_accesses_on_report_id_and_accessed_at"
    t.index ["report_id"], name: "index_report_share_accesses_on_report_id"
  end

  create_table "report_shares", force: :cascade do |t|
    t.bigint "report_id", null: false
    t.string "variant", null: false
    t.string "token", null: false
    t.datetime "expires_at", null: false
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["report_id", "variant"], name: "index_report_shares_on_report_id_and_variant"
    t.index ["report_id"], name: "index_report_shares_on_report_id"
    t.index ["token"], name: "index_report_shares_on_token", unique: true
  end

  create_table "reports", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.integer "version", null: false
    t.bigint "previous_report_id"
    t.string "status", default: "queued", null: false
    t.string "visibility", default: "internal_only", null: false
    t.string "triggered_by_type", null: false
    t.bigint "triggered_by_id", null: false
    t.bigint "reviewed_by_platform_user_id"
    t.datetime "reviewed_at"
    t.string "storage_key"
    t.string "content_type", default: "application/pdf"
    t.jsonb "report_snapshot", default: {}, null: false
    t.string "share_token"
    t.datetime "share_token_expires_at"
    t.datetime "generated_at"
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "review_workflow_status", default: "not_required", null: false
    t.datetime "reviews_completed_at"
    t.index ["company_id", "version"], name: "index_reports_on_company_id_and_version", unique: true
    t.index ["company_id"], name: "index_reports_on_company_id"
    t.index ["previous_report_id"], name: "index_reports_on_previous_report_id"
    t.index ["reviewed_by_platform_user_id"], name: "index_reports_on_reviewed_by_platform_user_id"
    t.index ["share_token"], name: "index_reports_on_share_token", unique: true, where: "(share_token IS NOT NULL)"
  end

  create_table "review_discussions", force: :cascade do |t|
    t.bigint "report_id", null: false
    t.bigint "company_id", null: false
    t.bigint "author_consultant_user_id", null: false
    t.bigint "target_consultant_user_id"
    t.bigint "employee_id"
    t.bigint "conversation_id"
    t.bigint "parent_id"
    t.string "target_type", null: false
    t.string "anchor_type", null: false
    t.string "anchor_id", null: false
    t.text "body", null: false
    t.string "status", default: "open", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author_consultant_user_id"], name: "index_review_discussions_on_author_consultant_user_id"
    t.index ["company_id"], name: "index_review_discussions_on_company_id"
    t.index ["conversation_id"], name: "index_review_discussions_on_conversation_id"
    t.index ["employee_id"], name: "index_review_discussions_on_employee_id"
    t.index ["parent_id"], name: "index_review_discussions_on_parent_id"
    t.index ["report_id", "anchor_type", "anchor_id"], name: "idx_review_discussions_report_anchor"
    t.index ["report_id", "parent_id"], name: "idx_review_discussions_report_parent"
    t.index ["report_id"], name: "index_review_discussions_on_report_id"
    t.index ["target_consultant_user_id"], name: "index_review_discussions_on_target_consultant_user_id"
  end

  create_table "root_causes", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "synthesis_run_id"
    t.string "root_cause_key", null: false
    t.integer "version", default: 1, null: false
    t.bigint "parent_version_id"
    t.string "status", default: "PROPOSED", null: false
    t.text "statement", null: false
    t.jsonb "explains", default: [], null: false
    t.string "affected_departments", default: [], null: false, array: true
    t.jsonb "supporting_signals", default: [], null: false
    t.string "fact_status", default: "INFERRED", null: false
    t.string "confidence", null: false
    t.text "what_would_confirm"
    t.jsonb "evidence", default: [], null: false
    t.string "origin", default: "AI", null: false
    t.string "prompt_version"
    t.string "schema_version", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_root_causes_on_company_id"
    t.index ["engagement_id", "root_cause_key", "version"], name: "idx_on_engagement_id_root_cause_key_version_a8c471e19f", unique: true
    t.index ["engagement_id"], name: "index_root_causes_on_engagement_id"
    t.index ["synthesis_run_id"], name: "index_root_causes_on_synthesis_run_id"
  end

  create_table "solution_catalog", force: :cascade do |t|
    t.string "name", null: false
    t.string "vendor"
    t.string "category", null: false
    t.text "description"
    t.string "website_url"
    t.string "tags", default: [], array: true
    t.string "match_keywords", default: [], array: true
    t.boolean "active", default: true, null: false
    t.string "partnership_tier", default: "none"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.string "entity_type", default: "tool"
    t.string "use_cases", default: [], array: true
    t.string "capabilities", default: [], array: true
    t.string "required_systems", default: [], array: true
    t.string "deployment_model"
    t.string "industries", default: [], array: true
    t.string "departments", default: [], array: true
    t.string "role_relevance", default: [], array: true
    t.string "maturity"
    t.string "security_notes"
    t.text "pricing_summary"
    t.text "limitations"
    t.string "evidence_urls", default: [], array: true
    t.bigint "owned_by_platform_user_id"
    t.datetime "published_at"
    t.datetime "last_verified_at"
    t.jsonb "match_profile", default: {}, null: false
    t.jsonb "metadata", default: {}, null: false
    t.vector "embedding", limit: 768
    t.boolean "first_party", default: false, null: false
    t.index ["slug"], name: "index_solution_catalog_on_slug", unique: true, where: "(slug IS NOT NULL)"
  end

  create_table "strategic_findings", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "management_discovery_context_id", null: false
    t.integer "version", default: 1, null: false
    t.bigint "parent_version_id"
    t.string "status", default: "ACTIVE", null: false
    t.string "category", null: false
    t.string "scope", null: false
    t.text "statement", null: false
    t.text "business_consequence"
    t.string "symptom_or_cause"
    t.string "source_basis", null: false
    t.string "fact_status", null: false
    t.string "management_importance"
    t.string "related_departments", default: [], null: false, array: true
    t.string "related_systems", default: [], null: false, array: true
    t.text "planned_initiative_link"
    t.text "validation_need"
    t.string "evidence", default: [], null: false, array: true
    t.string "edited_by_type"
    t.bigint "edited_by_id"
    t.text "edit_rationale"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_strategic_findings_on_company_id"
    t.index ["engagement_id"], name: "index_strategic_findings_on_engagement_id"
    t.index ["management_discovery_context_id"], name: "index_strategic_findings_on_management_discovery_context_id"
  end

  create_table "subscriptions", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "plan", default: "trial", null: false
    t.string "status", default: "trial", null: false
    t.datetime "trial_ends_at"
    t.datetime "current_period_ends_at"
    t.integer "conversation_limit"
    t.integer "conversations_used", default: 0, null: false
    t.string "stripe_customer_id"
    t.string "stripe_subscription_id"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_subscriptions_on_company_id", unique: true
  end

  create_table "synthesis_cluster_members", force: :cascade do |t|
    t.bigint "synthesis_cluster_id", null: false
    t.bigint "finding_id", null: false
    t.bigint "employee_id"
    t.string "variant_label"
    t.integer "stage_order"
    t.string "member_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_synthesis_cluster_members_on_employee_id"
    t.index ["finding_id"], name: "index_synthesis_cluster_members_on_finding_id"
    t.index ["synthesis_cluster_id", "finding_id"], name: "idx_on_synthesis_cluster_id_finding_id_8258af1529", unique: true
    t.index ["synthesis_cluster_id"], name: "index_synthesis_cluster_members_on_synthesis_cluster_id"
  end

  create_table "synthesis_clusters", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.bigint "synthesis_run_id"
    t.string "cluster_key", null: false
    t.integer "version", default: 1, null: false
    t.bigint "parent_version_id"
    t.string "status", default: "PROVISIONAL", null: false
    t.string "name", null: false
    t.text "description"
    t.string "cluster_type", null: false
    t.string "departments", default: [], null: false, array: true
    t.string "roles", default: [], null: false, array: true
    t.jsonb "variants", default: [], null: false
    t.jsonb "stages", default: [], null: false
    t.boolean "single_member", default: false, null: false
    t.string "fact_status", default: "INFERRED", null: false
    t.string "confidence"
    t.string "origin", default: "AI", null: false
    t.text "rationale"
    t.jsonb "evidence", default: [], null: false
    t.string "decided_by_type"
    t.bigint "decided_by_id"
    t.text "decision_rationale"
    t.string "schema_version", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_synthesis_clusters_on_company_id"
    t.index ["decided_by_type", "decided_by_id"], name: "index_synthesis_clusters_on_decided_by"
    t.index ["engagement_id", "cluster_key", "version"], name: "idx_on_engagement_id_cluster_key_version_d7f770307c", unique: true
    t.index ["engagement_id", "status"], name: "index_synthesis_clusters_on_engagement_id_and_status"
    t.index ["engagement_id"], name: "index_synthesis_clusters_on_engagement_id"
    t.index ["synthesis_run_id"], name: "index_synthesis_clusters_on_synthesis_run_id"
  end

  create_table "synthesis_decisions", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.string "action", null: false
    t.string "subject_type", null: false
    t.bigint "subject_id", null: false
    t.bigint "before_version_id"
    t.bigint "after_version_id"
    t.text "rationale", null: false
    t.string "actor_type", null: false
    t.bigint "actor_id", null: false
    t.jsonb "details", default: {}, null: false
    t.jsonb "rerun_scope", default: {}, null: false
    t.datetime "created_at", null: false
    t.index ["actor_type", "actor_id"], name: "index_synthesis_decisions_on_actor"
    t.index ["company_id"], name: "index_synthesis_decisions_on_company_id"
    t.index ["engagement_id"], name: "index_synthesis_decisions_on_engagement_id"
    t.index ["subject_type", "subject_id"], name: "index_synthesis_decisions_on_subject"
  end

  create_table "synthesis_runs", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "engagement_id", null: false
    t.integer "version", null: false
    t.string "trigger", null: false
    t.string "status", default: "QUEUED", null: false
    t.datetime "requested_at", null: false
    t.datetime "started_at"
    t.datetime "finished_at"
    t.string "input_digest"
    t.jsonb "coverage", default: {}, null: false
    t.jsonb "prompt_versions", default: {}, null: false
    t.jsonb "operating_picture", default: {}, null: false
    t.jsonb "consultant_operating_picture"
    t.string "operating_picture_status", default: "PROPOSED", null: false
    t.jsonb "initiative_conflicts", default: [], null: false
    t.jsonb "role_potential", default: [], null: false
    t.jsonb "coverage_notes", default: [], null: false
    t.string "confidence"
    t.jsonb "validation_drops", default: [], null: false
    t.jsonb "counts", default: {}, null: false
    t.string "fallback_reason"
    t.text "error"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_synthesis_runs_on_company_id"
    t.index ["engagement_id", "version"], name: "index_synthesis_runs_on_engagement_id_and_version", unique: true
    t.index ["engagement_id"], name: "index_synthesis_runs_on_engagement_id"
  end

  create_table "task_candidate_proposals", force: :cascade do |t|
    t.bigint "task_intelligence_run_id", null: false
    t.bigint "process_cluster_revision_id", null: false
    t.text "title", null: false
    t.string "disposition", null: false
    t.text "disposition_reason", null: false
    t.integer "rank"
    t.integer "score", null: false
    t.string "priority", null: false
    t.string "confidence", null: false
    t.jsonb "assessment", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["process_cluster_revision_id"], name: "index_task_candidate_proposals_on_process_cluster_revision_id"
    t.index ["task_intelligence_run_id", "process_cluster_revision_id"], name: "index_task_candidate_proposals_on_run_and_cluster_revision", unique: true
    t.index ["task_intelligence_run_id", "rank"], name: "idx_on_task_intelligence_run_id_rank_bc4757c93f", unique: true, where: "(rank IS NOT NULL)"
    t.index ["task_intelligence_run_id"], name: "index_task_candidate_proposals_on_task_intelligence_run_id"
  end

  create_table "task_evidence_refreshes", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.boolean "projection_pending", default: false, null: false
    t.bigint "source_generation", default: 0, null: false
    t.bigint "published_generation", default: 0, null: false
    t.integer "attempts", default: 0, null: false
    t.datetime "retry_at"
    t.string "failure_stage"
    t.string "last_error_class"
    t.datetime "last_failure_at"
    t.datetime "last_published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id"], name: "index_task_evidence_refreshes_on_conversation_id", unique: true
    t.index ["retry_at"], name: "index_task_evidence_refreshes_on_pending_retry", where: "(projection_pending OR (source_generation > published_generation))"
  end

  create_table "task_intelligence_runs", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.integer "version", null: false
    t.integer "target_size", null: false
    t.string "algorithm_version", null: false
    t.string "evaluation_mode", null: false
    t.string "fingerprint", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "version"], name: "index_task_intelligence_runs_on_company_id_and_version", unique: true
    t.index ["company_id"], name: "index_task_intelligence_runs_on_company_id"
  end

  create_table "task_selection_reviews", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "task_intelligence_run_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_task_selection_reviews_on_company_id"
    t.index ["task_intelligence_run_id"], name: "index_task_selection_reviews_on_task_intelligence_run_id", unique: true
  end

  create_table "task_selection_revisions", force: :cascade do |t|
    t.bigint "task_selection_review_id", null: false
    t.bigint "consultant_user_id", null: false
    t.integer "version", null: false
    t.string "action", null: false
    t.text "reason", null: false
    t.string "status", null: false
    t.jsonb "snapshot", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["consultant_user_id"], name: "index_task_selection_revisions_on_consultant_user_id"
    t.index ["task_selection_review_id", "version"], name: "idx_on_task_selection_review_id_version_efd8a39f0c", unique: true
    t.index ["task_selection_review_id"], name: "index_task_selection_revisions_on_task_selection_review_id"
    t.check_constraint "status::text = ANY (ARRAY['draft'::character varying, 'finalized'::character varying]::text[])", name: "task_selection_revision_status"
    t.check_constraint "version > 0", name: "task_selection_positive_version"
  end

  create_table "task_sources", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "employee_id", null: false
    t.bigint "conversation_id", null: false
    t.bigint "finding_id"
    t.string "source_kind", null: false
    t.string "local_task_id", null: false
    t.text "name", null: false
    t.text "description"
    t.integer "discovery_revision"
    t.integer "version", null: false
    t.jsonb "source_snapshot", null: false
    t.jsonb "evidence_references", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "retired", default: false, null: false
    t.index ["company_id"], name: "index_task_sources_on_company_id"
    t.index ["conversation_id", "source_kind", "local_task_id", "version"], name: "index_task_sources_on_local_identity_and_version", unique: true
    t.index ["conversation_id"], name: "index_task_sources_on_conversation_id"
    t.index ["employee_id"], name: "index_task_sources_on_employee_id"
    t.index ["finding_id"], name: "index_task_sources_on_finding_id"
  end

  create_table "webhook_events", force: :cascade do |t|
    t.string "provider", default: "meta_whatsapp", null: false
    t.string "external_id", null: false
    t.jsonb "payload", default: {}, null: false
    t.string "status", default: "received", null: false
    t.datetime "processed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["external_id"], name: "index_webhook_events_on_external_id", unique: true
  end

  create_table "whatsapp_delivery_metrics", force: :cascade do |t|
    t.datetime "hour_bucket", null: false
    t.string "metric_type", null: false
    t.integer "count", default: 0, null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["hour_bucket", "metric_type"], name: "index_whatsapp_metrics_on_hour_and_type", unique: true
  end

  add_foreign_key "agentic_ideas", "companies"
  add_foreign_key "agentic_ideas", "solution_catalog", column: "solution_catalog_entry_id"
  add_foreign_key "ai_runs", "companies"
  add_foreign_key "ai_runs", "engagements"
  add_foreign_key "catalog_candidates", "catalog_source_records"
  add_foreign_key "catalog_candidates", "solution_catalog", column: "suggested_catalog_entry_id"
  add_foreign_key "catalog_endorsements", "companies"
  add_foreign_key "catalog_endorsements", "consultant_users"
  add_foreign_key "catalog_endorsements", "reports"
  add_foreign_key "catalog_endorsements", "solution_catalog", column: "solution_catalog_entry_id"
  add_foreign_key "catalog_entry_aliases", "solution_catalog", column: "solution_catalog_entry_id"
  add_foreign_key "catalog_pricing_snapshots", "solution_catalog", column: "solution_catalog_entry_id"
  add_foreign_key "catalog_source_records", "catalog_sources"
  add_foreign_key "catalog_source_records", "catalog_sync_runs"
  add_foreign_key "catalog_sync_runs", "catalog_sources"
  add_foreign_key "clarification_requests", "companies", on_delete: :cascade
  add_foreign_key "clarification_requests", "task_sources", column: "left_source_id", on_delete: :cascade
  add_foreign_key "clarification_requests", "task_sources", column: "right_source_id", on_delete: :cascade
  add_foreign_key "company_catalog_matches", "companies"
  add_foreign_key "company_catalog_matches", "consultant_users", column: "added_by_consultant_id"
  add_foreign_key "company_catalog_matches", "recommendations"
  add_foreign_key "company_catalog_matches", "solution_catalog", column: "solution_catalog_entry_id"
  add_foreign_key "company_clarification_questions", "companies"
  add_foreign_key "company_clarification_questions", "company_users", column: "answered_by_company_user_id"
  add_foreign_key "company_clarification_questions", "consultant_users", column: "dismissed_by_consultant_user_id"
  add_foreign_key "company_clarification_questions", "document_analysis_runs"
  add_foreign_key "company_knowledge_entries", "companies"
  add_foreign_key "company_knowledge_entries", "document_analysis_runs"
  add_foreign_key "company_memory_facts", "companies"
  add_foreign_key "company_memory_facts", "conversations"
  add_foreign_key "company_memory_facts", "employees"
  add_foreign_key "company_registrations", "companies"
  add_foreign_key "company_registrations", "company_users"
  add_foreign_key "company_registrations", "platform_users", column: "reviewed_by_platform_user_id"
  add_foreign_key "company_signals", "companies"
  add_foreign_key "company_systems", "companies"
  add_foreign_key "company_users", "companies"
  add_foreign_key "company_users", "company_users", column: "invited_by_id"
  add_foreign_key "consultancy_opportunities", "companies"
  add_foreign_key "consultancy_opportunities", "engagements"
  add_foreign_key "consultancy_opportunities", "synthesis_runs"
  add_foreign_key "consultant_assignments", "companies"
  add_foreign_key "consultant_assignments", "consultant_users"
  add_foreign_key "consultant_assignments", "platform_users", column: "assigned_by_platform_user_id"
  add_foreign_key "consultant_chat_messages", "companies"
  add_foreign_key "consultant_chat_messages", "consultant_users", column: "sender_consultant_user_id"
  add_foreign_key "consultant_experiences", "consultant_users"
  add_foreign_key "consultant_info_replies", "consultant_info_requests"
  add_foreign_key "consultant_info_replies", "messages"
  add_foreign_key "consultant_info_requests", "companies"
  add_foreign_key "consultant_info_requests", "consultant_users"
  add_foreign_key "consultant_info_requests", "conversations"
  add_foreign_key "consultant_info_requests", "employees"
  add_foreign_key "consultant_info_requests", "messages"
  add_foreign_key "consultant_info_requests", "reports"
  add_foreign_key "consultant_info_requests", "review_discussions"
  add_foreign_key "consultant_outreach_replies", "consultant_outreaches"
  add_foreign_key "consultant_outreaches", "companies"
  add_foreign_key "consultant_outreaches", "company_users", column: "approved_by_company_user_id"
  add_foreign_key "consultant_outreaches", "consultant_users"
  add_foreign_key "consultant_outreaches", "conversations"
  add_foreign_key "consultant_outreaches", "employees"
  add_foreign_key "consultant_outreaches", "reports"
  add_foreign_key "consultant_requirements", "companies"
  add_foreign_key "consultant_requirements", "consultant_users"
  add_foreign_key "consultant_requirements", "discovery_packages"
  add_foreign_key "consultant_requirements", "employees"
  add_foreign_key "conversation_insights", "companies"
  add_foreign_key "conversation_insights", "conversations"
  add_foreign_key "conversation_insights", "employees"
  add_foreign_key "conversation_insights", "messages"
  add_foreign_key "conversation_sessions", "companies"
  add_foreign_key "conversation_sessions", "engagement_participants"
  add_foreign_key "conversation_sessions", "engagements"
  add_foreign_key "conversation_turns", "conversation_sessions"
  add_foreign_key "conversations", "companies"
  add_foreign_key "conversations", "employees"
  add_foreign_key "deep_dive_plan_revisions", "consultant_users"
  add_foreign_key "deep_dive_plan_revisions", "deep_dive_plans"
  add_foreign_key "deep_dive_plans", "task_selection_revisions"
  add_foreign_key "discovery_followup_questions", "consultant_info_requests"
  add_foreign_key "discovery_followup_questions", "consultant_requirements"
  add_foreign_key "discovery_followup_questions", "discovery_packages"
  add_foreign_key "discovery_followup_questions", "messages", column: "answered_message_id"
  add_foreign_key "discovery_followup_questions", "messages", column: "sent_message_id"
  add_foreign_key "discovery_package_items", "discovery_package_items", column: "linked_item_id"
  add_foreign_key "discovery_package_items", "discovery_packages"
  add_foreign_key "discovery_packages", "companies"
  add_foreign_key "discovery_packages", "conversations"
  add_foreign_key "discovery_packages", "employees"
  add_foreign_key "discovery_playbooks", "platform_users", column: "created_by_platform_user_id"
  add_foreign_key "discovery_question_feedbacks", "companies"
  add_foreign_key "discovery_question_feedbacks", "company_users"
  add_foreign_key "discovery_question_feedbacks", "messages"
  add_foreign_key "discovery_turns", "conversations"
  add_foreign_key "discovery_turns", "messages", column: "reply_message_id"
  add_foreign_key "discovery_turns", "messages", column: "source_message_id"
  add_foreign_key "document_analysis_events", "document_analysis_runs"
  add_foreign_key "document_analysis_runs", "companies"
  add_foreign_key "document_analysis_runs", "company_users", column: "triggered_by_company_user_id"
  add_foreign_key "document_chunks", "documents"
  add_foreign_key "document_requests", "companies"
  add_foreign_key "document_requests", "conversation_sessions"
  add_foreign_key "documents", "companies"
  add_foreign_key "documents", "company_users", column: "uploaded_by_company_user_id"
  add_foreign_key "documents", "conversations"
  add_foreign_key "documents", "document_requests"
  add_foreign_key "documents", "employees"
  add_foreign_key "documents", "messages"
  add_foreign_key "effort_normalizations", "companies"
  add_foreign_key "effort_normalizations", "engagements"
  add_foreign_key "effort_normalizations", "synthesis_clusters"
  add_foreign_key "employee_invitations", "companies"
  add_foreign_key "employee_invitations", "company_users"
  add_foreign_key "employee_invitations", "employees"
  add_foreign_key "employee_market_alerts", "catalog_candidates"
  add_foreign_key "employee_market_alerts", "companies"
  add_foreign_key "employee_market_alerts", "employees"
  add_foreign_key "employee_nudges", "company_users"
  add_foreign_key "employee_nudges", "conversations"
  add_foreign_key "employee_nudges", "employees"
  add_foreign_key "employee_submissions", "conversations"
  add_foreign_key "employee_value_digests", "companies"
  add_foreign_key "employee_value_digests", "employees"
  add_foreign_key "employee_value_preferences", "employees"
  add_foreign_key "employee_web_sessions", "companies"
  add_foreign_key "employee_web_sessions", "employees"
  add_foreign_key "employees", "companies"
  add_foreign_key "employees", "company_users", column: "invited_by_company_user_id"
  add_foreign_key "engagement_departments", "companies"
  add_foreign_key "engagement_departments", "engagement_participants", column: "created_by_participant_id"
  add_foreign_key "engagement_departments", "engagements"
  add_foreign_key "engagement_participants", "companies"
  add_foreign_key "engagement_participants", "company_users"
  add_foreign_key "engagement_participants", "employees"
  add_foreign_key "engagement_participants", "engagements"
  add_foreign_key "engagements", "companies"
  add_foreign_key "engagements", "company_users", column: "confidentiality_acknowledged_by_id"
  add_foreign_key "engagements", "company_users", column: "key_user_id"
  add_foreign_key "engagements", "consultant_users", column: "lead_consultant_id"
  add_foreign_key "estimate_overrides", "platform_users", column: "actor_id"
  add_foreign_key "estimate_overrides", "quotes"
  add_foreign_key "findings", "companies"
  add_foreign_key "findings", "consultant_users", column: "reviewed_by_id"
  add_foreign_key "findings", "conversations"
  add_foreign_key "findings", "employees"
  add_foreign_key "findings", "findings", column: "merged_into_id"
  add_foreign_key "impersonation_sessions", "companies"
  add_foreign_key "impersonation_sessions", "company_users"
  add_foreign_key "impersonation_sessions", "platform_users"
  add_foreign_key "insight_timeline_events", "companies"
  add_foreign_key "management_discovery_contexts", "companies"
  add_foreign_key "management_discovery_contexts", "conversation_sessions"
  add_foreign_key "management_discovery_contexts", "engagement_participants"
  add_foreign_key "management_discovery_contexts", "engagements"
  add_foreign_key "management_discovery_profiles", "companies"
  add_foreign_key "management_discovery_profiles", "consultant_users", column: "reviewed_by_id"
  add_foreign_key "management_discovery_profiles", "engagements"
  add_foreign_key "management_discovery_profiles", "management_questionnaire_snapshots", column: "snapshot_id"
  add_foreign_key "management_questionnaire_answer_drafts", "management_questionnaire_sessions", column: "session_id"
  add_foreign_key "management_questionnaire_answers", "companies"
  add_foreign_key "management_questionnaire_answers", "engagement_participants"
  add_foreign_key "management_questionnaire_answers", "engagements"
  add_foreign_key "management_questionnaire_answers", "management_questionnaire_answers", column: "superseded_by_id"
  add_foreign_key "management_questionnaire_answers", "management_questionnaire_sessions", column: "session_id"
  add_foreign_key "management_questionnaire_registry_entries", "management_questionnaire_sessions", column: "session_id"
  add_foreign_key "management_questionnaire_sessions", "companies"
  add_foreign_key "management_questionnaire_sessions", "engagement_participants"
  add_foreign_key "management_questionnaire_sessions", "engagements"
  add_foreign_key "management_questionnaire_sessions", "management_questionnaire_sessions", column: "parent_session_id"
  add_foreign_key "management_questionnaire_snapshots", "companies"
  add_foreign_key "management_questionnaire_snapshots", "engagement_participants"
  add_foreign_key "management_questionnaire_snapshots", "engagements"
  add_foreign_key "management_questionnaire_snapshots", "management_questionnaire_sessions", column: "session_id"
  add_foreign_key "management_validations", "companies"
  add_foreign_key "management_validations", "engagements"
  add_foreign_key "management_validations", "strategic_findings"
  add_foreign_key "management_validations", "synthesis_runs"
  add_foreign_key "media_attachments", "companies"
  add_foreign_key "media_attachments", "conversations"
  add_foreign_key "media_attachments", "documents"
  add_foreign_key "media_attachments", "employees"
  add_foreign_key "media_attachments", "messages"
  add_foreign_key "messages", "conversations"
  add_foreign_key "messages", "employee_submissions"
  add_foreign_key "messages", "messages", column: "reply_to_message_id"
  add_foreign_key "notifications", "companies"
  add_foreign_key "patterns", "companies"
  add_foreign_key "planned_initiatives", "companies"
  add_foreign_key "planned_initiatives", "engagements"
  add_foreign_key "planned_initiatives", "management_discovery_contexts"
  add_foreign_key "platform_audit_logs", "platform_users"
  add_foreign_key "prefill_candidates", "companies"
  add_foreign_key "prefill_candidates", "engagements"
  add_foreign_key "process_cluster_memberships", "process_cluster_revisions", on_delete: :cascade
  add_foreign_key "process_cluster_memberships", "task_sources", on_delete: :cascade
  add_foreign_key "process_cluster_revisions", "process_clusters", on_delete: :cascade
  add_foreign_key "process_clusters", "companies", on_delete: :cascade
  add_foreign_key "process_relationships", "companies"
  add_foreign_key "process_relationships", "engagements"
  add_foreign_key "process_relationships", "findings", column: "from_finding_id"
  add_foreign_key "process_relationships", "findings", column: "to_finding_id"
  add_foreign_key "process_relationships", "synthesis_runs"
  add_foreign_key "profile_changes", "companies"
  add_foreign_key "quote_events", "quotes"
  add_foreign_key "quotes", "companies"
  add_foreign_key "quotes", "company_users", column: "accepted_by_id"
  add_foreign_key "quotes", "company_users", column: "declined_by_id"
  add_foreign_key "quotes", "engagements"
  add_foreign_key "quotes", "margin_floor_versions"
  add_foreign_key "quotes", "platform_users", column: "approved_by_id"
  add_foreign_key "quotes", "platform_users", column: "rejected_by_id"
  add_foreign_key "quotes", "quotes", column: "parent_quote_id"
  add_foreign_key "quotes", "rate_card_versions"
  add_foreign_key "recommendation_feedbacks", "company_users"
  add_foreign_key "recommendation_feedbacks", "recommendations"
  add_foreign_key "recommendations", "companies"
  add_foreign_key "recommendations", "company_users", column: "company_feedback_by_id"
  add_foreign_key "report_artifacts", "reports"
  add_foreign_key "report_review_comments", "consultant_users"
  add_foreign_key "report_review_comments", "report_reviews"
  add_foreign_key "report_review_findings", "consultant_users"
  add_foreign_key "report_review_findings", "report_reviews"
  add_foreign_key "report_review_section_states", "report_reviews"
  add_foreign_key "report_reviews", "companies"
  add_foreign_key "report_reviews", "consultant_users"
  add_foreign_key "report_reviews", "reports"
  add_foreign_key "report_section_overrides", "consultant_users"
  add_foreign_key "report_section_overrides", "reports"
  add_foreign_key "report_share_accesses", "reports"
  add_foreign_key "report_shares", "reports"
  add_foreign_key "reports", "companies"
  add_foreign_key "reports", "platform_users", column: "reviewed_by_platform_user_id"
  add_foreign_key "reports", "reports", column: "previous_report_id"
  add_foreign_key "review_discussions", "companies"
  add_foreign_key "review_discussions", "consultant_users", column: "author_consultant_user_id"
  add_foreign_key "review_discussions", "consultant_users", column: "target_consultant_user_id"
  add_foreign_key "review_discussions", "conversations"
  add_foreign_key "review_discussions", "employees"
  add_foreign_key "review_discussions", "reports"
  add_foreign_key "review_discussions", "review_discussions", column: "parent_id"
  add_foreign_key "root_causes", "companies"
  add_foreign_key "root_causes", "engagements"
  add_foreign_key "root_causes", "synthesis_runs"
  add_foreign_key "strategic_findings", "companies"
  add_foreign_key "strategic_findings", "engagements"
  add_foreign_key "strategic_findings", "management_discovery_contexts"
  add_foreign_key "subscriptions", "companies"
  add_foreign_key "synthesis_cluster_members", "employees"
  add_foreign_key "synthesis_cluster_members", "findings"
  add_foreign_key "synthesis_cluster_members", "synthesis_clusters"
  add_foreign_key "synthesis_clusters", "companies"
  add_foreign_key "synthesis_clusters", "engagements"
  add_foreign_key "synthesis_clusters", "synthesis_runs"
  add_foreign_key "synthesis_decisions", "companies"
  add_foreign_key "synthesis_decisions", "engagements"
  add_foreign_key "synthesis_runs", "companies"
  add_foreign_key "synthesis_runs", "engagements"
  add_foreign_key "task_candidate_proposals", "process_cluster_revisions", on_delete: :cascade
  add_foreign_key "task_candidate_proposals", "task_intelligence_runs", on_delete: :cascade
  add_foreign_key "task_evidence_refreshes", "conversations", on_delete: :cascade
  add_foreign_key "task_intelligence_runs", "companies", on_delete: :cascade
  add_foreign_key "task_selection_reviews", "companies"
  add_foreign_key "task_selection_reviews", "task_intelligence_runs"
  add_foreign_key "task_selection_revisions", "consultant_users"
  add_foreign_key "task_selection_revisions", "task_selection_reviews"
  add_foreign_key "task_sources", "companies"
  add_foreign_key "task_sources", "conversations", on_delete: :cascade
  add_foreign_key "task_sources", "employees"
  add_foreign_key "task_sources", "findings", on_delete: :nullify
  # Discovery state fencing must survive db:schema:load.
  execute <<~SQL
    CREATE OR REPLACE FUNCTION fence_discovery_state_changes() RETURNS trigger AS $$
    BEGIN
      IF NEW.state_snapshot IS DISTINCT FROM OLD.state_snapshot
        OR NEW.status IS DISTINCT FROM OLD.status
        OR NEW.question_count IS DISTINCT FROM OLD.question_count THEN
        NEW.discovery_revision := GREATEST(NEW.discovery_revision, OLD.discovery_revision + 1);
        NEW.discovery_state_version := GREATEST(NEW.discovery_state_version, OLD.discovery_state_version + 1);
      END IF;
      RETURN NEW;
    END;
    $$ LANGUAGE plpgsql;
    DROP TRIGGER IF EXISTS fence_discovery_state_changes ON conversations;
    CREATE TRIGGER fence_discovery_state_changes BEFORE UPDATE ON conversations
      FOR EACH ROW EXECUTE FUNCTION fence_discovery_state_changes();
  SQL
end
