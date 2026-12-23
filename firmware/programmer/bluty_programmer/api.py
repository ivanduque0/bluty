"""The CMS API calls the program needs. The tokens only live in memory."""

import requests

from .i18n import t

TIMEOUT = (5, 20)
ROLES = ("super_admin", "technician")  # the API refuses the rest too
EXPLAINED = ("INVALID_CREDENTIALS", "WRONG_CURRENT_PASSWORD", "INVALID_REFRESH_TOKEN", "DEVICE_WITHOUT_NETWORK")


class ApiError(Exception):
    def __init__(self, message, code=None):
        super().__init__(message)
        self.code = code


class Api:
    def __init__(self, server, session=None):
        self.server = server.strip().rstrip("/")
        self._http = session or requests.Session()
        self._access = None
        self._refresh = None

    def login(self, email, password):
        self._keep(self._send("POST", "/cms/auth/login", {"email": email, "password": password}))
        try:
            if self._send("GET", "/cms/auth/me")["role"] not in ROLES:
                raise ApiError(t("api.noAccess"), 403)
        except ApiError:
            self.logout()
            raise

    def logout(self):
        """Best effort: the session ends here even when the server can't be told."""
        token, self._access, self._refresh = self._refresh, None, None
        if token:
            try:
                self._send("POST", "/cms/auth/logout", {"refreshToken": token})
            except ApiError:
                pass

    def contracts(self):
        return self._call("GET", "/cms/contracts")

    def controllers(self, contract_id):
        return self._call("GET", f"/cms/contracts/{contract_id}/controllers")

    def linked_actuators(self, contract_id, controller_id):
        return self._call("GET", f"/cms/contracts/{contract_id}/controllers/{controller_id}/actuators")

    def actuators(self, contract_id):
        return self._call("GET", f"/cms/contracts/{contract_id}/actuators")

    def networks(self, contract_id):
        return self._call("GET", f"/cms/contracts/{contract_id}/device-networks")

    def gates(self, contract_id):
        return self._call("GET", f"/cms/contracts/{contract_id}/gates")

    def provisioning(self, device, password):
        """The device's secrets, which the API only gives with the person's own password (ADR-0013)."""
        return self._call("POST", f"/cms/contracts/{device.contract_id}/{device.kind}s/{device.id}/provisioning",
                          {"currentPassword": password})

    def _keep(self, tokens):
        self._access, self._refresh = tokens["accessToken"], tokens["refreshToken"]

    def _call(self, method, path, body=None):
        try:
            return self._send(method, path, body)
        except ApiError as error:
            if error.code != 401 or not self._refresh:
                raise
        # The access token lasts minutes: renew it once and repeat the call.
        self._keep(self._send("POST", "/cms/auth/refresh", {"refreshToken": self._refresh}))
        return self._send(method, path, body)

    def _send(self, method, path, body=None):
        headers = {"Authorization": f"Bearer {self._access}"} if self._access else {}
        try:
            # A redirect could carry the password somewhere else.
            response = self._http.request(method, self.server + path, json=body, headers=headers, timeout=TIMEOUT,
                                          allow_redirects=False)
        except requests.RequestException as error:
            raise ApiError(t("api.noConnection", server=self.server)) from error
        try:
            data = response.json() if response.content else None
        except ValueError:
            data = None
        if 200 <= response.status_code < 300:
            if data is None and response.status_code != 204:
                raise ApiError(t("api.notBluty", server=self.server))
            return data
        raise self._error(response.status_code, data)

    @staticmethod
    def _error(status, data):
        data = data if isinstance(data, dict) else {}
        code = data.get("code")
        if code in EXPLAINED:
            return ApiError(t(f"api.code.{code}"), code)
        if status == 401:
            return ApiError(t("api.sessionEnded"), 401)
        if status == 403:
            return ApiError(t("api.noAccess"), 403)
        if status == 429:
            return ApiError(t("api.tooMany"), 429)
        message = data.get("message")
        if isinstance(message, list):
            message = ", ".join(str(item) for item in message)
        return ApiError(t("api.other", status=status, detail=message or t("app.noDetail")), code or status)
