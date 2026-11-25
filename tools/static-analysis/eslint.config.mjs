// Configuración de ESLint para el análisis estático (make lint). Sin dependencias: se ejecuta con npx.
const qualityRules = {
  // Correctitud
  'no-undef': 'error',
  'no-unused-vars': ['warn', { args: 'after-used' }],
  'no-unreachable': 'error',
  'no-dupe-keys': 'error',
  'no-empty': 'warn',
  'eqeqeq': ['warn', 'smart'],
  'no-var': 'warn',
  'prefer-const': 'warn',
  'no-console': 'warn',
  // Complejidad y tamaño (señales de deuda técnica)
  'complexity': ['warn', 10],
  'max-depth': ['warn', 3],
  'max-lines-per-function': ['warn', { max: 50, skipBlankLines: true, skipComments: true }],
  'max-statements': ['warn', 20],
  'max-params': ['warn', 4],
  'max-lines': ['warn', { max: 300, skipBlankLines: true, skipComments: true }],
  'no-magic-numbers': ['warn', { ignore: [0, 1, -1], ignoreArrayIndexes: true, enforceConst: true }],
};

const nodeGlobals = { require: 'readonly', module: 'writable', process: 'readonly', console: 'readonly', __dirname: 'readonly', Buffer: 'readonly', setTimeout: 'readonly' };
const browserGlobals = { window: 'readonly', document: 'readonly', fetch: 'readonly', alert: 'readonly', console: 'readonly', setTimeout: 'readonly', FormData: 'readonly' };

export default [
  {
    files: ['backend/src/**/*.js'],
    languageOptions: { ecmaVersion: 'latest', sourceType: 'commonjs', globals: nodeGlobals },
    rules: qualityRules,
  },
  {
    files: ['frontend/**/*.js'],
    ignores: ['frontend/node_modules/**'],
    languageOptions: { ecmaVersion: 'latest', sourceType: 'script', globals: browserGlobals },
    rules: qualityRules,
  },
  {
    files: ['mobile/**/*.js'],
    ignores: ['mobile/node_modules/**'],
    languageOptions: {
      ecmaVersion: 'latest',
      sourceType: 'module',
      parserOptions: { ecmaFeatures: { jsx: true } },
      globals: { ...browserGlobals, __DEV__: 'readonly' },
    },
    rules: qualityRules,
  },
];
