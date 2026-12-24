# Session 2, one drive run for the 16 surveys

Andres approved 4 A on December 23 in the Session 2 thread. The scope is
question 4 in NEXT.md at 4ae97ac, for 20261207_TEST on this Mac.

1. Push only the reviewed dlw branch at 602de5b and install that commit in
   the Mac test library. Verify both revisions. Leave the default route off
   the drive and other packages unchanged.
2. Match 28 exact filenames and versions in the existing inventory. Use the
   saved catalog and direct reads, with no live API calls. Check the saved
   files and the inventory, including the rows outside the selection.
3. Validate only the successful files. Process only valid IDs, then calculate
   only their eligible estimates. Preserve other surveys in shared tables.
   Verify saved results and report failures separately at each stage.

Use existing tools and one check per step. Keep the run small, preserve
version history, and make no changes to methods or production. The session
checked the scope against the installed pipdata selection and save functions.
