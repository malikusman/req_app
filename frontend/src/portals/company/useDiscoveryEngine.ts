import { useEffect, useState } from 'react';
import { discoveryEngine, type DiscoveryEngine } from '../../lib/managementQuestionnaire';

/**
 * The engagement's leadership-discovery engine, fetched once per sign-in and
 * shared by the nav, the page title, the dashboard and the leadership page.
 * Until known — and on any error — it is treated as the KeyPerson conversation.
 */
export function useDiscoveryEngine(token: string | null | undefined): DiscoveryEngine {
  const [engine, setEngine] = useState<DiscoveryEngine>('loading');

  useEffect(() => {
    if (!token) return;
    let live = true;
    void discoveryEngine(token).then((e) => {
      if (live) setEngine(e);
    });
    return () => {
      live = false;
    };
  }, [token]);

  return engine;
}
