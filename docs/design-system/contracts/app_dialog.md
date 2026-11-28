# App dialog

Status: provisional (R-114, E-135, D-195).

The container follows HTML `.w-dlg`: max width 354, radius 24, padding 24/20/20, gap 16, entrance scale 0.92 plus an 8px rise over 320ms. Exit is 280ms (D-198). Light is not a separate design. The caller supplies the title, body and actions. Claim failure uses Try Again and Close; this widget does not know that flow.

Identity: `dialog.app`.
