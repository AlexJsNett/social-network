import { WsEvent } from "@sn/shared";
import cors from "cors";
import dotenv from "dotenv";
import express from "express";
import rateLimit from "express-rate-limit";
import helmet from "helmet";
import { WebSocketServer } from "ws";

dotenv.config();

const BUILD_VERSION =
  process.env.BUILD_VERSION ||
  `${process.env.npm_package_version || "1.0.0"}-${Date.now()}`;

const app = express();

app.use(
  helmet({
    contentSecurityPolicy: {
      directives: {
        defaultSrc: ["'self'"],
        styleSrc: ["'self'", "'unsafe-inline'"],
        scriptSrc: ["'self'"],
        imgSrc: ["'self'", "data:", "https:"],
        connectSrc: ["'self'", "ws:", "wss:"],
        fontSrc: ["'self'", "data:"],
      },
    },
    crossOriginEmbedderPolicy: false,
    crossOriginResourcePolicy: { policy: "cross-origin" },
    hsts: {
      maxAge: 31536000,
      includeSubDomains: true,
      preload: true,
    },
  })
);

const corsOptions = {
  origin: process.env.CORS_ORIGIN
    ? process.env.CORS_ORIGIN.split(",")
    : process.env.NODE_ENV === "production"
      ? false
      : ["http://localhost:3000"],
  credentials: true,
  optionsSuccessStatus: 200,
};

app.use(cors(corsOptions));

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: process.env.NODE_ENV === "production" ? 100 : 1000,
  message: "Too many requests from this IP, please try again later.",
  standardHeaders: true,
  legacyHeaders: false,
});

app.use(limiter);

app.use((req, res, next) => {
  res.setHeader(
    "Cache-Control",
    "no-store, no-cache, must-revalidate, proxy-revalidate"
  );
  res.setHeader("Pragma", "no-cache");
  res.setHeader("Expires", "0");
  res.setHeader("X-Build-Version", BUILD_VERSION);
  res.setHeader("X-Content-Type-Options", "nosniff");
  res.setHeader("X-DNS-Prefetch-Control", "off");
  res.setHeader("X-Download-Options", "noopen");
  res.setHeader("X-Permitted-Cross-Domain-Policies", "none");
  next();
});

app.use(
  express.json({
    limit: "10mb",
    strict: true,
    type: "application/json",
  })
);

app.use(express.urlencoded({ extended: false, limit: "10mb" }));

app.get("/api/health", (_, res) =>
  res.json({ status: "ok", version: BUILD_VERSION })
);

const PORT = process.env.PORT || 4000;

const server = app.listen(PORT, () =>
  console.log(`API running on http://localhost:${PORT}`)
);

const wss = new WebSocketServer({
  server,
  verifyClient: (info: { origin?: string }) => {
    const origin = info.origin;
    const allowedOrigins = process.env.CORS_ORIGIN
      ? process.env.CORS_ORIGIN.split(",")
      : process.env.NODE_ENV === "production"
        ? []
        : ["http://localhost:3000"];

    if (process.env.NODE_ENV === "production" && !origin) {
      return false;
    }

    if (process.env.NODE_ENV === "development") {
      return true;
    }

    return allowedOrigins.some((allowedOrigin) =>
      origin?.startsWith(allowedOrigin)
    );
  },
});

const MAX_MESSAGE_SIZE = 1024 * 1024; // 1MB

wss.on("connection", (ws, req) => {
  console.log("WS connected from:", req.socket.remoteAddress);

  ws.on("message", (msg) => {
    const messageSize = Buffer.isBuffer(msg)
      ? msg.length
      : msg.toString().length;

    if (messageSize > MAX_MESSAGE_SIZE) {
      console.error("Message too large:", messageSize);
      ws.close(1009, "Message too large");
      return;
    }

    try {
      const data = JSON.parse(msg.toString());
      console.log("Received:", data);
    } catch (error) {
      console.error("Invalid JSON format:", error);
      ws.close(1008, "Invalid JSON format");
    }
  });

  ws.on("error", (error) => {
    console.error("WebSocket error:", error);
  });

  ws.on("close", (code, reason) => {
    console.log("WebSocket closed:", code, reason.toString());
  });

  const event: WsEvent = { type: "USER_ONLINE", userId: "123" };
  ws.send(JSON.stringify(event));
});
