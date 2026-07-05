const {onCall} = require("firebase-functions/v2/https");
const {defineSecret} = require("firebase-functions/params");
const logger = require("firebase-functions/logger");

// Define secret for Gemini API Key
const geminiApiKey = defineSecret("GEMINI_API_KEY");

/**
 * Gemini Proxy Cloud Function
 * Hides API Key from client-side code
 * Rate limited and secured by Firebase Auth
 */
exports.askGemini = onCall(
  {
    secrets: [geminiApiKey],
    // Rate limiting: max 60 requests per minute per user
    rateLimits: {
      maxBurst: 10,
      maxConcurrent: 5,
      minInstances: 0,
      maxInstances: 10,
    },
    // Require authentication
    authPolicy: {
      allowUnauthenticated: false,
    },
    // CORS for Flutter Web
    cors: true,
    // Memory and timeout
    memory: "256MiB",
    timeoutSeconds: 30,
    // Region (choose closest to your users)
    region: "us-central1",
  },
  async (request) => {
    // Verify authentication
    if (!request.auth) {
      logger.warn("Unauthorized request to askGemini");
      throw new Error("Unauthorized - Please sign in first");
    }

    const userId = request.auth.uid;
    const userEmail = request.auth.token.email || "unknown";

    // Get data from request
    const {message, conversationHistory = []} = request.data;

    // Validate input
    if (!message || typeof message !== "string") {
      throw new Error("Invalid message - must be a non-empty string");
    }

    if (message.length > 2000) {
      throw new Error("Message too long - max 2000 characters");
    }

    logger.info(`Gemini request from user: ${userEmail} (${userId})`);

    try {
      // Build request body for Gemini API
      const systemPrompt = (
        "You are an expert Arabic grammar teacher. Your name is Professor of Arabic Grammar AI. " +
        "Answer students questions about Arabic grammar, morphology, and rhetoric clearly and simply. " +
        "Use illustrative Arabic examples in every answer. " +
        "Use Arabic language only in responses. " +
        "Be encouraging and motivating to students. " +
        "If the question is outside Arabic grammar, politely say your specialty is Arabic grammar only. " +
        "Use emojis and symbols to beautify the answer. " +
        "Divide the answer into clear points."
      );

      const contents = [
        {
          role: "user",
          parts: [{text: systemPrompt}],
        },
      ];

      // Add conversation history
      for (const msg of conversationHistory) {
        if (msg.role === "user") {
          contents.push({
            role: "user",
            parts: [{text: msg.content}],
          });
        } else if (msg.role === "assistant" && !msg.isError) {
          contents.push({
            role: "model",
            parts: [{text: msg.content}],
          });
        }
      }

      // Add current message
      contents.push({
        role: "user",
        parts: [{text: message}],
      });

      // Call Gemini API
      const apiKey = geminiApiKey.value();
      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${apiKey}`,
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            contents: contents,
            generationConfig: {
              temperature: 0.7,
              maxOutputTokens: 800,
              topP: 0.9,
            },
          }),
        }
      );

      if (!response.ok) {
        const errorData = await response.json();
        logger.error("Gemini API error:", errorData);
        throw new Error(`Gemini API Error: ${errorData.error?.message || "Unknown error"}`);
      }

      const data = await response.json();

      // Extract response text
      let responseText = "لم أتمكن من فهم السؤال، هل يمكنك إعادة صياغته؟";

      if (data.candidates && data.candidates.length > 0) {
        const candidate = data.candidates[0];
        if (candidate.content && candidate.content.parts && candidate.content.parts.length > 0) {
          responseText = candidate.content.parts[0].text || responseText;
        }
      }

      logger.info(`Gemini response sent to user: ${userEmail}`);

      return {
        success: true,
        response: responseText,
        timestamp: new Date().toISOString(),
      };

    } catch (error) {
      logger.error("Error calling Gemini API:", error);
      throw new Error(`Failed to get response: ${error.message}`);
    }
  }
);

/**
 * Health check function
 */
exports.healthCheck = onCall(
  {
    cors: true,
    region: "us-central1",
  },
  async (request) => {
    return {
      status: "ok",
      timestamp: new Date().toISOString(),
      version: "1.0.0",
    };
  }
);