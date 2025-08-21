
const { DynamoDBClient, PutItemCommand, GetItemCommand } = require("@aws-sdk/client-dynamodb");
const ddb = new DynamoDBClient({});
exports.handler = async (event) => {
  const table = process.env.TABLE_NAME;
  const route = event.requestContext.http.path;
  const method = event.requestContext.http.method;
  if (method === "POST" && route === "/items") {
    const body = JSON.parse(event.body || "{}");
    const id = body.id || Math.random().toString(36).slice(2);
    await ddb.send(new PutItemCommand({
      TableName: table,
      Item: { pk: { S: `ITEM#${id}` }, sk: { S: `ITEM#${id}` }, data: { S: JSON.stringify(body) } }
    }));
    return { statusCode: 201, body: JSON.stringify({ id }) };
  }
  const m = route.match(/^\/items\/(.+)$/);
  if (method === "GET" && m) {
    const id = m[1];
    const res = await ddb.send(new GetItemCommand({
      TableName: table,
      Key: { pk: { S: `ITEM#${id}` }, sk: { S: `ITEM#${id}` } }
    }));
    const data = res.Item ? JSON.parse(res.Item.data.S) : null;
    return { statusCode: data ? 200 : 404, body: JSON.stringify(data || { message: "Not found" }) };
  }
  return { statusCode: 404, body: JSON.stringify({ message: "Route not found" }) };
};
