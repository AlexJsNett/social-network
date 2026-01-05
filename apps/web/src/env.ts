import { z } from "zod";

const envSchema = z.object({
  NEXT_PUBLIC_APP_URL: z
    .string()
    .url("NEXT_PUBLIC_APP_URL must be a valid URL")
    .optional(),
  NEXT_PUBLIC_BUILD_ID: z.string().optional(),
  NODE_ENV: z
    .enum(["development", "production", "test"])
    .default("development"),
});

function validateEnv() {
  try {
    return envSchema.parse(process.env);
  } catch (error: unknown) {
    if (error instanceof z.ZodError) {
      console.error("❌ Invalid environment variables:");
      console.error("");
      error.errors.forEach((err: z.ZodIssue) => {
        const envKey = err.path[0] as string;
        console.error(`  • ${envKey}: ${err.message}`);
        if (process.env[envKey]) {
          console.error(`    Current value: ${process.env[envKey]}`);
        } else {
          console.error(`    Variable is missing or empty`);
        }
      });
      console.error("");
      console.error("Please check your .env file and fix the errors above.");
      process.exit(1);
    }
    throw error;
  }
}

if (typeof window === "undefined") {
  validateEnv();
}

export const env = {
  NEXT_PUBLIC_APP_URL: process.env.NEXT_PUBLIC_APP_URL,
  NEXT_PUBLIC_BUILD_ID: process.env.NEXT_PUBLIC_BUILD_ID,
  NODE_ENV: process.env.NODE_ENV || "development",
};

export type Env = z.infer<typeof envSchema>;
