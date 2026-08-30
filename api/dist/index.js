"use strict";
var __awaiter = (this && this.__awaiter) || function (thisArg, _arguments, P, generator) {
    function adopt(value) { return value instanceof P ? value : new P(function (resolve) { resolve(value); }); }
    return new (P || (P = Promise))(function (resolve, reject) {
        function fulfilled(value) { try { step(generator.next(value)); } catch (e) { reject(e); } }
        function rejected(value) { try { step(generator["throw"](value)); } catch (e) { reject(e); } }
        function step(result) { result.done ? resolve(result.value) : adopt(result.value).then(fulfilled, rejected); }
        step((generator = generator.apply(thisArg, _arguments || [])).next());
    });
};
const express = require('express');
require('dotenv').config();
const { SNSClient, PublishCommand } = require("@aws-sdk/client-sns");
const client = new SNSClient({
    region: process.env.APP_REGION || "us-west-1",
    endpoint: process.env.AWS_ENDPOINT_URL || "http://localhost:4566",
    credentials: {
        accessKeyId: "test",
        secretAccessKey: "test"
    }
});
const topicArn = process.env.TOPIC_ARN;
const app = express();
const port = 3000;
app.use(express.json());
app.get('/', (req, res) => {
    res.send('Hello World!');
});
app.post('/orders', (req, res) => __awaiter(void 0, void 0, void 0, function* () {
    try {
        if (!req.body || Object.keys(req.body).length === 0) {
            return res.status(400).json({ "error": "empty order" });
        }
        const order = req.body;
        const result = yield sendOrderToTopic(order);
        return res.json(result);
    }
    catch (error) {
        console.error(error);
        if (error instanceof Error) {
            return res.status(500).json({ error: error.message });
        }
        return res.status(500).json({ error: "Ocurrio un error" });
    }
}));
app.listen(port, () => {
    console.log(`Example app listening on port ${port}`);
});
const sendOrderToTopic = (order) => __awaiter(void 0, void 0, void 0, function* () {
    const message = JSON.stringify(order);
    console.log(topicArn);
    const command = new PublishCommand({
        Message: message,
        TopicArn: topicArn,
    });
    const response = yield client.send(command);
    console.log(response);
    return response;
});
