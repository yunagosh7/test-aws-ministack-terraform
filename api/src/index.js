const express = require('express');
const { SQSClient, ListQueuesCommand, SendMessageCommand } = require("@aws-sdk/client-sqs");
require('dotenv').config();


const client = new SQSClient({ region: "us-west-1" });
const SQS_QUEUE_URL = process.env.SQS_QUEUE_URL

const params = { /** input parameters */ };
const command = new ListQueuesCommand(params);

const app = express()
const port = 3000

app.use(express.json())

app.get('/', (req, res) => {
  res.send('Hello World!')
})

app.post('/orders', (req, res) => {
  if(!req.body) return res.json({"error": "empty order"}).status(400);
  const order = req.body 
  const result = sendOrderToQueue(JSON.stringify(order))
  return res.json(result);
})

app.listen(port, () => {
  console.log(`Example app listening on port ${port}`)
})


const sendOrderToQueue = async (order) => {
  const command = new SendMessageCommand({
    QueueUrl: SQS_QUEUE_URL,
    DelaySeconds: 0,
    MessageBody: order
  });

  const response = await client.send(command);
  console.log(response);
  return response;
};



