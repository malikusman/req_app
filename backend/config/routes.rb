# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  get "health/ready", to: "health#ready"
  mount ActionCable.server => "/cable"

  namespace :api do
    namespace :v1 do
      namespace :auth do
        post "platform/login", to: "platform_sessions#create"
        post "company/login", to: "company_sessions#create"
        post "consultant/login", to: "consultant_sessions#create"
        # Pre-rename path — a cached frontend bundle still posts to it.
        post "reviewer/login", to: "consultant_sessions#create"
      end

      get "webhooks/whatsapp", to: "webhooks/whatsapp#verify"
      post "webhooks/whatsapp", to: "webhooks/whatsapp#create"
      post "webhooks/stripe", to: "webhooks/stripe#create"

      get "billing/mock_checkout", to: "billing/mock_checkout#show"

      namespace :internal do
        get "playbooks/active", to: "playbooks#active"
      end

      get "consultant_users/:id/avatar", to: "consultant_avatars#show"

      namespace :platform do
        resources :companies, only: %i[index show update]
        resources :engagements, only: %i[create update] do
          member do
            post :resend_invitation
            post :reread_website
          end
          # Stage 1 pricing (Doc 17 §9): work the quote out now, or close an
          # engagement whose price wasn't agreed.
          post "stage1_quote", to: "stage1_quotes#calculate"
          post "close", to: "stage1_quotes#close"
        end
        # The Stage 1 rate card and the margin floor, versioned (Doc 17 §7–8).
        get "rate_card", to: "rate_cards#show"
        post "rate_card", to: "rate_cards#create"
        post "margin_floor", to: "rate_cards#create_floor"
        resources :stage1_quotes, only: %i[index show] do
          member do
            post :approve
            post :adjust
            post :change_inputs
            post :reject
          end
        end
        resources :playbooks, only: %i[index show create update] do
          member do
            post :activate
          end
        end
        get "trials", to: "trials#index"
        post "trials/:company_id/extend", to: "trials#extend"
        get "system", to: "system#show"
        resources :solutions, only: %i[index create update]
        get "catalog/sources", to: "catalog_sources#index"
        post "catalog/sources", to: "catalog_sources#create"
        patch "catalog/sources/:id", to: "catalog_sources#update"
        delete "catalog/sources/:id", to: "catalog_sources#destroy"
        post "catalog/sources/:id/sync", to: "catalog_sources#sync"
        post "catalog/sources/seed_recommended", to: "catalog_sources#seed_recommended"
        get "catalog/candidates", to: "catalog_candidates#index"
        get "catalog/candidates/:id", to: "catalog_candidates#show"
        post "catalog/candidates/:id/approve", to: "catalog_candidates#approve"
        post "catalog/candidates/:id/reject", to: "catalog_candidates#reject"
        post "catalog/candidates/:id/merge", to: "catalog_candidates#merge"
        post "catalog/sync", to: "catalog_sync#create"
        get "companies/:company_id/question_feedback", to: "question_feedback#index"
        get "companies/:company_id/reports", to: "reports#index"
        get "companies/:company_id/conversations", to: "conversations#index"
        get "companies/:company_id/conversations/:id", to: "conversations#show"
        get "companies/:company_id/media_attachments/:id/download", to: "media_attachments#download"
        get "companies/:company_id/intelligence/snapshot", to: "intelligence#snapshot"
        get "companies/:company_id/intelligence/signals", to: "intelligence#signals"
        get "companies/:company_id/intelligence/patterns", to: "intelligence#patterns"
        get "companies/:company_id/intelligence/recommendations", to: "intelligence#recommendations"
        get "companies/:company_id/intelligence/timeline", to: "intelligence#timeline"
        get "companies/:company_id/company_systems", to: "company_systems#index"
        post "companies/:company_id/company_systems", to: "company_systems#create"
        patch "companies/:company_id/company_systems/:id", to: "company_systems#update"
        delete "companies/:company_id/company_systems/:id", to: "company_systems#destroy"
        post "companies/:company_id/company_systems/infer", to: "company_systems#infer"
        get "companies/:company_id/agentic_ideas", to: "agentic_ideas#index"
        post "companies/:company_id/agentic_ideas", to: "agentic_ideas#create"
        patch "companies/:company_id/agentic_ideas/:id", to: "agentic_ideas#update"
        post "companies/:company_id/agentic_ideas/:id/publish", to: "agentic_ideas#publish"
        post "companies/:company_id/agentic_ideas/:id/archive", to: "agentic_ideas#archive"
        post "companies/:company_id/agentic_ideas/synthesize", to: "agentic_ideas#synthesize"
        get "reports/pending", to: "reports#pending"
        post "companies/:company_id/reports", to: "reports#create"
        post "companies/:company_id/reports/:id/approve", to: "reports#approve"
        get "companies/:company_id/reports/:id/checks", to: "reports#checks"
        get "companies/:company_id/reports/:id/download", to: "reports#download"
        get "companies/:company_id/reports/:id/preview", to: "reports#preview"
        post "companies/:company_id/impersonate", to: "impersonations#create"
        get "monitoring", to: "monitoring#show"
        get "interview_health", to: "interview_health#index"
        get "dashboard", to: "dashboard#show"
        get "audit_logs", to: "audit_logs#index"
        get "registrations", to: "registrations#index"
        post "registrations/companies/:id/approve", to: "registrations#approve_company"
        post "registrations/companies/:id/reject", to: "registrations#reject_company"
        post "registrations/consultants/:id/approve", to: "registrations#approve_consultant"
        post "registrations/consultants/:id/reject", to: "registrations#reject_consultant"
        resources :consultants, only: %i[index show create update] do
          member do
            get :cv
          end
        end
        get "companies/:company_id/consultant_assignments", to: "consultant_assignments#index"
        post "companies/:company_id/consultant_assignments", to: "consultant_assignments#create"
        delete "companies/:company_id/consultant_assignments/:id", to: "consultant_assignments#destroy"
        get "companies/:company_id/consultant_chat", to: "consultant_chat#index"
      end

      namespace :consultant do
        # The Discovery handover the consultant amends, and the stated needs they
        # raise against it. Not nested under a company — a package is identified by
        # its own id, and DiscoveryPackagePolicy::Scope already limits it to the
        # consultant's assigned companies.
        scope "discovery_packages/:package_id", controller: "discovery_packages" do
          patch "/", action: :update
          post "items", action: :create_item
          patch "items/:id", action: :update_item
          post "requirements", action: :create_requirement
          patch "requirements/:id", action: :update_requirement
          patch "followup_questions/:id", action: :update_question
          post "followup_questions/:id/send", action: :send_question
        end

        get "me", to: "me#show"
        get "dashboard", to: "dashboard#show"
        get "followups", to: "followups#index"
        get "profile", to: "profile#show"
        patch "profile", to: "profile#update"
        patch "profile/questionnaire", to: "profile#update_questionnaire"
        post "profile/avatar", to: "profile#avatar"
        post "profile/cv", to: "profile#cv"
        get "profile/cv", to: "profile#show_cv"
        resources :notifications, only: %i[index update] do
          collection do
            post :mark_all_read
          end
        end
        resources :companies, only: %i[index show] do
          # Correcting the client's facts after they submitted onboarding (Doc 07 §12).
          resource :facts, only: :update, controller: "company_facts"
          # The conversations with leadership (Doc 08).
          get "leadership", to: "key_person_sessions#show"
          patch "leadership/participants/:participant_id", to: "key_person_sessions#update_participant"
          post "leadership/participants/:participant_id/invite", to: "key_person_sessions#invite"
          post "leadership/participants/:participant_id/close", to: "key_person_sessions#close"
          post "leadership/participants/:participant_id/further_session", to: "key_person_sessions#further_session"
          patch "leadership/findings/:id", to: "key_person_sessions#update_finding"
          patch "leadership/plan", to: "key_person_sessions#update_plan"
          # Consolidation and synthesis (Doc 10): what was grouped and concluded,
          # and the consultant's decisions on it.
          get "synthesis", to: "synthesis#show"
          post "synthesis/run", to: "synthesis#run"
          post "synthesis/decisions", to: "synthesis#decide"
          # The Stage 1 proposal as the client sees it, and where it stands.
          get "stage1_quote", to: "stage1_quotes#show"
          resources :employees, only: %i[index show], controller: "employees"
          resources :conversations, only: %i[index show], controller: "conversations"
          resources :task_sources, only: :index
          resources :process_clusters, only: %i[index show]
          resources :task_intelligence_runs, only: %i[index show] do
            resources :deep_dive_plans, only: %i[index show update] do
              post :generate, on: :member
              post :approve, on: :member
            end
            resource :selection_review, only: :show, controller: "task_selection_reviews" do
              post :commands, action: :command
            end
            get "candidates/:candidate_id", action: :candidate, on: :member
          end
          get "signals", to: "intelligence#signals"
          get "patterns", to: "intelligence#patterns"
          get "recommendations", to: "intelligence#recommendations"
          get "review_sync", to: "review_sync#show"
          # The McKinsey-style section library a consultant adds sections from.
          get "section_templates", to: "section_templates#index"
          # What else is worth asking this employee, and why. GET is side-effect
          # free; POST turns a suggestion into a real requirement.
          resources :discovery_packages, only: [], controller: "discovery_packages" do
            resources :deep_dive_suggestions, only: %i[index create],
                      controller: "deep_dive_suggestions"
          end
          resources :reports, only: %i[index show create], controller: "reports" do
            member do
              get :download
              get :preview
              get :checks
              # Mint the next version when new evidence has landed. See
              # Reports::ConsultantRefreshService for why it is a new version.
              post :refresh
              get :workspace, to: "review_workspace#show"
            end
            resources :section_overrides, only: %i[index create update destroy], controller: "report_section_overrides"
            resources :discussions, only: %i[index create], controller: "review_discussions" do
              member do
                post :reply
                patch :resolve
              end
            end
            resource :review, only: %i[show update], controller: "report_reviews" do
              post :submit, on: :member
              resources :comments, only: %i[index create update destroy], controller: "report_review_comments"
              resources :findings, only: %i[index create update destroy], controller: "report_review_findings"
              patch "section_states/:section_key", to: "report_review_section_states#update"
            end
          end
          resources :info_requests, only: %i[index create show], controller: "info_requests"
          post "employees/:employee_id/followup", to: "info_requests#create"
          get "employees/:employee_id/followup", to: "info_requests#thread"
          resources :chat_messages, only: %i[index create], controller: "chat_messages"
          get "media_attachments", to: "media_attachments#index"
          get "media_attachments/:id/download", to: "media_attachments#download"
          get "documents", to: "documents#index"
          get "documents/:id", to: "documents#show"
          get "documents/:id/download", to: "documents#download"
          get "document_analysis", to: "document_analysis#show"
          post "clarification_questions/:id/dismiss", to: "document_analysis#dismiss_question"
          resources :outreaches, only: %i[index create show], controller: "outreaches"
          get "catalog", to: "catalog#index"
          get "catalog/available", to: "catalog#available"
          post "catalog/add", to: "catalog#add_product"
          post "catalog/:id/endorse", to: "catalog#endorse"
          resources :findings, only: %i[index update], controller: "findings" do
            member do
              post :merge
            end
          end
          resources :agentic_ideas, only: %i[index create update], controller: "agentic_ideas" do
            member do
              post :publish
            end
          end
        end
      end

      namespace :company do
        get "me", to: "me#show"
        patch "me", to: "me#update"
        get "dashboard", to: "dashboard#show"
        get "expert_consultants", to: "expert_consultants#index"
        # The Stage 1 proposal (Doc 17 §10).
        get "stage1_quote", to: "stage1_quotes#show"
        get "stage1_quotes/:id/pdf", to: "stage1_quotes#pdf"
        post "stage1_quotes/:id/accept", to: "stage1_quotes#accept"
        post "stage1_quotes/:id/decline", to: "stage1_quotes#decline"
        get "onboarding", to: "onboarding#show"
        patch "onboarding/profile", to: "onboarding#update_profile"
        patch "onboarding/questionnaire", to: "onboarding#update_questionnaire"
        # Autosave: answers only, none of the side effects the full save performs.
        patch "onboarding/questionnaire/answers", to: "onboarding#update_questionnaire_answers"
        post "onboarding/submit", to: "onboarding#submit"
        # The key user's conversation with leadership (Doc 08).
        scope "leadership", controller: "key_person_sessions", as: "leadership" do
          get "", action: :show
          post "consent"
          post "messages", action: :message
          post "voice_note"
          post "pause"
          post "resume"
          patch "scope", action: :update_scope
          post "people", action: :confirm_person
          post "people/dismiss", action: :dismiss_person
          post "documents", action: :upload
        end
        # Management Discovery v3.2, for engagements switched to it
        # (docs/MANAGEMENT_DISCOVERY_V32_ARCHITECTURE.md).
        scope "management_questionnaire", controller: "management_questionnaire", as: "management_questionnaire" do
          get "", action: :show
          post "start"
          put "draft"
          post "answers", action: :commit
          get "answers/:question_id/revisions", action: :revisions
          post "back"
          post "navigate"
          post "pause"
          post "resume"
        end
        resources :onboarding_participants, path: "onboarding/participants", only: %i[index create update destroy]
        resources :onboarding_prefill_candidates, path: "onboarding/prefill_candidates", only: [] do
          member do
            post :confirm
            post :correct
            post :reject
          end
        end
        resources :documents, only: %i[index show create update destroy] do
          member do
            get :download
            post :replace
          end
        end
        resources :document_analysis_runs, only: %i[index show create]
        resources :knowledge_entries, only: %i[index]
        resources :clarification_questions, only: %i[index] do
          member do
            post :answer
          end
        end
        resources :outreaches, only: %i[index show], controller: "outreaches" do
          member do
            post :approve
            post :decline
            post :answer
          end
        end
        get "intelligence/snapshot", to: "intelligence#snapshot"
        get "intelligence/signals", to: "intelligence#signals"
        get "intelligence/patterns", to: "intelligence#patterns"
        get "intelligence/timeline", to: "intelligence#timeline"
        # No discovery_questions, conversations or media_attachments here. Each
        # would hand the client what an employee said — the questions paraphrase
        # the answers — and the consent text every employee accepts promises
        # "only summarized insights … not raw chat logs or original files".
        # Participation status lives on employees; consultants keep full access.
        resources :recommendations, only: %i[index] do
          member do
            patch :feedback, action: :update_feedback
          end
        end
        resources :agentic_ideas, only: %i[index], controller: "agentic_ideas"
        # No :create — generation is not a company action. See ReportPolicy#create?.
        resources :reports, only: %i[index show] do
          member do
            get :download
            # HTML for the in-portal document reader (page nav + section jumps).
            get :read
            post :share
            post :revoke_share
          end
        end
        get "settings/organization", to: "settings#organization"
        patch "settings/organization", to: "settings#update_organization"
        post "settings/organization/web_research", to: "settings#refresh_web_research"
        get "settings/security", to: "settings#security"
        resources :notifications, only: %i[index update] do
          collection do
            post :mark_all_read
          end
        end
        get "billing", to: "billing#show"
        post "billing/checkout", to: "billing#checkout"
        resources :employees, only: %i[index show create] do
          member do
            post :nudge
            patch :phone, action: :update_phone
          end
          collection do
            post :bulk_create
          end
          resource :value_preference, only: %i[show update], controller: "employee_value_preferences" do
            post :generate_digest
            post :send_digest
          end
        end
      end

      namespace :public do
        get "config", to: "config#show"
        get "reports/:token", to: "reports#show"
        # Another manager's conversation with leadership, by their signed link.
        scope "leadership/:token", controller: "key_person_sessions", as: "leadership" do
          get "", action: :show
          post "consent"
          post "messages", action: :message
          post "voice_note"
          post "pause"
          post "resume"
          post "documents", action: :upload
        end
        get "discover/sessions/:token", to: "discover_sessions#show"
        post "discover/sessions/:token/verify", to: "discover_verifications#create"
        get "discover/messages", to: "discover_messages#index"
        post "discover/messages", to: "discover_messages#create"
        post "discover/attachments", to: "discover_attachments#create"
        get "discover/messages/:id/speech", to: "discover_speech#show"
        get "discover/consent", to: "discover_consent#show"
        post "discover/consent", to: "discover_consent#create"
        post "discover/voice/session", to: "discover_voice#session_create"
        post "discover/voice/session/stop", to: "discover_voice#session_stop"
        get "outreach/:token", to: "outreach_replies#show"
        post "outreach/:token/reply", to: "outreach_replies#create"
        post "demo_requests", to: "demo_requests#create"
        post "company_registrations", to: "company_registrations#create"
        post "consultant_applications", to: "consultant_applications#create"
        # Pre-rename path, kept so links already in the wild (marketing site,
        # sent emails) keep working. Remove once nothing references it.
        post "reviewer_applications", to: "consultant_applications#create"
        post "password_resets", to: "password_resets#create"
        get "password_resets/verify", to: "password_resets#show"
        put "password_resets/confirm", to: "password_resets#update"
        patch "password_resets/confirm", to: "password_resets#update"
      end
    end
  end
end
