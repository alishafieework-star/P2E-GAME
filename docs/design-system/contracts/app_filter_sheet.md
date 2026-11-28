# App filter sheet

Status: provisional (R-114, D-194).

The sheet reuses `AppSheet` and `AppFilterChip`. Groups, option ids and labels come from the caller. A tap changes only the draft. Clear restores each group's default ids. Apply closes the sheet and returns the draft. Dismissing the sheet leaves the applied selection unchanged. The old HTML game picker is not part of this sheet.

Identity: `filter.sheet`.
