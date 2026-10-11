import { encodeAppUserCursor } from '../../domain/app-user-cursor.js';
import { InvalidAppUserCursorError } from '../../domain/membership-errors.js';
import { AppUserDirectory } from '../ports/app-user-directory.js';
import {
  ListAppUsersUseCase,
  MAX_APP_USERS_PAGE_SIZE,
} from './list-app-users.use-case.js';

class RecordingDirectory extends AppUserDirectory {
  calls: Parameters<AppUserDirectory['search']>[] = [];

  search(...args: Parameters<AppUserDirectory['search']>) {
    this.calls.push(args);
    return Promise.resolve({ items: [], nextCursor: null });
  }
}

describe('ListAppUsersUseCase', () => {
  let directory: RecordingDirectory;
  let list: ListAppUsersUseCase;

  beforeEach(() => {
    directory = new RecordingDirectory();
    list = new ListAppUsersUseCase(directory);
  });

  it('passes the search on with a decoded cursor and a capped page size', async () => {
    const cursor = {
      name: 'maria gomez',
      id: '1b2c3d4e-5f6a-4b7c-8d9e-0f1a2b3c4d5e',
    };

    await list.execute(
      { search: 'maría', contractId: 'c1' },
      encodeAppUserCursor(cursor),
      1000,
    );

    expect(directory.calls).toEqual([
      [
        { search: 'maría', contractId: 'c1' },
        { cursor, limit: MAX_APP_USERS_PAGE_SIZE },
      ],
    ]);
  });

  it('starts from the first page with the default size', async () => {
    await list.execute({ contractId: 'c1' });

    expect(directory.calls).toEqual([
      [{ contractId: 'c1' }, { cursor: null, limit: 50 }],
    ]);
  });

  it('lists nothing when neither a search nor a contract is given', async () => {
    await expect(list.execute({})).resolves.toEqual({
      items: [],
      nextCursor: null,
    });
    expect(directory.calls).toEqual([]);
  });

  it('rejects a cursor it did not produce', async () => {
    await expect(
      list.execute({ search: 'ma' }, 'garbage'),
    ).rejects.toBeInstanceOf(InvalidAppUserCursorError);
    expect(directory.calls).toEqual([]);
  });
});
