# frozen_string_literal: true

# Management Discovery v3.2: the fixed A/B management questionnaire
# (docs/MANAGEMENT_DISCOVERY_V32_ARCHITECTURE.md). Selected per engagement by
# engagements.management_questionnaire_version; NULL keeps the KeyPerson
# leadership conversation.
module ManagementQuestionnaire
  def self.table_name_prefix = "management_questionnaire_"

  # Versions this build can run. A session pins one at creation.
  SUPPORTED_VERSIONS = %w[3.2.0].freeze
  QUESTIONNAIRE_ID = "mjadi.management_onboarding"

  def self.enabled_for?(engagement) = engagement&.management_questionnaire_version.present?
end
