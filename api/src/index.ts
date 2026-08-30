const express = require('express');
require('dotenv').config();
const { SNSClient, PublishCommand } = require("@aws-sdk/client-sns");


const client = new SNSClient({ 
  region: process.env.APP_REGION || "us-west-1",
  endpoint: process.env.AWS_ENDPOINT_URL || "http://localhost:4566",
  credentials: {
    accessKeyId: process.env.AWS_ACCESS_KEY,
    secretAccessKey: process.env.AWS_SECRET_KEY
  }
});
const topicArn = process.env.ORDERS_TOPIC_ARN

const app = express()
const port = process.env.API_PORT ?? 3000

app.use(express.json())

app.get('/', (req, res) => {
  res.send('Hello World!')
})

app.post('/orders', async (req, res) => {
  try {
    if (!req.body || Object.keys(req.body).length === 0) {
      return res.status(400).json({ "error": "empty order" });
    }
    const order = req.body;
    
    const result = await sendOrderToTopic(order); 
    
    return res.json(result);
  } catch (error) {
    console.error(error);
    if(error instanceof Error) {
      return res.status(500).json({ error: error.message });
    }
    return res.status(500).json({ error: "Ocurrio un error" });
  }
});

app.listen(port, () => {
  console.log(`Example app listening on port ${port}`)
})


const sendOrderToTopic = async (order) => {
  
  const message = JSON.stringify(order);
  console.log(topicArn)
  const command = new PublishCommand({
    Message: message,
    TopicArn: topicArn,
  })
  
  const response = await client.send(command);

  console.log(response);
  return response;
};



