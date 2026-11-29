# 1. GET-запрос с проверкой статуса, заголовков и JSONPath
GET {{base_url}}/get?suite=hurl
Authorization: Bearer {{token}}

HTTP 200
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.args.suite" == "hurl"

# 2. POST-запрос с JSON-телом и валидацией ответа
POST {{base_url}}/post
Authorization: Bearer {{token}}
Content-Type: application/json
{
  "project": "sdet-template",
  "runner": "hurl"
}

HTTP 200
[Asserts]
jsonpath "$.json.runner" == "hurl"

