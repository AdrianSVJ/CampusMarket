// Runs the same HTTP-contract tests without installing Deno. Deployment still
// uses Deno; this adapter does not validate its runtime permissions or typing.
import { test } from 'node:test';
globalThis.Deno = { test };
await import('../supabase/tests/product_media_edge_test.ts');
