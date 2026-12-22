module.exports = [{
  files: ['src/**/*.js'],
  linterOptions: { noInlineConfig: true },
  rules: { complexity: ['error', 7], 'no-unused-vars': 'error',
    'no-undef': 'error', 'no-unreachable': 'error', 'no-dupe-keys': 'error' }
}]
