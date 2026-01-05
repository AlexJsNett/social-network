import dotenv from "dotenv";
import { z } from "zod";

dotenv.config();

const envSchema = z.object({
  NODE_ENV: z
    .enum(["development", "production", "test"])
    .default("development"),
  PORT: z
    .string()
    .regex(/^\d+$/, "PORT must be a number")
    .transform((val: string) => parseInt(val, 10))
    .pipe(z.number().int().min(1).max(65535))
    .default("4000"),
  CORS_ORIGIN: z.string().optional(),
  BUILD_VERSION: z.string().optional(),
});

function validateEnv() {
  try {
    return envSchema.parse(process.env);
  } catch (error: unknown) {
    if (error instanceof z.ZodError) {
      console.error("❌ Invalid environment variables:");
      console.error("");
      error.errors.forEach((err: z.ZodIssue) => {
        console.error(`  • ${err.path.join(".")}: ${err.message}`);
        if (err.path.length > 0 && process.env[err.path[0] as string]) {
          console.error(
            `    Current value: ${process.env[err.path[0] as string]}`
          );
        }
      });
      console.error("");
      console.error("Please check your .env file and fix the errors above.");
      process.exit(1);
    }
    throw error;
  }
}

export const env = validateEnv();

export type Env = z.infer<typeof envSchema>;
