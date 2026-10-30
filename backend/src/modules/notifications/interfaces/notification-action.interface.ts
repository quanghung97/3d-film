/** Versioned routing snapshot fetched by the authenticated notification owner. */
export interface NotificationAction {
  version: 1;
  type:
    | 'letters'
    | 'synastry_letters'
    | 'paywall'
    | 'home'
    | 'ask_prefill'
    | 'transit_detail'
    | 'calendar';
  conversationId?: string;
  turnId?: string;
  question?: string;
  periodContext?: Record<string, unknown>;
  transitSnapshot?: Record<string, unknown>;
  mode?: 'vedic' | 'western';
}
