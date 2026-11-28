# Mission navigation — reviewed source map

This overview is a source-reconciliation aid. Solid arrows below combine established HTML paths and explicit design concepts. Dashed arrows require current-design entry/semantics confirmation. No HTML browser traversal has been verified.

```mermaid
flowchart TD
  Mission[Mission]
  Mission --> Games[Games missions]
  Mission --> Apps[Apps missions]
  Mission --> QA[QA Testing]
  Mission --> Surveys[Surveys]
  Mission --> Platform[Platform missions]
  Mission --> Ready[Ready View All - HTML list]
  Mission --> Waiting[Waiting View All - HTML list]
  Mission --> History[Mission History]
  Mission -. entry absent in pictured current page .-> Bulk[Claim All result]
  Games --> AllGames[All games state]
  Games --> GameFilters[Game filters]
  Games --> Detail[Mission detail sheet]
  Games --> Quest[Quest details]
  Detail --> Claimed[Reward claimed outcome]
  Detail --> Failed[Claim failed outcome]
  Bulk --> Failed
  Quest -. completion and claim ordering changed .-> QuestComplete[Quest completed - Claim Reward]
  Quest --> GameBoundary[Games module boundary]
  Apps --> App[App details and downloading]
  Apps --> Pending[Waiting confirmation sheet]
  Apps --> NotConfirmed[Not confirmed sheet]
  NotConfirmed --> Support[Shared support form]
  App --> Claimed
  QA --> Test[QA open or full test]
  Test --> Joined[Joined or waitlisted state]
  Joined --> Bug[Report a bug]
  Bug --> Sent[Report sent outcome]
  Sent --> Reports[My reports]
  Reports --> ReportDetail[Report detail by status]
  ReportDetail --> Support
  Bug -. older entry not pictured currently .-> Issues[Known issues]
  Reports -. destination unresolved .-> ReportFilter[My Reports filter]
  QA --> Past[Past tests]
  Surveys --> Intro[Survey intro]
  Intro --> Questions[Survey questions]
  Questions --> Leave[Leave sheet]
  Leave --> Surveys
  Leave --> Questions
  Questions --> Screened[Screened out outcome]
  Questions --> Completed[Survey completed - quality check]
  Surveys -. older sheet entry .-> Review[Waiting review sheet]
  Platform --> Quest
  Platform --> Invite[Invite friends sheet]
  Platform -. destination unproven .-> Streak[View Streak]
  History --> HistoryFilter[History filter]
  History -. status-specific detail requires reconciliation .-> Detail
  Support --> TicketSent[Ticket sent]
  TicketSent --> Ticket[Ticket conversation]
  Ticket --> CloseTicket[Close ticket and rating]
  Mission --> Account[Account menu - global boundaries]
  Games --> Campaign[Campaign module boundary]
  Apps --> Campaign
  QA --> Campaign
  Surveys --> Campaign
  Platform --> Campaign
```

Back/Close conditions are in `navigation.json` (HTML) and `wireframe-navigation-evidence.json` (older caption evidence). Current visible controls are in `modern-control-review.json`. The two detailed graphs intentionally retain their source provenance; do not merge contradictory transitions into a single approved route contract.
