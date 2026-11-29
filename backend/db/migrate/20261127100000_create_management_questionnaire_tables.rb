# frozen_string_literal: true

# Management Discovery v3.2 (docs/MANAGEMENT_DISCOVERY_V32_ARCHITECTURE.md).
#
# Every table here is new. The one change to an existing table is a nullable
# column on engagements that selects the discovery engine: NULL keeps the KeyPerson
# leadership conversation, so existing engagements behave exactly as before.
class CreateManagementQuestionnaireTables < ActiveRecord::Migration[7.1]
  def change
    add_column :engagements, :management_questionnaire_version, :string

    # Stable department IDs for scope_ids. A respondent's department name is found
    # or created here, case-insensitively, as "proposed"; nothing writes
    # engagements.departments_in_scope.
    create_table :engagement_departments do |t|
      t.references :company, null: false, foreign_key: true
      t.references :engagement, null: false, foreign_key: true
      t.string :name, null: false
      t.string :normalized_name, null: false
      t.string :parent_unit
      t.string :boundary_note
      t.string :status, null: false, default: "proposed"
      t.string :source, null: false
      t.references :created_by_participant, foreign_key: { to_table: :engagement_participants }
      t.timestamps
      t.index %i[engagement_id normalized_name], unique: true
    end

    create_table :management_questionnaire_sessions do |t|
      t.references :company, null: false, foreign_key: true
      t.references :engagement, null: false, foreign_key: true
      t.references :engagement_participant, null: false, foreign_key: true
      t.string :questionnaire_id, null: false
      t.string :questionnaire_version, null: false
      # A confirmed scope change after Part B started makes a new revision.
      t.integer :revision, null: false, default: 1
      t.references :parent_session, foreign_key: { to_table: :management_questionnaire_sessions }
      t.string :state, null: false, default: "A_IN_PROGRESS"
      t.string :cursor_question_id, null: false, default: "A01"
      t.datetime :paused_at
      t.string :language, null: false, default: "en"
      # Scope, as the gate last decided it.
      t.string :scope_mode
      t.text :scope_ids, array: true, null: false, default: []
      t.jsonb :scope_departments, null: false, default: []
      t.string :variant, null: false, default: "COMMON"
      t.string :scope_status, null: false, default: "unconfirmed"
      t.string :awaiting_reason
      # The limit engagement administration set; the respondent can never widen it.
      t.jsonb :assigned_boundary, null: false, default: {}
      t.string :authority_status, null: false, default: "not_required"
      t.jsonb :authority_request, null: false, default: {}
      t.string :authority_decided_by_type
      t.bigint :authority_decided_by_id
      t.datetime :authority_decided_at
      t.text :authority_reason
      t.jsonb :clarification_counts, null: false, default: {}
      t.jsonb :state_history, null: false, default: []
      t.integer :lock_version, null: false, default: 0
      t.datetime :started_at
      t.datetime :last_activity_at
      t.datetime :completed_at
      t.datetime :superseded_at
      t.timestamps
      t.index %i[engagement_participant_id revision], unique: true, name: "idx_mq_sessions_participant_revision"
      t.index :engagement_participant_id, unique: true, where: "state <> 'SUPERSEDED'",
                                          name: "idx_mq_sessions_one_open_per_participant"
    end
    add_check_constraint :management_questionnaire_sessions,
                         "state IN ('A_IN_PROGRESS','AWAITING_SCOPE','B_IN_PROGRESS','AB_COMPLETE','SUPERSEDED')",
                         name: "mq_sessions_state"
    add_check_constraint :management_questionnaire_sessions,
                         "authority_status IN ('not_required','pending','approved','rejected')",
                         name: "mq_sessions_authority_status"

    # A draft is never evidence and is never extracted.
    create_table :management_questionnaire_answer_drafts do |t|
      t.references :session, null: false, foreign_key: { to_table: :management_questionnaire_sessions }
      t.string :question_id, null: false
      t.jsonb :payload, null: false, default: {}
      t.timestamps
      t.index %i[session_id question_id], unique: true, name: "idx_mq_drafts_session_question"
    end

    # One row per committed revision (answer.schema.json). Rows are never edited
    # except the extraction columns and superseded_by_id.
    create_table :management_questionnaire_answers do |t|
      t.uuid :answer_id, null: false, default: -> { "gen_random_uuid()" }
      t.references :session, null: false, foreign_key: { to_table: :management_questionnaire_sessions }
      t.references :company, null: false, foreign_key: true
      t.references :engagement, null: false, foreign_key: true
      t.references :engagement_participant, null: false, foreign_key: true
      t.string :question_id, null: false
      t.integer :revision, null: false
      t.string :questionnaire_version, null: false
      t.string :scope_mode
      t.text :scope_ids, array: true, null: false, default: []
      t.string :variant, null: false
      t.string :status, null: false
      t.string :language, null: false
      t.text :input_channels, array: true, null: false, default: []
      t.text :raw_answer
      t.text :selected_option_ids, array: true, null: false, default: []
      t.jsonb :selected_option_labels, null: false, default: {}
      t.jsonb :other_text_by_option, null: false, default: {}
      t.jsonb :structured_input_values, null: false, default: {}
      t.jsonb :fields, null: false, default: {}
      t.jsonb :field_evidence, null: false, default: []
      t.text :conflict_ids, array: true, null: false, default: []
      t.boolean :clarification_used, null: false, default: false
      t.string :extraction_status, null: false, default: "not_run"
      t.string :client_request_id, null: false
      t.references :superseded_by, foreign_key: { to_table: :management_questionnaire_answers }
      t.datetime :saved_at, null: false
      t.timestamps
      t.index :answer_id, unique: true
      t.index %i[session_id question_id revision], unique: true, name: "idx_mq_answers_session_question_revision"
      t.index %i[session_id client_request_id], unique: true, name: "idx_mq_answers_idempotency"
    end
    add_check_constraint :management_questionnaire_answers,
                         "status IN ('answered','partial','unknown','not_applicable','skipped')",
                         name: "mq_answers_status"
    add_check_constraint :management_questionnaire_answers,
                         "extraction_status IN ('not_run','pending','extracted','failed','needs_review')",
                         name: "mq_answers_extraction_status"

    # Apps, data sources and AI apps the respondent named, rebuilt from committed
    # raw input. The choices B14, B15, B17 and B24 offer; never from extraction.
    create_table :management_questionnaire_registry_entries do |t|
      t.references :session, null: false, foreign_key: { to_table: :management_questionnaire_sessions }
      t.string :registry, null: false
      t.string :ref_id, null: false
      t.string :kind, null: false
      t.string :name, null: false
      t.string :option_id
      t.string :source_question_id, null: false
      t.uuid :source_answer_id, null: false
      t.string :source_path, null: false
      t.text :scope_ids, array: true, null: false, default: []
      t.string :status, null: false, default: "active"
      t.timestamps
      t.index %i[session_id ref_id], unique: true, name: "idx_mq_registry_session_ref"
      t.index %i[session_id registry status], name: "idx_mq_registry_session_registry"
    end

    # Frozen at AB_COMPLETE; the future Part C input. Not sent anywhere in this release.
    create_table :management_questionnaire_snapshots do |t|
      t.uuid :snapshot_id, null: false, default: -> { "gen_random_uuid()" }
      t.references :session, null: false, foreign_key: { to_table: :management_questionnaire_sessions },
                             index: { unique: true }
      t.references :company, null: false, foreign_key: true
      t.references :engagement, null: false, foreign_key: true
      t.references :engagement_participant, null: false, foreign_key: true
      t.string :questionnaire_version, null: false
      t.string :scope_mode, null: false
      t.text :scope_ids, array: true, null: false, default: []
      t.string :variant, null: false
      t.jsonb :answer_ids, null: false, default: {}
      t.jsonb :payload, null: false, default: {}
      t.string :checksum, null: false
      t.datetime :created_at, null: false
      t.index :snapshot_id, unique: true
    end

    # The consultant-facing profile (profile.schema.json). Created "pending" at
    # AB_COMPLETE; built in a later phase.
    create_table :management_discovery_profiles do |t|
      t.uuid :profile_id, null: false, default: -> { "gen_random_uuid()" }
      t.references :company, null: false, foreign_key: true
      t.references :engagement, null: false, foreign_key: true
      t.references :snapshot, null: false, foreign_key: { to_table: :management_questionnaire_snapshots }
      t.string :questionnaire_version, null: false
      t.integer :version, null: false, default: 1
      t.string :status, null: false, default: "pending"
      t.jsonb :payload
      t.string :prompt_version
      t.references :reviewed_by, foreign_key: { to_table: :consultant_users }
      t.datetime :reviewed_at
      t.timestamps
      t.index :profile_id, unique: true
      t.index %i[snapshot_id version], unique: true
    end
    add_check_constraint :management_discovery_profiles,
                         "status IN ('pending','ready','needs_review','failed','consultant_reviewed')",
                         name: "mdp_status"
  end
end
