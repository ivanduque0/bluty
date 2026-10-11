import { serverApi, unwrap } from '@/lib/api/server-api';
import { ContractsList } from './contracts-list';

/** Loads the contracts on the server; searching happens in the browser. */
export async function ContractsTable() {
  const api = await serverApi();
  const contracts = await api.GET('/cms/contracts').then(unwrap);
  return <ContractsList contracts={contracts} />;
}
