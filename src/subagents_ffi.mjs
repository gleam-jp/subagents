export function halt(code) {
  if (typeof process !== 'undefined' && process.exit) {
    process.exit(code);
  }
  throw new Error(`Exit with code ${code}`);
}
