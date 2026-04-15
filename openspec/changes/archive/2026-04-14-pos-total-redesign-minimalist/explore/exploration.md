## Exploration: POS Total Redesign Minimalist

### Current State
The existing UI uses a traditional Flutter "Material" look with a heavy blue primary color (`#003366`). It relies on standard `Card` widgets and a dense layout that, while functional, lacks the modern minimalist aesthetic requested. The code is split between `mobile_view` and `tablet_view`, creating some duplication in layout logic.

### Affected Areas
- `pos_flutter/lib/ui/` — ALL FILES TO BE DELETED to ensure a clean slate.
- `pos_flutter/lib/main.dart` — Entry point needs redirection to the new UI structure.
- `pos_flutter/lib/logic/` — Will be preserved but needs to be correctly wired to new UI components.

### Approaches
1. **Incremental Refactor** — Change colors and fonts slowly.
   - Pros: Safer, keeps the app working at all times.
   - Cons: Harder to achieve a truly minimalist feel without breaking old layout constraints.
   - Effort: Medium.

2. **Total UI Reconstruction (Recommended)** — Delete `lib/ui/` and implement a fresh minimalist design system.
   - Pros: Clean architecture, consistent minimalist theme, optimized for speed and focus.
   - Cons: High initial development effort; requires careful re-wiring of Blocs.
   - Effort: High.

### Recommendation
I recommend a **Total UI Reconstruction**. A minimalist POS should feel "invisible" until needed. By removing the current UI baggage, we can focus on a design where white space defines the structure rather than borders and heavy colors.

### Risks
- **Feature Parity**: Ensuring that features like "Shift Management" or "History" aren't lost in the redesign.
- **Bloc Integration**: The logic layer (Sales, Products, Shifts) must remain untouched, so the new UI must strictly adhere to the existing Bloc events and states.
- **Usability**: Minimalism shouldn't hide critical actions (like 'Charge') under too many layers.

### Ready for Proposal
Yes — The direction is clear: Loyverse-inspired but leaner, with a focus on search and speed.
