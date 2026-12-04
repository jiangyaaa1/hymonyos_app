import { common } from '@kit.AbilityKit';
import { relationalStore } from '@kit.ArkData';

// UI 与持久化分离。记录分类型保存，后续可无损迁移为独立业务表。
// 同一数据库供页面和 FormExtensionAbility 使用，避免跨进程 Preferences 缓存不一致。
export class Repository {
  private static instance: Repository = new Repository();
  private database: relationalStore.RdbStore | undefined = undefined;
  private opening: Promise<void> | undefined = undefined;

  static shared(): Repository { return Repository.instance; }

  async open(context: common.Context): Promise<void> {
    if (this.database !== undefined) { return; }
    if (this.opening !== undefined) { return this.opening; }
    this.opening = this.initialize(context);
    try { await this.opening; } finally { this.opening = undefined; }
  }

  private async initialize(context: common.Context): Promise<void> {
    const db = await relationalStore.getRdbStore(context, {
      name: 'qingjian.db', securityLevel: relationalStore.SecurityLevel.S2, encrypt: true
    });
    await db.executeSql('CREATE TABLE IF NOT EXISTS records (id TEXT NOT NULL, kind TEXT NOT NULL, payload TEXT NOT NULL, updated_at INTEGER NOT NULL, PRIMARY KEY (kind, id))');
    await db.executeSql('CREATE INDEX IF NOT EXISTS record_kind ON records(kind, updated_at)');
    this.database = db;
  }

  private db(): relationalStore.RdbStore {
    if (this.database === undefined) { throw new Error('本地数据库尚未就绪，请稍后重试'); }
    return this.database;
  }

  async all<T>(kind: string): Promise<T[]> {
    const rows = await this.db().querySql('SELECT payload FROM records WHERE kind = ? ORDER BY updated_at DESC, id DESC', [kind]);
    const output: T[] = [];
    try {
      while (rows.goToNextRow()) { output.push(JSON.parse(rows.getString(0)) as T); }
    } finally { rows.close(); }
    return output;
  }

  async put<T>(kind: string, id: string, value: T): Promise<void> {
    await this.db().executeSql('INSERT OR REPLACE INTO records (id, kind, payload, updated_at) VALUES (?, ?, ?, ?)',
      [id, kind, JSON.stringify(value), Date.now()]);
  }

  async remove(kind: string, id: string): Promise<void> {
    await this.db().executeSql('DELETE FROM records WHERE kind = ? AND id = ?', [kind, id]);
  }
}
