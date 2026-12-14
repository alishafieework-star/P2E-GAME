# Notifications API contract (D-455, provisional)

> The real backend does not use this contract: see D-495 and `docs/api/home/`. It remains the dev fake server contract.

All requests carry the signed-in user's token (D-184). Responses are account-scoped; the client cache is too.
Content, order and outcomes belong to the backend. Prefix `v1/notifications`.

| Method | Path | Purpose |
|---|---|---|
| GET | `/` `?category=&cursor=` | Page of items, newest first. Returns `items`, `nextCursor`, `unreadCount`, `unreadByCategory`. |
| POST | `/read` `{ids:[…]}` or `{all:true}` | Mark read. Returns `unreadCount`. |
| POST | `/{id}/remove` | Remove. Returns a short-lived `undoToken`. |
| POST | `/undo` `{undoToken}` | Restore the removed item. |
| POST | `/{id}/action` `{action}` | `claim` / `accept` / `decline`. Returns the new item state. |
| GET / POST | `/preferences` | Account preferences (below). |

Item: `id`, `category` (`rewards|social|games|account`), `type` (`missions|rewards|friends|clan|events|updates|shop|wallet`),
`icon` (registry key), `title`, `subtitle`, `meta[]`, `createdAt` (ISO UTC), `unread`, `urgent`, `actions[]`
(`claim|accept|decline`), `deepLink` (an app location).

Account preferences: `enabled`, `types{missions,rewards,friends,clan,events,updates,shop}` (wallet is always on),
`quietHours{enabled,from:"HH:mm",to:"HH:mm",days:[0..6],allowUrgent}`, `pausedUntil|null`,
`delivery{push,email,sms}`.

Device-only (never sent): sound (`chime|coinDrop|levelUp|softPop|none`), vibration (`off|short|long|heartbeat`),
bannersWhilePlaying, badge.

Delivery rule (client `NotificationPolicy`): drop when disabled, type muted, or paused; inside quiet hours
or `pausedUntil` deliver silently to the inbox unless `urgent && allowUrgent`; wallet/security is never muted.
