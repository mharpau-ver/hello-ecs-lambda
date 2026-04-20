const express = require('express');
const serverless = require('serverless-http');
const app = express();

const messages = [
  "Hello from the cloud!",
  "Cloud is just someone else's computer.",
  "ECS and Lambda are friends.",
  "Node.js is running here.",
  "Serverless is the way."
];

function getRandomMessage() {
  return messages[Math.floor(Math.random() * messages.length)];
}

const platform = process.env.PLATFORM || 'UNKNOWN';

app.get('/', (req, res) => {
  res.send(`<h1>${getRandomMessage()}</h1><p>Platform: ${platform}</p>`);
});

app.get('/ecs', (req, res) => {
  res.send(`<h1>${getRandomMessage()}</h1><p>Platform: ${platform} (Route /ecs)</p>`);
});

app.get('/health', (req, res) => {
  res.status(200).send('OK');
});

// For Lambda
module.exports.handler = serverless(app);

// For ECS (Local testing / Docker)
if (require.main === module) {
  const port = process.env.PORT || 8080;
  app.listen(port, () => {
    console.log(`Server listening on port ${port} (Platform: ${platform})`);
  });
}
