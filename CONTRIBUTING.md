# Workflow

| Branch | Purpose |
|---|---|
| `main` | Games that work. Protected: changes arrive only by pull request with CI passing. |
| `develop` | Integration. Kept in step with `main`. |
| `feature/<name>`, `fix/<name>` | One branch per feature or fix. |
| `play/<Game>` | Throwaway snapshots made by `./play`. Never merge or edit these. |

1. `git switch main && git pull`
2. `git switch -c feature/<short-name>`
3. Edit in `games/`, try it on the phone with `./play <Game>`, commit, push.
4. Open a pull request into `main`. CI runs the rule tests, builds every game, launches it in the
   iPhone simulator and scans for secrets.
5. **Squash and merge.** The branch is deleted automatically.

## Rollback
Revert the merge commit on a new branch and open a PR.
