# UX Gate
- **Trigger**: Any change or design affecting a human user's experience (UI, wireframes, APIs, CLIs, workflows, errors, notifications, or perceived speed). Load before planning or editing.
- **Blocked until**: Target user (end-user or developer) and their primary goal are defined.

## Universal UX (Always Apply)
- Make flows, names, flags, and contracts self-evident with sensible defaults.
- Never expose raw stack traces or cryptic error codes.
- State errors in plain language with the exact recovery step.
- Show immediate, clear feedback for every user action.
- Bound latency and avoid blocking waits.
- Guard destructive actions with clear confirmation or undo paths.

## Visual UI (Apply When Designing or Touching Views, Wireframes, Layouts, or Components)
- Keep layouts clutter-free with generous whitespace.
- Cut any element whose removal does not hurt the user's task.
- Keep one clear primary action per view.
- Tuck secondary actions behind progressive disclosure.
- Reuse existing design tokens and native/shared components before custom styles.
- Handle all 4 states: **populated**, **loading**, **empty** (with next action), and **error** (plain language + recovery).
- Enforce readable contrast, semantic structure and screen-reader labels, keyboard/focus order, responsive overflow, and comfortable touch/click targets.
- Follow native platform conventions; avoid blocking popups for routine feedback, dense input walls, or unlabeled icons.
- For wireframes and mockups, prioritize layout zones, information hierarchy, and interaction flows over visual polish.
- Present wireframes in a scannable structure (e.g., ASCII layout, component hierarchy, or annotated flow) that is easy to iterate on.

## Exit
- Confirm user goal, intuitive flow, error recovery, and (if visual) zero clutter, all 4 states, overflow, and accessibility are designed into the plan/implementation and covered in verification (or in the wireframe/spec for design-only tasks).
