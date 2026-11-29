import { useEffect } from 'react';
import { useLocation } from 'react-router-dom';

const titles: Record<string, string> = {
  '/platform/dashboard': 'Dashboard',
  '/platform/companies': 'Companies',
  '/platform/consultants': 'Consultants',
  '/platform/trials': 'Trials',
  '/platform/playbooks': 'Playbooks',
  '/platform/solutions': 'Solutions',
  '/platform/system': 'System health',
  '/platform/monitoring': 'Monitoring',
  '/platform/audit': 'Audit log',
  '/company/dashboard': 'Dashboard',
  '/company/employees': 'Employees',
  '/company/intelligence': 'Intelligence',
  '/company/intelligence/signals': 'Intelligence',
  '/company/intelligence/patterns': 'Intelligence',
  '/company/intelligence/timeline': 'Intelligence',
  '/company/documents': 'Documents',
  '/company/outreaches': 'Consultant questions',
  '/company/recommendations': 'Intelligence',
  '/company/reports': 'Reports',
  '/company/billing': 'Billing',
  '/company/settings': 'Settings',
  '/company/onboarding': 'Profile',
  '/company/consultants': 'Consultants',
  '/company/knowledge': 'Knowledge',
  '/platform/registrations': 'Registrations',
  '/platform/pricing': 'Pricing',
  '/platform/pricing/rates': 'Rates and margin floor',
  '/company/proposal': 'Your proposal',
  '/company/leadership': 'Conversation with leadership',
  '/consultant/dashboard': 'Dashboard',
  '/consultant/profile': 'Profile',
  '/consultant/inbox': 'Inbox',
  '/consultant/followups': 'Inbox',
};

function resolveTitle(pathname: string, fallback: string, overrides?: Record<string, string>): string {
  const exact = overrides?.[pathname] ?? titles[pathname];
  if (exact) return exact;

  if (pathname.includes('/consultant/companies/') && pathname.includes('/reports/') && pathname.endsWith('/review')) {
    return 'Report review';
  }
  if (pathname.match(/\/consultant\/companies\/\d+\/employees\/\d+\/followup/)) {
    return 'Employee follow-up';
  }
  if (pathname.includes('/companies/') && pathname.includes('/conversations/')) {
    return 'Conversation';
  }
  if (pathname.includes('/companies/') && pathname.includes('/conversations')) {
    return 'Conversations';
  }
  if (pathname.includes('/companies/') && pathname.includes('/chat')) {
    return 'Co-consultant chat';
  }
  if (pathname.match(/\/consultant\/companies\/\d+$/)) {
    return 'Company overview';
  }
  if (pathname.match(/\/consultant\/companies\/\d+\/task-selection$/)) {
    return 'Deep Dive Task Selection';
  }
  if (pathname.match(/\/consultant\/companies\/\d+\/deep-dive-plans\/\d+$/)) {
    return 'Deep Dive plans';
  }
  if (pathname.match(/\/platform\/companies\/\d+/)) {
    return 'Company detail';
  }

  return fallback;
}

/** `overrides` replaces the title of particular paths (e.g. the v3.2 leadership page). */
export function usePageMeta(fallback = 'Mjadi', overrides?: Record<string, string>) {
  const { pathname } = useLocation();
  const title = resolveTitle(pathname, fallback, overrides);

  useEffect(() => {
    document.title = title === 'Mjadi' ? 'Mjadi' : `${title} · Mjadi`;
  }, [title]);

  return { title };
}
