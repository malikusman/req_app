# frozen_string_literal: true

# Management Discovery v3.2 is switched on one engagement at a time, by hand.
# Nothing migrates existing engagements (docs/MANAGEMENT_DISCOVERY_V32_ARCHITECTURE.md §2).
namespace :management_questionnaire do
  desc "Switch one engagement to the v3.2 management questionnaire: rails 'management_questionnaire:enable[ID]'"
  task :enable, %i[engagement_id version] => :environment do |_, args|
    engagement = Engagement.find(args.fetch(:engagement_id))
    version = args[:version].presence || ManagementQuestionnaire::SUPPORTED_VERSIONS.last
    ManagementQuestionnaire::Catalog.fetch(version) # refuses an unknown or altered version
    if engagement.conversation_sessions.exists?
      abort "Engagement #{engagement.id} already has a KeyPerson conversation; it stays on KeyPerson."
    end

    engagement.update!(management_questionnaire_version: version)
    puts "Engagement #{engagement.id} (#{engagement.company.name}) now uses the management questionnaire #{version}."
  end

  desc "Switch an engagement back to KeyPerson, only if no questionnaire session exists"
  task :disable, %i[engagement_id] => :environment do |_, args|
    engagement = Engagement.find(args.fetch(:engagement_id))
    if engagement.management_questionnaire_sessions.exists?
      abort "Engagement #{engagement.id} has questionnaire answers; it can't be switched back silently."
    end

    engagement.update!(management_questionnaire_version: nil)
    puts "Engagement #{engagement.id} is back on the KeyPerson conversation."
  end
end
