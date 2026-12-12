# Help Center API (draft)

Status: draft for the backend team. The app currently runs against
`InMemoryHelpRepository` (D-470). Every request carries the user's token (D-184).
The server owns content, order, ticket status and outcomes; the client only renders.

Port: `lib/features/help_center/src/domain/help_repository.dart`.

| Port method | Proposed request | Notes |
|---|---|---|
| `home()` | `GET /help/home` | support status, reply time, counts, trending topics, latest tickets, new replies |
| `faqOverview()` | `GET /help/faq` | "Most asked" plus a short section per department |
| `answers(...)` | `GET /help/answers?department=&q=&cursor=` | filter or search, cursor paging |
| `article(id)` | `GET /help/answers/{id}` | steps, note, shortcut (in-app path), related |
| `sendFeedback` | `POST /help/answers/{id}/feedback` `{helpful}` | |
| `tickets()` | `GET /help/tickets` | newest activity first |
| `topics(department)` | `GET /help/topics?department=` | |
| `suggestedAnswers(topicId)` | `GET /help/topics/{id}/answers` | step 2b |
| `orders()` | `GET /help/orders` | "Related order (optional)" |
| `createTicket` | `POST /help/tickets` | message, department, topic, order, attachments, opened answer ids |
| `chat(ticketId, olderThan)` | `GET /help/tickets/{id}/messages?before=` | oldest first |
| `sendMessage` | `POST /help/tickets/{id}/messages` | idempotent on `clientId` |
| `addBranch` | `POST /help/tickets/{id}/branches` `{department}` | linked chat in the same group |

Limits: 3 attachments per message, 5 MB each, PNG, JPG or PDF.
Open for the backend: typing and real-time transport (polling first), push for new replies through the notification inbox, attachment upload (multipart or pre-signed).
