// @ts-nocheck
import { Client } from 'pg';

const migrationTestRequested =
  process.env.CONVERSATION_ENCRYPTION_MIGRATION_TEST_DATABASE === 'true';
const databaseName = process.env.DATABASE_NAME;

if (
  migrationTestRequested &&
  databaseName !== 'lifelight_conversation_encryption_task2'
) {
  throw new Error(
    'Conversation encryption migration tests require the dedicated lifelight_conversation_encryption_task2 database.',
  );
}

const describeMigration = migrationTestRequested ? describe : describe.skip;

describeMigration('Conversation encryption migration storage', () => {
  let client: Client;

  beforeAll(async () => {
    client = new Client({
      host: process.env.DATABASE_HOST ?? 'localhost',
      port: Number(process.env.DATABASE_PORT ?? 5432),
      user: process.env.DATABASE_USER ?? 'postgres',
      password: process.env.DATABASE_PASSWORD ?? 'postgres',
      database: databaseName,
    });
    await client.connect();
  });

  afterAll(async () => client.end());

  it('stores scalar and stream content without plaintext markers', async () => {
    const { rows: scalarRows } = await client.query(`
      select title as value from conversations
      union all select content from messages
      union all select reason from message_reports
    `);
    expect(scalarRows.length).toBeGreaterThan(0);
    for (const { value } of scalarRows) {
      expect(value).toMatch(/^v1:/);
      expect(value).not.toContain('PLAINTEXT_');
    }

    const { rows: streamRows } = await client.query(`
      select content, payload
      from stream_events
      where kind = 'text_delta'
    `);
    expect(streamRows.length).toBeGreaterThan(0);
    for (const { content, payload } of streamRows) {
      expect(content).toMatch(/^v1:/);
      expect(content).not.toContain('PLAINTEXT_');
      expect(payload).not.toHaveProperty('content');
    }
  });
});
