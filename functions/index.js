const functions = require("firebase-functions");
const admin = require("firebase-admin");
const axios = require("axios");

admin.initializeApp();

exports.sendEmergencySMS = functions.https.onCall(async (data, context) => {
  const { type, userName, lat, lng, alertId } = data;

  const destinationNumber = "8590318390"; // your number

  const message = `EMERGENCY ALERT:
Type: ${type}
From: ${userName}
Location: https://maps.google.com/?q=${lat},${lng}
Alert ID: ${alertId}`;

  try {
    const response = await axios.post(
      "https://www.fast2sms.com/dev/bulkV2",
      {
        route: "v3",
        sender_id: "TXTIND",
        message: message,
        language: "english",
        numbers: destinationNumber,
      },
      {
        headers: {
          authorization: "zFDVyf1ktWhp6g3o0dNej4BOG8rIsPXR9C2TnabxYiQqJSEMvlxXe10ZMQo7qDJSGvbR2uU8H9m4Kdgk",   // <-- VERY IMPORTANT
        },
      }
    );

    return { success: true, response: response.data };
  } catch (error) {
    console.error("SMS Error:", error);
    throw new functions.https.HttpsError("unknown", "SMS failed");
  }
});
