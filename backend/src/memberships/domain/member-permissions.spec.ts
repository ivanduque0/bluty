import type { Actor } from '../../shared/application/actor.js';
import {
  MemberNotManageableError,
  SetByAdministrationError,
} from './membership-errors.js';
import {
  assertMayAssignRole,
  assertMayManage,
  assertMayUndo,
  partialName,
} from './member-permissions.js';
import type { Membership } from './membership.js';

const cms: Actor = { type: 'cms_user', id: 'staff-1' };
const primary: Actor = { type: 'member', id: 'membership-1' };
const membership = (role: Membership['role']) => ({ role }) as Membership;

describe('member permissions', () => {
  it('lets primary members manage secondary members and employees only', () => {
    expect(() =>
      assertMayManage(primary, membership('employee')),
    ).not.toThrow();
    expect(() =>
      assertMayManage(primary, membership('secondary')),
    ).not.toThrow();
    expect(() => assertMayManage(primary, membership('primary'))).toThrow(
      MemberNotManageableError,
    );
    expect(() => assertMayManage(cms, membership('primary'))).not.toThrow();
  });

  it('keeps the primary role for the administration', () => {
    expect(() => assertMayAssignRole(primary, 'primary')).toThrow(
      MemberNotManageableError,
    );
    expect(() => assertMayAssignRole(primary, 'employee')).not.toThrow();
    expect(() => assertMayAssignRole(cms, 'primary')).not.toThrow();
  });

  it('lets only the administration undo what it set', () => {
    expect(() => assertMayUndo(primary, 'cms_user')).toThrow(
      SetByAdministrationError,
    );
    expect(() => assertMayUndo(primary, 'member')).not.toThrow();
    expect(() => assertMayUndo(cms, 'cms_user')).not.toThrow();
    expect(() => assertMayUndo(cms, 'member')).not.toThrow();
  });

  it.each([
    ['María Gómez Pérez', 'María G.'],
    ['  pedro   pérez ', 'pedro P.'],
    ['Ana', 'Ana'],
  ])('shows %o as %o', (full, partial) => {
    expect(partialName(full)).toBe(partial);
  });
});
