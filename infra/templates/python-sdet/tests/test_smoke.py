import httpx
from pydantic import BaseModel


class GetResponse(BaseModel):
    url: str
    args: dict[str, str]
    headers: dict[str, str]


def test_get_smoke(api_client: httpx.Client) -> None:
    response = api_client.get("/get", params={"suite": "smoke"})
    assert response.status_code == 200

    payload = GetResponse.model_validate(response.json())
    assert payload.args["suite"] == "smoke"


def test_post_json_smoke(api_client: httpx.Client) -> None:
    body = {"project": "sdet-template", "status": "ok"}
    response = api_client.post("/post", json=body)
    assert response.status_code == 200

    data = response.json()
    assert data["json"] == body
