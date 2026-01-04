# Commit Message Convention

This project follows [Conventional Commits](https://www.conventionalcommits.org/) specification.

## Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

## Types

- **feat**: A new feature
- **fix**: A bug fix
- **docs**: Documentation only changes
- **style**: Changes that do not affect the meaning of the code (white-space, formatting, etc)
- **refactor**: A code change that neither fixes a bug nor adds a feature
- **perf**: A code change that improves performance
- **test**: Adding missing tests or correcting existing tests
- **build**: Changes that affect the build system or external dependencies
- **ci**: Changes to CI configuration files and scripts
- **chore**: Other changes that don't modify src or test files
- **revert**: Reverts a previous commit

## Rules

- Type must be lowercase
- Subject must not end with a period
- Subject must not be empty
- Header must not exceed 100 characters
- Body must have a blank line before it
- Body lines must not exceed 100 characters

## Examples

✅ Good:

```
feat(web): add user authentication
fix(api): resolve memory leak in websocket handler
docs: update README with setup instructions
chore: update dependencies
```

❌ Bad:

```
Added new feature
fix bug
FEAT: add login
feat(web): Add user authentication.
```
