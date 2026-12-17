# PR proposal

Do not create a pull request on GitHub. Instead, return a **PR proposal**: a GitHub compare-page URL prefilled with the pull request title and description so the user can open the pull request themselves.

1. **Title**: Check the repository's pull request rules and the last 20 merged human-authored pull requests:

   ```bash
   gh pr list --repo <owner>/<repo> --state merged --limit 20
   ```

   Match the dominant human-written title pattern.
2. **Description**: Include only the direct URL to the related Jira ticket (for example, `https://atlassian.atlassian.net/browse/ABC-123`). If there is no Jira ticket link, leave `body` empty.
3. **Compare URL**: Append the URL-encoded query parameters `expand=1`, `body=<description>`, and `title=<title>`:
   - Compared to the default branch:
     `https://github.com/user/repo/compare/feat/my-feat-branch?expand=1&body=https://atlassian.atlassian.net/browse/ABC-123&title=ABC-123:%20Add%20new%20feature`
   - Compared to a specific base branch:
     `https://github.com/user/repo/compare/my-other-branch...fix/my-fix-branch?expand=1&body=https://atlassian.atlassian.net/browse/ABC-456&title=ABC-456:%20Fix%20bug`
