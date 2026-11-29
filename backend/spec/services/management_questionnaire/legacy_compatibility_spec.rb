# frozen_string_literal: true

require "rails_helper"
require "rake"

# Existing engagements keep the KeyPerson conversation, statuses and pricing
# exactly as before; only an engagement explicitly switched to v3.2 changes.
RSpec.describe "Management questionnaire legacy compatibility" do
  before do
    allow(Openai::Client).to receive(:new).and_return(KeyPersonFakeClient.scripted)
    allow(OpenaiCircuitBreaker).to receive(:open?).and_return(false)
  end

  it "leaves new and existing engagements on KeyPerson (no automatic migration)" do
    expect(create(:engagement).management_questionnaire_version).to be_nil
  end

  it "still starts a KeyPerson conversation on a legacy engagement" do
    participant = mq_key_participant(mq_engagement(version: nil))
    session = KeyPerson::Conversation.new(participant).start!
    expect(session).to be_a(ConversationSession)
    expect(ManagementQuestionnaire::Session.count).to eq(0)
  end

  it "won't start a KeyPerson conversation on an engagement switched to v3.2" do
    participant = mq_key_participant(mq_engagement)
    expect { KeyPerson::Conversation.new(participant).start! }.to raise_error(KeyPerson::Conversation::NotAvailable)
    expect(ConversationSession.count).to eq(0)
  end

  it "adds no engagement status and leaves the transitions as they were" do
    expect(Engagement::STATUSES).to eq(%w[SET_UP ONBOARDING KEY_PERSON_DISCOVERY STAGE_1_PRICING STAGE_1_ACTIVE CLOSED])
    expect(Engagement::STATUSES).not_to include("AB_COMPLETE")
    expect(Engagements::Transition::ALLOWED["KEY_PERSON_DISCOVERY"]).to eq(%w[STAGE_1_PRICING])
  end

  it "doesn't hand a v3.2 engagement to pricing on AB_COMPLETE (pricing rule unchanged, decision open)" do
    engagement = mq_engagement
    engagement.update!(planned_departments: [{ "name" => "Sales", "count" => 3 }])
    session = mq_session(engagement)
    mq_through_part_a(session)
    mq_finish_part_b(session)

    expect(session.reload.state).to eq("AB_COMPLETE")
    expect(engagement.reload.status).to eq("KEY_PERSON_DISCOVERY")
    expect { Engagements::Transition.call(engagement: engagement, to: "STAGE_1_PRICING") }
      .to raise_error(Engagements::Transition::Error, /conversation with leadership isn't finished/)
  end

  it "writes nothing synthesis or the dashboard read" do
    session = mq_session(mq_engagement)
    mq_through_part_a(session)
    mq_finish_part_b(session)
    expect(ManagementDiscoveryContext.count).to eq(0)
    expect(StrategicFinding.count).to eq(0)
  end

  it "refuses to switch an engagement that already has a KeyPerson conversation" do
    Rails.application.load_tasks unless Rake::Task.task_defined?("management_questionnaire:enable")
    engagement = mq_engagement(version: nil)
    KeyPerson::Conversation.new(mq_key_participant(engagement)).start!
    task = Rake::Task["management_questionnaire:enable"]
    task.reenable
    expect { task.invoke(engagement.id.to_s) }.to raise_error(SystemExit)
    expect(engagement.reload.management_questionnaire_version).to be_nil
  end
end
