import { createRequire } from 'node:module';
import { createHash } from 'node:crypto';
import { resolve } from 'node:path';
import { readFile, readdir } from 'node:fs/promises';

// Pass a directory containing node_modules/@electric-sql/pglite.
const require = createRequire(resolve(process.argv[2] ?? '.local/pg-check', 'package.json'));
const { PGlite } = require('@electric-sql/pglite');
const db = new PGlite();
try {
  await db.exec(`create role anon; create role authenticated; create role service_role bypassrls;
    create schema auth; create table auth.users(id uuid primary key);
    create function auth.uid() returns uuid language sql stable as $$
      select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
    grant usage on schema auth to authenticated, anon;`);
  const migrations = (await readdir('supabase/migrations')).filter(f => f.endsWith('.sql')).sort();
  const readiness = await readFile('supabase/check_product_media.sql', 'utf8');
  if ((await db.query(readiness)).rows.every(row => row.ok)) {
    throw new Error('Media checks accepted an empty database');
  }
  for (const file of [...migrations.map(f => 'migrations/' + f), 'tests/foundation_rls.sql', 'tests/product_media.sql']) {
    await db.exec(await readFile('supabase/' + file, 'utf8'));
    console.log('OK', file);
  }
  const checks = (await db.query(readiness)).rows;
  if (!checks.length || checks.some(row => !row.ok)) {
    throw new Error('Media schema check failed: ' + JSON.stringify(checks));
  }
  console.log('Media schema checks:', checks.length);
  const proof = await readFile('supabase/verify_product_photo.sql', 'utf8');
  const png = await readFile('web/icons/Icon-192.png');
  if (!proof.includes(createHash('sha256').update(png).digest('hex'))) {
    throw new Error('Update the photo verification query for the current PNG');
  }
  if ((await db.query(proof)).rows.length) throw new Error('Unexpected remote photo evidence in local DB');
  console.log('Categories:', (await db.query('select count(*)::int as count from public.categories')).rows[0].count);
} finally { await db.close(); }
