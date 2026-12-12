"""Create the Home Assistant account on a brand-new setup.

Runs inside the Home Assistant container (see `task up`), with the values from
.env passed as environment variables. It does what the welcome screens in the
browser do, through the same API, and does nothing if an account already exists.

The onboarding API is internal to Home Assistant; this was written against
version 2026.12.2 and may need adjusting after an upgrade.
"""

import asyncio
import os
import sys

import aiohttp

URL = "http://localhost:8123"
CLIENT_ID = URL + "/"
# The dashboard declared under lovelace: in configuration.yaml.
DEFAULT_DASHBOARD = "home-lab"


def env(name: str) -> str:
    return os.environ.get(name, "").strip()


async def wait_for_status(session: aiohttp.ClientSession) -> list | None:
    """Return the onboarding steps, or None when onboarding is already finished."""
    for _ in range(90):
        try:
            async with session.get(f"{URL}/api/onboarding") as resp:
                if resp.status == 200:
                    return await resp.json()
                if resp.status == 404:
                    return None
        except aiohttp.ClientError:
            pass
        await asyncio.sleep(2)
    sys.exit("Home Assistant did not answer on port 8123.")


async def apply_settings(session: aiohttp.ClientSession, token: str) -> None:
    """Set time zone, country and home location, like the welcome screens do,
    and open the YAML dashboard by default instead of the generated one."""
    config = {"time_zone": env("TZ"), "country": env("HA_COUNTRY"), "language": env("HA_LANGUAGE")}
    if env("HA_LATITUDE") and env("HA_LONGITUDE"):
        config["latitude"] = float(env("HA_LATITUDE"))
        config["longitude"] = float(env("HA_LONGITUDE"))
    config = {key: value for key, value in config.items() if value != ""}
    commands = {
        "the location settings": {"type": "config/core/update", **config},
        "the default dashboard": {
            "type": "frontend/set_system_data",
            "key": "core",
            "value": {"default_panel": DEFAULT_DASHBOARD},
        },
    }
    async with session.ws_connect(f"{URL}/api/websocket") as ws:
        await ws.receive_json()
        await ws.send_json({"type": "auth", "access_token": token})
        await ws.receive_json()
        for number, (what, command) in enumerate(commands.items(), start=1):
            await ws.send_json({"id": number, **command})
            result = await ws.receive_json()
            if not result.get("success"):
                print(f"Could not apply {what}: {result.get('error')}")


async def main() -> None:
    username, password = env("HA_USERNAME"), env("HA_PASSWORD")
    async with aiohttp.ClientSession() as session:
        steps = await wait_for_status(session)
        done = {step["step"] for step in steps or [] if step["done"]}
        if steps is None or "user" in done:
            print("Home Assistant already has an account.")
            return
        if not username or not password:
            print("HA_USERNAME / HA_PASSWORD are not set in .env:")
            print(f"create your account in the browser at {URL}")
            return

        payload = {
            "client_id": CLIENT_ID,
            "name": env("HA_NAME") or username,
            "username": username,
            "password": password,
            "language": env("HA_LANGUAGE") or "en",
        }
        async with session.post(f"{URL}/api/onboarding/users", json=payload) as resp:
            if resp.status != 200:
                sys.exit(f"Could not create the account: {await resp.text()}")
            code = (await resp.json())["auth_code"]

        form = {"client_id": CLIENT_ID, "grant_type": "authorization_code", "code": code}
        async with session.post(f"{URL}/auth/token", data=form) as resp:
            if resp.status != 200:
                sys.exit(f"Account created, but could not sign in: {await resp.text()}")
            token = (await resp.json())["access_token"]
        headers = {"Authorization": f"Bearer {token}"}

        await apply_settings(session, token)

        finish = {
            "core_config": None,
            "analytics": None,
            "integration": {"client_id": CLIENT_ID, "redirect_uri": f"{URL}/?auth_callback=1"},
        }
        for step, body in finish.items():
            async with session.post(f"{URL}/api/onboarding/{step}", json=body, headers=headers) as resp:
                if resp.status != 200:
                    sys.exit(f"Account created, but step '{step}' failed: {await resp.text()}")

        print(f"Home Assistant account '{username}' created. Log in at {URL}")


asyncio.run(main())
