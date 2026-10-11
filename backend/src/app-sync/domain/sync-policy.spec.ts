import { contractsWithKeys } from './sync-policy.js';

const membership = (contractId: string, suspended: boolean) => ({
  suspended,
  contract: { id: contractId },
});

describe('contractsWithKeys', () => {
  it('includes a contract while any membership in it is not suspended', () => {
    expect(
      contractsWithKeys([
        membership('torres', true),
        membership('torres', false),
        membership('quinta', true),
      ]),
    ).toEqual(new Set(['torres']));
  });

  it('is empty when every membership is suspended', () => {
    expect(contractsWithKeys([membership('torres', true)])).toEqual(new Set());
  });
});
