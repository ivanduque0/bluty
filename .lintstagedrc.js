// Runs on staged files only, from the repository root (see .husky/pre-commit).
const quote = (files) => files.map((file) => `"${file}"`).join(' ');

export default {
  'backend/**/*.ts': (files) => [
    `prettier --write ${quote(files)}`,
    `backend/node_modules/.bin/oxlint -c backend/.oxlintrc.json ${quote(files)}`,
    // Types depend on other files, so the whole backend project is checked once.
    'npm --prefix backend run typecheck',
  ],
  'cms/**/*.{ts,tsx}': (files) => [
    `prettier --write ${quote(files)}`,
    // ESLint and types need the whole CMS project, so they run once.
    'npm --prefix cms run lint',
    'npm --prefix cms run typecheck',
  ],
  '*.{js,json,yml,yaml}': (files) => `prettier --write ${quote(files)}`,
};
