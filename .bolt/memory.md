# Project memory

## Product intent & audience

- MindAnime Wisdom Platform: web app delivering curated daily expert insights, a motivational quote engine, and structured reflection prompts.
- Target audience: users seeking self-improvement / motivational content in a premium editorial format.
- Content model includes posts with: title, excerpt, author, readTime, category, imageUrl; some posts are premium (gated, lock icon).
- Engagement features: voting and comment counts on post cards.
- ~26 mapped cover image files are preloaded at app startup.

## Brand personality & voice

- Premium, editorial, contemplative tone.
- Content framed as "wisdom" — calm and authoritative rather than hype-driven.

## Visual design & UX direction

- Dark mode editorial aesthetic; zinc-based dark palette (zinc-950 / zinc-800 / zinc-700) with amber accent for category badges (amber-950/amber-800).
- Cards: rounded-2xl, border, shadow-2xl, subtle hover scale + border highlight, active scale.
- Post card cover area: fixed height + aspect ratio, `object-fit: cover`. Cover image must render immediately and eagerly — no lazy loading, IntersectionObserver, opacity fade-in, or "wait until loaded" gating.
- Gradients/overlays must sit BEHIND the image, never on top. Only a thin dark fade at the very bottom edge (for text readability) is allowed over the image. Gradient + category-name placeholder shown only on image load failure (onError).
- Feed cards and lesson detail page must use the exact same image component and image source.
- Typography: bold titles, zinc-50; excerpts zinc-400 with line-clamp-2; meta text zinc-500.
- Components: PostCard with vote button, comment count, premium lock icon.
- Stack: Vite + React (JSX), Tailwind CSS, Lucide React icons, `@/` path alias to `src/`.

## Decisions, constraints & rationale

- `.bolt/prompt` is authoritative; not duplicated here.
- Use lucide-react for icons; avoid extra UI packages unless requested.
- Cover image visibility is a hard requirement: images must be visible on first paint in the feed without interaction. Root cause of a past feed bug was a shared cover component starting images at `opacity: 0` pending a load callback, leaving only the gradient visible.
- All cover images are preloaded when the app starts so the feed shows covers immediately.
- Preserve current PostCard behavior (voting, comments, premium lock) when modifying card design.
- Fallback cover `/default-wisdom-cover.webp` used when imageUrl empty.

## Open questions & assumptions

- Assumed the `Post` type and current PostCard features remain the baseline; verify before large refactors.
- No confirmation yet on broader card design direction beyond image-visibility fixes; changes to feed cards should stay scoped to the image issue unless requested otherwise.