import { useMemo } from 'react';
import { PageHeader, Skeleton } from '../../components/ui';
import { useCompanyToken } from '../../lib/auth';
import { MANAGEMENT_DISCOVERY_LABEL } from '../../lib/managementQuestionnaire';
import { LeadershipChat } from '../shared/conversation/LeadershipChat';
import { ManagementQuestionnaire } from './managementQuestionnaire/ManagementQuestionnaire';
import { useDiscoveryEngine } from './useDiscoveryEngine';

/**
 * The key user's leadership discovery, in the portal. The engagement decides the
 * engine: the conversation with leadership (Doc 08) unless it was switched to
 * Management Discovery v3.2. Anything unexpected keeps the conversation,
 * exactly as before.
 */
export function CompanyLeadership() {
  const token = useCompanyToken();
  const door = useMemo(() => ({ base: '/api/v1/company/leadership', token }), [token]);
  const engine = useDiscoveryEngine(token);

  if (engine === 'questionnaire' && token) {
    return (
      <div className="mx-auto flex w-full max-w-5xl flex-col pb-12">
        <PageHeader
          title={MANAGEMENT_DISCOVERY_LABEL}
          description="Part A: about you, your organization and what the assessment should cover."
          className="mb-6"
        />
        <ManagementQuestionnaire token={token} />
      </div>
    );
  }

  return (
    <div className="flex min-h-[calc(100dvh-8rem)] flex-col gap-6">
      <PageHeader
        title="Your conversation with Mjadi"
        description="Where you're taking the business, what gets in the way, and where we should look first."
      />
      {engine === 'loading' && token ? <Skeleton variant="card" /> : token && <LeadershipChat door={door} keyUserToken={token} />}
    </div>
  );
}
