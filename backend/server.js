const express = require("express");
const { google } = require("googleapis");
const admin = require("firebase-admin");
const serviceAccount = require("./service-account.json");
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const app = express();
app.use(express.json());




const auth = new google.auth.GoogleAuth({
  keyFile: "./service-account.json",  
  scopes: ["https://www.googleapis.com/auth/firebase.messaging"],
});

async function getAccessToken() {
  const client = await auth.getClient();
  const tokenResponse = await client.getAccessToken();
  return tokenResponse.token;
}

app.post("/sendNotification", async (req, res) => {
  try {
    const { token, senderId, senderName, messageType, text } = req.body;
    const accessToken = await getAccessToken();

    const response = await fetch(
      `https://fcm.googleapis.com/v1/projects/${serviceAccount.project_id}/messages:send`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Authorization": `Bearer ${accessToken}`,
        },
        body: JSON.stringify({
          message: {
            token,
            data: { senderId, senderName, messageType, text },
            notification: {
              title: senderName,
              body:
                messageType === "text"
      ? (text ? text.substring(0, text.length > 20 ? 20 : text.length) : "")
      : `${senderName} sent a ${messageType}`,
            },
          },
        }),
      }
    );

    const result = await response.json();
    res.json(result);
  } catch (err) {
    console.error("Error sending notification:", err);
    res.status(500).json({ error: err.message });
  }
});


app.post("/sendReminder", async (req, res) => {
  try {
    const { token, title, body } = req.body;
    if (!token) return res.status(400).json({ error: "Token missing" });

   const message = {
  token: token,
  notification: { title, body },
  data: { type: "reminder", title, body }
};


    const response = await admin.messaging().send(message);
    res.json({ success: true, response });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});


app.post("/broadcastNotification", async (req, res) => {
  try {
    const { tokens, title, body } = req.body;

    if (!tokens || !Array.isArray(tokens) || tokens.length === 0) {
      return res.status(400).json({ error: "Tokens array is missing or empty" });
    }

    if (!title || !body) {
      return res.status(400).json({ error: "Title or body is missing" });
    }

    const message = {
  token: tokens,
  notification: { title, body },
  data: { type: "broadcast", title, body }
};


   
    const response = await admin.messaging().sendEachForMulticast(message);

    console.log("Broadcast response:", response);
    return res.status(200).json({ success: true, response });
  } catch (error) {
    console.error("Error sending broadcast:", error);
    return res.status(500).json({ error: error.message });
  }
});
app.listen(3000, () => console.log("Server running on port 3000"));

