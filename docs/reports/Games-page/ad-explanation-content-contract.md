# Ad explanation content

Layer 3, owned by Games. Component ID and structure reference are
`games.ad-explanation-content`. The read-only Home reference is
[Why This Ad](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19474-27530).

The body accepts a title, an ordered list of decorative icon and text pairs,
a confirmation label, and a confirmation callback. The caller owns all copy
and the dismissal behavior. AppSheet owns the handle, surface, and transition.
The confirmation uses the existing medium tonal button. The title and rows can
wrap, and the confirmation has a derived action identity.

The live Dark design establishes the title inset, grouped reason rows,
reason typography, separators, and full-width confirmation. These measurements
are in the Games token source. Host spacing, the Light twin, and final copy
remain open. Preview data stays in tests.
